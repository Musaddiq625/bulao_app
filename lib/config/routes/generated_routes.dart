import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/view/chat/chat_view.dart';
import 'package:bulao_app/view/my_bookings/my_bookings_view.dart';
import 'package:bulao_app/view/profile/profile_view.dart';
import 'package:bulao_app/view/splash/splash_view.dart';
import 'package:bulao_app/view/home/home_view.dart';
import 'package:bulao_app/view/disputes/dispute_view.dart';
import 'package:bulao_app/view/booking_detail/booking_detail_view.dart';
import 'package:flutter/material.dart';

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  MaterialPageRoute<dynamic> materialRoute(Widget widget) {
    return MaterialPageRoute(builder: (context) => widget);
  }

  switch (settings.name) {
    case RouteConstants.splash:
      return materialRoute(const SplashView());
    case RouteConstants.home:
      return materialRoute(const HomeView());
    case RouteConstants.chat:
      return materialRoute(const ChatView());
    case RouteConstants.profile:
      return materialRoute(const ProfileView());
    case RouteConstants.bookings:
      return materialRoute(const BookingsView());
    case RouteConstants.bookingDetail:
      final booking = settings.arguments as BookingModel;
      return materialRoute(BookingDetailView(booking: booking));
    case RouteConstants.disputes:
      return materialRoute(const DisputeView());
    default:
      return materialRoute(
        const Scaffold(body: Center(child: Text('Unknown Route'))),
      );
  }
}
