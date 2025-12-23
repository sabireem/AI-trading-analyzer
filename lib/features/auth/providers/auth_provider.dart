import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../../../core/services/kite_service.dart';
import '../../../core/services/storage_service.dart';

/// Authentication state management
class AuthProvider extends ChangeNotifier {
  final KiteService _kiteService;
  final SecureStorageService _storage;
  final Logger _logger = Logger();
  
  AuthState _authState = AuthState.initial;
  String? _error;
  String? _userId;
  String? _userName;
  
  AuthProvider(this._kiteService, this._storage);
  
  // Getters
  AuthState get authState => _authState;
  String? get error => _error;
  String? get userId => _userId;
  String? get userName => _userName;
  
  bool get isAuthenticated => _authState == AuthState.authenticated;
  bool get isLoading => _authState == AuthState.loading;
  bool get isUnauthenticated => _authState == AuthState.unauthenticated;
  
  /// Initialize auth state (check if user is already logged in)
  Future<void> initialize() async {
    try {
      _setAuthState(AuthState.loading);
      
      await _kiteService.initialize();
      
      if (_kiteService.isAuthenticated()) {
        _userId = await _storage.getUserId();
        _userName = await _storage.getUserName();
        _setAuthState(AuthState.authenticated);
        _logger.i('User authenticated from saved session');
      } else {
        _setAuthState(AuthState.unauthenticated);
      }
    } catch (e) {
      _logger.e('Authentication initialization error: $e');
      _error = e.toString();
      _setAuthState(AuthState.unauthenticated);
    }
  }
  
  /// Get Kite login URL
  String getLoginUrl() {
    return _kiteService.getLoginUrl();
  }
  
  /// Complete authentication after OAuth callback
  Future<bool> completeLogin(String requestToken) async {
    try {
      _setAuthState(AuthState.loading);
      _error = null;
      
      final userData = await _kiteService.generateSession(requestToken);
      
      _userId = userData['user_id'];
      _userName = userData['user_name'];
      
      _setAuthState(AuthState.authenticated);
      _logger.i('Login successful for user: $_userName');
      
      return true;
    } catch (e) {
      _logger.e('Login completion error: $e');
      _error = 'Failed to complete login: ${e.toString()}';
      _setAuthState(AuthState.unauthenticated);
      return false;
    }
  }
  
  /// Logout user
  Future<void> logout() async {
    try {
      _setAuthState(AuthState.loading);
      
      await _kiteService.logout();
      
      _userId = null;
      _userName = null;
      _error = null;
      
      _setAuthState(AuthState.unauthenticated);
      _logger.i('User logged out successfully');
    } catch (e) {
      _logger.e('Logout error: $e');
      _error = 'Failed to logout: ${e.toString()}';
      notifyListeners();
    }
  }
  
  void _setAuthState(AuthState state) {
    _authState = state;
    notifyListeners();
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}
