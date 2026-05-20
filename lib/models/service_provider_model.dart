import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum ServiceCategory {
  plumber,
  electrician,
  acTechnician,
  mechanic,
  cleaner,
  tutor,
  beautician,
  carpenter,
  painter,
  driver,
  applianceRepair,
  other,
}

class ServiceProviderModel {
  final String uid;
  final String userId;

  final String name;
  final String? businessName;

  final String phone;
  final String? email;

  /// default:
  /// https://i.pravatar.cc/80
  final String profileImage;

  final String description;

  /// services
  final List<ServiceCategory> categories;

  /// example:
  /// ["AC Repair", "AC Installation"]
  final List<String> services;

  /// matching factors
  final double rating;
  final int totalReviews;

  final double reliabilityScore;
  final double onTimeScore;
  final double cancellationRate;

  /// pricing
  final double basePrice;
  final double hourlyRate;

  final bool emergencyAvailable;

  /// location
  final double latitude;
  final double longitude;

  /// skills
  final List<String> skills;

  /// [
  ///   {
  ///     "day": "Monday",
  ///     "from": "09:00",
  ///     "to": "13:00"
  ///   }
  /// ]
  final List<Map<String, dynamic>> availability;

  /// Checks if the provider is available on the given weekday index (Monday=1, Sunday=7).
  bool isDayEnabled(int dayIndex) {
    if (dayIndex < 1 || dayIndex > 7) return false;
    final dayName = DateFormat(
      'EEEE',
      'en_US',
    ).format(DateTime(2024, 1, dayIndex));
    return availability.any(
      (slot) => slot['day']?.toString().toLowerCase() == dayName.toLowerCase(),
    );
  }

  /// Retrieves a list of hourly [TimeRange] objects for the given weekday index.
  List<TimeRange> getTimeSlotsForDay(int dayIndex) {
    if (dayIndex < 1 || dayIndex > 7) return const [];
    final dayName = DateFormat(
      'EEEE',
      'en_US',
    ).format(DateTime(2024, 1, dayIndex));
    final slots = availability.where(
      (slot) => slot['day']?.toString().toLowerCase() == dayName.toLowerCase(),
    );

    final List<TimeRange> timeSlots = [];
    for (final slot in slots) {
      final from = slot['from'] as String? ?? '00:00';
      final to = slot['to'] as String? ?? '00:00';
      final startParts = from.split(':');
      final endParts = to.split(':');
      if (startParts.length < 2 || endParts.length < 2) continue;

      final startHour = int.tryParse(startParts[0]) ?? 0;
      final startMinute = int.tryParse(startParts[1]) ?? 0;
      final endHour = int.tryParse(endParts[0]) ?? 0;
      final endMinute = int.tryParse(endParts[1]) ?? 0;

      int currentMinutes = startHour * 60 + startMinute;
      final endMinutes = endHour * 60 + endMinute;

      while (currentMinutes + 60 <= endMinutes) {
        final currentHour = currentMinutes ~/ 60;
        final currentMinute = currentMinutes % 60;
        final nextHour = (currentMinutes + 60) ~/ 60;
        final nextMinute = (currentMinutes + 60) % 60;

        timeSlots.add(
          TimeRange(
            start: TimeOfDay(hour: currentHour, minute: currentMinute),
            end: TimeOfDay(hour: nextHour, minute: nextMinute),
          ),
        );
        currentMinutes += 60;
      }
    }
    return timeSlots;
  }

  const ServiceProviderModel({
    this.uid = '',
    this.userId = '',
    this.name = '',
    this.businessName,
    this.phone = '',
    this.email,
    this.profileImage = 'https://i.pravatar.cc/80',
    this.description = '',
    this.categories = const [],
    this.services = const [],
    this.rating = 0,
    this.totalReviews = 0,
    this.reliabilityScore = 0,
    this.onTimeScore = 0,
    this.cancellationRate = 0,
    this.basePrice = 0,
    this.hourlyRate = 0,
    this.emergencyAvailable = false,
    this.latitude = 0,
    this.longitude = 0,
    this.skills = const [],
    this.availability = const [],
  });

  factory ServiceProviderModel.fromJson(
    Map<String, dynamic>? json, {
    String uid = '',
  }) {
    return ServiceProviderModel(
      uid: uid,

      userId: json?['user_id'] ?? '',

      name: json?['name'] ?? '',

      businessName: json?['business_name'],

      phone: json?['phone'] ?? '',

      email: json?['email'],

      profileImage: json?['profile_image'] ?? 'https://i.pravatar.cc/80',

      description: json?['description'] ?? '',

      categories: (json?['categories'] as List<dynamic>? ?? [])
          .map(
            (e) => ServiceCategory.values.firstWhere(
              (x) => x.name == e,
              orElse: () => ServiceCategory.other,
            ),
          )
          .toList(),

      services: List<String>.from(json?['services'] ?? []),

      rating: (json?['rating'] as num?)?.toDouble() ?? 0,

      totalReviews: json?['total_reviews'] ?? 0,

      reliabilityScore: (json?['reliability_score'] as num?)?.toDouble() ?? 0,

      onTimeScore: (json?['on_time_score'] as num?)?.toDouble() ?? 0,

      cancellationRate: (json?['cancellation_rate'] as num?)?.toDouble() ?? 0,

      basePrice: (json?['base_price'] as num?)?.toDouble() ?? 0,

      hourlyRate: (json?['hourly_rate'] as num?)?.toDouble() ?? 0,

      emergencyAvailable: json?['emergency_available'] ?? false,

      latitude: (json?['latitude'] as num?)?.toDouble() ?? 0,

      longitude: (json?['longitude'] as num?)?.toDouble() ?? 0,

      skills: List<String>.from(json?['skills'] ?? []),

      availability: List<Map<String, dynamic>>.from(
        json?['availability'] ?? [],
      ),
    );
  }

  factory ServiceProviderModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ServiceProviderModel.fromJson(doc.data(), uid: doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,

      'name': name,

      'business_name': businessName,

      'phone': phone,

      'email': email,

      'profile_image': profileImage,

      'description': description,

      'categories': categories.map((e) => e.name).toList(),

      'services': services,

      'rating': rating,

      'total_reviews': totalReviews,

      'reliability_score': reliabilityScore,

      'on_time_score': onTimeScore,

      'cancellation_rate': cancellationRate,

      'base_price': basePrice,

      'hourly_rate': hourlyRate,

      'emergency_available': emergencyAvailable,

      'latitude': latitude,

      'longitude': longitude,

      'skills': skills,

      'availability': availability,
    };
  }

  ServiceProviderModel copyWith({
    String? uid,
    String? userId,
    String? name,
    String? businessName,
    String? phone,
    String? email,
    String? profileImage,
    String? description,
    List<ServiceCategory>? categories,
    List<String>? services,
    double? rating,
    int? totalReviews,
    double? reliabilityScore,
    double? onTimeScore,
    double? cancellationRate,
    double? basePrice,
    double? hourlyRate,
    bool? emergencyAvailable,
    double? latitude,
    double? longitude,
    List<String>? skills,
    List<Map<String, dynamic>>? availability,
  }) {
    return ServiceProviderModel(
      uid: uid ?? this.uid,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      businessName: businessName ?? this.businessName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      description: description ?? this.description,
      categories: categories ?? this.categories,
      services: services ?? this.services,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      reliabilityScore: reliabilityScore ?? this.reliabilityScore,
      onTimeScore: onTimeScore ?? this.onTimeScore,
      cancellationRate: cancellationRate ?? this.cancellationRate,
      basePrice: basePrice ?? this.basePrice,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      emergencyAvailable: emergencyAvailable ?? this.emergencyAvailable,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      skills: skills ?? this.skills,
      availability: availability ?? this.availability,
    );
  }
}

/// Represents a time range with start and end times.
@immutable
class TimeRange {
  final TimeOfDay start;
  final TimeOfDay end;

  const TimeRange({required this.start, required this.end});

  /// Returns true if the given [time] falls within this range (inclusive).
  bool contains(TimeOfDay time) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    final timeMinutes = time.hour * 60 + time.minute;
    return timeMinutes >= startMinutes && timeMinutes <= endMinutes;
  }

  @override
  String toString() {
    // Basic formatting fallback
    final startStr =
        '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
    final endStr =
        '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
    return '$startStr - $endStr';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TimeRange && other.start == start && other.end == end;
  }

  @override
  int get hashCode => start.hashCode ^ end.hashCode;
}
