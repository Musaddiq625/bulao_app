import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/view_model/services/ai_service.dart';
import 'package:flutter/foundation.dart';

enum ChatStatus {
  initial,
  processing,
  intentExtracted,
  providersDiscovered,
  failure,
}

class ChatController extends ChangeNotifier {
  final _aiService = AiService();

  ChatStatus _status = ChatStatus.initial;
  ChatStatus get status => _status;

  String _statusMessage = "";
  String get statusMessage => _statusMessage;

  String? _error;
  String? get error => _error;

  String _selectedModel = 'Gemini 3.1 Flash-Lite';
  String get selectedModel => _selectedModel;

  // Keep an empty providers list to satisfy UI expectations if referenced
  final List<ServiceProviderModel> _providers = [];
  List<ServiceProviderModel> get providers => List.unmodifiable(_providers);

  final List<Map<String, dynamic>> _messages = [
    {
      "text":
          "Hello! I am your AI service coordinator. How can I help you today?",
      "isUser": false,
    },
  ];

  List<Map<String, dynamic>> get messages => List.unmodifiable(_messages);

  void updateModel(String modelDisplay) {
    _selectedModel = modelDisplay;

    // Map friendly UI names to technical model names in firebase_ai
    String technicalModelName;
    switch (modelDisplay) {
      case 'Gemini 3.1 Pro':
        technicalModelName = 'gemini-3.1-pro-preview';
        break;
      case 'Gemini 3 Flash':
        technicalModelName = 'gemini-3-flash-preview';
        break;
      case 'Gemini 3.1 Flash-Lite':
      default:
        technicalModelName = 'gemini-3.1-flash-lite';
        break;
    }

    _aiService.setModel(technicalModelName);
    notifyListeners();
  }

  void resetChat() {
    _messages.clear();
    _messages.add({
      "text":
          "Hello! I am your AI service coordinator. How can I help you today?",
      "isUser": false,
    });
    _aiService.resetChat();
    _status = ChatStatus.initial;
    _error = null;
    notifyListeners();
  }

  Future<void> handleUserMessage(String text) async {
    if (text.trim().isEmpty) return;

    debugPrint('User sent message: $text');
    _messages.add({"text": text, "isUser": true});

    // Add a placeholder message for the AI's response that we will stream text into
    final int responseIndex = _messages.length;
    _messages.add({"text": "", "isUser": false});

    _status = ChatStatus.processing;
    _statusMessage = "Thinking...";
    notifyListeners();

    try {
      final responseStream = _aiService.sendMessageStream(text);

      await for (final chunk in responseStream) {
        final chunkText = chunk.text;
        if (chunkText != null && chunkText.isNotEmpty) {
          _messages[responseIndex]["text"] =
              (_messages[responseIndex]["text"] as String) + chunkText;
          notifyListeners();
        }
      }

      _status = ChatStatus.initial;
      notifyListeners();
    } catch (e) {
      debugPrint('Error in ChatController: $e');
      _messages[responseIndex]["text"] =
          "Sorry, I encountered an error while communicating with the AI. Please try again.";
      _error = e.toString();
      _status = ChatStatus.failure;
      notifyListeners();
    }
  }
}
