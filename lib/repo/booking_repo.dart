import 'package:bulao_app/models/booking_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class BookingRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<BookingModel> createBooking({
    required String userId,
    required String providerId,
    required String serviceName,
    required DateTime scheduledAt,
    String address = '',
    double totalPrice = 0,
    BookingStatus status = BookingStatus.confirmed,
  }) async {
    debugPrint('Creating booking record in Firestore...');
    final docRef = _firestore.collection('bookings').doc();
    
    final booking = BookingModel(
      bookingId: docRef.id,
      userId: userId,
      providerId: providerId,
      serviceName: serviceName,
      scheduledAt: scheduledAt,
      address: address,
      totalPrice: totalPrice,
      status: status,
      createdAt: DateTime.now(),
    );

    await docRef.set(booking.toJson());
    debugPrint('Firestore document created at: ${docRef.path}');

    return booking;
  }

  Future<List<BookingModel>> getUserBookings(String userId) async {
    debugPrint('Fetching bookings for user: $userId');
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching user bookings: $e');
      rethrow;
    }
  }

  Future<List<BookingModel>> getProviderBookings(String providerId) async {
    debugPrint('Fetching bookings for provider: $providerId');
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .where('provider_id', isEqualTo: providerId)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching provider bookings: $e');
      rethrow;
    }
  }
}
