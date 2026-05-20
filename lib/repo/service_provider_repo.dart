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

    Query query = _firestore.collection(collectionPath);

    if (category != null && category.isNotEmpty) {
      query = query.where('categories', arrayContains: category.toLowerCase());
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
      final doc = await _firestore.collection(collectionPath).doc(uid).get();
      if (doc.exists) {
        return ServiceProviderModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching service provider by ID: $e');
      rethrow;
    }
  }

  /// Real-time stream of a single service provider
  Stream<ServiceProviderModel?> getServiceProviderStream(String uid) {
    return _firestore.collection(collectionPath).doc(uid).snapshots().map((
      doc,
    ) {
      if (!doc.exists) return null;
      return ServiceProviderModel.fromFirestore(doc);
    });
  }

  /// Real-time stream of service providers with optional category filter
  Stream<List<ServiceProviderModel>> getServiceProvidersStream({
    String? category,
  }) {
    Query query = _firestore.collection(collectionPath);

    if (category != null && category.isNotEmpty) {
      query = query.where('categories', arrayContains: category.toLowerCase());
    }

    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map(
            (doc) => ServiceProviderModel.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            ),
          )
          .toList(),
    );
  }

  /// Saves or updates a service provider's information in Firestore
  Future<void> saveServiceProvider(ServiceProviderModel provider) async {
    try {
      debugPrint('Saving service provider to Firestore: ${provider.uid}');
      if (provider.uid.isEmpty) {
        final docRef = _firestore.collection(collectionPath).doc();
        final newProvider = provider.copyWith(uid: docRef.id);
        await docRef.set(newProvider.toJson());
      } else {
        await _firestore
            .collection(collectionPath)
            .doc(provider.uid)
            .set(provider.toJson(), SetOptions(merge: true));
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
    final a =
        0.5 -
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
    debugPrint(
      'Calculating nearby service providers from coordinates: ($latitude, $longitude)',
    );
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
            'estimated_travel_time_mins': (distance * 2.5)
                .round(), // Assume ~2.5 mins per km in local traffic
          });
        }
      }

      // Sort by proximity
      results.sort(
        (a, b) =>
            (a['distance_km'] as double).compareTo(b['distance_km'] as double),
      );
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
      if (totalReviews != null) updates['total_reviews'] = totalReviews;
      if (reliabilityScore != null)
        updates['reliability_score'] = reliabilityScore;
      if (onTimeScore != null) updates['on_time_score'] = onTimeScore;
      if (cancellationRate != null)
        updates['cancellation_rate'] = cancellationRate;

      if (updates.isNotEmpty) {
        await _firestore.collection(collectionPath).doc(uid).update(updates);
        debugPrint('Provider stats updated successfully: $updates');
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
      await _firestore.collection(collectionPath).doc(uid).update({
        'availability': availability,
      });
      debugPrint('Provider calendar availability updated successfully.');
    } catch (e) {
      debugPrint('Error updating provider availability: $e');
      rethrow;
    }
  }

  /// Updates provider details like pricing, emergency status, and location
  Future<void> updateProviderDetails(ServiceProviderModel provider) async {
    debugPrint('Updating details for provider ${provider.uid}');
    try {
      await _firestore.collection(collectionPath).doc(provider.uid).update({
        'emergency_available': provider.emergencyAvailable,
        'base_price': provider.basePrice,
        'hourly_rate': provider.hourlyRate,
        'latitude': provider.latitude,
        'longitude': provider.longitude,
      });
      debugPrint('Provider details updated successfully.');
    } catch (e) {
      debugPrint('Error updating provider details: $e');
      rethrow;
    }
  }

  /// Deletes a service provider record from Firestore
  Future<void> deleteServiceProvider(String uid) async {
    debugPrint('Deleting service provider record $uid...');
    try {
      await _firestore.collection(collectionPath).doc(uid).delete();
      debugPrint('Service provider deleted successfully.');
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
        onTimeScore: 0.93,
        cancellationRate: 0.03,
        basePrice: 500,
        hourlyRate: 300,
        emergencyAvailable: true,
        latitude: 31.4800,
        longitude: 74.3200,
        skills: ['Pipe Fitting', 'Gas Repairs'],
        availability: [
          {'day': 'Monday', 'from': '09:00', 'to': '17:00'},
          {'day': 'Tuesday', 'from': '09:00', 'to': '17:00'},
          {'day': 'Wednesday', 'from': '09:00', 'to': '17:00'},
          {'day': 'Thursday', 'from': '09:00', 'to': '17:00'},
          {'day': 'Friday', 'from': '09:00', 'to': '13:00'},
          {'day': 'Saturday', 'from': '10:00', 'to': '15:00'},
        ],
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
        onTimeScore: 0.97,
        cancellationRate: 0.01,
        basePrice: 800,
        hourlyRate: 500,
        emergencyAvailable: true,
        latitude: 31.5200,
        longitude: 74.3500,
        skills: ['Solar Installation', 'Safety Audit'],
        availability: [
          {'day': 'Monday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Tuesday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Wednesday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Thursday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Friday', 'from': '08:00', 'to': '12:00'},
          {'day': 'Saturday', 'from': '09:00', 'to': '16:00'},
          {'day': 'Sunday', 'from': '10:00', 'to': '14:00'},
        ],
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
        onTimeScore: 0.88,
        cancellationRate: 0.06,
        basePrice: 1500,
        hourlyRate: 800,
        emergencyAvailable: false,
        latitude: 31.4500, // Lahore
        longitude: 74.3000,
        skills: ['Inverter AC Expert', 'Duct Cleaning'],
        availability: [
          {'day': 'Monday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Tuesday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Wednesday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Thursday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Saturday', 'from': '09:00', 'to': '17:00'},
        ],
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
        onTimeScore: 0.95,
        cancellationRate: 0.02,
        basePrice: 2000,
        hourlyRate: 1000,
        emergencyAvailable: true,
        latitude: 33.6844, // Islamabad
        longitude: 73.0479,
        skills: ['Split AC', 'Window AC'],
        availability: [
          {'day': 'Monday', 'from': '08:00', 'to': '17:00'},
          {'day': 'Tuesday', 'from': '08:00', 'to': '17:00'},
          {'day': 'Wednesday', 'from': '08:00', 'to': '17:00'},
          {'day': 'Thursday', 'from': '08:00', 'to': '17:00'},
          {'day': 'Friday', 'from': '08:00', 'to': '13:00'},
          {'day': 'Saturday', 'from': '10:00', 'to': '16:00'},
        ],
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
        onTimeScore: 0.90,
        cancellationRate: 0.04,
        basePrice: 1200,
        hourlyRate: 700,
        emergencyAvailable: false,
        latitude: 25.3960, // Hyderabad
        longitude: 68.3578,
        skills: ['Gas Refill Specialist'],
        availability: [
          {'day': 'Monday', 'from': '09:00', 'to': '17:00'},
          {'day': 'Tuesday', 'from': '09:00', 'to': '17:00'},
          {'day': 'Wednesday', 'from': '09:00', 'to': '17:00'},
          {'day': 'Thursday', 'from': '09:00', 'to': '17:00'},
          {'day': 'Saturday', 'from': '10:00', 'to': '15:00'},
        ],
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
        onTimeScore: 0.95,
        cancellationRate: 0.02,
        basePrice: 2000,
        hourlyRate: 1000,
        emergencyAvailable: false,
        latitude: 31.5500, // Lahore
        longitude: 74.4000,
        skills: ['Organic Products', 'Fast Service'],
        availability: [
          {'day': 'Monday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Tuesday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Wednesday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Thursday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Friday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Saturday', 'from': '10:00', 'to': '16:00'},
        ],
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
        onTimeScore: 0.91,
        cancellationRate: 0.04,
        basePrice: 1000,
        hourlyRate: 600,
        emergencyAvailable: true,
        latitude: 31.5000, // Lahore
        longitude: 74.3300,
        skills: ['Engine Specialist', 'Diagnostic Expert'],
        availability: [
          {'day': 'Monday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Tuesday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Wednesday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Thursday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Friday', 'from': '08:00', 'to': '13:00'},
          {'day': 'Saturday', 'from': '09:00', 'to': '17:00'},
        ],
      ),
      // Tutors
      ServiceProviderModel(
        name: 'Zainab Abbasi',
        businessName: 'Abbasi Home Tuition',
        phone: '03337778899',
        email: 'zainab@abbasi.com',
        profileImage: 'https://i.pravatar.cc/150?u=zainab_a',
        description: 'Professional O/A Level Math and Physics home tutor.',
        categories: [ServiceCategory.tutor],
        services: ['Math Home Tuition', 'Science Tuition', 'Exam Prep'],
        rating: 4.8,
        totalReviews: 54,
        reliabilityScore: 0.96,
        onTimeScore: 0.94,
        cancellationRate: 0.02,
        basePrice: 3000,
        hourlyRate: 1200,
        emergencyAvailable: false,
        latitude: 24.8607, // Karachi
        longitude: 67.0011,
        skills: ['O-Level Specialist', 'Algebra Expert'],
        availability: [
          {'day': 'Monday', 'from': '14:00', 'to': '19:00'},
          {'day': 'Tuesday', 'from': '14:00', 'to': '19:00'},
          {'day': 'Wednesday', 'from': '14:00', 'to': '19:00'},
          {'day': 'Thursday', 'from': '14:00', 'to': '19:00'},
          {'day': 'Saturday', 'from': '09:00', 'to': '14:00'},
        ],
      ),
      // Beauticians
      ServiceProviderModel(
        name: 'Sana Qureshi',
        businessName: 'Glam Studio by Sana',
        phone: '03124445588',
        email: 'sana@glamstudio.com',
        profileImage: 'https://i.pravatar.cc/150?u=sana_q',
        description:
            'Professional salon beautician offering bridal and party makeovers.',
        categories: [ServiceCategory.beautician],
        services: ['Bridal Makeup', 'Party Makeup', 'Facial & Skincare'],
        rating: 4.9,
        totalReviews: 76,
        reliabilityScore: 0.98,
        onTimeScore: 0.95,
        cancellationRate: 0.01,
        basePrice: 2500,
        hourlyRate: 1000,
        emergencyAvailable: false,
        latitude: 24.8830, // Karachi
        longitude: 67.0580,
        skills: ['HD Makeup', 'Organic Skincare'],
        availability: [
          {'day': 'Friday', 'from': '10:00', 'to': '20:00'},
          {'day': 'Saturday', 'from': '10:00', 'to': '20:00'},
          {'day': 'Sunday', 'from': '10:00', 'to': '20:00'},
        ],
      ),
      // Carpenters
      ServiceProviderModel(
        name: 'Kashif Lodhi',
        businessName: 'Lodhi Wood Arts',
        phone: '03451112233',
        email: 'kashif@lodhiwood.com',
        profileImage: 'https://i.pravatar.cc/150?u=kashif_l',
        description:
            'Master carpenter specializing in custom furniture and cabinet repairs.',
        categories: [ServiceCategory.carpenter],
        services: ['Furniture Repair', 'Door Installation', 'Wooden Polish'],
        rating: 4.6,
        totalReviews: 38,
        reliabilityScore: 0.92,
        onTimeScore: 0.90,
        cancellationRate: 0.04,
        basePrice: 700,
        hourlyRate: 400,
        emergencyAvailable: true,
        latitude: 33.5651, // Rawalpindi
        longitude: 73.0169,
        skills: ['Modular Kitchens', 'Deco Polish'],
        availability: [
          {'day': 'Monday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Tuesday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Wednesday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Thursday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Friday', 'from': '09:00', 'to': '13:00'},
          {'day': 'Saturday', 'from': '09:00', 'to': '18:00'},
        ],
      ),
      // Painters
      ServiceProviderModel(
        name: 'Yasir Shah',
        businessName: 'Vibrant Painters',
        phone: '03215554433',
        email: 'yasir@vibrantpainters.com',
        profileImage: 'https://i.pravatar.cc/150?u=yasir_s',
        description:
            'Professional wall painting, texture painting, and damp-proofing.',
        categories: [ServiceCategory.painter],
        services: ['Interior Wall Painting', 'Exterior Painting', 'Wall Putty'],
        rating: 4.7,
        totalReviews: 29,
        reliabilityScore: 0.94,
        onTimeScore: 0.92,
        cancellationRate: 0.03,
        basePrice: 1000,
        hourlyRate: 500,
        emergencyAvailable: false,
        latitude: 34.0151, // Peshawar
        longitude: 71.5805,
        skills: ['Texture Painting', 'Damp Proofing'],
        availability: [
          {'day': 'Monday', 'from': '08:00', 'to': '17:00'},
          {'day': 'Tuesday', 'from': '08:00', 'to': '17:00'},
          {'day': 'Wednesday', 'from': '08:00', 'to': '17:00'},
          {'day': 'Thursday', 'from': '08:00', 'to': '17:00'},
          {'day': 'Friday', 'from': '08:00', 'to': '12:00'},
          {'day': 'Saturday', 'from': '09:00', 'to': '17:00'},
        ],
      ),
      // Drivers
      ServiceProviderModel(
        name: 'Muhammad Haris',
        businessName: 'Safe Chauffeurs',
        phone: '03029998877',
        email: 'haris@safechauffeurs.com',
        profileImage: 'https://i.pravatar.cc/150?u=haris_m',
        description:
            'Safe, punctual, and polite professional driver for auto and manual cars.',
        categories: [ServiceCategory.driver],
        services: [
          'Chauffeur Service',
          'City-to-City Driving',
          'Airport Transfer',
        ],
        rating: 4.9,
        totalReviews: 112,
        reliabilityScore: 0.99,
        onTimeScore: 0.98,
        cancellationRate: 0.01,
        basePrice: 1200,
        hourlyRate: 500,
        emergencyAvailable: true,
        latitude: 31.4700, // Lahore
        longitude: 74.3800,
        skills: ['Defensive Driving', 'Manual & Auto transmission'],
        availability: [
          {'day': 'Monday', 'from': '00:00', 'to': '23:59'},
          {'day': 'Tuesday', 'from': '00:00', 'to': '23:59'},
          {'day': 'Wednesday', 'from': '00:00', 'to': '23:59'},
          {'day': 'Thursday', 'from': '00:00', 'to': '23:59'},
          {'day': 'Friday', 'from': '00:00', 'to': '23:59'},
          {'day': 'Saturday', 'from': '00:00', 'to': '23:59'},
          {'day': 'Sunday', 'from': '00:00', 'to': '23:59'},
        ],
      ),
      // Appliance Repair
      ServiceProviderModel(
        name: 'Zahid Malik',
        businessName: 'Malik Appliance Care',
        phone: '03158887766',
        email: 'zahid@malikappliance.com',
        profileImage: 'https://i.pravatar.cc/150?u=zahid_m',
        description:
            'Reliable repair for automatic washing machines, refrigerators, and ovens.',
        categories: [ServiceCategory.applianceRepair],
        services: [
          'Washing Machine Repair',
          'Refrigerator Gas Refill',
          'Microwave Repair',
        ],
        rating: 4.5,
        totalReviews: 41,
        reliabilityScore: 0.91,
        onTimeScore: 0.89,
        cancellationRate: 0.05,
        basePrice: 600,
        hourlyRate: 400,
        emergencyAvailable: true,
        latitude: 30.1575, // Multan
        longitude: 71.5249,
        skills: ['Microcontroller Repair', 'Cooling System Repair'],
        availability: [
          {'day': 'Monday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Tuesday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Wednesday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Thursday', 'from': '09:00', 'to': '18:00'},
          {'day': 'Friday', 'from': '09:00', 'to': '13:00'},
          {'day': 'Saturday', 'from': '10:00', 'to': '16:00'},
        ],
      ),
      // Others / Handyman
      ServiceProviderModel(
        name: 'Bilal Mughal',
        businessName: 'Mughal Home Helpers',
        phone: '03417774433',
        email: 'bilal@mughalhelpers.com',
        profileImage: 'https://i.pravatar.cc/150?u=bilal_m',
        description:
            'Gardening, CCTV camera setup, solar cleaning, and versatile handyman tasks.',
        categories: [ServiceCategory.other],
        services: [
          'CCTV Camera Installation',
          'Gardening & Landscaping',
          'Handyman Support',
        ],
        rating: 4.7,
        totalReviews: 33,
        reliabilityScore: 0.94,
        onTimeScore: 0.92,
        cancellationRate: 0.03,
        basePrice: 500,
        hourlyRate: 300,
        emergencyAvailable: true,
        latitude: 31.4504, // Faisalabad
        longitude: 73.1350,
        skills: ['Network Cabling', 'Landscape Design'],
        availability: [
          {'day': 'Monday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Tuesday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Wednesday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Thursday', 'from': '08:00', 'to': '18:00'},
          {'day': 'Friday', 'from': '08:00', 'to': '13:00'},
          {'day': 'Saturday', 'from': '09:00', 'to': '17:00'},
        ],
      ),
      // Tutors (Islamabad)
      ServiceProviderModel(
        name: 'Zain Malik',
        businessName: 'Apex Tutors Network',
        phone: '03348889922',
        email: 'zain@apextutors.com',
        profileImage: 'https://i.pravatar.cc/150?u=zain_m',
        description:
            'Professional teacher providing концептуальные and customized lessons for high school concepts.',
        categories: [ServiceCategory.tutor],
        services: [
          'Science Tuition',
          'English Language Classes',
          'Entry Test Prep',
        ],
        rating: 4.8,
        totalReviews: 62,
        reliabilityScore: 0.97,
        onTimeScore: 0.96,
        cancellationRate: 0.02,
        basePrice: 3500,
        hourlyRate: 1500,
        emergencyAvailable: false,
        latitude: 33.7294, // Islamabad
        longitude: 73.0931,
        skills: ['Physics Specialist', 'SAT Prep'],
        availability: [
          {'day': 'Monday', 'from': '15:00', 'to': '20:00'},
          {'day': 'Tuesday', 'from': '15:00', 'to': '20:00'},
          {'day': 'Wednesday', 'from': '15:00', 'to': '20:00'},
          {'day': 'Thursday', 'from': '15:00', 'to': '20:00'},
          {'day': 'Saturday', 'from': '10:00', 'to': '16:00'},
        ],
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
}
