import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AiMessageHeader extends StatelessWidget {
  final String name;
  final String time;

  const AiMessageHeader({super.key, required this.name, required this.time});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.wb_sunny_outlined, size: 20),
        const SizedBox(width: 8),
        Text(
          name,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const Spacer(),
        Text(
          time,
          style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey[500]),
        ),
      ],
    );
  }
}
