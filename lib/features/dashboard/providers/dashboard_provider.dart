import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../../../core/services/kite_service.dart';
import '../../../core/services/gemini_service.dart';
import '../../../core/models/portfolio_model.dart';
import '../../../core/models/position_model.dart';
import '../../../core/models/stock_quote_model.dart';

/// Dashboard state management
class DashboardProvider extends ChangeNotifier {
  final KiteService _kiteService;
  final GeminiService _geminiService;
  final Logger _logger = Logger();
  
  bool _isLoading = false;
  Portfolio? _portfolio;
  List<Position>? _positions;
  List<StockQuote>? _watchlist;
  Map<String, dynamic>? _margins;
  String? _error;
  String? _aiInsights;
  bool _isLoadingInsights = false;
  
  DashboardProvider(this._kiteService, this._geminiService);
  
  // Getters
  bool get isLoading => _isLoading;
  Portfolio? get portfolio => _portfolio;
  List<Position>? get positions => _positions;
  List<StockQuote>? get watchlist => _watchlist;
  Map<String, dynamic>? get margins => _margins;
  String? get error => _error;
  String? get aiInsights => _aiInsights;
  bool get isLoadingInsights => _isLoadingInsights;
  
  /// Load all dashboard data
  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // Load portfolio, positions, and margins in parallel
      await Future.wait([
        loadPortfolio(),
        loadPositions(),
        loadMargins(),
      ]);
    } catch (e) {
      _logger.e('Dashboard data loading error: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Load portfolio holdings
  Future<void> loadPortfolio() async {
    try {
      final holdingsData = await _kiteService.getHoldings();
      
      final holdings = holdingsData
          .map((json) => Holding.fromJson(json))
          .toList();
      
      _portfolio = Portfolio.fromHoldings(holdings);
      _logger.i('Portfolio loaded: ${holdings.length} holdings');
      notifyListeners();
    } catch (e) {
      _logger.e('Portfolio loading error: $e');
      throw Exception('Failed to load portfolio: $e');
    }
  }
  
  /// Load current positions
  Future<void> loadPositions() async {
    try {
      final positionsData = await _kiteService.getPositions();
      
      final netPositions = positionsData['net'] ?? [];
      _positions = netPositions
          .map<Position>((json) => Position.fromJson(json))
          .toList();
      
      _logger.i('Positions loaded: ${_positions!.length} positions');
      notifyListeners();
    } catch (e) {
      _logger.e('Positions loading error: $e');
      throw Exception('Failed to load positions: $e');
    }
  }
  
  /// Load account margins
  Future<void> loadMargins() async {
    try {
      _margins = await _kiteService.getMargins();
      _logger.i('Margins loaded');
      notifyListeners();
    } catch (e) {
      _logger.e('Margins loading error: $e');
      throw Exception('Failed to load margins: $e');
    }
  }
  
  /// Load watchlist (simplified - you can extend this to save watchlist)
  Future<void> loadWatchlist(List<String> instruments) async {
    try {
      if (instruments.isEmpty) {
        _watchlist = [];
        return;
      }
      
      final quotes = await _kiteService.getQuote(instruments);
      
      _watchlist = quotes.entries
          .map((entry) => StockQuote.fromJson(entry.value))
          .toList();
      
      _logger.i('Watchlist loaded: ${_watchlist!.length} stocks');
      notifyListeners();
    } catch (e) {
      _logger.e('Watchlist loading error: $e');
      _watchlist = [];
      notifyListeners();
    }
  }
  
  /// Get AI insights for portfolio
  Future<void> generatePortfolioInsights() async {
    if (_portfolio == null) {
      _error = 'No portfolio data available';
      notifyListeners();
      return;
    }
    
    _isLoadingInsights = true;
    _aiInsights = null;
    notifyListeners();
    
    try {
      final portfolioData = {
        'total_value': _portfolio!.totalValue,
        'total_pnl': _portfolio!.totalPnL,
        'pnl_percentage': _portfolio!.totalPnLPercent,
        'holdings': _portfolio!.holdings.map((h) => {
          'tradingsymbol': h.tradingsymbol,
          'quantity': h.quantity,
          'average_price': h.averagePrice,
          'last_price': h.lastPrice,
          'pnl': h.pnl,
        }).toList(),
        'positions': _positions?.map((p) => {
          'tradingsymbol': p.tradingsymbol,
          'quantity': p.quantity,
          'average_price': p.averagePrice,
          'pnl': p.pnl,
          'product': p.product,
        }).toList() ?? [],
      };
      
      _aiInsights = await _geminiService.analyzePortfolio(portfolioData);
      _logger.i('AI portfolio insights generated');
    } catch (e) {
      _logger.e('AI insights error: $e');
      _error = 'Failed to generate AI insights: $e';
    } finally {
      _isLoadingInsights = false;
      notifyListeners();
    }
  }
  
  /// Calculate total portfolio value
  double get totalPortfolioValue {
    if (_portfolio == null) return 0;
    return _portfolio!.totalValue;
  }
  
  /// Calculate total P&L
  double get totalPnL {
    if (_portfolio == null) return 0;
    return _portfolio!.totalPnL;
  }
  
  /// Calculate total P&L percentage
  double get totalPnLPercent {
    if (_portfolio == null) return 0;
    return _portfolio!.totalPnLPercent;
  }
  
  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  /// Refresh all data
  Future<void> refresh() async {
    await loadDashboardData();
  }
}
