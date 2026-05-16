import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String userId;
  final String providerId;
  final String providerName;
  final String serviceType;
  final String scheduledTime;
  final String status;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.providerName,
    required this.serviceType,
    required this.scheduledTime,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'user_id': userId,
      'provider_id': providerId,
      'provider_name': providerName,
      'service_type': serviceType,
      'scheduled_time': scheduledTime,
      'status': status,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  factory BookingModel.fromFirestore(Map<String, dynamic> data, String id) {
    return BookingModel(
      id: id,
      userId: data['user_id'] as String? ?? '',
      providerId: data['provider_id'] as String? ?? '',
      providerName: data['provider_name'] as String? ?? '',
      serviceType: data['service_type'] as String? ?? '',
      scheduledTime: data['scheduled_time'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
}
