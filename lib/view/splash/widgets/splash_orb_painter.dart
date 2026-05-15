import 'dart:math' as math;
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

class SplashOrbPainter extends CustomPainter {
  final double amplitude;
  final double phase;

  SplashOrbPainter({required this.amplitude, required this.phase});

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
  bool shouldRepaint(covariant SplashOrbPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude || oldDelegate.phase != phase;
  }
}
