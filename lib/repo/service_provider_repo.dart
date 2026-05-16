import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:flutter/foundation.dart';

class ServiceProviderRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Comprehensive function to fetch service providers with optional filters
  Future<List<ServiceProviderModel>> getServiceProviders({
    String? category,
    double? minRating,
    bool? isVerified,
    String? location,
    int? limit,
  }) async {
    debugPrint(
      'Querying Firestore for service providers with filters: '
      'category=$category, minRating=$minRating, isVerified=$isVerified, location=$location',
    );

    Query query = _firestore.collection('service_providers');

    if (category != null && category.isNotEmpty) {
      query = query.where('categories', arrayContains: category.toLowerCase());
    }

    if (minRating != null) {
      query = query.where('rating', isGreaterThanOrEqualTo: minRating);
    }

    final snapshot = await query.get();

    debugPrint('Firestore returned ${snapshot.docs.length} documents.');
    return snapshot.docs
        .map(
          (doc) => ServiceProviderModel.fromFirestore(
            doc as DocumentSnapshot<Map<String, dynamic>>,
          ),
        )
        .toList();
  }

  @Deprecated('Use getServiceProviders instead')
  Future<List<ServiceProviderModel>> getProvidersByCategory(
    String category,
  ) async {
    return getServiceProviders(category: category);
  }

  /// Seed mock data into Firestore
  Future<void> seedProviders() async {
    final List<ServiceProviderModel> mockProviders = [
      // Plumbers
      ServiceProviderModel(
        name: 'Ahmed Khan',
        businessName: 'Khan Plumbing Works',
        phone: '03001234567',
        email: 'ahmed@khanplumbing.com',
        profileImage: 'https://i.pravatar.cc/150?u=ahmed_k',
        description: 'Expert in leak repairs and bathroom installations.',
        categories: [ServiceCategory.plumber],
        services: ['Leak Repair', 'Pipe Installation', 'Drain Unblocking'],
        rating: 4.7,
        totalReviews: 45,
        reliabilityScore: 0.95,
        basePrice: 500,
        hourlyRate: 300,
        emergencyAvailable: true,
        latitude: 31.4800,
        longitude: 74.3200,
        skills: ['Pipe Fitting', 'Gas Repairs'],
      ),
      // Electricians
      ServiceProviderModel(
        name: 'Saad Ali',
        businessName: 'Ali Electric Solutions',
        phone: '03112223344',
        email: 'saad@alielectric.com',
        profileImage: 'https://i.pravatar.cc/150?u=saad_a',
        description: 'Professional electrician for home and office wiring.',
        categories: [ServiceCategory.electrician],
        services: ['Wiring', 'Fan Repair', 'UPS Installation'],
        rating: 4.9,
        totalReviews: 89,
        reliabilityScore: 0.98,
        basePrice: 800,
        hourlyRate: 500,
        emergencyAvailable: true,
        latitude: 31.5200,
        longitude: 74.3500,
        skills: ['Solar Installation', 'Safety Audit'],
      ),
      // AC Technicians
      ServiceProviderModel(
        name: 'Imran Sheikh',
        businessName: 'Ice Cold AC Services',
        phone: '03224445566',
        email: 'imran@icecold.com',
        profileImage: 'https://i.pravatar.cc/150?u=imran_s',
        description: 'Stay cool with our expert AC servicing and gas refills.',
        categories: [ServiceCategory.acTechnician],
        services: ['AC Servicing', 'Gas Refill', 'AC Installation'],
        rating: 4.5,
        totalReviews: 120,
        reliabilityScore: 0.90,
        basePrice: 1500,
        hourlyRate: 800,
        emergencyAvailable: false,
        latitude: 31.4500,
        longitude: 74.3000,
        skills: ['Inverter AC Expert', 'Duct Cleaning'],
      ),
      // Cleaners
      ServiceProviderModel(
        name: 'Fatima Zahra',
        businessName: 'Sparkle Cleaners',
        phone: '03335556677',
        email: 'fatima@sparkle.com',
        profileImage: 'https://i.pravatar.cc/150?u=fatima_z',
        description: 'Eco-friendly deep cleaning services for your home.',
        categories: [ServiceCategory.cleaner],
        services: ['Deep Cleaning', 'Sofa Cleaning', 'Carpet Wash'],
        rating: 4.8,
        totalReviews: 210,
        reliabilityScore: 0.96,
        basePrice: 2000,
        hourlyRate: 1000,
        emergencyAvailable: false,
        latitude: 31.5500,
        longitude: 74.4000,
        skills: ['Organic Products', 'Fast Service'],
      ),
      // Mechanics
      ServiceProviderModel(
        name: 'Bilal Butt',
        businessName: 'Auto Care Mechanics',
        phone: '03447778899',
        email: 'bilal@autocare.com',
        profileImage: 'https://i.pravatar.cc/150?u=bilal_b',
        description: 'On-site car repair and maintenance services.',
        categories: [ServiceCategory.mechanic],
        services: ['Car Tuning', 'Oil Change', 'Brake Repair'],
        rating: 4.6,
        totalReviews: 67,
        reliabilityScore: 0.92,
        basePrice: 1000,
        hourlyRate: 600,
        emergencyAvailable: true,
        latitude: 31.5000,
        longitude: 74.3300,
        skills: ['Engine Specialist', 'Diagnostic Expert'],
      ),
    ];

    debugPrint('Seeding ${mockProviders.length} providers into Firestore...');

    final WriteBatch batch = _firestore.batch();

    for (var provider in mockProviders) {
      final docRef = _firestore.collection('service_providers').doc();
      batch.set(docRef, provider.toJson());
    }

    await batch.commit();
    debugPrint('Successfully seeded mock providers.');
  }
}
