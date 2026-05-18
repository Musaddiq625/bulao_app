import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/repo/booking_repo.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/foundation.dart';

enum BookingUIStatus { initial, loading, success, failure }

class BookingController extends ChangeNotifier {
  final _bookingRepo = BookingRepo();

  BookingUIStatus _status = BookingUIStatus.initial;
  BookingUIStatus get status => _status;

  BookingModel? _booking;
  BookingModel? get booking => _booking;

  List<BookingModel> _userBookings = [];
  List<BookingModel> get userBookings => _userBookings;

  String? _error;
  String? get error => _error;

  Future<void> confirmBooking({
    required String providerId,
    required String serviceName,
    required DateTime scheduledAt,
    String address = '',
    double totalPrice = 0,
  }) async {
    debugPrint(
      'Confirming booking for $serviceName at $scheduledAt',
    );
    try {
      _status = BookingUIStatus.loading;
      notifyListeners();

      final userId = SessionController().userModel.uid.isNotEmpty
          ? SessionController().userModel.uid
          : SessionController.customerUid;

      _booking = await _bookingRepo.createBooking(
        userId: userId,
        providerId: providerId,
        serviceName: serviceName,
        scheduledAt: scheduledAt,
        address: address,
        totalPrice: totalPrice,
      );

      debugPrint('Booking successful. ID: ${_booking?.bookingId}');
      _status = BookingUIStatus.success;
      notifyListeners();
    } catch (e) {
      debugPrint('Booking failed: $e');
      _error = e.toString();
      _status = BookingUIStatus.failure;
      notifyListeners();
    }
  }

  Future<void> fetchUserBookings() async {
    try {
      _status = BookingUIStatus.loading;
      notifyListeners();

      final userId = SessionController().userModel.uid.isNotEmpty
          ? SessionController().userModel.uid
          : SessionController.customerUid;
      _userBookings = await _bookingRepo.getUserBookings(userId);

      _status = BookingUIStatus.success;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching user bookings: $e');
      _error = e.toString();
      _status = BookingUIStatus.failure;
      notifyListeners();
    }
  }

  void reset() {
    _status = BookingUIStatus.initial;
    _booking = null;
    _error = null;
    notifyListeners();
  }
}
