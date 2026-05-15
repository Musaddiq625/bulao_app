import 'package:bulao_app/src/routes/route_constants.dart';
import 'package:bulao_app/src/screens/booking_screen.dart';
import 'package:bulao_app/src/screens/chat_screen.dart';
import 'package:bulao_app/src/screens/splash_screen.dart';
import 'package:flutter/material.dart';

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  MaterialPageRoute<dynamic> materialRoute(Widget widget) {
    return MaterialPageRoute(builder: (context) => widget);
  }

  switch (settings.name) {
    case RouteConstants.splash:
      return materialRoute(const SplashScreen());
    case RouteConstants.chat:
      return materialRoute(const ChatScreen());
    case RouteConstants.booking:
      return materialRoute(BookingScreen(args: settings.arguments as Map<String, dynamic>));
    default:
      return materialRoute(const Scaffold(body: Center(child: Text('Unknown Route'))));
  }
}
