import 'package:bulao_app/view_model/cubits/booking/booking_state.dart';
import 'package:bulao_app/view_model/di/locator.dart';
import 'package:bulao_app/view_model/services/booking_service.dart';
import 'package:bulao_app/utils/logger_util.dart';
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
    LoggerUtil.logs('Confirming booking for $providerName ($serviceType) at $scheduledTime');
    try {
      emit(BookingLoading());
      
      final booking = await _bookingService.createBooking(
        providerId: providerId,
        providerName: providerName,
        serviceType: serviceType,
        scheduledTime: scheduledTime,
      );

      LoggerUtil.logs('Booking successful. ID: ${booking.id}');
      emit(BookingSuccess(booking));
    } catch (e) {
      LoggerUtil.logs('Booking failed: $e');
      emit(BookingFailure(e.toString()));
    }
  }
}
