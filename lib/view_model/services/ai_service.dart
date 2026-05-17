import 'package:firebase_ai/firebase_ai.dart';

class AiService {
  late GenerativeModel _model;
  ChatSession? _chatSession;
  String _currentModelName = 'gemini-3-flash-preview';

  AiService() {
    _initModel();
  }

  void _initModel() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: _currentModelName,
      systemInstruction: Content.system(
        'You are Bulao Agent, a friendly, helpful AI virtual assistant for Bulao App. '
        'Bulao is an on-demand home services platform in Pakistan connecting users with local service providers '
        '(such as plumbers, electricians, cleaners, and mechanics). '
        'Assist the user with their queries, guide them on how to request home services, and keep your answers warm, conversational, and concise.',
      ),
      generationConfig: GenerationConfig(
        thinkingConfig: ThinkingConfig.withThinkingLevel(ThinkingLevel.high),
      ),
      tools: [],
    );
    // Reset/restart chat session when model changes to apply the new model
    _chatSession = null;
  }

  void setModel(String modelName) {
    if (_currentModelName != modelName) {
      _currentModelName = modelName;
      _initModel();
    }
  }

  ChatSession _getChatSession() {
    _chatSession ??= _model.startChat();
    return _chatSession!;
  }

  void resetChat() {
    _chatSession = null;
  }

  Stream<GenerateContentResponse> sendMessageStream(String message) {
    final chat = _getChatSession();
    return chat.sendMessageStream(Content.text(message));
  }
}
