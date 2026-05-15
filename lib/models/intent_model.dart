class IntentModel {
  final String intent;
  final String serviceType;
  final String location;
  final String? time;
  final String urgency;
  final double confidence;
  final String? clarificationMessage;
  final String? summaryMessage;

  IntentModel({
    required this.intent,
    required this.serviceType,
    required this.location,
    this.time,
    required this.urgency,
    required this.confidence,
    this.clarificationMessage,
    this.summaryMessage,
  });

  bool get isComplete =>
      serviceType != 'Unknown' &&
      location.isNotEmpty &&
      time != null &&
      time!.isNotEmpty;

  factory IntentModel.fromJson(Map<String, dynamic> json) {
    return IntentModel(
      intent: json['intent'] as String? ?? 'service_booking',
      serviceType: json['service_type'] as String? ?? 'Unknown',
      location: json['location'] as String? ?? '',
      time: json['time'] as String?,
      urgency: json['urgency'] as String? ?? 'normal',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      clarificationMessage: json['clarification_message'] as String?,
      summaryMessage: json['summary_message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'intent': intent,
      'service_type': serviceType,
      'location': location,
      'time': time,
      'urgency': urgency,
      'confidence': confidence,
      'clarification_message': clarificationMessage,
      'summary_message': summaryMessage,
    };
  }
}
