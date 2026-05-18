import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AiResponseBubble extends StatelessWidget {
  final String content;
  final bool isTrace;

  const AiResponseBubble({
    super.key,
    required this.content,
    this.isTrace = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isTrace ? Colors.black87 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isTrace
            ? Border.all(color: Colors.greenAccent, width: 1.5)
            : null,
      ),
      child: Text(
        content,
        style: isTrace
            ? const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13.0,
                color: Colors.white,
              )
            : GoogleFonts.outfit(
                fontSize: 16,
                color: Colors.black87,
                height: 1.4,
              ),
      ),
    );
  }
}
