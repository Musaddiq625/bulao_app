import 'package:bulao_app/view_model/cubits/booking/booking_state.dart';
import 'package:bulao_app/view_model/di/locator.dart';
import 'package:bulao_app/view_model/services/booking_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookingCubit extends Cubit<BookingState> {
  BookingCubit() : super(BookingInitial());

  final _bookingService = getIt.get<BookingService>();

  Future<void> confirmBooking({
    required String providerId,
    required String providerName,
    required String serviceType,
    required String scheduledTime,
  }) async {
    debugPrint('Confirming booking for $providerName ($serviceType) at $scheduledTime');
    try {
      emit(BookingLoading());
      
      final booking = await _bookingService.createBooking(
        providerId: providerId,
        providerName: providerName,
        serviceType: serviceType,
        scheduledTime: scheduledTime,
      );

      debugPrint('Booking successful. ID: ${booking.id}');
      emit(BookingSuccess(booking));
    } catch (e) {
      debugPrint('Booking failed: $e');
      emit(BookingFailure(e.toString()));
    }
  }
}
