import 'dart:async';
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/splash/widgets/splash_content.dart';
import 'package:bulao_app/view/splash/widgets/splash_footer.dart';
import 'package:bulao_app/view_model/controllers/location_controller.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1000),
        )..forward(),
        curve: Curves.easeIn,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initApp();
    });
  }

  Future<void> _initApp() async {
    // Initialize User Session
    await context.read<SessionController>().initialization;
    
    if (mounted) {
      // Start fetching user location in the background (runs asynchronously)
      final sessionController = context.read<SessionController>();
      context.read<LocationController>().fetchUserLocation(context, sessionController);
    }
    
    // Minimum splash duration
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pushReplacementNamed(
        context,
        RouteConstants.home,
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Stack(
          children: [
            SplashContent(animationController: _animationController),
            const SplashFooter(),
          ],
        ),
      ),
    );
  }
}
