class ServiceProviderModel {
  final String id;
  final String name;
  final String category;
  final double rating;
  final bool verified;
  final double distanceKm;
  final List<String> availableSlots;
  final int completedJobs;
  final String location;

  ServiceProviderModel({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.verified,
    required this.distanceKm,
    required this.availableSlots,
    required this.completedJobs,
    required this.location,
  });

  factory ServiceProviderModel.fromFirestore(Map<String, dynamic> json, String id) {
    return ServiceProviderModel(
      id: id,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      verified: json['verified'] as bool? ?? false,
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0.0,
      availableSlots: (json['available_slots'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      completedJobs: json['completed_jobs'] as int? ?? 0,
      location: json['location'] as String? ?? '',
    );
  }
}
