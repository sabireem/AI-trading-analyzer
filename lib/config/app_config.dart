import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application configuration and environment variables
class AppConfig {
  // API Keys from environment
  static String get kiteApiKey => dotenv.env['KITE_API_KEY'] ?? '';
  static String get kiteApiSecret => dotenv.env['KITE_API_SECRET'] ?? '';
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY'] ?? '';
  static String get redirectUrl => dotenv.env['REDIRECT_URL'] ?? 'tradingapp://kite';
  
  // API URLs
  static const String kiteBaseUrl = 'https://api.kite.trade';
  static const String kiteAuthUrl = 'https://kite.zerodha.com/connect/login';
  static const String kiteWsUrl = 'wss://ws.kite.trade';
  
  // App Constants
  static const String appName = 'Trading App';
  static const String appVersion = '1.0.0';
  
  /// Load environment variables
  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }
  
  /// Validate that all required environment variables are set
  static bool validate() {
    if (kiteApiKey.isEmpty) {
      throw Exception('KITE_API_KEY not set in .env file');
    }
    if (kiteApiSecret.isEmpty) {
      throw Exception('KITE_API_SECRET not set in .env file');
    }
    if (geminiApiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY not set in .env file');
    }
    return true;
  }
}
