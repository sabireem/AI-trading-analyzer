import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:crypto/crypto.dart';
import 'package:logger/logger.dart';
import '../../config/app_config.dart';
import 'storage_service.dart';

/// Service for Zerodha Kite API integration
class KiteService {
  final Dio _dio;
  final SecureStorageService _storage;
  final Logger _logger = Logger();
  
  String? _accessToken;
  
  KiteService(this._storage) : _dio = Dio(BaseOptions(
    baseUrl: AppConfig.kiteBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  )) {
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => _logger.d(obj),
    ));
    
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          _logger.e('API Error: ${error.message}');
          handler.next(error);
        },
      ),
    );
  }
  
  /// Initialize service by loading saved access token
  Future<void> initialize() async {
    _accessToken = await _storage.getAccessToken();
    if (_accessToken != null) {
      _setAuthHeader(_accessToken!);
      _logger.i('Kite service initialized with saved token');
    }
  }
  
  /// Get Kite login URL for OAuth
  String getLoginUrl() {
    return '${AppConfig.kiteAuthUrl}?api_key=${AppConfig.kiteApiKey}&v=3';
  }
  
  /// Generate session from request token (after OAuth callback)
  Future<Map<String, dynamic>> generateSession(String requestToken) async {
    try {
      final checksum = _generateChecksum(requestToken);
      
      final response = await _dio.post(
        '/session/token',
        data: {
          'api_key': AppConfig.kiteApiKey,
          'request_token': requestToken,
          'checksum': checksum,
        },
      );
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        final data = response.data['data'];
        _accessToken = data['access_token'];
        
        // Save token and user info
        await _storage.saveAccessToken(_accessToken!);
        await _storage.saveUserInfo(
          userId: data['user_id'],
          userName: data['user_name'],
          email: data['email'],
        );
        
        _setAuthHeader(_accessToken!);
        _logger.i('Session generated successfully');
        
        return data;
      } else {
        throw Exception('Failed to generate session: ${response.data}');
      }
    } catch (e) {
      _logger.e('Session generation error: $e');
      rethrow;
    }
  }
  
  /// Generate SHA-256 checksum for authentication
  String _generateChecksum(String requestToken) {
    final input = '${AppConfig.kiteApiKey}$requestToken${AppConfig.kiteApiSecret}';
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
  
  /// Set authorization header
  void _setAuthHeader(String token) {
    _dio.options.headers['Authorization'] = 'token ${AppConfig.kiteApiKey}:$token';
  }
  
  // ========== MARKET DATA ==========
  
  /// Get real-time quote for instruments
  /// Example: ['NSE:INFY', 'BSE:SENSEX']
  Future<Map<String, dynamic>> getQuote(List<String> instruments) async {
    try {
      final response = await _dio.get(
        '/quote',
        queryParameters: {'i': instruments.join(',')},
      );
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch quote');
      }
    } catch (e) {
      _logger.e('Get quote error: $e');
      rethrow;
    }
  }
  
  /// Get OHLC (Open, High, Low, Close) data
  Future<Map<String, dynamic>> getOHLC(List<String> instruments) async {
    try {
      final response = await _dio.get(
        '/quote/ohlc',
        queryParameters: {'i': instruments.join(',')},
      );
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch OHLC');
      }
    } catch (e) {
      _logger.e('Get OHLC error: $e');
      rethrow;
    }
  }
  
  /// Get historical data (candlestick data)
  /// interval: minute, day, 3minute, 5minute, 10minute, 15minute, 30minute, 60minute
  Future<List<dynamic>> getHistoricalData({
    required String instrumentToken,
    required String interval,
    required DateTime from,
    required DateTime to,
    bool continuous = false,
  }) async {
    try {
      final response = await _dio.get(
        '/instruments/historical/$instrumentToken/$interval',
        queryParameters: {
          'from': from.toIso8601String(),
          'to': to.toIso8601String(),
          'continuous': continuous ? 1 : 0,
        },
      );
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data']['candles'];
      } else {
        throw Exception('Failed to fetch historical data');
      }
    } catch (e) {
      _logger.e('Get historical data error: $e');
      rethrow;
    }
  }
  
  /// Get list of all tradable instruments
  Future<List<dynamic>> getInstruments({String? exchange}) async {
    try {
      final url = exchange != null
          ? '/instruments/$exchange'
          : '/instruments';
      
      final response = await _dio.get(url);
      
      if (response.statusCode == 200) {
        // Response is CSV format, parse it
        return _parseInstrumentsCsv(response.data);
      } else {
        throw Exception('Failed to fetch instruments');
      }
    } catch (e) {
      _logger.e('Get instruments error: $e');
      rethrow;
    }
  }
  
  List<Map<String, dynamic>> _parseInstrumentsCsv(String csv) {
    final lines = csv.split('\n');
    if (lines.isEmpty) return [];
    
    final headers = lines[0].split(',');
    final instruments = <Map<String, dynamic>>[];
    
    for (int i = 1; i < lines.length; i++) {
      if (lines[i].trim().isEmpty) continue;
      
      final values = lines[i].split(',');
      final instrument = <String, dynamic>{};
      
      for (int j = 0; j < headers.length && j < values.length; j++) {
        instrument[headers[j].trim()] = values[j].trim();
      }
      
      instruments.add(instrument);
    }
    
    return instruments;
  }
  
  // ========== PORTFOLIO ==========
  
  /// Get user's holdings (long-term positions)
  Future<List<dynamic>> getHoldings() async {
    try {
      final response = await _dio.get('/portfolio/holdings');
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch holdings');
      }
    } catch (e) {
      _logger.e('Get holdings error: $e');
      rethrow;
    }
  }
  
  /// Get user's positions (intraday + overnight)
  Future<Map<String, dynamic>> getPositions() async {
    try {
      final response = await _dio.get('/portfolio/positions');
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch positions');
      }
    } catch (e) {
      _logger.e('Get positions error: $e');
      rethrow;
    }
  }
  
  /// Convert position (MIS to CNC or vice versa)
  Future<bool> convertPosition({
    required String exchange,
    required String tradingsymbol,
    required String transactionType,
    required String positionType,
    required int quantity,
    required String oldProduct,
    required String newProduct,
  }) async {
    try {
      final response = await _dio.put(
        '/portfolio/positions',
        data: {
          'exchange': exchange,
          'tradingsymbol': tradingsymbol,
          'transaction_type': transactionType,
          'position_type': positionType,
          'quantity': quantity,
          'old_product': oldProduct,
          'new_product': newProduct,
        },
      );
      
      return response.statusCode == 200 && response.data['status'] == 'success';
    } catch (e) {
      _logger.e('Convert position error: $e');
      rethrow;
    }
  }
  
  // ========== ORDERS ==========
  
  /// Place a new order
  /// transactionType: BUY or SELL
  /// product: CNC (delivery), MIS (intraday), NRML (normal)
  /// orderType: MARKET, LIMIT, SL (stop-loss limit), SL-M (stop-loss market)
  Future<String> placeOrder({
    required String exchange,
    required String tradingsymbol,
    required String transactionType,
    required int quantity,
    required String product,
    required String orderType,
    double? price,
    double? triggerPrice,
    String? validity,
    int? disclosedQuantity,
    String? tag,
  }) async {
    try {
      final orderData = {
        'exchange': exchange,
        'tradingsymbol': tradingsymbol,
        'transaction_type': transactionType,
        'quantity': quantity,
        'product': product,
        'order_type': orderType,
        'validity': validity ?? 'DAY',
      };
      
      if (price != null) orderData['price'] = price;
      if (triggerPrice != null) orderData['trigger_price'] = triggerPrice;
      if (disclosedQuantity != null) orderData['disclosed_quantity'] = disclosedQuantity;
      if (tag != null) orderData['tag'] = tag;
      
      final response = await _dio.post(
        '/orders/regular',
        data: orderData,
      );
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        final orderId = response.data['data']['order_id'];
        _logger.i('Order placed successfully: $orderId');
        return orderId;
      } else {
        throw Exception('Failed to place order: ${response.data}');
      }
    } catch (e) {
      _logger.e('Place order error: $e');
      rethrow;
    }
  }
  
  /// Get all orders
  Future<List<dynamic>> getOrders() async {
    try {
      final response = await _dio.get('/orders');
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch orders');
      }
    } catch (e) {
      _logger.e('Get orders error: $e');
      rethrow;
    }
  }
  
  /// Get order history for a specific order
  Future<List<dynamic>> getOrderHistory(String orderId) async {
    try {
      final response = await _dio.get('/orders/$orderId');
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch order history');
      }
    } catch (e) {
      _logger.e('Get order history error: $e');
      rethrow;
    }
  }
  
  /// Modify an existing order
  Future<String> modifyOrder({
    required String orderId,
    String? orderType,
    int? quantity,
    double? price,
    double? triggerPrice,
    String? validity,
    int? disclosedQuantity,
  }) async {
    try {
      final modifyData = <String, dynamic>{};
      
      if (orderType != null) modifyData['order_type'] = orderType;
      if (quantity != null) modifyData['quantity'] = quantity;
      if (price != null) modifyData['price'] = price;
      if (triggerPrice != null) modifyData['trigger_price'] = triggerPrice;
      if (validity != null) modifyData['validity'] = validity;
      if (disclosedQuantity != null) modifyData['disclosed_quantity'] = disclosedQuantity;
      
      final response = await _dio.put(
        '/orders/regular/$orderId',
        data: modifyData,
      );
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        _logger.i('Order modified successfully: $orderId');
        return orderId;
      } else {
        throw Exception('Failed to modify order');
      }
    } catch (e) {
      _logger.e('Modify order error: $e');
      rethrow;
    }
  }
  
  /// Cancel an order
  Future<bool> cancelOrder(String orderId, {String? variety}) async {
    try {
      final response = await _dio.delete(
        '/orders/${variety ?? 'regular'}/$orderId',
      );
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        _logger.i('Order cancelled successfully: $orderId');
        return true;
      } else {
        return false;
      }
    } catch (e) {
      _logger.e('Cancel order error: $e');
      rethrow;
    }
  }
  
  // ========== TRADES ==========
  
  /// Get all executed trades
  Future<List<dynamic>> getTrades() async {
    try {
      final response = await _dio.get('/trades');
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch trades');
      }
    } catch (e) {
      _logger.e('Get trades error: $e');
      rethrow;
    }
  }
  
  // ========== USER & MARGINS ==========
  
  /// Get user profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get('/user/profile');
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch profile');
      }
    } catch (e) {
      _logger.e('Get profile error: $e');
      rethrow;
    }
  }
  
  /// Get account margins
  Future<Map<String, dynamic>> getMargins({String? segment}) async {
    try {
      final url = segment != null ? '/user/margins/$segment' : '/user/margins';
      final response = await _dio.get(url);
      
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return response.data['data'];
      } else {
        throw Exception('Failed to fetch margins');
      }
    } catch (e) {
      _logger.e('Get margins error: $e');
      rethrow;
    }
  }
  
  /// Logout (invalidate access token)
  Future<bool> logout() async {
    try {
      final response = await _dio.delete('/session/token');
      
      // Clear local storage
      await _storage.clearAll();
      _accessToken = null;
      _dio.options.headers.remove('Authorization');
      
      _logger.i('Logged out successfully');
      return response.statusCode == 200;
    } catch (e) {
      _logger.e('Logout error: $e');
      rethrow;
    }
  }
  
  /// Check if user is authenticated
  bool isAuthenticated() {
    return _accessToken != null && _accessToken!.isNotEmpty;
  }
}
