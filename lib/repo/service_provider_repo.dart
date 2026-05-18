import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:flutter/foundation.dart';

class ServiceProviderRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String collectionPath = 'service_providers';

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
      'category=$category, minRating=$minRating, location=$location',
    );

    Query query;
    if (category != null && category.isNotEmpty) {
      final serviceId = _getServiceIdFromString(category);
      query = _firestore
          .collection('categorized_providers')
          .doc(serviceId)
          .collection('providers');
    } else {
      query = _firestore.collectionGroup('providers');
    }

    if (minRating != null) {
      query = query.where('rating', isGreaterThanOrEqualTo: minRating);
    }

    if (limit != null) {
      query = query.limit(limit);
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

  /// Fetches a single service provider by ID
  Future<ServiceProviderModel?> getServiceProviderById(String uid) async {
    try {
      debugPrint('Fetching service provider: $uid');
      final snapshot = await _firestore
          .collectionGroup('providers')
          .where(FieldPath.documentId, isEqualTo: uid)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return ServiceProviderModel.fromFirestore(
          snapshot.docs.first as DocumentSnapshot<Map<String, dynamic>>,
        );
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching service provider by ID: $e');
      rethrow;
    }
  }

  /// Real-time stream of a single service provider
  Stream<ServiceProviderModel?> getServiceProviderStream(String uid) {
    return _firestore
        .collectionGroup('providers')
        .where(FieldPath.documentId, isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          return ServiceProviderModel.fromFirestore(
            snapshot.docs.first as DocumentSnapshot<Map<String, dynamic>>,
          );
        });
  }

  /// Real-time stream of service providers with optional category filter
  Stream<List<ServiceProviderModel>> getServiceProvidersStream({String? category}) {
    Query query;
    if (category != null && category.isNotEmpty) {
      final serviceId = _getServiceIdFromString(category);
      query = _firestore
          .collection('categorized_providers')
          .doc(serviceId)
          .collection('providers');
    } else {
      query = _firestore.collectionGroup('providers');
    }

    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => ServiceProviderModel.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            ))
        .toList());
  }

  /// Saves or updates a service provider's information in Firestore
  Future<void> saveServiceProvider(ServiceProviderModel provider) async {
    try {
      debugPrint('Saving service provider to Firestore: ${provider.uid}');
      final category = provider.categories.isNotEmpty 
          ? provider.categories.first.name 
          : ServiceCategory.other.name;
      final serviceId = _getServiceIdFromString(category);

      final providersCol = _firestore
          .collection('categorized_providers')
          .doc(serviceId)
          .collection('providers');

      if (provider.uid.isEmpty) {
        final docRef = providersCol.doc();
        final newProvider = provider.copyWith(uid: docRef.id);
        await docRef.set(newProvider.toJson());
      } else {
        await providersCol.doc(provider.uid).set(provider.toJson(), SetOptions(merge: true));
      }
      debugPrint('Service provider saved successfully.');
    } catch (e) {
      debugPrint('Error saving service provider: $e');
      rethrow;
    }
  }

  /// Helper to calculate the Haversine distance in kilometers between two coordinates
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295; // Pi/180
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  /// Geographically queries service providers, computes travel distance,
  /// filters within radius, and returns them sorted from closest to farthest
  Future<List<Map<String, dynamic>>> getNearbyServiceProviders({
    required double latitude,
    required double longitude,
    double maxDistanceKm = 50.0,
    String? category,
  }) async {
    debugPrint('Calculating nearby service providers from coordinates: ($latitude, $longitude)');
    try {
      final providers = await getServiceProviders(category: category);
      final List<Map<String, dynamic>> results = [];

      for (var provider in providers) {
        final distance = calculateDistance(
          latitude,
          longitude,
          provider.latitude,
          provider.longitude,
        );

        if (distance <= maxDistanceKm) {
          results.add({
            'provider': provider,
            'distance_km': distance,
            'estimated_travel_time_mins': (distance * 2.5).round(), // Assume ~2.5 mins per km in local traffic
          });
        }
      }

      // Sort by proximity
      results.sort((a, b) => (a['distance_km'] as double).compareTo(b['distance_km'] as double));
      return results;
    } catch (e) {
      debugPrint('Error calculating nearby providers: $e');
      rethrow;
    }
  }

  /// Dynamically updates provider's statistical score values following job completions or disputes
  Future<void> updateProviderStats(
    String uid, {
    double? rating,
    int? totalReviews,
    double? reliabilityScore,
    double? onTimeScore,
    double? cancellationRate,
  }) async {
    debugPrint('Updating stats for provider $uid');
    try {
      final Map<String, dynamic> updates = {};
      if (rating != null) updates['rating'] = rating;
      if (totalReviews != null) updates['totalReviews'] = totalReviews;
      if (reliabilityScore != null) updates['reliabilityScore'] = reliabilityScore;
      if (onTimeScore != null) updates['onTimeScore'] = onTimeScore;
      if (cancellationRate != null) updates['cancellationRate'] = cancellationRate;

      if (updates.isNotEmpty) {
        final snapshot = await _firestore
            .collectionGroup('providers')
            .where(FieldPath.documentId, isEqualTo: uid)
            .limit(1)
            .get();

        if (snapshot.docs.isNotEmpty) {
          await snapshot.docs.first.reference.update(updates);
          debugPrint('Provider stats updated successfully: $updates');
        } else {
          debugPrint('Provider $uid not found for stats update.');
        }
      }
    } catch (e) {
      debugPrint('Error updating provider stats: $e');
      rethrow;
    }
  }

  /// Updates provider active calendar availability slots
  Future<void> updateProviderAvailability(
    String uid,
    List<Map<String, dynamic>> availability,
  ) async {
    debugPrint('Updating calendar availability slots for provider $uid');
    try {
      final snapshot = await _firestore
          .collectionGroup('providers')
          .where(FieldPath.documentId, isEqualTo: uid)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.update({
          'availability': availability,
        });
        debugPrint('Provider calendar availability updated successfully.');
      } else {
        debugPrint('Provider $uid not found for availability update.');
      }
    } catch (e) {
      debugPrint('Error updating provider availability: $e');
      rethrow;
    }
  }

  /// Deletes a service provider record from Firestore
  Future<void> deleteServiceProvider(String uid) async {
    debugPrint('Deleting service provider record $uid...');
    try {
      final snapshot = await _firestore
          .collectionGroup('providers')
          .where(FieldPath.documentId, isEqualTo: uid)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.delete();
        debugPrint('Service provider deleted successfully.');
      } else {
        debugPrint('Provider $uid not found for deletion.');
      }
    } catch (e) {
      debugPrint('Error deleting service provider: $e');
      rethrow;
    }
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
        latitude: 31.4500, // Lahore
        longitude: 74.3000,
        skills: ['Inverter AC Expert', 'Duct Cleaning'],
      ),
      // Islamabad AC Technician
      ServiceProviderModel(
        name: 'Tariq Mehmood',
        businessName: 'Capital Coolers',
        phone: '03331112222',
        email: 'tariq@capitalcoolers.com',
        profileImage: 'https://i.pravatar.cc/150?u=tariq_m',
        description: 'Islamabad\'s top rated AC repair and maintenance.',
        categories: [ServiceCategory.acTechnician],
        services: ['AC Servicing', 'AC Installation'],
        rating: 4.8,
        totalReviews: 45,
        reliabilityScore: 0.96,
        basePrice: 2000,
        hourlyRate: 1000,
        emergencyAvailable: true,
        latitude: 33.6844, // Islamabad
        longitude: 73.0479,
        skills: ['Split AC', 'Window AC'],
      ),
      // Hyderabad AC Technician
      ServiceProviderModel(
        name: 'Kamran Sindhi',
        businessName: 'Hyderabad Chillers',
        phone: '03114449999',
        email: 'kamran@hydchillers.com',
        profileImage: 'https://i.pravatar.cc/150?u=kamran_s',
        description: 'Fast and reliable AC services across Hyderabad.',
        categories: [ServiceCategory.acTechnician],
        services: ['AC Servicing', 'Gas Refill'],
        rating: 4.6,
        totalReviews: 32,
        reliabilityScore: 0.92,
        basePrice: 1200,
        hourlyRate: 700,
        emergencyAvailable: false,
        latitude: 25.3960, // Hyderabad
        longitude: 68.3578,
        skills: ['Gas Refill Specialist'],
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
        latitude: 31.5500, // Lahore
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
        latitude: 31.5000, // Lahore
        longitude: 74.3300,
        skills: ['Engine Specialist', 'Diagnostic Expert'],
      ),
    ];

    debugPrint('Seeding ${mockProviders.length} providers into Firestore...');

    final WriteBatch batch = _firestore.batch();

    for (var provider in mockProviders) {
      final docRef = _firestore.collection(collectionPath).doc();
      batch.set(docRef, provider.copyWith(uid: docRef.id).toJson());
    }

    await batch.commit();
    debugPrint('Successfully seeded mock providers.');
  }

  /// Seeding category-wise mock providers into Firestore
  Future<void> seedCategorizedProviders() async {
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
      // Islamabad AC Technician
      ServiceProviderModel(
        name: 'Tariq Mehmood',
        businessName: 'Capital Coolers',
        phone: '03331112222',
        email: 'tariq@capitalcoolers.com',
        profileImage: 'https://i.pravatar.cc/150?u=tariq_m',
        description: 'Islamabad\'s top rated AC repair and maintenance.',
        categories: [ServiceCategory.acTechnician],
        services: ['AC Servicing', 'AC Installation'],
        rating: 4.8,
        totalReviews: 45,
        reliabilityScore: 0.96,
        basePrice: 2000,
        hourlyRate: 1000,
        emergencyAvailable: true,
        latitude: 33.6844,
        longitude: 73.0479,
        skills: ['Split AC', 'Window AC'],
      ),
      // Hyderabad AC Technician
      ServiceProviderModel(
        name: 'Kamran Sindhi',
        businessName: 'Hyderabad Chillers',
        phone: '03114449999',
        email: 'kamran@hydchillers.com',
        profileImage: 'https://i.pravatar.cc/150?u=kamran_s',
        description: 'Fast and reliable AC services across Hyderabad.',
        categories: [ServiceCategory.acTechnician],
        services: ['AC Servicing', 'Gas Refill'],
        rating: 4.6,
        totalReviews: 32,
        reliabilityScore: 0.92,
        basePrice: 1200,
        hourlyRate: 700,
        emergencyAvailable: false,
        latitude: 25.3960,
        longitude: 68.3578,
        skills: ['Gas Refill Specialist'],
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

    debugPrint('Seeding ${mockProviders.length} providers in category-wise sections...');

    final WriteBatch batch = _firestore.batch();
    final Set<String> seededServiceIds = {};

    for (var provider in mockProviders) {
      for (var category in provider.categories) {
        final serviceId = _getServiceId(category);
        final displayName = _getCategoryDisplayName(category);

        // 1. Seed the /services/{serviceId} document if not done in this batch
        if (!seededServiceIds.contains(serviceId)) {
          final serviceDocRef = _firestore.collection('services').doc(serviceId);
          batch.set(serviceDocRef, {'name': displayName});

          // 2. Establish the parent document in /categorized_providers/{serviceId}
          final parentDocRef = _firestore.collection('categorized_providers').doc(serviceId);
          batch.set(parentDocRef, <String, dynamic>{}); // Empty parent document

          seededServiceIds.add(serviceId);
        }

        // 3. Seed /categorized_providers/{serviceId}/providers/{providerId}
        final providerId = _firestore.collection('categorized_providers').doc(serviceId).collection('providers').doc().id;
        final providerDocRef = _firestore
            .collection('categorized_providers')
            .doc(serviceId)
            .collection('providers')
            .doc(providerId);

        final Map<String, dynamic> data = {
          'name': provider.name,
          'businessName': provider.businessName,
          'phone': provider.phone,
          'email': provider.email,
          'profileImage': provider.profileImage,
          'description': provider.description,
          'categories': provider.categories.map((c) => c.name).toList(),
          'services': provider.services,
          'rating': provider.rating,
          'totalReviews': provider.totalReviews,
          'reliabilityScore': provider.reliabilityScore,
          'basePrice': provider.basePrice,
          'hourlyRate': provider.hourlyRate,
          'emergencyAvailable': provider.emergencyAvailable,
          'latitude': provider.latitude,
          'longitude': provider.longitude,
          'skills': provider.skills,
        };

        batch.set(providerDocRef, data);
      }
    }

    await batch.commit();
    debugPrint('Successfully seeded category-wise mock providers.');
  }

  String _getServiceId(ServiceCategory category) {
    final name = category.name;
    final snakeCase = name.replaceAllMapped(
      RegExp(r'(?<=[a-z])[A-Z]'),
      (Match m) => '_${m.group(0)!.toLowerCase()}',
    ).toLowerCase();
    return '${snakeCase}_svc_id';
  }

  String _getServiceIdFromString(String categoryName) {
    final lower = categoryName.toLowerCase();
    String name = categoryName;
    if (lower == 'plumber') { name = 'plumber'; }
    else if (lower == 'electrician') { name = 'electrician'; }
    else if (lower == 'actechnician' || lower == 'ac technician' || lower == 'ac_technician') { name = 'acTechnician'; }
    else if (lower == 'mechanic') { name = 'mechanic'; }
    else if (lower == 'cleaner') { name = 'cleaner'; }
    else if (lower == 'tutor') { name = 'tutor'; }
    else if (lower == 'beautician') { name = 'beautician'; }
    else if (lower == 'carpenter') { name = 'carpenter'; }
    else if (lower == 'painter') { name = 'painter'; }
    else if (lower == 'driver') { name = 'driver'; }
    else if (lower == 'appliancerepair' || lower == 'appliance repair' || lower == 'appliance_repair') { name = 'applianceRepair'; }
    else { name = 'other'; }

    final snakeCase = name.replaceAllMapped(
      RegExp(r'(?<=[a-z])[A-Z]'),
      (Match m) => '_${m.group(0)!.toLowerCase()}',
    ).toLowerCase();
    return '${snakeCase}_svc_id';
  }

  String _getCategoryDisplayName(ServiceCategory category) {
    switch (category) {
      case ServiceCategory.plumber:
        return 'Plumber';
      case ServiceCategory.electrician:
        return 'Electrician';
      case ServiceCategory.acTechnician:
        return 'AC Technician';
      case ServiceCategory.mechanic:
        return 'Mechanic';
      case ServiceCategory.cleaner:
        return 'Cleaner';
      case ServiceCategory.tutor:
        return 'Tutor';
      case ServiceCategory.beautician:
        return 'Beautician';
      case ServiceCategory.carpenter:
        return 'Carpenter';
      case ServiceCategory.painter:
        return 'Painter';
      case ServiceCategory.driver:
        return 'Driver';
      case ServiceCategory.applianceRepair:
        return 'Appliance Repair';
      case ServiceCategory.other:
        return 'Other';
    }
  }
}
