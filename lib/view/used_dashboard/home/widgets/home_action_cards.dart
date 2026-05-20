import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/view/used_dashboard/chat/chat_view.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeActionCards extends StatelessWidget {
  const HomeActionCards({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth =
        MediaQuery.of(context).size.width -
        48; // Account for horizontal padding

    return GestureDetector(
      onTap: () {
        HapticsUtils.mediumImpact();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ChatView(autoOpenVoice: true),
          ),
        );
      },
      child: SizedBox(
        height: 310,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 1. Lavender Card (Left) — Talk with Bulao AI (auto-opens voice)
            Positioned(
              left: 0,
              top: 10,
              width: screenWidth * 0.50, // Reduced width
              child: const _MainActionCard(
                color: AppColors.primary,
                icon: Icons.mic_none_outlined,
                title: 'Talk with\nBulao AI',
                subtitle: "Let's try it now",
                iconBg: Colors.white,
                height: 300,
              ),
            ),

            // 2. Worker (Middle-Right, layered behind Amber Card)
            Positioned(
              left: screenWidth * 0.38, // Adjusted for new card width
              top: -55,
              child: Image.asset(
                'assets/worker.PNG',
                height: 320,
                fit: BoxFit.contain,
              ),
            ),

            // 3. Amber Card (Right-Bottom) — New chat (no auto voice)
            Positioned(
              right: 0,
              bottom: 0,
              width: screenWidth * 0.44, // Slightly wider to balance
              child: GestureDetector(
                onTap: () {
                  HapticsUtils.mediumImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChatView()),
                  );
                },
                child: const _SmallActionCard(
                  color: AppColors.secondary,
                  icon: Icons.chat_bubble_outline,
                  title: 'New chat',
                  showBadge: true,
                  height: 115,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainActionCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconBg;
  final double height;

  const _MainActionCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconBg,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(36),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, size: 28, color: AppColors.textPrimary),
          ),
          const Spacer(),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: AppColors.textPrimary.withValues(alpha: 0.4),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallActionCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final bool showBadge;
  final double height;

  const _SmallActionCard({
    required this.color,
    required this.icon,
    required this.title,
    this.showBadge = false,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: height,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: AppColors.textPrimary),
              ),
              const Spacer(),
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (showBadge)
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF87171).withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'New',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
