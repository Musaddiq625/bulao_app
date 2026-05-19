import 'package:bulao_app/models/booking_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class BookingRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Creates a new booking record in Firestore and returns the created model.
  /// Maintained signature for backwards compatibility with controllers.
  Future<BookingModel> createBooking({
    required String userId,
    required String providerId,
    required String serviceName,
    required DateTime scheduledAt,
    String description = '',
    String address = '',
    double latitude = 0.0,
    double longitude = 0.0,
    double totalPrice = 0,
    BookingStatus status = BookingStatus.confirmed,
  }) async {
    debugPrint('Creating booking record in Firestore...');
    try {
      final docRef = _firestore.collection('bookings').doc();

      final booking = BookingModel(
        bookingId: docRef.id,
        userId: userId,
        providerId: providerId,
        serviceName: serviceName,
        description: description,
        scheduledAt: scheduledAt,
        address: address,
        latitude: latitude,
        longitude: longitude,
        totalPrice: totalPrice,
        status: status,
        createdAt: DateTime.now(),
      );

      await docRef.set(booking.toJson());
      debugPrint('Firestore document created at: ${docRef.path}');

      // Log user booking activity performance silently
      await _logUserPerformance(
        userId,
        docRef.id,
        'booking_created',
        details: {
          'service_name': serviceName,
          'provider_id': providerId,
          'scheduled_at': scheduledAt.toIso8601String(),
        },
      );

      return booking;
    } catch (e) {
      debugPrint('Error creating booking: $e');
      rethrow;
    }
  }

  /// Fetches a single booking by its ID.
  Future<BookingModel?> getBookingById(String bookingId) async {
    debugPrint('Fetching booking by ID: $bookingId');
    try {
      final doc = await _firestore.collection('bookings').doc(bookingId).get();
      if (!doc.exists) return null;
      return BookingModel.fromFirestore(doc);
    } catch (e) {
      debugPrint('Error fetching booking by ID: $e');
      rethrow;
    }
  }

  /// Real-time stream of a single booking.
  Stream<BookingModel?> getBookingStream(String bookingId) {
    return _firestore.collection('bookings').doc(bookingId).snapshots().map((
      doc,
    ) {
      if (!doc.exists) return null;
      return BookingModel.fromFirestore(doc);
    });
  }

  /// Fetches all bookings for a user, sorted by creation date descending.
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

  /// Real-time stream of all bookings for a user.
  Stream<List<BookingModel>> getUserBookingsStream(String userId) {
    return _firestore
        .collection('bookings')
        .where('user_id', isEqualTo: userId)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BookingModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Fetches bookings for a user filtered by status.
  Future<List<BookingModel>> getUserBookingsByStatus(
    String userId,
    BookingStatus status,
  ) async {
    debugPrint(
      'Fetching bookings for user $userId with status: ${status.name}',
    );
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .where('user_id', isEqualTo: userId)
          .where('status', isEqualTo: status.name)
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching user bookings by status: $e');
      rethrow;
    }
  }

  /// Fetches all bookings for a provider, sorted by creation date descending.
  Future<List<BookingModel>> getProviderBookings(String providerId) async {
    debugPrint('Fetching bookings for provider: $providerId');
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .where('provider_id', isEqualTo: providerId)
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching provider bookings: $e');
      rethrow;
    }
  }

  /// Real-time stream of all bookings for a provider.
  Stream<List<BookingModel>> getProviderBookingsStream(String providerId) {
    return _firestore
        .collection('bookings')
        .where('provider_id', isEqualTo: providerId)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BookingModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Fetches bookings for a provider filtered by status.
  Future<List<BookingModel>> getProviderBookingsByStatus(
    String providerId,
    BookingStatus status,
  ) async {
    debugPrint(
      'Fetching bookings for provider $providerId with status: ${status.name}',
    );
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .where('provider_id', isEqualTo: providerId)
          .where('status', isEqualTo: status.name)
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching provider bookings by status: $e');
      rethrow;
    }
  }

  /// Updates status of a specific booking and stamps completed_at if completed.
  Future<void> updateBookingStatus(
    String bookingId,
    BookingStatus status,
  ) async {
    debugPrint('Updating booking $bookingId status to: ${status.name}');
    try {
      final booking = await getBookingById(bookingId);
      final updates = <String, dynamic>{'status': status.name};

      if (status == BookingStatus.completed) {
        updates['completed_at'] = Timestamp.fromDate(DateTime.now());
      }

      await _firestore.collection('bookings').doc(bookingId).update(updates);
      debugPrint('Booking status updated successfully.');

      if (booking != null) {
        String action = 'booking_updated';
        if (status == BookingStatus.cancelled) {
          action = 'booking_cancelled';
        } else if (status == BookingStatus.completed) {
          action = 'booking_completed';
        }
        await _logUserPerformance(
          booking.userId,
          bookingId,
          action,
          details: {
            'previous_status': booking.status.name,
            'new_status': status.name,
          },
        );
      }
    } catch (e) {
      debugPrint('Error updating booking status: $e');
      rethrow;
    }
  }

  /// Opens or updates a dispute for a booking.
  Future<void> updateBookingDispute(
    String bookingId, {
    required bool hasDispute,
    bool? supportTransferred,
  }) async {
    debugPrint(
      'Updating dispute for booking $bookingId, hasDispute: $hasDispute',
    );
    try {
      final updates = <String, dynamic>{
        'has_dispute': hasDispute,
        'status': hasDispute
            ? BookingStatus.disputed.name
            : BookingStatus.confirmed.name,
      };

      if (supportTransferred != null) {
        updates['support_transferred'] = supportTransferred;
      }

      await _firestore.collection('bookings').doc(bookingId).update(updates);
      debugPrint('Booking dispute state updated successfully.');
    } catch (e) {
      debugPrint('Error updating booking dispute: $e');
      rethrow;
    }
  }

  /// Modifies details (like time, price, description, etc) of a booking flexibly.
  Future<void> updateBookingDetails(
    String bookingId,
    Map<String, dynamic> updates,
  ) async {
    debugPrint('Updating details for booking $bookingId...');
    try {
      final booking = await getBookingById(bookingId);
      // Map Dart DateTime to Firestore Timestamp
      final processedUpdates = updates.map((key, value) {
        if (value is DateTime) {
          return MapEntry(key, Timestamp.fromDate(value));
        }
        return MapEntry(key, value);
      });

      await _firestore
          .collection('bookings')
          .doc(bookingId)
          .update(processedUpdates);
      debugPrint('Booking details updated successfully.');

      if (booking != null) {
        await _logUserPerformance(
          booking.userId,
          bookingId,
          'booking_updated',
          details: updates,
        );
      }
    } catch (e) {
      debugPrint('Error updating booking details: $e');
      rethrow;
    }
  }

  /// Deletes a booking record from database.
  Future<void> deleteBooking(String bookingId) async {
    debugPrint('Deleting booking record $bookingId...');
    try {
      await _firestore.collection('bookings').doc(bookingId).delete();
      debugPrint('Booking deleted successfully.');
    } catch (e) {
      debugPrint('Error deleting booking: $e');
      rethrow;
    }
  }

  /// Logs performance activity of the user silently to Firestore.
  Future<void> _logUserPerformance(
    String userId,
    String bookingId,
    String action, {
    Map<String, dynamic>? details,
  }) async {
    try {
      await _firestore.collection('user_performance_history').add({
        'user_id': userId,
        'booking_id': bookingId,
        'action': action,
        'timestamp': FieldValue.serverTimestamp(),
        'details': details ?? {},
      });
      debugPrint('Logged performance event: $action for user $userId');
    } catch (e) {
      debugPrint('Error logging user performance: $e');
    }
  }

  /// Checks if the user has any cancelled booking, and at least one other active or completed booking.
  Future<bool> hasUserCancelledAndSwitched(String userId) async {
    try {
      final bookings = await getUserBookings(userId);
      final hasCancellation = bookings.any(
        (b) => b.status == BookingStatus.cancelled,
      );
      final hasOtherActiveOrCompleted = bookings.any(
        (b) =>
            b.status == BookingStatus.confirmed ||
            b.status == BookingStatus.completed,
      );
      return hasCancellation && hasOtherActiveOrCompleted;
    } catch (e) {
      debugPrint('Error checking user cancellation/switching history: $e');
      return false;
    }
  }

  /// Records the user's feedback when they switch a provider.
  Future<void> recordSwitchFeedback({
    required String userId,
    required String reason,
    String? explanation,
  }) async {
    try {
      await _firestore.collection('switch_feedbacks').add({
        'user_id': userId,
        'reason': reason,
        'explanation': explanation ?? '',
        'timestamp': FieldValue.serverTimestamp(),
      });
      debugPrint('Logged switch feedback for user $userId: reason=$reason');
    } catch (e) {
      debugPrint('Error recording switch feedback: $e');
      rethrow;
    }
  }
}
