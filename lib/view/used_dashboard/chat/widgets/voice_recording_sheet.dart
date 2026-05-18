import 'dart:math' as math;
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/used_dashboard/chat/widgets/siri_orb_painter.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class VoiceRecordingSheet extends StatefulWidget {
  final Function(String) onTranscribed;

  const VoiceRecordingSheet({super.key, required this.onTranscribed});

  @override
  State<VoiceRecordingSheet> createState() => _VoiceRecordingSheetState();
}

class _VoiceRecordingSheetState extends State<VoiceRecordingSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _voiceAnimationController;
  double _amplitude = 0.2;

  @override
  void initState() {
    super.initState();
    _voiceAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _voiceAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Simulate amplitude changes
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        setState(() {
          _amplitude = 0.3 + (math.Random().nextDouble() * 0.7);
        });
      }
    });

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Spacer(),
              Text(
                'Listening...',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 40),
              // Custom Siri-like Orb Animation
              SizedBox(
                height: 200,
                width: 200,
                child: AnimatedBuilder(
                  animation: _voiceAnimationController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: SiriOrbPainter(
                        amplitude: _amplitude,
                        phase: _voiceAnimationController.value,
                      ),
                    );
                  },
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 40,
                ),
                child: Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: () {
                        widget.onTranscribed(
                          'Can you show me the growth projection for 2025?',
                        );
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.check,
                        size: 40,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 20,
            right: 20,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.close,
                color: Colors.white54,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
