import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AiResponseBubble extends StatelessWidget {
  final String content;

  const AiResponseBubble({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        content,
        style: GoogleFonts.outfit(
          fontSize: 16,
          color: Colors.black87,
          height: 1.4,
        ),
      ),
    );
  }
}
