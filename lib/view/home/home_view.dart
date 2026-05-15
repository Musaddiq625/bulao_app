import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/home/widgets/curved_text_painter.dart';
import 'package:bulao_app/view/home/widgets/home_action_cards.dart';
import 'package:bulao_app/view/home/widgets/home_greeting.dart';
import 'package:bulao_app/view/home/widgets/home_top_bar.dart';
import 'package:bulao_app/view/home/widgets/recent_bookings.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Stack(
            children: [
              // Decorative Curved Header Element
              Positioned(
                top: -60,
                right: -60,
                child: CustomPaint(
                  size: const Size(300, 300),
                  painter: CurvedTextPainter(
                    text: 'feel the vibes with gemini',
                    textStyle: GoogleFonts.outfit(
                      fontSize: 24,
                      color: Colors.black.withValues(alpha: 0.05),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HomeTopBar(),
                    SizedBox(height: 32),
                    HomeGreeting(),
                    SizedBox(height: 32),
                    HomeActionCards(),
                    SizedBox(height: 40),
                    RecentBookings(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
