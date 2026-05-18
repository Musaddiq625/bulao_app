import 'dart:math' as math;
import 'package:flutter/material.dart';

class CurvedTextPainter extends CustomPainter {
  final String text;
  final TextStyle textStyle;

  CurvedTextPainter({required this.text, required this.textStyle});

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final double anglePadding = 0.1; // adjust as needed

    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    canvas.translate(size.width / 2, size.height / 2);

    for (int i = 0; i < text.length; i++) {
      final String char = text[i];
      textPainter.text = TextSpan(text: char, style: textStyle);
      textPainter.layout();

      final double angle =
          (i * (anglePadding)) - (text.length * anglePadding / 2);

      canvas.save();
      canvas.translate(
        radius * 1.2 * math.cos(angle + math.pi / 2),
        radius * 1.2 * math.sin(angle + math.pi / 2),
      );
      canvas.rotate(angle);
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
