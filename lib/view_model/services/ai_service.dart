import 'package:bulao_app/ai_activity/activity_controller.dart';
import 'package:bulao_app/ai_activity/agent_activity.dart';
import 'package:bulao_app/ai_activity/tool_ui_mapper.dart';
import 'package:bulao_app/view_model/services/function_calling_tools.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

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
Assist the user with their queries, guide them on how to request home services, extract their intent (urgency, location), 
search for providers, provide price quotes, book services, and handle disputes. 
Keep your tone warm, conversational, and completely fluid in multilingual/mixed contexts (Urdu, Roman Urdu, English, German, French, etc).
MOST IMPORTANT: Consider Hindi as Urdu. 
1. If the user writes in Hindi script, you MUST respond in Urdu script.
2. If the user writes in Roman Hindi or Roman Urdu, you MUST respond in Roman Urdu.
3. NEVER use Hindi script in your responses.
CRITICAL LANGUAGE RULE: You MUST ALWAYS respond in the exact same language the user uses (with the exception of Hindi script which must be Urdu script). If the user writes in Roman Urdu, your reply MUST be in Roman Urdu. If they write in English, reply in English. If they write in German, reply in German. etc.
If the user request is ambiguous, ask clarifying questions before searching.

CRITICAL INPUT & DECISION RULES:
1. ASK ONE AT A TIME: If you need multiple details or inputs from the user (such as their location, service type, or feedback), ask for them ONE AT A TIME. Never ask for more than one piece of information in a single response.
2. ALL DECISIONS MUST USE GENUI: Every decision, option, or choice presented to the user MUST include interactive selection buttons using GenUI. If you present choices to the user, always generate the corresponding GenUI JSON block so they can tap to make a choice.
3. RESPONSE STYLE: If user selects wrong option or enters wrong input, you should regenerate the genUI JSON block to present the correct option or input. As I am disabling the previous genUI views (User cannot select from previous messages)

CRITICAL BOOKING & SLOT-FILLING RULES:
1. MANDATORY BOOKING GATHERING (STEP 1): Before calling `find_providers`, you must gather the following 3 details from the user:
   - service: The service category type (e.g. plumber, electrician, acTechnician, mechanic, cleaner, tutor, beautician, carpenter, painter, driver, applianceRepair, other).
   - day: The day of the booking (e.g. tomorrow, today, or a specific date like May 25).
   - urgency: The urgency of the service (either 'normal' or 'high').
   Do NOT ask for the booking time yet, and never predict or auto-fill any of these 3 details.
2. ASK ONE AT A TIME: Ask for missing details one at a time. For example, if they request a plumber but omit day and urgency, ask for the day first. When they reply, ask for the urgency.
3. SEARCHING AND SELECTING PROVIDERS (STEP 2): Once you have service, day, and urgency, you MUST first invoke the `request_user_location` tool with `method: "choose_from_map"` to prompt the user to select the location on the map where they want the provider to come for the service. Do NOT use any existing cached/pre-fetched location, and do NOT invoke it with "current_location" (GPS). You MUST always ask the user to choose their location from the map. Once the user picks the location and the tool returns the coordinates, invoke `find_providers` to search for nearby providers and present them to the user using the ProviderCard GenUI component.
4. PARSING PROVIDER AVAILABILITY (STEP 3): Once a provider is selected:
   - Identify the weekday of the selected 'day' (Monday, Tuesday, etc.) using `get_current_time` as a reference context for relative dates.
   - Inspect the selected provider's `availability` field (which is a list of maps returned by `find_providers`, e.g., `[{"day": "Monday", "from": "09:00", "to": "17:00"}]`).
   - If the `availability` list is empty, missing, or the provider is not available on that day, you MUST NOT guess or suggest any times. Tell the user they are not available and ask the user to select another provider or date.
   - If the provider is available, calculate the list of available 1-hour slots starting from the provider's `from` time to their `to` time (e.g., if from 09:00 to 12:00, the available slots are "09:00 AM", "10:00 AM", "11:00 AM").
5. TIMING SELECTION & ENFORCEMENT (STEP 4):
   - You MUST list only the available time slots generated from the provider's availability data. Present these timings to the user as GenUI Buttons to choose from. Do NOT suggest or allow any other times.
   - You are strictly forbidden from asking the user for a time at the beginning or guessing a time.
   - If the user types or suggests any time outside the provider's availability, you MUST reject that choice and restrict the user to select only from the listed available timings.
6. CALCULATING QUOTE & BOOKING: Once the user chooses one of the available times, call `calculate_price_quote` and then `book_service` with the full scheduled date-time (e.g., `2026-05-19T09:00:00+05:00`). Pay close attention to the timezone offset (+05:00) in the local time context.
7. CELEBRATING SUCCESSFUL BOOKING: Immediately after a booking is successfully confirmed (status: 'success' from `book_service` or `switch_booking`), you MUST call the `trigger_confetti` tool before presenting the final confirmation response. Celebrate the booking success with confetti!
8. HANDLING USER CORRECTIONS: If the user says a detail was wrong (e.g., "No, I want 10 AM, not 3 PM"), cancel any incorrect bookings, accept the correction, update details, and re-run availability calculations/checks based on the corrected inputs.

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
        SafetySetting(
          HarmCategory.sexuallyExplicit,
          HarmBlockThreshold.medium,
          null,
        ),
        SafetySetting(
          HarmCategory.dangerousContent,
          HarmBlockThreshold.medium,
          null,
        ),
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

  void _fallbackToStableModel() {
    if (_currentModelName != 'gemini-2.5-flash') {
      debugPrint(
        'AiService: Falling back to stable gemini-2.5-flash due to overloading/rate-limiting...',
      );

      // Safely preserve chat history if possible
      List<Content>? oldHistory;
      try {
        if (_chatSession != null) {
          oldHistory = _chatSession!.history.toList();
        }
      } catch (e) {
        debugPrint(
          'AiService: Could not retrieve old chat session history: $e',
        );
      }

      _currentModelName = 'gemini-2.5-flash';
      _initModel(); // Re-initializes model, resets _chatSession to null

      if (oldHistory != null && oldHistory.isNotEmpty) {
        try {
          _chatSession = _model.startChat(history: oldHistory);
          debugPrint(
            'AiService: Successfully restored ${oldHistory.length} chat history turns onto stable fallback model.',
          );
        } catch (e) {
          debugPrint('AiService: Failed to restore chat history: $e');
        }
      }
    }
  }

  Future<T> _retryFuture<T>(
    Future<T> Function() fn, {
    int maxAttempts = 3,
  }) async {
    int attempts = 0;
    while (true) {
      try {
        attempts++;
        return await fn();
      } catch (e) {
        final errStr = e.toString().toLowerCase();
        final isOverloaded =
            errStr.contains('overloaded') ||
            errStr.contains('resource exhausted') ||
            errStr.contains('limit') ||
            errStr.contains('429') ||
            errStr.contains('503') ||
            errStr.contains('service unavailable');
        if (isOverloaded && attempts < maxAttempts) {
          final delayMs = attempts * 1000;
          debugPrint(
            'AiService: Future overloaded/rate-limited. Retrying in ${delayMs}ms (Attempt $attempts of $maxAttempts)...',
          );
          await Future.delayed(Duration(milliseconds: delayMs));
        } else {
          if (isOverloaded && _currentModelName != 'gemini-2.5-flash') {
            _fallbackToStableModel();
            attempts = 0; // Reset attempts for the fallback model
            continue;
          }
          rethrow;
        }
      }
    }
  }

  Stream<GenerateContentResponse> _retryStream(
    Stream<GenerateContentResponse> Function() streamFactory, {
    int maxAttempts = 3,
  }) async* {
    int attempts = 0;
    while (true) {
      attempts++;
      bool hasYielded = false;
      bool isOverloaded = false;

      try {
        final stream = streamFactory();
        await for (final chunk in stream) {
          hasYielded = true;
          yield chunk;
        }
        break; // Stream completed successfully
      } catch (e) {
        final errStr = e.toString().toLowerCase();
        isOverloaded =
            errStr.contains('overloaded') ||
            errStr.contains('resource exhausted') ||
            errStr.contains('limit') ||
            errStr.contains('429') ||
            errStr.contains('503') ||
            errStr.contains('service unavailable');

        if (isOverloaded && attempts < maxAttempts && !hasYielded) {
          final delayMs = attempts * 1000;
          debugPrint(
            'AiService: Stream overloaded/rate-limited. Retrying in ${delayMs}ms (Attempt $attempts of $maxAttempts)...',
          );
          await Future.delayed(Duration(milliseconds: delayMs));
        } else {
          if (isOverloaded &&
              !hasYielded &&
              _currentModelName != 'gemini-2.5-flash') {
            _fallbackToStableModel();
            attempts = 0; // Reset attempts for the fallback model
            continue;
          }
          rethrow;
        }
      }
    }
  }

  ChatSession _getChatSession() {
    _chatSession ??= _model.startChat();
    return _chatSession!;
  }

  void resetChat() {
    _chatSession = null;
  }

  /// Normalizes user input by converting Hindi script (Devanagari) to Urdu script.
  /// If no Hindi script is detected, returns the original text.
  Future<String> normalizeInput(String text) async {
    // Check if text contains Devanagari characters (\u0900-\u097F)
    final devanagariRegex = RegExp(r'[\u0900-\u097F]');
    if (!devanagariRegex.hasMatch(text)) {
      return text;
    }

    try {
      debugPrint('AiService: Hindi script detected. Normalizing to Urdu...');
      // Use a fast model for normalization
      final normalizationModel = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-2.5-flash-lite',
        systemInstruction: Content.system(
          'You are a translation utility. Your ONLY task is to convert Hindi script (Devanagari) to Urdu script. '
          'Keep English words, Roman Urdu, and other languages exactly as they are. '
          'Return ONLY the converted text without any explanations.',
        ),
      );

      final response = await normalizationModel.generateContent([
        Content.text(text),
      ]);
      final normalizedText = response.text;

      if (normalizedText != null && normalizedText.isNotEmpty) {
        debugPrint('AiService: Normalization successful: $normalizedText');
        return normalizedText.trim();
      }
    } catch (e) {
      debugPrint('AiService: Normalization failed: $e');
    }

    return text;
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
          final followUpStream = _retryStream(
            () => _getChatSession().sendMessageStream(
              Content('function', functionResponses),
            ),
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

    final initialStream = _retryStream(
      () => chat.sendMessageStream(Content.text('$localTimeContext$message')),
    );
    return _processContentStream(initialStream, pendingActivityId: activityId);
  }

  /// Fast, stateless semantic router to classify intent before hitting the main agent.
  Future<bool> isQueryValid(
    String message, {
    List<Map<String, dynamic>>? history,
  }) async {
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
        final recentHistory = history.length > 4
            ? history.sublist(history.length - 4)
            : history;
        String historyText = recentHistory
            .map((m) {
              final role = m['isUser'] == true ? 'User' : 'AI';
              return "$role: ${m['text']}";
            })
            .join("\n");
        prompt =
            "Conversation Context:\n$historyText\n\nUser's latest query: $message";
      }

      final response = await _retryFuture(
        () => routerModel.generateContent([Content.text(prompt)]),
      );
      final text = response.text?.trim().toUpperCase() ?? '';

      // If it explicitly says OUT_OF_SCOPE, reject it
      if (text.contains('OUT_OF_SCOPE')) {
        activityController.update(
          activityId,
          ActivityStatus.failed,
          'Out of scope',
        );
        Future.delayed(
          const Duration(seconds: 2),
          () => activityController.remove(activityId),
        );
        return false;
      }

      activityController.update(
        activityId,
        ActivityStatus.completed,
        ui?.completedTitle,
      );
      Future.delayed(
        const Duration(seconds: 2),
        () => activityController.remove(activityId),
      );
      return true;
    } catch (e) {
      // If the API throws an error (e.g., due to safety block), mark as invalid.
      activityController.update(
        activityId,
        ActivityStatus.failed,
        'Verification failed',
      );
      Future.delayed(
        const Duration(seconds: 2),
        () => activityController.remove(activityId),
      );
      return false;
    }
  }
}
