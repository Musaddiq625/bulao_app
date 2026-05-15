import 'dart:math' as math;
import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../chat/chat_view.dart';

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
                    text: 'fec... es with cooper',
                    textStyle: GoogleFonts.outfit(
                      fontSize: 24,
                      color: Colors.black.withValues(alpha: 0.05),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(),
                    const SizedBox(height: 32),
                    _buildGreeting(context),
                    const SizedBox(height: 32),
                    _buildActionCards(context),
                    const SizedBox(height: 40),
                    _buildRecentSearchHeader(context),
                    const SizedBox(height: 16),
                    _buildRecentSearchList(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final hour = DateTime.now().hour;
    final isDay = hour >= 6 && hour <= 18;
    final weatherIcon = isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round;
    final cityName = 'San Francisco'; // Example city

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                weatherIcon,
                size: 20,
                color: isDay ? Colors.orange : Colors.indigo,
              ),
              const SizedBox(width: 8),
              Text(
                cityName,
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.refresh, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
        const CircleAvatar(
          radius: 24,
          backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=james'),
        ),
      ],
    );
  }

  Widget _buildGreeting(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hello 👋', style: Theme.of(context).textTheme.displayLarge),
        const SizedBox(height: 4),
        Text(
          'Make your day easy with us',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildActionCards(BuildContext context) {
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
            child: _buildMainActionCard(
              context: context,
              color: AppColors.primary,
              icon: Icons.mic_none_outlined,
              title: 'Talk with\nCooper',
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
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ChatView()),
                  );
                },
                child: _buildSmallActionCard(
                  context: context,
                  color: AppColors.secondary,
                  icon: Icons.chat_bubble_outline,
                  title: 'New chat',
                  showBadge: true,
                  height: 142,
                ),
              ),
              const SizedBox(height: 16),
              _buildSmallActionCard(
                context: context,
                color: AppColors.textPrimary,
                icon: Icons.center_focus_weak,
                title: 'Search by\nimage',
                textColor: Colors.white,
                height: 142,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMainActionCard({
    required BuildContext context,
    required Color color,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconBg,
    required double height,
  }) {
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

  Widget _buildSmallActionCard({
    required BuildContext context,
    required Color color,
    required IconData icon,
    required String title,
    bool showBadge = false,
    Color textColor = AppColors.textPrimary,
    required double height,
  }) {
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
                  color: textColor == Colors.white
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.white.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: textColor),
              ),
              const Spacer(),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: textColor, height: 1.2),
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

  Widget _buildRecentSearchHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Booking',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, RouteConstants.booking);
          },
          child: Text(
            'See All Bookings',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textHint,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentSearchList(BuildContext context) {
    final List<Map<String, dynamic>> searches = [
      {
        'title': 'What is a wild animal?',
        'icon': Icons.mic_none_outlined,
        'color': AppColors.primary,
      },
      {
        'title': 'Scaning images',
        'icon': Icons.center_focus_weak,
        'color': const Color(0xFFF1F1F1),
      },
      {
        'title': 'Analysis my dribbble shot',
        'icon': Icons.chat_bubble_outline,
        'color': AppColors.secondary,
      },
      {
        'title': 'How show the prototype figma',
        'icon': Icons.mic_none_outlined,
        'color': AppColors.primary,
      },
    ];

    return Column(
      children: searches.map((search) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: search['color'],
                  shape: BoxShape.circle,
                ),
                child: Icon(search['icon'], size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  search['title'],
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              Icon(Icons.more_horiz, color: Colors.grey[400]),
            ],
          ),
        );
      }).toList(),
    );
  }
}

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
