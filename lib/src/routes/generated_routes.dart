import 'package:bulao_app/src/routes/route_constants.dart';
import 'package:bulao_app/src/screens/booking/booking_view.dart';
import 'package:bulao_app/src/screens/chat/chat_screen.dart';
import 'package:bulao_app/src/screens/splash/splash_view.dart';
import 'package:bulao_app/src/screens/home/home_view.dart';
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
      return materialRoute(const ChatScreen());
    case RouteConstants.booking:
      return materialRoute(
        BookingView(args: settings.arguments as Map<String, dynamic>),
      );
    default:
      return materialRoute(
        const Scaffold(body: Center(child: Text('Unknown Route'))),
      );
  }
}
