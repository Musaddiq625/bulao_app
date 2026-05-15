import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bulao_app/src/utils/logger_util.dart';

class MockDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> populateMockProviders() async {
    final providers = [
      {
        "name": "Ali Plumbing Services",
        "category": "Plumber",
        "rating": 4.8,
        "verified": true,
        "distance_km": 2.1,
        "available_slots": ["09:00", "11:00", "14:00"],
        "completed_jobs": 192,
        "location": "DHA Phase 2",
      },
      {
        "name": "Quick Fix Electricians",
        "category": "Electrician",
        "rating": 4.5,
        "verified": true,
        "distance_km": 1.5,
        "available_slots": ["10:00", "12:00", "16:00"],
        "completed_jobs": 85,
        "location": "DHA Phase 2",
      },
      {
        "name": "Asad Electric & Co",
        "category": "Electrician",
        "rating": 4.9,
        "verified": true,
        "distance_km": 3.0,
        "available_slots": ["18:00", "20:00"],
        "completed_jobs": 340,
        "location": "Clifton",
      },
      {
        "name": "Sana Beautician",
        "category": "Beautician",
        "rating": 4.7,
        "verified": false,
        "distance_km": 0.8,
        "available_slots": ["10:00", "13:00", "15:00"],
        "completed_jobs": 50,
        "location": "DHA Phase 1",
      },
      {
        "name": "Karachi Pipe Experts",
        "category": "Plumber",
        "rating": 4.2,
        "verified": true,
        "distance_km": 5.2,
        "available_slots": ["08:00", "10:00", "18:00"],
        "completed_jobs": 112,
        "location": "Gulshan-e-Iqbal",
      }
    ];

    try {
      final batch = _firestore.batch();
      for (final provider in providers) {
        final docRef = _firestore.collection('providers').doc();
        batch.set(docRef, provider);
      }
      await batch.commit();
      LoggerUtil.logs('Successfully populated mock providers.');
    } catch (e) {
      LoggerUtil.logs('Error populating mock providers: $e');
    }
  }
}
