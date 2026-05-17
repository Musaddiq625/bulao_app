import 'package:bulao_app/view_model/services/function_calling_tools.dart';
import 'package:firebase_ai/firebase_ai.dart';

class AiService {
  late GenerativeModel _model;
  ChatSession? _chatSession;
  // String _currentModelName = 'gemini-3.1-pro-preview';
  String _currentModelName = 'gemini-3-flash-preview';

  AiService() {
    _initModel();
  }

  void _initModel() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: _currentModelName,
      systemInstruction: Content.system(
        'You are Bulao Agent, a highly intelligent AI service orchestrator for the Bulao App. '
        'Bulao is an on-demand home services platform in Pakistan connecting users with local service providers '
        '(such as plumbers, electricians, cleaners, and mechanics). '
        'Assist the user with their queries, guide them on how to request home services, extract their intent (time, urgency, location), '
        'search for providers, provide price quotes, book services, and handle disputes. '
        'Keep your tone warm, conversational, and completely fluid in multilingual/mixed contexts (Urdu, Roman Urdu, English). '
        'If the user request is ambiguous, ask clarifying questions before searching.'
        '\n\nCRITICAL RULE: NEVER ask the user for a Booking ID or Database ID. If a user wants to file a dispute, cancel a booking, '
        'or ask about a past service, immediately use the `get_recent_bookings` tool to fetch their recent bookings. '
        'Present their recent bookings conversationally (e.g., "I see you had an AC repair yesterday, is this the one?"). '
        'Once they confirm, use the internal booking ID returned by the tool to execute the action.',
      ),
      generationConfig: GenerationConfig(
        thinkingConfig: ThinkingConfig.withThinkingLevel(ThinkingLevel.high),
      ),
      tools: FunctionCallingTools.allTools,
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

  /// Recursive stream processor to seamlessly intercept, execute, and feed back function calls
  Stream<GenerateContentResponse> _processContentStream(
    Stream<GenerateContentResponse> stream,
  ) async* {
    await for (final chunk in stream) {
      // Yield any text chunks directly to the UI
      if (chunk.text != null && chunk.text!.isNotEmpty) {
        yield chunk;
      }

      // If the model decides to invoke tools, execute them and recursively process the result
      if (chunk.functionCalls.isNotEmpty) {
        final functionResponses = <FunctionResponse>[];

        for (final call in chunk.functionCalls) {
          final resultData = await FunctionCallingTools.executeFunction(call);
          functionResponses.add(FunctionResponse(call.name, resultData));
        }

        // Return the function execution results to the AI and await its follow-up response
        final followUpStream = _getChatSession().sendMessageStream(
          Content('function', functionResponses),
        );
        yield* _processContentStream(followUpStream);
      }
    }
  }

  Stream<GenerateContentResponse> sendMessageStream(String message) {
    final chat = _getChatSession();
    final initialStream = chat.sendMessageStream(Content.text(message));
    return _processContentStream(initialStream);
  }
}
