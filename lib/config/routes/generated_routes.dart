import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/view/booking/booking_view.dart';
import 'package:bulao_app/view/chat/chat_view_old.dart';
import 'package:bulao_app/view/chat/chat_view.dart';
import 'package:bulao_app/view/splash/splash_view.dart';
import 'package:bulao_app/view/home/home_view.dart';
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
    case RouteConstants.chatNew:
      return materialRoute(const ChatView());
    case RouteConstants.chat:
      return materialRoute(const ChatViewOld());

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
