import 'package:bulao_app/src/models/booking_model.dart';
import 'package:flutter/foundation.dart';

@immutable
sealed class BookingState {}

final class BookingInitial extends BookingState {}

final class BookingLoading extends BookingState {}

final class BookingSuccess extends BookingState {
  final BookingModel booking;
  BookingSuccess(this.booking);
}

final class BookingFailure extends BookingState {
  final String error;
  BookingFailure(this.error);
}
