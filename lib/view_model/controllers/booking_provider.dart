import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/view_model/di/locator.dart';
import 'package:bulao_app/view_model/services/booking_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum BookingStatus { initial, loading, success, failure }

class BookingProvider extends ChangeNotifier {
  final _bookingService = getIt.get<BookingService>();

  BookingStatus _status = BookingStatus.initial;
  BookingStatus get status => _status;

  BookingModel? _booking;
  BookingModel? get booking => _booking;

  List<BookingModel> _userBookings = [];
  List<BookingModel> get userBookings => _userBookings;

  String? _error;
  String? get error => _error;

  Future<void> confirmBooking({
    required String providerId,
    required String providerName,
    required String serviceType,
    required String scheduledTime,
  }) async {
    debugPrint('Confirming booking for $providerName ($serviceType) at $scheduledTime');
    try {
      _status = BookingStatus.loading;
      notifyListeners();
      
      final userId = FirebaseAuth.instance.currentUser?.uid ?? 'guest_user';
      
      _booking = await _bookingService.createBooking(
        userId: userId,
        providerId: providerId,
        providerName: providerName,
        serviceType: serviceType,
        scheduledTime: scheduledTime,
      );

      debugPrint('Booking successful. ID: ${_booking?.id}');
      _status = BookingStatus.success;
      notifyListeners();
    } catch (e) {
      debugPrint('Booking failed: $e');
      _error = e.toString();
      _status = BookingStatus.failure;
      notifyListeners();
    }
  }

  Future<void> fetchUserBookings() async {
    try {
      _status = BookingStatus.loading;
      notifyListeners();

      final userId = FirebaseAuth.instance.currentUser?.uid ?? 'guest_user';
      _userBookings = await _bookingService.getUserBookings(userId);

      _status = BookingStatus.success;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching user bookings: $e');
      _error = e.toString();
      _status = BookingStatus.failure;
      notifyListeners();
    }
  }

  void reset() {
    _status = BookingStatus.initial;
    _booking = null;
    _error = null;
    notifyListeners();
  }
}
