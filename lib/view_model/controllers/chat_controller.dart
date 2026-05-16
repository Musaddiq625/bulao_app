import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/view_model/services/ai_service.dart';
import 'package:bulao_app/repo/booking_repo.dart';
import 'package:bulao_app/repo/service_provider_repo.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/foundation.dart';

enum ChatStatus {
  initial,
  processing,
  intentExtracted,
  providersDiscovered,
  failure,
}

class ChatController extends ChangeNotifier {
  final _providerRepo = ServiceProviderRepo();
  final _aiService = AiService();
  final _bookingRepo = BookingRepo();

  ChatStatus _status = ChatStatus.initial;
  ChatStatus get status => _status;

  String _statusMessage = "";
  String get statusMessage => _statusMessage;

  Map<String, dynamic>? _currentIntent;
  Map<String, dynamic>? get currentIntent => _currentIntent;

  List<ServiceProviderModel> _providers = [];
  List<ServiceProviderModel> get providers => _providers;

  String? _error;
  String? get error => _error;

  final List<Map<String, dynamic>> _messages = [
    {
      "text":
          "Hello! I am your AI service coordinator. How can I help you today?",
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
      // Phase 1: Receptionist Agent (Requirements Gathering & Redundancy Check)
      debugPrint('Calling Receptionist Agent...');
      _statusMessage = "Analyzing request...";
      notifyListeners();

      final userId = SessionController().userModel.uid.isNotEmpty
          ? SessionController().userModel.uid
          : SessionController.sessionUid;
      final userBookings = await _bookingRepo.getUserBookings(userId);

      final intent = await _aiService.extractIntent(
        text,
        previousIntent: _currentIntent,
        userBookings: userBookings,
      );
      _currentIntent = intent;
      debugPrint('Current gathered slots: $intent');

      // Check for Redundancy Interrupt
      if (intent['intent'] == 'redundancy_conflict') {
        debugPrint(
          'Redundancy conflict detected: ${intent['clarification_message']}',
        );
        _messages.add({
          "text":
              intent['clarification_message'] as String? ??
              "You already have a similar booking. Would you like to replace it?",
          "isUser": false,
        });
        _status =
            ChatStatus.intentExtracted; // Stop here and wait for user reply
        notifyListeners();
        return;
      }

      final isComplete = (intent['service_type'] ?? 'Unknown') != 'Unknown' &&
          (intent['location'] as String? ?? '').isNotEmpty &&
          (intent['time'] as String? ?? '').isNotEmpty;

      if (!isComplete) {
        debugPrint(
          'Information missing. Asking: ${intent['clarification_message']}',
        );
        _messages.add({
          "text":
              intent['clarification_message'] as String? ??
              "Could you provide more details (service, location, or time)?",
          "isUser": false,
        });
        _status = ChatStatus.providersDiscovered;
        _providers = [];
        notifyListeners();
        return;
      }

      // Phase 2: Confirming and Proceeding
      if (intent['summary_message'] != null) {
        _messages.add({"text": intent['summary_message'] as String, "isUser": false});
      }

      final serviceType = intent['service_type'] as String? ?? 'Unknown';
      final location = intent['location'] as String? ?? 'Unknown';

      debugPrint(
        'Intent complete. Searching for $serviceType in $location',
      );
      _statusMessage =
          "Request confirmed. Searching for ${serviceType}s in $location...";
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
      final intentServiceType = intent['service_type'] as String? ?? "Unknown";
      final category = intentServiceType.isNotEmpty
          ? intentServiceType[0].toUpperCase() +
                intentServiceType.substring(1).toLowerCase()
          : "Unknown";

      debugPrint('Querying Firestore for providers with category: $category');
      final discoveredProviders = await _providerRepo.getServiceProviders(
        category: category,
      );
      debugPrint('Found ${discoveredProviders.length} providers in Firestore.');

      if (discoveredProviders.isEmpty) {
        debugPrint('No providers found for category: $category.');
        _messages.add({
          "text":
              "I couldn't find any providers matching your request in ${intent['location']}.",
          "isUser": false,
        });
        _providers = [];
        _status = ChatStatus.providersDiscovered;
        notifyListeners();
        return;
      }

      _messages.add({
        "text":
            "I found ${discoveredProviders.length} providers. Matchmaker Agent is selecting the best Top 3 available...",
        "isUser": false,
      });
      _providers = discoveredProviders;
      _status = ChatStatus.providersDiscovered;
      notifyListeners();

      // Phase 4: Availability Check & Matchmaker Agent Selection
      debugPrint('Fetching availability for candidates...');
      _statusMessage = "Checking provider schedules...";
      _status = ChatStatus.processing;
      notifyListeners();

      // We already have userId and userBookings from Phase 1
      final Map<String, List<BookingModel>> providerBookingsMap = {};
      for (var provider in discoveredProviders) {
        providerBookingsMap[provider.uid] = await _bookingRepo
            .getProviderBookings(provider.uid);
      }

      debugPrint('Starting Matchmaker Agent selection...');
      _statusMessage = "Matchmaker Agent is evaluating candidates...";
      notifyListeners();

      final decision = await _aiService.rankProviders(
        intent,
        discoveredProviders,
        userBookings: userBookings,
        providerBookingsMap: providerBookingsMap,
      );
      final recommendations =
          decision['recommendations'] as List<dynamic>? ?? [];
      final overallAnalysis =
          decision['overall_analysis'] as String? ??
          "Selected best Top 3 matches.";

      final List<ServiceProviderModel> topProviders = [];
      String reasoningTrace =
          "✓ Understanding Request\n✓ Logic Check (Redundancy)\n✓ Discovering Providers\n✓ Matchmaker Analysis\n\n$overallAnalysis\n\nTop 3 Recommendations:";

      for (var rec in recommendations.take(3)) {
        final providerId = rec['provider_id'];
        final reasoningList =
            rec['reasoning'] as List<dynamic>? ?? ["Matched requirements"];
        final reasoning = reasoningList.join(", ");

        final provider = discoveredProviders.firstWhere(
          (p) => p.uid == providerId,
          orElse: () => discoveredProviders.first,
        );

        if (!topProviders.contains(provider)) {
          topProviders.add(provider);
          reasoningTrace +=
              "\n\n${topProviders.length}. ${provider.name}\n- $reasoning";
        }
      }

      _messages.add({"text": reasoningTrace, "isUser": false, "isTrace": true});
      _providers = topProviders;
      _status = ChatStatus.providersDiscovered;
      notifyListeners();
      debugPrint('Ranking complete. Displaying top 3 providers.');
    } catch (e) {
      debugPrint('Error in ChatController: $e');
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
