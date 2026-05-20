import 'package:bulao_app/ai_activity/activity_controller.dart';
import 'package:bulao_app/config/routes/generated_routes.dart';
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view_model/controllers/booking_controller.dart';
import 'package:bulao_app/view_model/controllers/chat_controller.dart';
import 'package:bulao_app/view_model/controllers/dispute_controller.dart';
import 'package:bulao_app/view_model/controllers/location_controller.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:bulao_app/view_model/services/connectivity_service.dart';
import 'package:bulao_app/components/connectivity_overlay.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:bulao_app/firebase_options.dart';
import 'package:bulao_app/repo/groq_repo.dart';
import 'package:provider/provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GroqRepository.fetchApiKey();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionController()),
        ChangeNotifierProvider(create: (_) => LocationController()),
        ChangeNotifierProvider(create: (_) => BookingController()),
        ChangeNotifierProvider(create: (_) => ChatController()),
        ChangeNotifierProvider(create: (_) => DisputeController()),
        ChangeNotifierProvider(create: (_) => AgentActivityController()),
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Bulao App',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: RouteConstants.splash,
      onGenerateRoute: onGenerateRoute,
      builder: (context, child) {
        return ConnectivityOverlay(child: child!);
      },
    );
  }
}
