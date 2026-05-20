import 'package:cloud_firestore/cloud_firestore.dart';

enum DisputeStatus {
  open,
  underReview,
  transferredToSupport,
  resolved,
  rejected,
}

enum DisputeRaisedBy { user, provider }

enum DisputeType {
  noShow,
  cancellation,
  lateArrival,
  badService,
  overcharging,
  paymentIssue,
  safetyIssue,
  other,
}

class DisputeModel {
  final String uid;

  /// relations
  final String bookingId;
  final String userId;
  final String providerId;

  /// creator
  final DisputeRaisedBy raisedBy;

  /// classification
  final DisputeType type;

  final String title;
  final String description;

  /// lifecycle
  final DisputeStatus status;

  /// critical routing flag (AI decides this, not user)
  final bool supportTransferred;

  /// support handling
  final String supportAgentId;

  /// AI signal (not actor)
  final double riskScore;

  /// outcome
  final String resolution;

  /// timestamps
  final DateTime createdAt;
  final DateTime? resolvedAt;

  DisputeModel({
    this.uid = '',

    this.bookingId = '',
    this.userId = '',
    this.providerId = '',

    this.raisedBy = DisputeRaisedBy.user,

    this.type = DisputeType.other,

    this.title = '',
    this.description = '',

    this.status = DisputeStatus.open,

    this.supportTransferred = false,

    this.supportAgentId = '',

    this.riskScore = 0,

    this.resolution = '',

    DateTime? createdAt,
    this.resolvedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory DisputeModel.fromJson(Map<String, dynamic>? json, {String uid = ''}) {
    return DisputeModel(
      uid: uid,

      bookingId: json?['booking_id'] ?? '',
      userId: json?['user_id'] ?? '',
      providerId: json?['provider_id'] ?? '',

      raisedBy: DisputeRaisedBy.values.firstWhere(
        (e) => e.name == json?['raised_by'],
        orElse: () => DisputeRaisedBy.user,
      ),

      type: DisputeType.values.firstWhere(
        (e) => e.name == json?['type'],
        orElse: () => DisputeType.other,
      ),

      title: json?['title'] ?? '',
      description: json?['description'] ?? '',

      status: DisputeStatus.values.firstWhere(
        (e) => e.name == json?['status'],
        orElse: () => DisputeStatus.open,
      ),

      supportTransferred: json?['support_transferred'] ?? false,

      supportAgentId: json?['support_agent_id'] ?? '',

      riskScore: (json?['risk_score'] as num?)?.toDouble() ?? 0,

      resolution: json?['resolution'] ?? '',

      createdAt:
          (json?['created_at'] as Timestamp?)?.toDate().toLocal() ??
          DateTime.now(),

      resolvedAt: (json?['resolved_at'] as Timestamp?)?.toDate().toLocal(),
    );
  }

  factory DisputeModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return DisputeModel.fromJson(doc.data(), uid: doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'booking_id': bookingId,
      'user_id': userId,
      'provider_id': providerId,

      'raised_by': raisedBy.name,

      'type': type.name,

      'title': title,
      'description': description,

      'status': status.name,

      'support_transferred': supportTransferred,
      'support_agent_id': supportAgentId,

      'risk_score': riskScore,

      'resolution': resolution,

      'created_at': Timestamp.fromDate(createdAt),
      'resolved_at': resolvedAt != null
          ? Timestamp.fromDate(resolvedAt!)
          : null,
    };
  }

  DisputeModel copyWith({
    String? uid,
    String? bookingId,
    String? userId,
    String? providerId,
    DisputeRaisedBy? raisedBy,
    DisputeType? type,
    String? title,
    String? description,
    DisputeStatus? status,
    bool? supportTransferred,
    String? supportAgentId,
    double? riskScore,
    String? resolution,
    DateTime? createdAt,
    DateTime? resolvedAt,
  }) {
    return DisputeModel(
      uid: uid ?? this.uid,
      bookingId: bookingId ?? this.bookingId,
      userId: userId ?? this.userId,
      providerId: providerId ?? this.providerId,
      raisedBy: raisedBy ?? this.raisedBy,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      supportTransferred: supportTransferred ?? this.supportTransferred,
      supportAgentId: supportAgentId ?? this.supportAgentId,
      riskScore: riskScore ?? this.riskScore,
      resolution: resolution ?? this.resolution,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }
}
