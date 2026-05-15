import 'dart:convert';
import 'package:bulao_app/src/models/intent_model.dart';
import 'package:bulao_app/src/models/provider_model.dart';
import 'package:bulao_app/src/utils/logger_util.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  late GenerativeModel _understandingModel;
  late GenerativeModel _decisionModel;

  AiService() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty || apiKey == 'YOUR_API_KEY_HERE') {
      LoggerUtil.logs("WARNING: GEMINI_API_KEY is not set properly in .env");
    }
    // final model = 'gemini-2.0-flash-lite'; // exhausted on 14th May
    // final model = 'gemini-2.0-flash';
    final model = 'gemini-2.5-flash-lite';
    // final model = 'gemini-2.5-flash';

    _understandingModel = GenerativeModel(
      model: model,
      apiKey: apiKey ?? '',
      systemInstruction: Content.system('''
You are the "Requirements Gathering Agent" for Bulao App.
Your goal is to ensure we have three things: 1. service_type, 2. location, 3. time.

Context: 
- You will be provided with "existing_slots". These are things we already know.
- If a user provides a new detail, update the slots.
- If something is still missing, set intent to "clarification_needed" and ask for ONLY the missing pieces in "clarification_message".
- Once ALL THREE (service_type, location, time) are present, set intent to "service_booking" and provide a "summary_message" confirming all details.

Output ONLY JSON:
{
  "intent": "service_booking" | "clarification_needed",
  "service_type": "string",
  "location": "string",
  "time": "string",
  "urgency": "high" | "normal",
  "confidence": 0.0-1.0,
  "clarification_message": "ask for missing info if any",
  "summary_message": "if all 3 gathered, summarize: 'I have noted: [service] at [location] for [time]. Should I find the best providers for you?'"
}
'''),
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );

    _decisionModel = GenerativeModel(
      model: model,
      apiKey: apiKey ?? '',
      systemInstruction: Content.system('''
You are the "Decision Agent" for Bulao App.
Your job is to analyze and rank the top 3 best providers based on user intent.

Consider:
- Urgency: if high, prioritize distance and availability.
- Quality: prioritize rating and completed jobs.
- Context: match provider location to user location.

Output ONLY JSON:
{
  "recommendations": [
    {
      "provider_id": "id",
      "reasoning": ["point 1", "point 2"],
      "confidence": 0.95
    }
  ],
  "overall_analysis": "Short summary of selection logic"
}
'''),
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );
  }

  Future<IntentModel> extractIntent(
    String userText, {
    IntentModel? previousIntent,
  }) async {
    try {
      String contextPrompt = "User input: $userText";
      if (previousIntent != null) {
        contextPrompt +=
            "\nExisting slots: ${jsonEncode(previousIntent.toJson())}";
      }

      final response = await _understandingModel.generateContent([
        Content.text(contextPrompt),
      ]);
      final String responseText = response.text ?? '{}';
      LoggerUtil.logs("Understanding Agent Output: $responseText");
      return IntentModel.fromJson(jsonDecode(responseText));
    } catch (e) {
      LoggerUtil.logs("Error in Understanding Agent: $e");
      throw Exception("AI Understanding failed.");
    }
  }

  Future<Map<String, dynamic>> rankProviders(
    IntentModel intent,
    List<ProviderModel> providers,
  ) async {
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
            },
          )
          .toList();

      final prompt =
          '''
Intent: ${jsonEncode(intent.toJson())}
Providers: ${jsonEncode(providersJson)}
''';

      final response = await _decisionModel.generateContent([
        Content.text(prompt),
      ]);
      final String responseText = response.text ?? '{}';
      LoggerUtil.logs("Decision Agent Output: $responseText");
      return jsonDecode(responseText);
    } catch (e) {
      LoggerUtil.logs("Error in Decision Agent: $e");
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
