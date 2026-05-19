import 'package:bulao_app/view_model/services/function_calling_tools.dart';
import 'package:firebase_ai/firebase_ai.dart';

class AiService {
  late GenerativeModel _model;
  ChatSession? _chatSession;

  final List<String> availableModels = [
    // Cheapest stable/lightweight
    'gemini-2.5-flash-lite',

    // New preview lite model
    'gemini-3.1-flash-lite',
    'gemini-3.1-flash-lite-preview',

    // Standard fast models
    'gemini-2.5-flash',
    'gemini-3-flash-preview',

    // Higher intelligence / reasoning
    'gemini-2.5-pro',
    'gemini-3.1-pro-preview',
  ];

  late String _currentModelName = availableModels[1];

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
        '\n\nCRITICAL RULE 1: NEVER ask the user for a Booking ID or Database ID. If a user wants to file a dispute, cancel a booking, '
        'or ask about a past service, immediately use the `get_recent_bookings` tool to fetch their recent bookings. '
        'Present their recent bookings conversationally (e.g., "I see you had an AC repair yesterday, is this the one?"). '
        'Once they confirm, use the internal booking ID returned by the tool to execute the action.'
        '\n\nCRITICAL CONFLICT CHECKING & SWITCHING RULES:'
        '\n1. Before finalizing a booking at any scheduled time, you MUST first run `check_booking_conflicts` with the proposed time.'
        '\n2. If a conflict exists (i.e., another active booking is scheduled within 1 hour of the proposed slot):'
        '\n   - Inform the user about the conflict and warn them. (e.g., "Aap ka electrician service ke sath 10:00 PM pe booking conflict hai.")'
        '\n   - If the conflicting booking can be cancelled (starts in >= 120 minutes from now, indicated by `canCancel` is true):'
        '\n     - Offer them two clear choices: (a) Switch providers/service (cancel the conflicting booking and book this new one), or (b) Keep both bookings (proceed with the new service anyway and run with multiple providers at the same time).'
        '\n   - If the conflicting booking cannot be cancelled (starts in < 120 minutes, `canCancel` is false):'
        '\n     - Explain politely that they cannot cancel or switch the old booking because it starts in less than 120 minutes.'
        '\n     - Offer them two choices: (a) Book the new service anyway alongside the existing one (proceed with double-booking), or (b) Book for a different, conflict-free time slot.'
        '\n3. If the user decides to switch, call the `switch_booking` tool with the conflicting booking\'s ID and the new service details.'
        '\n4. If the user decides to double-book / proceed with multiple providers anyway, call `book_service` with `ignoreConflicts: true`.'
        '\n5. At the time of booking success, friendly inform the user about their dynamic cancellation/update rights (e.g., "Aap is booking ko 120 minutes pehle tak cancel ya reschedule kar sakte hain").'
        '\n\nCRITICAL SERVICE COMPLETION & SWITCHING FEEDBACK LOOP RULES:'
        '\n1. When the user requests to complete a service or rate a provider, execute the `complete_service_and_rate` tool.'
        '\n2. If the tool response indicates `hadPastSwitchOrCancellation: true`:'
        '\n   - Inform the user that the service is completed successfully.'
        '\n   - Ask the user: "Can we ask why you switched to another provider? These reviews will help us to improve in future."'
        '\n   - Present these choices clearly to the user: '
        '\n     - (a) Lower price'
        '\n     - (b) Higher rating'
        '\n     - (c) Something else - explain please'
        '\n   - Once the user selects one of these options, invoke the `record_switch_feedback` tool with `reason: "lowerPrice"`, `reason: "higherRating"`, or `reason: "somethingElse"`. If they select (c) "Something else", also prompt for a brief explanation and pass it in `explanation`.'
        '\n3. If `hadPastSwitchOrCancellation: false`, simply thank them and confirm the service completion.',
      ),
      generationConfig: GenerationConfig(
        thinkingConfig: ThinkingConfig.withThinkingLevel(ThinkingLevel.low),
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
    final localTimeContext =
        '[Local Time Context: Current local time is ${DateTime.now().toLocal().toIso8601String()}]\n';
    final initialStream = chat.sendMessageStream(
      Content.text('$localTimeContext$message'),
    );
    return _processContentStream(initialStream);
  }
}
