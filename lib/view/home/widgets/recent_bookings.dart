import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RecentBookings extends StatelessWidget {
  const RecentBookings({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: 16),
        _buildList(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'Recent Booking',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, RouteConstants.myBookings);
          },
          child: Text(
            'See All Bookings',
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: Colors.grey[400],
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildList(BuildContext context) {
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
                  ).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[300], size: 20),
            ],
          ),
        );
      }).toList(),
    );
  }
}

