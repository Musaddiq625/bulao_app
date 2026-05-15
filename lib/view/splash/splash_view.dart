import 'dart:async';
import 'dart:math' as math;
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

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

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          RouteConstants.home,
        );
      }
    });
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
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated AI Orb
                  SizedBox(
                    height: 180,
                    width: 180,
                    child: AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: SiriOrbPainter(
                            amplitude: 0.5,
                            phase: _animationController.value,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 48),
                  Text(
                    'BULAO AI',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Coordinating your future',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'POWERED BY GEMINI',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: AppColors.textHint.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SiriOrbPainter extends CustomPainter {
  final double amplitude;
  final double phase;

  SiriOrbPainter({required this.amplitude, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 3;

    final layers = [
      {'color': AppColors.accent.withValues(alpha: 0.6), 'speed': 1.0},
      {'color': AppColors.primary.withValues(alpha: 0.5), 'speed': 1.5},
      {'color': AppColors.secondary.withValues(alpha: 0.4), 'speed': 0.8},
      {'color': Colors.cyan.withValues(alpha: 0.4), 'speed': 1.2},
    ];

    for (var i = 0; i < layers.length; i++) {
      final layer = layers[i];
      final currentPhase = (phase * (layer['speed'] as double) + i * 0.5) % 1.0;
      final radius =
          baseRadius *
          (0.8 + 0.4 * math.sin(currentPhase * 2 * math.pi)) *
          (1 + amplitude * 0.5);

      paint.color = layer['color'] as Color;

      final offset = Offset(
        15 * math.cos(currentPhase * 2 * math.pi + i),
        15 * math.sin(currentPhase * 2 * math.pi * 1.5 + i),
      );

      canvas.drawCircle(center + offset, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SiriOrbPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude || oldDelegate.phase != phase;
  }
}
