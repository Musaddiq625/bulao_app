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
    debugPrint('Querying Firestore for service providers with filters: '
        'category=$category, minRating=$minRating, isVerified=$isVerified, location=$location');

    Query query = _firestore.collection('providers');

    if (category != null && category.isNotEmpty) {
      query = query.where('categories', arrayContains: category.toLowerCase());
    }

    if (minRating != null) {
      query = query.where('rating', isGreaterThanOrEqualTo: minRating);
    }

    final snapshot = await query.get();

    debugPrint('Firestore returned ${snapshot.docs.length} documents.');
    return snapshot.docs
        .map((doc) => ServiceProviderModel.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>))
        .toList();
  }

  @Deprecated('Use getServiceProviders instead')
  Future<List<ServiceProviderModel>> getProvidersByCategory(String category) async {
    return getServiceProviders(category: category);
  }
}
