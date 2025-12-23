import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../../../core/services/gemini_service.dart';

/// AI Chat state management
class AIProvider extends ChangeNotifier {
  final GeminiService _geminiService;
  final Logger _logger = Logger();
  
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  String? _error;
  bool _isChatInitialized = false;
  
  AIProvider(this._geminiService);
  
  // Getters
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;
  String? get error => _error;
  bool get isChatInitialized => _isChatInitialized;
  
  /// Initialize chat session
  Future<void> initializeChat() async {
    try {
      await _geminiService.startChat();
      
      _messages.add(ChatMessage(
        text: 'Hello! I\'m your AI trading assistant. I can help you analyze stocks, '
            'understand your portfolio, and answer trading questions.\n\n'
            'Try asking me about market trends, stock analysis, or trading strategies!',
        isUser: false,
        timestamp: DateTime.now(),
      ));
      
      _isChatInitialized = true;
      _logger.i('AI chat initialized');
      notifyListeners();
    } catch (e) {
      _logger.e('Chat initialization error: $e');
      _error = 'Failed to initialize chat: ${e.toString()}';
      notifyListeners();
    }
  }
  
  /// Send message (non-streaming)
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    
    if (!_isChatInitialized) {
      await initializeChat();
    }
    
    // Add user message
    _messages.add(ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    ));
    
    _isTyping = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _geminiService.sendMessage(text);
      
      _messages.add(ChatMessage(
        text: response,
        isUser: false,
        timestamp: DateTime.now(),
      ));
      
      _logger.i('Message sent and response received');
    } catch (e) {
      _logger.e('Send message error: $e');
      _messages.add(ChatMessage(
        text: 'Sorry, I encountered an error. Please try again.',
        isUser: false,
        timestamp: DateTime.now(),
        isError: true,
      ));
      _error = e.toString();
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }
  
  /// Send message with streaming response
  Future<void> sendMessageStream(String text) async {
    if (text.trim().isEmpty) return;
    
    if (!_isChatInitialized) {
      await initializeChat();
    }
    
    // Add user message
    _messages.add(ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    ));
    
    _isTyping = true;
    _error = null;
    notifyListeners();
    
    try {
      // Add placeholder for AI message
      final aiMessageIndex = _messages.length;
      _messages.add(ChatMessage(
        text: '',
        isUser: false,
        timestamp: DateTime.now(),
      ));
      
      final stream = _geminiService.sendMessageStream(text);
      final buffer = StringBuffer();
      
      await for (final chunk in stream) {
        buffer.write(chunk);
        
        // Update the AI message with accumulated text
        _messages[aiMessageIndex] = ChatMessage(
          text: buffer.toString(),
          isUser: false,
          timestamp: DateTime.now(),
        );
        
        notifyListeners();
      }
      
      _logger.i('Streaming message completed');
    } catch (e) {
      _logger.e('Streaming message error: $e');
      _messages.add(ChatMessage(
        text: 'Sorry, I encountered an error. Please try again.',
        isUser: false,
        timestamp: DateTime.now(),
        isError: true,
      ));
      _error = e.toString();
    } finally {
      _isTyping = false;
      notifyListeners();
    }
  }
  
  /// Clear chat history
  void clearChat() {
    _messages.clear();
    _geminiService.clearChat();
    _isChatInitialized = false;
    _error = null;
    _logger.i('Chat cleared');
    notifyListeners();
    
    // Reinitialize
    initializeChat();
  }
  
  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

/// Chat message model
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isError;
  
  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isError = false,
  });
}
