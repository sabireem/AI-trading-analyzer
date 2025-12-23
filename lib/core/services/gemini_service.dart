import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:logger/logger.dart';
import '../../config/app_config.dart';

/// Service for Google Gemini AI integration
class GeminiService {
  late final GenerativeModel _model;
  late final GenerativeModel _visionModel;
  ChatSession? _chatSession;
  final Logger _logger = Logger();
  
  GeminiService() {
    _initializeModels();
  }
  
  void _initializeModels() {
    try {
      // Main text model
      _model = GenerativeModel(
        model: 'gemini-2.0-flash-exp',
        apiKey: AppConfig.geminiApiKey,
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topK: 40,
          topP: 0.95,
          maxOutputTokens: 2048,
        ),
        safetySettings: [
          SafetySetting(
            HarmCategory.harassment,
            HarmBlockThreshold.medium,
          ),
          SafetySetting(
            HarmCategory.hateSpeech,
            HarmBlockThreshold.medium,
          ),
          SafetySetting(
            HarmCategory.dangerousContent,
            HarmBlockThreshold.medium,
          ),
        ],
      );
      
      // Vision model for chart analysis
      _visionModel = GenerativeModel(
        model: 'gemini-pro-vision',
        apiKey: AppConfig.geminiApiKey,
      );
      
      _logger.i('Gemini AI models initialized');
    } catch (e) {
      _logger.e('Error initializing Gemini models: $e');
      rethrow;
    }
  }
  
  // ========== STOCK ANALYSIS ==========
  
  /// Analyze a stock with technical indicators
  Future<String> analyzeStock({
    required String symbol,
    required Map<String, dynamic> currentData,
    required Map<String, dynamic> technicalIndicators,
    List<dynamic>? historicalData,
  }) async {
    try {
      final prompt = _buildStockAnalysisPrompt(
        symbol,
        currentData,
        technicalIndicators,
        historicalData,
      );
      
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Unable to generate analysis';
    } catch (e) {
      _logger.e('Stock analysis error: $e');
      return 'Error generating analysis: ${e.toString()}';
    }
  }
  
  String _buildStockAnalysisPrompt(
    String symbol,
    Map<String, dynamic> currentData,
    Map<String, dynamic> indicators,
    List<dynamic>? historicalData,
  ) {
    return '''
Analyze the stock $symbol for the Indian stock market with the following data:

**Current Market Data:**
- Price: ₹${currentData['last_price'] ?? 'N/A'}
- Change: ${currentData['change'] ?? 'N/A'}%
- Volume: ${currentData['volume'] ?? 'N/A'}
- Day High: ₹${currentData['ohlc']?['high'] ?? 'N/A'}
- Day Low: ₹${currentData['ohlc']?['low'] ?? 'N/A'}
- Open: ₹${currentData['ohlc']?['open'] ?? 'N/A'}

**Technical Indicators:**
- RSI: ${indicators['rsi'] ?? 'N/A'}
- MACD: ${indicators['macd'] ?? 'N/A'}
- EMA 20: ${indicators['ema20'] ?? 'N/A'}
- EMA 50: ${indicators['ema50'] ?? 'N/A'}
- Bollinger Bands: Upper=${indicators['bb_upper'] ?? 'N/A'}, Lower=${indicators['bb_lower'] ?? 'N/A'}

${historicalData != null ? '**Historical Pattern:** Last ${historicalData.length} candles analyzed' : ''}

Provide a comprehensive trading analysis with the following structure:

## 📊 Trend Analysis
Current trend (bullish/bearish/sideways) and momentum assessment.

## 🎯 Support & Resistance
Key price levels to watch.

## 💡 Trade Recommendation
Clear BUY/SELL/HOLD recommendation with detailed reasoning.

## ⚠️ Risk Assessment
Risk level (Low/Medium/High) and suggested stop-loss price.

## 🎯 Target Prices
Short-term (1-3 days) and medium-term (1-2 weeks) price targets if applicable.

**IMPORTANT DISCLAIMER:** This is AI-generated analysis based on technical indicators only. This is NOT SEBI-registered financial advice. Users should conduct their own research and consult with certified financial advisors before making investment decisions. Past performance does not guarantee future results.
''';
  }
  
  // ========== PORTFOLIO ANALYSIS ==========
  
  /// Analyze user's complete portfolio
  Future<String> analyzePortfolio(Map<String, dynamic> portfolioData) async {
    try {
      final prompt = _buildPortfolioAnalysisPrompt(portfolioData);
      
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Unable to analyze portfolio';
    } catch (e) {
      _logger.e('Portfolio analysis error: $e');
      return 'Error analyzing portfolio: ${e.toString()}';
    }
  }
  
  String _buildPortfolioAnalysisPrompt(Map<String, dynamic> data) {
    return '''
Analyze this investment portfolio:

**Portfolio Overview:**
- Total Value: ₹${data['total_value'] ?? 'N/A'}
- Total P&L: ₹${data['total_pnl'] ?? 'N/A'} (${data['pnl_percentage'] ?? 'N/A'}%)
- Number of Holdings: ${data['holdings']?.length ?? 0}
- Number of Positions: ${data['positions']?.length ?? 0}

**Holdings:**
${_formatHoldings(data['holdings'] ?? [])}

**Active Positions:**
${_formatPositions(data['positions'] ?? [])}

Provide a comprehensive portfolio analysis:

## 📈 Performance Analysis
Overall portfolio performance and what's driving returns.

## ⚖️ Risk Assessment
Portfolio concentration, diversification analysis, and sector exposure.

## 🎯 Recommendations
Specific actionable suggestions for rebalancing or optimization.

## 🛡️ Risk Management
Stop-loss suggestions and position sizing advice.

## 💡 Opportunities
Potential improvements and gaps in the portfolio.

**DISCLAIMER:** This is AI-generated portfolio analysis, not SEBI-registered investment advice. Consult certified financial advisors before making investment decisions.
''';
  }
  
  String _formatHoldings(List<dynamic> holdings) {
    if (holdings.isEmpty) return 'No holdings';
    
    return holdings.take(10).map((h) {
      return '- ${h['tradingsymbol']}: ${h['quantity']} shares @ ₹${h['average_price']} '
          '(Current: ₹${h['last_price']}, P&L: ₹${h['pnl']})';
    }).join('\n');
  }
  
  String _formatPositions(List<dynamic> positions) {
    if (positions.isEmpty) return 'No active positions';
    
    return positions.take(10).map((p) {
      return '- ${p['tradingsymbol']}: ${p['quantity']} @ ₹${p['average_price']}, '
          'P&L: ₹${p['pnl']} (${p['product']})';
    }).join('\n');
  }
  
  // ========== AI CHAT ==========
  
  /// Initialize chat session with trading context
  Future<void> startChat({String? customContext}) async {
    try {
      final systemPrompt = customContext ?? _getDefaultChatContext();
      
      _chatSession = _model.startChat(
        history: [
          Content.text(systemPrompt),
          Content.model([
            TextPart(
              'Understood. I\'m ready to assist with trading analysis and questions '
              'about the Indian stock market. I\'ll provide data-driven insights while '
              'always emphasizing that this is AI-generated information, not SEBI-registered advice.',
            ),
          ]),
        ],
      );
      
      _logger.i('Chat session started');
    } catch (e) {
      _logger.e('Error starting chat: $e');
      rethrow;
    }
  }
  
  String _getDefaultChatContext() {
    return '''
You are an expert trading analyst for the Indian stock market. You help users understand their portfolio, analyze stocks, and answer trading-related questions.

**Important Guidelines:**
1. Always mention this is AI-generated information, NOT SEBI-registered financial advice
2. Encourage users to do their own research and consult certified financial advisors
3. Provide data-driven insights based on technical analysis
4. Consider risk management in all recommendations
5. Explain concepts in simple, easy-to-understand terms
6. Use ₹ for Indian Rupees
7. Reference NSE/BSE when discussing Indian stocks
8. Be conversational but professional

You have access to the user's portfolio data and real-time market information through the app.
''';
  }
  
  /// Send message and get response (non-streaming)
  Future<String> sendMessage(String message) async {
    try {
      if (_chatSession == null) {
        await startChat();
      }
      
      final response = await _chatSession!.sendMessage(
        Content.text(message),
      );
      
      return response.text ?? 'No response generated';
    } catch (e) {
      _logger.e('Chat message error: $e');
      return 'Sorry, I encountered an error. Please try again.';
    }
  }
  
  /// Send message and get streaming response
  Stream<String> sendMessageStream(String message) async* {
    try {
      if (_chatSession == null) {
        await startChat();
      }
      
      final response = _chatSession!.sendMessageStream(
        Content.text(message),
      );
      
      await for (final chunk in response) {
        if (chunk.text != null) {
          yield chunk.text!;
        }
      }
    } catch (e) {
      _logger.e('Streaming chat error: $e');
      yield 'Error: ${e.toString()}';
    }
  }
  
  // ========== CHART PATTERN RECOGNITION ==========
  
  /// Analyze chart image for patterns (requires image bytes)
  Future<String> analyzeChartImage(Uint8List imageBytes) async {
    try {
      final response = await _visionModel.generateContent([
        Content.multi([
          TextPart(
            'Analyze this stock chart and identify:\n'
            '1. Chart patterns (triangles, head & shoulders, flags, double tops/bottoms, etc.)\n'
            '2. Trend direction (bullish, bearish, or sideways)\n'
            '3. Support and resistance levels\n'
            '4. Any notable formations or breakouts\n'
            '5. Actionable trading insights\n\n'
            'DISCLAIMER: This is AI-generated technical analysis, not financial advice.',
          ),
          DataPart('image/png', imageBytes),
        ])
      ]);
      
      return response.text ?? 'Unable to analyze chart';
    } catch (e) {
      _logger.e('Chart analysis error: $e');
      return 'Error analyzing chart: ${e.toString()}';
    }
  }
  
  // ========== MARKET SENTIMENT ==========
  
  /// Generate market sentiment analysis
  Future<String> getMarketSentiment({
    required List<Map<String, dynamic>> topMovers,
    required Map<String, dynamic> indices,
  }) async {
    try {
      final prompt = '''
Analyze the current Indian market sentiment:

**Major Indices:**
${indices.entries.map((e) => '- ${e.key}: ${e.value}').join('\n')}

**Top Movers:**
${topMovers.map((m) => '- ${m['symbol']}: ${m['change']}%').join('\n')}

Provide a brief market sentiment analysis covering:
1. Overall market mood (bullish/bearish/neutral)
2. Key sectors driving movement
3. Risk factors to watch
4. Opportunities

Keep it concise (3-4 paragraphs). Include disclaimer.
''';
      
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Unable to generate market sentiment';
    } catch (e) {
      _logger.e('Market sentiment error: $e');
      return 'Error generating sentiment: ${e.toString()}';
    }
  }
  
  /// Generate simple text response (general purpose)
  Future<String> generateText(String prompt) async {
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'No response generated';
    } catch (e) {
      _logger.e('Text generation error: $e');
      return 'Error: ${e.toString()}';
    }
  }
  
  /// Clear chat history
  void clearChat() {
    _chatSession = null;
    _logger.i('Chat session cleared');
  }
}
