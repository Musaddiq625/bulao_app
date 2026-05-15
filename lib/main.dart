import 'package:bulao_app/config/routes/generated_routes.dart';
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:bulao_app/view_model/di/locator.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:bulao_app/firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  setupLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bulao AI',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      debugShowMaterialGrid: false,
      initialRoute: RouteConstants.splash,
      onGenerateRoute: onGenerateRoute,
    );
  }
}
