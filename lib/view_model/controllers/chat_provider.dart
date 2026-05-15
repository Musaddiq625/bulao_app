import 'package:bulao_app/models/intent_model.dart';
import 'package:bulao_app/models/provider_model.dart';
import 'package:bulao_app/view_model/di/locator.dart';
import 'package:bulao_app/view_model/services/ai_service.dart';
import 'package:bulao_app/view_model/services/provider_service.dart';
import 'package:flutter/foundation.dart';

enum ChatStatus { initial, processing, intentExtracted, providersDiscovered, failure }

class ChatProvider extends ChangeNotifier {
  final _providerService = getIt.get<ProviderService>();
  final _aiService = getIt.get<AiService>();

  ChatStatus _status = ChatStatus.initial;
  ChatStatus get status => _status;

  String _statusMessage = "";
  String get statusMessage => _statusMessage;

  IntentModel? _currentIntent;
  IntentModel? get currentIntent => _currentIntent;

  List<ProviderModel> _providers = [];
  List<ProviderModel> get providers => _providers;

  String? _error;
  String? get error => _error;

  final List<Map<String, dynamic>> _messages = [
    {
      "text": "Hello! I am your AI service coordinator. How can I help you today?",
      "isUser": false,
    },
  ];

  List<Map<String, dynamic>> get messages => List.unmodifiable(_messages);

  Future<void> handleUserMessage(String text) async {
    debugPrint('User sent message: $text');
    _messages.add({"text": text, "isUser": true});
    _status = ChatStatus.processing;
    _statusMessage = "Understanding request...";
    notifyListeners();

    try {
      // Phase 1: Requirements Gathering (Slot Filling)
      debugPrint('Extracting intent with context memory...');
      final intent = await _aiService.extractIntent(
        text,
        previousIntent: _currentIntent,
      );
      _currentIntent = intent;
      debugPrint('Current gathered slots: ${intent.toJson()}');

      if (!intent.isComplete) {
        debugPrint('Information missing. Asking: ${intent.clarificationMessage}');
        _messages.add({
          "text": intent.clarificationMessage ??
              "Could you provide more details (service, location, or time)?",
          "isUser": false,
        });
        _status = ChatStatus.providersDiscovered;
        _providers = [];
        notifyListeners();
        return;
      }

      // Phase 2: Confirming and Proceeding
      if (intent.summaryMessage != null) {
        _messages.add({"text": intent.summaryMessage!, "isUser": false});
      }

      debugPrint('Intent complete. Searching for ${intent.serviceType} in ${intent.location}');
      _statusMessage = "Request confirmed. Searching for ${intent.serviceType}s in ${intent.location}...";
      _status = ChatStatus.processing;
      notifyListeners();

      _status = ChatStatus.intentExtracted;
      notifyListeners();

      // Phase 3: Discover Providers
      debugPrint('Discovering providers from Firestore...');
      _statusMessage = "Discovering providers...";
      _status = ChatStatus.processing;
      notifyListeners();

      // Ensure Title Case for Firestore Query (e.g. "plumber" -> "Plumber")
      final category = intent.serviceType.isNotEmpty
          ? intent.serviceType[0].toUpperCase() + intent.serviceType.substring(1).toLowerCase()
          : "Unknown";

      debugPrint('Querying Firestore for providers with category: $category');
      final discoveredProviders = await _providerService.getProvidersByCategory(category);
      debugPrint('Found ${discoveredProviders.length} providers in Firestore.');

      if (discoveredProviders.isEmpty) {
        debugPrint('No providers found for category: $category.');
        _messages.add({
          "text": "I couldn't find any providers matching your request in ${intent.location}.",
          "isUser": false,
        });
        _providers = [];
        _status = ChatStatus.providersDiscovered;
        notifyListeners();
        return;
      }

      _messages.add({
        "text": "I found ${discoveredProviders.length} providers. Decision Agent is analyzing best matches...",
        "isUser": false,
      });
      _providers = discoveredProviders;
      _status = ChatStatus.providersDiscovered;
      notifyListeners();

      // Phase 4: Decision Agent Ranking
      debugPrint('Starting Decision Agent ranking...');
      _statusMessage = "Decision Agent is evaluating candidates...";
      _status = ChatStatus.processing;
      notifyListeners();

      final decision = await _aiService.rankProviders(intent, discoveredProviders);
      final recommendations = decision['recommendations'] as List<dynamic>? ?? [];
      final overallAnalysis = decision['overall_analysis'] as String? ?? "Ranked best matches.";

      final List<ProviderModel> topProviders = [];
      String reasoningTrace = "✓ Understanding Request\n✓ Extracting Intent\n✓ Discovering Providers\n✓ Ranking Candidates\n\n$overallAnalysis\n\nTop Recommendations:";

      for (var rec in recommendations.take(3)) {
        final providerId = rec['provider_id'];
        final reasoningList = rec['reasoning'] as List<dynamic>? ?? ["Matched requirements"];
        final reasoning = reasoningList.join(", ");

        final provider = discoveredProviders.firstWhere(
          (p) => p.id == providerId,
          orElse: () => discoveredProviders.first,
        );

        if (!topProviders.contains(provider)) {
          topProviders.add(provider);
          reasoningTrace += "\n\n${topProviders.length}. ${provider.name}\n- $reasoning";
        }
      }

      _messages.add({"text": reasoningTrace, "isUser": false, "isTrace": true});
      _providers = topProviders;
      _status = ChatStatus.providersDiscovered;
      notifyListeners();
      debugPrint('Ranking complete. Displaying top 3 providers.');
    } catch (e) {
      debugPrint('Error in ChatProvider: $e');
      _messages.add({
        "text": "Sorry, I encountered an error: $e",
        "isUser": false,
      });
      _error = e.toString();
      _status = ChatStatus.failure;
      notifyListeners();
    }
  }
}
