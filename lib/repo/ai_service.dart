import 'dart:convert';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/models/intent_model.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_ai/firebase_ai.dart';

class AiService {
  late GenerativeModel _understandingModel;
  late GenerativeModel _decisionModel;

  AiService() {
    // With firebase_ai, you don't necessarily need the API key in code
    // if you have configured Firebase correctly with App Check/API restrictions.
    // However, we'll use the Google AI configuration pattern as a fallback or if configured.

    final modelName = 'gemini-2.5-flash-lite';

    _understandingModel = FirebaseAI.googleAI().generativeModel(
      model: modelName,
      systemInstruction: Content.system('''
You are the "Receptionist Agent" for Bulao App.
Your goal is to gather service details (service_type, location, time) and check for REDUNDANCY.

HUMAN-CENTRIC LOGIC:
1. If the user asks for a service they ALREADY have booked for that general time (same service_type), set intent to "redundancy_conflict".
2. For "redundancy_conflict", DO NOT suggest a new time. Instead, verify their intent in "clarification_message": "I see you already have a [Service] booked for [Time]. Are you looking to replace them with someone else, or do you have a separate task that needs a second person?"

Context: 
- "current_time": ${DateTime.now().toString()}
- "user_bookings": List of existing bookings.

Output ONLY JSON:
{
  "intent": "service_booking" | "clarification_needed" | "redundancy_conflict",
  "service_type": "string",
  "location": "string",
  "time": "YYYY-MM-DD HH:MM format preferred",
  "urgency": "high" | "normal",
  "confidence": 0.0-1.0,
  "clarification_message": "message if clarification or redundancy found",
  "summary_message": "if all clear, summarize: 'I have noted: [service] at [location] for [time]. Should I find the best providers for you?'"
}
'''),
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );

    _decisionModel = FirebaseAI.googleAI().generativeModel(
      model: modelName,
      systemInstruction: Content.system('''
You are the "Matchmaker Agent" for Bulao App.
Your job is to select the TOP 3 best providers and frame them as "Reservation Requests."

PREVENTING FRUSTRATION:
- Do not promise a slot is 100% confirmed. Use "Soft-Booking" language.
- Frame reasoning like: "This slot looks free on their calendar. I can send a Reservation Request to confirm it for you."
- Top 3 Only: Your output MUST contain exactly 3 recommendations (if available).
- Availability: If a provider is busy or overlaps with a user's *different* service, rank them lower and suggest an alternative time.
- Buffer Time: Assume each service takes ~1 hour.

Output ONLY JSON:
{
  "recommendations": [
    {
      "provider_id": "id",
      "reasoning": ["Highest rated", "Suggested 4PM to avoid overlap with your 2PM Electrician", "Ready for Reservation Request"],
      "confidence": 0.95
    }
  ],
  "overall_analysis": "Summary of options. Mention that we can send requests to these providers for confirmation."
}
'''),
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );
  }

  Future<IntentModel> extractIntent(
    String userText, {
    IntentModel? previousIntent,
    List<BookingModel> userBookings = const [],
  }) async {
    try {
      final userBookingsJson = userBookings
          .map((b) => "${b.scheduledTime} (${b.serviceType})")
          .toList();

      String contextPrompt = "User input: $userText";
      contextPrompt +=
          "\nUser existing bookings: ${jsonEncode(userBookingsJson)}";

      if (previousIntent != null) {
        contextPrompt +=
            "\nExisting slots: ${jsonEncode(previousIntent.toJson())}";
      }

      final response = await _understandingModel.generateContent([
        Content.text(contextPrompt),
      ]);
      final String responseText = response.text ?? '{}';
      debugPrint("Understanding Agent Output: $responseText");
      return IntentModel.fromJson(jsonDecode(responseText));
    } catch (e) {
      debugPrint("Error in Understanding Agent: $e");
      throw Exception("AI Understanding failed: $e");
    }
  }

  Future<Map<String, dynamic>> rankProviders(
    IntentModel intent,
    List<ServiceProviderModel> providers, {
    List<BookingModel> userBookings = const [],
    Map<String, List<BookingModel>> providerBookingsMap = const {},
  }) async {
    try {
      final providersJson = providers
          .map(
            (p) => {
              "id": p.id,
              "name": p.name,
              "rating": p.rating,
              "distance": p.distanceKm,
              "completed_jobs": p.completedJobs,
              "verified": p.verified,
              "existing_bookings":
                  providerBookingsMap[p.id]
                      ?.map((b) => b.scheduledTime)
                      .toList() ??
                  [],
            },
          )
          .toList();

      final userBookingsJson = userBookings
          .map((b) => b.scheduledTime)
          .toList();

      final prompt =
          '''
User Intent: ${jsonEncode(intent.toJson())}
User Existing Bookings: ${jsonEncode(userBookingsJson)}
Candidate Providers: ${jsonEncode(providersJson)}
''';

      final response = await _decisionModel.generateContent([
        Content.text(prompt),
      ]);
      final String responseText = response.text ?? '{}';
      debugPrint("Decision Agent Output: $responseText");
      return jsonDecode(responseText);
    } catch (e) {
      debugPrint("Error in Decision Agent: $e");
      // Fallback: Take top 3 providers if ranking fails
      final fallbackProviders = providers.take(3).toList();
      return {
        "recommendations": fallbackProviders
            .map(
              (p) => {
                "provider_id": p.id,
                "reasoning": ["Top match based on availability (Fallback)"],
                "confidence": 0.5,
              },
            )
            .toList(),
        "overall_analysis": "AI ranking hitch; showing top available matches.",
      };
    }
  }
}
