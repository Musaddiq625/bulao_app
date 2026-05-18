import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/splash/widgets/splash_orb_painter.dart';
import 'package:flutter/material.dart';

class SplashContent extends StatelessWidget {
  final AnimationController animationController;

  const SplashContent({super.key, required this.animationController});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated AI Orb
          SizedBox(
            height: 180,
            width: 180,
            child: AnimatedBuilder(
              animation: animationController,
              builder: (context, child) {
                return CustomPaint(
                  painter: SplashOrbPainter(
                    amplitude: 0.5,
                    phase: animationController.value,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 48),
          Text(
            'BULAO AI',
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(letterSpacing: 4),
          ),
          const SizedBox(height: 8),
          Text(
            'Coordinating your future',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
