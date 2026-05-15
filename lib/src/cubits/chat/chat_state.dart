import 'package:bulao_app/src/models/intent_model.dart';
import 'package:bulao_app/src/models/provider_model.dart';
import 'package:flutter/foundation.dart';

@immutable
sealed class ChatState {}

final class ChatInitial extends ChatState {}

final class ChatProcessing extends ChatState {
  final String statusMessage;
  ChatProcessing(this.statusMessage);
}

final class ChatIntentExtracted extends ChatState {
  final IntentModel intent;
  ChatIntentExtracted(this.intent);
}

final class ChatProvidersDiscovered extends ChatState {
  final IntentModel intent;
  final List<ProviderModel> providers;
  ChatProvidersDiscovered(this.intent, this.providers);
}

final class ChatFailure extends ChatState {
  final String error;
  ChatFailure(this.error);
}
