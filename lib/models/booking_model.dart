import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus {
  confirmed,
  completed,
  cancelled,
  disputed,
}

class BookingModel {
  final String bookingId;

  /// relations
  final String userId;
  final String providerId;

  /// service
  final String serviceName;
  final String description;

  /// scheduling
  final DateTime scheduledAt;

  /// location
  final String address;
  final double latitude;
  final double longitude;

  /// pricing
  final double totalPrice;

  /// workflow
  final BookingStatus status;

  /// support/dispute
  final bool hasDispute;
  final bool supportTransferred;

  /// timestamps
  final DateTime createdAt;
  final DateTime? completedAt;

  BookingModel({
    this.bookingId = '',

    this.userId = '',
    this.providerId = '',

    this.serviceName = '',
    this.description = '',

    DateTime? scheduledAt,

    this.address = '',
    this.latitude = 0,
    this.longitude = 0,

    this.totalPrice = 0,

    this.status = BookingStatus.confirmed,

    this.hasDispute = false,
    this.supportTransferred = false,

    DateTime? createdAt,
    this.completedAt,
  }) : scheduledAt = scheduledAt ?? DateTime.now(),
       createdAt = createdAt ?? DateTime.now();

  factory BookingModel.fromJson(
    Map<String, dynamic>? json, {
    String bookingId = '',
  }) {
    return BookingModel(
      bookingId: bookingId,

      userId: json?['user_id'] ?? '',

      providerId: json?['provider_id'] ?? '',

      serviceName: json?['service_name'] ?? '',

      description: json?['description'] ?? '',

      scheduledAt:
          (json?['scheduled_at'] as Timestamp?)?.toDate().toLocal() ??
          DateTime.now(),

      address: json?['address'] ?? '',

      latitude: (json?['latitude'] as num?)?.toDouble() ?? 0,

      longitude: (json?['longitude'] as num?)?.toDouble() ?? 0,

      totalPrice:
          (json?['total_price'] as num?)?.toDouble() ?? 0,

      status: BookingStatus.values.firstWhere(
        (e) => e.name == json?['status'],
        orElse: () => BookingStatus.confirmed,
      ),

      hasDispute: json?['has_dispute'] ?? false,

      supportTransferred:
          json?['support_transferred'] ?? false,

      createdAt:
          (json?['created_at'] as Timestamp?)?.toDate().toLocal() ??
          DateTime.now(),

      completedAt:
          (json?['completed_at'] as Timestamp?)?.toDate().toLocal(),
    );
  }

  factory BookingModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return BookingModel.fromJson(
      doc.data(),
      bookingId: doc.id,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,

      'provider_id': providerId,

      'service_name': serviceName,

      'description': description,

      'scheduled_at': Timestamp.fromDate(scheduledAt),

      'address': address,

      'latitude': latitude,

      'longitude': longitude,

      'total_price': totalPrice,

      'status': status.name,

      'has_dispute': hasDispute,

      'support_transferred': supportTransferred,

      'created_at': Timestamp.fromDate(createdAt),

      'completed_at': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
    };
  }

  BookingModel copyWith({
    String? bookingId,

    String? userId,
    String? providerId,

    String? serviceName,
    String? description,

    DateTime? scheduledAt,

    String? address,
    double? latitude,
    double? longitude,

    double? totalPrice,

    BookingStatus? status,

    bool? hasDispute,
    bool? supportTransferred,

    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return BookingModel(
      bookingId: bookingId ?? this.bookingId,

      userId: userId ?? this.userId,

      providerId: providerId ?? this.providerId,

      serviceName: serviceName ?? this.serviceName,

      description: description ?? this.description,

      scheduledAt: scheduledAt ?? this.scheduledAt,

      address: address ?? this.address,

      latitude: latitude ?? this.latitude,

      longitude: longitude ?? this.longitude,

      totalPrice: totalPrice ?? this.totalPrice,

      status: status ?? this.status,

      hasDispute: hasDispute ?? this.hasDispute,

      supportTransferred:
          supportTransferred ?? this.supportTransferred,

      createdAt: createdAt ?? this.createdAt,

      completedAt: completedAt ?? this.completedAt,
    );
  }
}