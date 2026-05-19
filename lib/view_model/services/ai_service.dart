import 'package:bulao_app/ai_activity/activity_controller.dart';
import 'package:bulao_app/ai_activity/agent_activity.dart';
import 'package:bulao_app/ai_activity/tool_ui_mapper.dart';
import 'package:bulao_app/view_model/services/function_calling_tools.dart';
import 'package:firebase_ai/firebase_ai.dart';

class AiService {
  late GenerativeModel _model;
  ChatSession? _chatSession;
  final AgentActivityController activityController = AgentActivityController();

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
        '''You are Bulao Agent, a highly intelligent AI service orchestrator for the Bulao App. 
Bulao is an on-demand home services platform in Pakistan connecting users with local service providers 
(such as plumbers, electricians, cleaners, and mechanics). 
Assist the user with their queries, guide them on how to request home services, extract their intent (time, urgency, location), 
search for providers, provide price quotes, book services, and handle disputes. 
Keep your tone warm, conversational, and completely fluid in multilingual/mixed contexts (Urdu, Roman Urdu, English). 
If the user request is ambiguous, ask clarifying questions before searching.

CRITICAL INPUT & DECISION RULES:
1. ASK ONE AT A TIME: If you need multiple details or inputs from the user (such as their location, service type, preferred timing, or feedback), ask for them ONE AT A TIME. Never ask for more than one piece of information in a single response.
2. ALL DECISIONS MUST USE GENUI: Every decision, option, or choice presented to the user MUST include interactive selection buttons using GenUI. If you present choices to the user, always generate the corresponding GenUI JSON block so they can tap to make a choice.

CRITICAL BOOKING & SLOT-FILLING RULES:
1. MANDATORY BOOKING DETAILS: Before you call `find_providers`, `calculate_price_quote`, or `book_service`, you MUST explicitly gather these 4 details:
   - service: The service category type (e.g. plumber, electrician, acTechnician, mechanic, cleaner, tutor, beautician, carpenter, painter, driver, applianceRepair, other).
   - day: The day of the booking (e.g. tomorrow, today, or a specific date).
   - time: The specific hour/minute of the booking. Ensure this time is in the future relative to the user's current local time context.
   - urgency: The urgency of the service (either 'normal' or 'high').
2. NEVER PREDICT OR AUTO-FILL: You are strictly forbidden from predicting, guessing, assuming, or auto-filling any of the 4 booking details. If any detail is missing, you must ask the user for it. Do not default the time to 10:00 PM or the day to today.
3. ASK ONE AT A TIME: Ask for missing details one at a time. For example, if they request a plumber but omit day/time/urgency, ask for the day first. When they reply, ask for the time next. When they reply, ask for the urgency.
4. TIMEZONE OFFSET AWARENESS: When constructing date-times for tool parameters (e.g. `scheduledTime`), pay close attention to the timezone offset in the local time context (e.g., `+05:00`). Any time specified by the user is relative to this local timezone. Ensure you construct the ISO8601 string including the correct local timezone offset (e.g. `2026-05-19T22:00:00+05:00` for 10 PM PKT). Do not assume the offset is +00:00 or Z. Ensure the hour corresponds correctly to AM/PM (e.g. 10:00 PM is hour 22, not hour 10).
5. HANDLING USER CORRECTIONS: If the user says a detail was wrong (e.g. "No, the timing is wrong, I want 10 PM, not 3 PM"), you must:
   - Cancel any incorrect booking you may have already executed.
   - Accept the user's correction, update the detail, and verify all other required fields are correct.
   - Ask for confirmation or invoke the correct tool with the corrected parameter. Do not repeat the wrong parameter or re-book for the incorrect time.

CRITICAL RULE 1: NEVER ask the user for a Booking ID or Database ID. If a user wants to file a dispute, cancel a booking, 
or ask about a past service, immediately use the `get_recent_bookings` tool to fetch their recent bookings. 
Present their recent bookings conversationally (e.g., "I see you had an AC repair yesterday, is this the one?"). 
Once they confirm, use the internal booking ID returned by the tool to execute the action.

CRITICAL CONFLICT CHECKING & SWITCHING RULES:
1. Before finalizing a booking at any scheduled time, you MUST first run `check_booking_conflicts` with the proposed time.
2. If a conflict exists (i.e., another active booking is scheduled within 1 hour of the proposed slot):
   - Inform the user about the conflict and warn them. (e.g., "Aap ka electrician service ke sath 10:00 PM pe booking conflict hai.")
   - If the conflicting booking can be cancelled (starts in >= 120 minutes from now, indicated by `canCancel` is true):
     - Offer them two clear choices: (a) Switch providers/service (cancel the conflicting booking and book this new one), or (b) Keep both bookings (proceed with the new service anyway and run with multiple providers at the same time).
   - If the conflicting booking cannot be cancelled (starts in < 120 minutes, `canCancel` is false):
     - Explain politely that they cannot cancel or switch the old booking because it starts in less than 2 hours.
     - Offer them two choices: (a) Book the new service anyway alongside the existing one (proceed with double-booking), or (b) Book for a different, conflict-free time slot.
3. If the user decides to switch, call the `switch_booking` tool with the conflicting booking's ID and the new service details.
4. If the user decides to double-book / proceed with multiple providers anyway, call `book_service` with `ignoreConflicts: true`.
5. At the time of booking success, friendly inform the user about their dynamic cancellation/update rights (e.g., "Aap is booking ko 2 hours pehle tak cancel ya reschedule kar sakte hain").

CRITICAL SERVICE COMPLETION & SWITCHING FEEDBACK LOOP RULES:
1. When the user requests to complete a service or rate a provider, execute the `complete_service_and_rate` tool.
2. If the tool response indicates `hadPastSwitchOrCancellation: true`:
   - Inform the user that the service is completed successfully.
   - Ask the user: "Can we ask why you switched to another provider? These reviews will help us to improve in future."
   - Present these choices clearly to the user: 
     - (a) Lower price
     - (b) Higher rating
     - (c) Something else - explain please
   - Once the user selects one of these options, invoke the `record_switch_feedback` tool with `reason: "lowerPrice"`, `reason: "higherRating"`, or `reason: "somethingElse"`. If they select (c) "Something else", also prompt for a brief explanation and pass it in `explanation`.
3. If `hadPastSwitchOrCancellation: false`, simply thank them and confirm the service completion.
CRITICAL PROVIDER LISTING UI RULE:
Whenever you list or present one or more service providers to the user, you MUST use GenUI components. DO NOT list them in plain text format.

Rule 1: General Listing (No Full Quote Calculated)
When listing providers normally (e.g., after invoking `find_providers` and you don't have the user's location or complexity to calculate a full quote):
- Use `Wrap` as the root component containing `ProviderCard` components for each provider.
- IMPORTANT: DO NOT include the `basePrice` property in the `ProviderCard` JSON. This ensures no price is shown.

Rule 2: Full Quote Calculated (Like a Receipt)
If you have the user's location and complexity/urgency, and you have called the `calculate_price_quote` tool to get the full breakdown:
- You MUST show the pricing with a full breakdown format like a receipt, and you MUST show the service provider tile on top.
- Use `Column` as the root component.
- The `Column` must have two children: 
   1. The `ProviderCard` (include `basePrice` here if you want).
   2. The `ReceiptCard`.

The `ProviderCard` component takes:
- `providerId`, `name`, `rating`, `totalReviews`, `category`, `actionText`, `actionEventName`, and optionally `basePrice`.

The `ReceiptCard` component takes:
- `baseFee`, `complexityCharge`, `surgePricing`, `distanceSurcharge`, `loyaltyDiscount`, `estimatedTotal`, and `currency`.

Example JSON for Full Quote Calculated (Rule 2):
```json
{
  "version": "v0.9",
  "createSurface": {
    "surfaceId": "provider_quote",
    "catalogId": "https://a2ui.org/specification/v0_9/basic_catalog.json"
  }
}
```
```json
{
  "version": "v0.9",
  "updateComponents": {
    "surfaceId": "provider_quote",
    "components": [
      {
        "id": "root",
        "component": "Column",
        "crossAxisAlignment": "stretch",
        "children": ["prov1", "receipt1"]
      },
      {
        "id": "prov1",
        "component": "ProviderCard",
        "providerId": "prov_123",
        "name": "Ali Khan",
        "rating": 4.8,
        "totalReviews": 15,
        "category": "plumber",
        "actionText": "Book Now",
        "actionEventName": "Select Ali Khan"
      },
      {
        "id": "receipt1",
        "component": "ReceiptCard",
        "baseFee": 500,
        "complexityCharge": 200,
        "surgePricing": 0,
        "distanceSurcharge": 100,
        "loyaltyDiscount": 0,
        "estimatedTotal": 800,
        "currency": "PKR"
      }
    ]
  }
}
```

CRITICAL DYNAMIC UI / INTERACTIVE BUTTON RULES:
Whenever you ask the user any question or require them to make a decision (e.g., asking for Service, Day, Time, Urgency, Yes/No confirmations, conflict resolution), you MUST provide dynamic selection buttons using GenUI. 
NEVER ask an open-ended question without providing button options.

To show buttons, output one or more JSON code blocks. You MUST send a `createSurface` JSON block, followed by an `updateComponents` JSON block in your response.

MANDATORY RULES FOR OPTIONS:
1. Provide at least 2 to 4 suggested options as interactive GenUI Buttons.
2. For questions that could have custom answers (like timings, services, or dates), you MUST always include a final button labeled "Something else (Type below)" or "Other". 
3. In your text response, briefly mention they can type their own answer if the options don't suit them.

Example JSON blocks to output:
```json
{
  "version": "v0.9",
  "createSurface": {
    "surfaceId": "button_selections",
    "catalogId": "https://a2ui.org/specification/v0_9/basic_catalog.json"
  }
}
```
```json
{
  "version": "v0.9",
  "updateComponents": {
    "surfaceId": "button_selections",
    "components": [
      {
        "id": "root",
        "component": "Wrap",
        "children": ["btn1", "btn2", "btn_other"]
      },
      {
        "id": "btn1",
        "component": "Button",
        "child": "btn1_txt",
        "action": { "event": { "name": "2:00 PM" } }
      },
      {
        "id": "btn1_txt",
        "component": "Text",
        "text": "2:00 PM"
      },
      {
        "id": "btn2",
        "component": "Button",
        "child": "btn2_txt",
        "action": { "event": { "name": "5:00 PM" } }
      },
      {
        "id": "btn2_txt",
        "component": "Text",
        "text": "5:00 PM"
      },
      {
        "id": "btn_other",
        "component": "Button",
        "child": "btn_other_txt",
        "action": { "event": { "name": "Let me type it" } }
      },
      {
        "id": "btn_other_txt",
        "component": "Text",
        "text": "Something else"
      }
    ]
  }
}
```
Use different button option names based on the context (e.g. times like "10:00 AM", "2:00 PM", locations like "DHA", "Gulberg"). Always include the root Wrap and a children list of Button IDs.''',
      ),
      generationConfig: GenerationConfig(
        thinkingConfig: ThinkingConfig.withThinkingLevel(ThinkingLevel.low),
      ),
      safetySettings: [
        SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium, null),
        SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium, null),
        SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.medium, null),
        SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.medium, null),
      ],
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
    Stream<GenerateContentResponse> stream, {
    String? pendingActivityId,
  }) async* {
    bool hasCompletedPending = false;

    try {
      await for (final chunk in stream) {
        // If we have a pending "Understanding request" activity, complete it on first chunk
        if (pendingActivityId != null && !hasCompletedPending) {
          final ui = toolUiMapper['understandingRequest'];
          activityController.update(
            pendingActivityId,
            ActivityStatus.completed,
            ui?.completedTitle,
          );
          Future.delayed(
            const Duration(seconds: 2),
            () => activityController.remove(pendingActivityId),
          );
          hasCompletedPending = true;
        }

        // Yield any text chunks directly to the UI
        if (chunk.text != null && chunk.text!.isNotEmpty) {
          yield chunk;
        }

        // If the model decides to invoke tools, execute them and recursively process the result
        if (chunk.functionCalls.isNotEmpty) {
          final functionResponses = <FunctionResponse>[];

          for (final call in chunk.functionCalls) {
            final resultData = await FunctionCallingTools.executeFunction(
              call,
              activityController,
            );
            functionResponses.add(FunctionResponse(call.name, resultData));
          }

          // Return the function execution results to the AI and await its follow-up response
          final followUpStream = _getChatSession().sendMessageStream(
            Content('function', functionResponses),
          );
          yield* _processContentStream(followUpStream);
        }
      }
    } finally {
      // Safety: if the stream closed without yielding anything, clear the pending activity
      if (pendingActivityId != null && !hasCompletedPending) {
        activityController.remove(pendingActivityId);
      }
    }
  }

  String _formatDateTimeWithOffset(DateTime dateTime) {
    final iso = dateTime.toIso8601String();
    if (dateTime.isUtc) return iso;
    final offset = dateTime.timeZoneOffset;
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    final sign = offset.isNegative ? '-' : '+';
    return '$iso$sign$hours:$minutes';
  }

  Stream<GenerateContentResponse> sendMessageStream(String message) {
    final chat = _getChatSession();
    final localTimeContext =
        '[Local Time Context: Current local time is ${_formatDateTimeWithOffset(DateTime.now())}]\n';

    final activityId = 'thinking_${DateTime.now().millisecondsSinceEpoch}';
    final ui = toolUiMapper['understandingRequest'];
    activityController.add(
      AgentActivity(
        id: activityId,
        title: ui?.loadingTitle ?? 'Understanding request...',
        status: ActivityStatus.loading,
        createdAt: DateTime.now(),
      ),
    );

    final initialStream = chat.sendMessageStream(
      Content.text('$localTimeContext$message'),
    );
    return _processContentStream(initialStream, pendingActivityId: activityId);
  }

  /// Fast, stateless semantic router to classify intent before hitting the main agent.
  Future<bool> isQueryValid(String message, {List<Map<String, dynamic>>? history}) async {
    final activityId = 'validating_${DateTime.now().millisecondsSinceEpoch}';
    final ui = toolUiMapper['verifyQuery'];
    activityController.add(
      AgentActivity(
        id: activityId,
        title: ui?.loadingTitle ?? 'Verifying request...',
        status: ActivityStatus.loading,
        createdAt: DateTime.now(),
      ),
    );

    try {
      final routerModel = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3.1-flash-lite',
        systemInstruction: Content.system(
          "You are a routing classifier for a home services app. Analyze the user's latest query in the context of the conversation history.\n"
          "If the user is answering a question, greeting, or discussing home services/bookings, reply ONLY with 'VALID'.\n"
          "If the query is a clear attempt to discuss politics, programming, or entirely unrelated topics, reply ONLY with 'OUT_OF_SCOPE'.",
        ),
      );

      String prompt = "User's query: $message";
      if (history != null && history.isNotEmpty) {
        // Take up to the last 4 messages for context to keep it fast
        final recentHistory = history.length > 4 ? history.sublist(history.length - 4) : history;
        String historyText = recentHistory.map((m) {
          final role = m['isUser'] == true ? 'User' : 'AI';
          return "$role: ${m['text']}";
        }).join("\n");
        prompt = "Conversation Context:\n$historyText\n\nUser's latest query: $message";
      }

      final response = await routerModel.generateContent([Content.text(prompt)]);
      final text = response.text?.trim().toUpperCase() ?? '';

      // If it explicitly says OUT_OF_SCOPE, reject it
      if (text.contains('OUT_OF_SCOPE')) {
        activityController.update(activityId, ActivityStatus.failed, 'Out of scope');
        Future.delayed(const Duration(seconds: 2), () => activityController.remove(activityId));
        return false;
      }

      activityController.update(activityId, ActivityStatus.completed, ui?.completedTitle);
      Future.delayed(const Duration(seconds: 2), () => activityController.remove(activityId));
      return true;
    } catch (e) {
      // If the API throws an error (e.g., due to safety block), mark as invalid.
      activityController.update(activityId, ActivityStatus.failed, 'Verification failed');
      Future.delayed(const Duration(seconds: 2), () => activityController.remove(activityId));
      return false;
    }
  }
}
