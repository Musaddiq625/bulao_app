import 'dart:math' as math;
import 'package:flutter/material.dart';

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

    // Draw multiple layers of colored blobs
    final layers = [
      {'color': const Color(0xFF6C63FF).withValues(alpha: 0.6), 'speed': 1.0},
      {'color': const Color(0xFFE2DFFF).withValues(alpha: 0.5), 'speed': 1.5},
      {'color': const Color(0xFFFEF3C7).withValues(alpha: 0.4), 'speed': 0.8},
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
