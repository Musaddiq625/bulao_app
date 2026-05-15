import 'package:bulao_app/src/routes/generated_routes.dart';
import 'package:bulao_app/src/routes/route_constants.dart';
import 'package:bulao_app/src/theme/app_theme.dart';
import 'package:flutter/material.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MaterialApp(
        title: 'Bulao App',
        theme: AppTheme.lightTheme,
        initialRoute: RouteConstants.splash,
        onGenerateRoute: onGenerateRoute,
      ),
    );
  }
}
