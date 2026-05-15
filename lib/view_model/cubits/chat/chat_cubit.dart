import 'package:bulao_app/view_model/cubits/chat/chat_state.dart';
import 'package:bulao_app/view_model/di/locator.dart';
import 'package:bulao_app/models/intent_model.dart';
import 'package:bulao_app/models/provider_model.dart';
import 'package:bulao_app/view_model/services/ai_service.dart';
import 'package:bulao_app/view_model/services/provider_service.dart';
import 'package:bulao_app/utils/logger_util.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit() : super(ChatInitial());

  final _providerService = getIt.get<ProviderService>();
  final _aiService = getIt.get<AiService>();

  IntentModel? _currentIntent;

  final List<Map<String, dynamic>> _messages = [
    {
      "text":
          "Hello! I am your AI service coordinator. How can I help you today?",
      "isUser": false,
    },
  ];

  List<Map<String, dynamic>> get messages => List.unmodifiable(_messages);

  Future<void> handleUserMessage(String text) async {
    LoggerUtil.logs('User sent message: $text');
    _messages.add({"text": text, "isUser": true});
    emit(ChatProcessing("Understanding request..."));

    try {
      // Phase 1: Requirements Gathering (Slot Filling)
      LoggerUtil.logs('Extracting intent with context memory...');
      final intent = await _aiService.extractIntent(
        text,
        previousIntent: _currentIntent,
      );
      _currentIntent = intent;
      LoggerUtil.logs('Current gathered slots: ${intent.toJson()}');

      if (!intent.isComplete) {
        LoggerUtil.logs(
          'Information missing. Asking: ${intent.clarificationMessage}',
        );
        _messages.add({
          "text":
              intent.clarificationMessage ??
              "Could you provide more details (service, location, or time)?",
          "isUser": false,
        });
        emit(ChatProvidersDiscovered(intent, []));
        return;
      }

      // Phase 2: Confirming and Proceeding
      if (intent.summaryMessage != null) {
        _messages.add({"text": intent.summaryMessage!, "isUser": false});
      }

      LoggerUtil.logs(
        'Intent complete. Searching for ${intent.serviceType} in ${intent.location}',
      );
      emit(
        ChatProcessing(
          "Request confirmed. Searching for ${intent.serviceType}s in ${intent.location}...",
        ),
      );

      emit(ChatIntentExtracted(intent));

      // await Future.delayed(const Duration(milliseconds: 800));

      // 3. Discover Providers
      LoggerUtil.logs('Discovering providers from Firestore...');
      emit(ChatProcessing("Discovering providers..."));

      // Ensure Title Case for Firestore Query (e.g. "plumber" -> "Plumber")
      final category = intent.serviceType.isNotEmpty
          ? intent.serviceType[0].toUpperCase() +
                intent.serviceType.substring(1).toLowerCase()
          : "Unknown";

      LoggerUtil.logs(
        'Querying Firestore for providers with category: $category',
      );
      final providers = await _providerService.getProvidersByCategory(category);
      LoggerUtil.logs('Found ${providers.length} providers in Firestore.');

      if (providers.isEmpty) {
        LoggerUtil.logs('No providers found for category: $category.');
        _messages.add({
          "text":
              "I couldn't find any providers matching your request in ${intent.location}.",
          "isUser": false,
        });
        emit(ChatProvidersDiscovered(intent, providers));
        return;
      }

      _messages.add({
        "text":
            "I found ${providers.length} providers. Decision Agent is analyzing best matches...",
        "isUser": false,
      });
      emit(ChatProvidersDiscovered(intent, providers));

      // Phase 4: Decision Agent Ranking
      LoggerUtil.logs('Starting Decision Agent ranking...');
      emit(ChatProcessing("Decision Agent is evaluating candidates..."));

      final decision = await _aiService.rankProviders(intent, providers);
      final recommendations =
          decision['recommendations'] as List<dynamic>? ?? [];
      final overallAnalysis =
          decision['overall_analysis'] as String? ?? "Ranked best matches.";

      final List<ProviderModel> topProviders = [];
      String reasoningTrace =
          "✓ Understanding Request\n✓ Extracting Intent\n✓ Discovering Providers\n✓ Ranking Candidates\n\n$overallAnalysis\n\nTop Recommendations:";

      for (var rec in recommendations.take(3)) {
        final providerId = rec['provider_id'];
        final reasoningList =
            rec['reasoning'] as List<dynamic>? ?? ["Matched requirements"];
        final reasoning = reasoningList.join(", ");

        final provider = providers.firstWhere(
          (p) => p.id == providerId,
          orElse: () => providers.first,
        );

        if (!topProviders.contains(provider)) {
          topProviders.add(provider);
          reasoningTrace +=
              "\n\n${topProviders.length}. ${provider.name}\n- $reasoning";
        }
      }

      _messages.add({"text": reasoningTrace, "isUser": false, "isTrace": true});

      emit(ChatProvidersDiscovered(intent, topProviders));
      LoggerUtil.logs('Ranking complete. Displaying top 3 providers.');
    } catch (e) {
      LoggerUtil.logs('Error in ChatCubit: $e');
      _messages.add({
        "text": "Sorry, I encountered an error: $e",
        "isUser": false,
      });
      emit(ChatFailure(e.toString()));
    }
  }
}
