import 'package:bulao_app/models/booking_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<BookingModel> createBooking({
    required String providerId,
    required String providerName,
    required String serviceType,
    required String scheduledTime,
  }) async {
    debugPrint('Creating booking record in Firestore...');
    final docRef = _firestore.collection('bookings').doc();
    
    final booking = BookingModel(
      id: docRef.id,
      providerId: providerId,
      providerName: providerName,
      serviceType: serviceType,
      scheduledTime: scheduledTime,
      status: 'confirmed',
      createdAt: DateTime.now(),
    );

    await docRef.set(booking.toFirestore());
    debugPrint('Firestore document created at: ${docRef.path}');

    return booking;
  }
}
