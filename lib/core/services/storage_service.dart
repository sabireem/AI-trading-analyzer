import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

/// Secure storage service for sensitive data like API keys and tokens
class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
  
  final Logger _logger = Logger();
  
  // Storage Keys
  static const String _keyAccessToken = 'kite_access_token';
  static const String _keyRefreshToken = 'kite_refresh_token';
  static const String _keyUserId = 'user_id';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  
  /// Save Kite access token
  Future<void> saveAccessToken(String token) async {
    try {
      await _storage.write(key: _keyAccessToken, value: token);
      _logger.i('Access token saved successfully');
    } catch (e) {
      _logger.e('Error saving access token: $e');
      rethrow;
    }
  }
  
  /// Get Kite access token
  Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: _keyAccessToken);
    } catch (e) {
      _logger.e('Error reading access token: $e');
      return null;
    }
  }
  
  /// Save user information
  Future<void> saveUserInfo({
    required String userId,
    required String userName,
    String? email,
  }) async {
    try {
      await _storage.write(key: _keyUserId, value: userId);
      await _storage.write(key: _keyUserName, value: userName);
      if (email != null) {
        await _storage.write(key: _keyUserEmail, value: email);
      }
      _logger.i('User info saved successfully');
    } catch (e) {
      _logger.e('Error saving user info: $e');
      rethrow;
    }
  }
  
  /// Get user ID
  Future<String?> getUserId() async {
    try {
      return await _storage.read(key: _keyUserId);
    } catch (e) {
      _logger.e('Error reading user ID: $e');
      return null;
    }
  }
  
  /// Get user name
  Future<String?> getUserName() async {
    try {
      return await _storage.read(key: _keyUserName);
    } catch (e) {
      _logger.e('Error reading user name: $e');
      return null;
    }
  }
  
  /// Check if user is logged in (has access token)
  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
  
  /// Clear all stored data (logout)
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
      _logger.i('All secure storage cleared');
    } catch (e) {
      _logger.e('Error clearing storage: $e');
      rethrow;
    }
  }
  
  /// Delete specific key
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
      _logger.i('Key deleted: $key');
    } catch (e) {
      _logger.e('Error deleting key $key: $e');
      rethrow;
    }
  }
}
