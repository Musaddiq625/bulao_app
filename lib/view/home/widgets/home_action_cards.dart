import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view/chat/chat_view.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeActionCards extends StatelessWidget {
  const HomeActionCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Large Card
        Expanded(
          flex: 5,
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, RouteConstants.chat);
            },
            child: _MainActionCard(
              color: AppColors.primary,
              icon: Icons.mic_none_outlined,
              title: 'Talk with\nBulao AI',
              subtitle: 'Let\'s try it now',
              iconBg: Colors.white.withValues(alpha: 0.5),
              height: 300,
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Right Small Cards
        Expanded(
          flex: 4,
          child: Column(
            children: [
              const SizedBox(height: 100),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ChatView()),
                  );
                },
                child: const _SmallActionCard(
                  color: AppColors.secondary,
                  icon: Icons.chat_bubble_outline,
                  title: 'New chat',
                  showBadge: true,
                  height: 142,
                ),
              ),
            ],
          ),
        ),
      ],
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 28),
          ),
          const Spacer(),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(height: 1.2),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary.withValues(alpha: 0.6),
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
      children: [
        Container(
          width: double.infinity,
          height: height,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary == Colors.white
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.white.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: AppColors.textPrimary),
              ),
              const Spacer(),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary, height: 1.2),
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
                color: AppColors.error.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'New',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
