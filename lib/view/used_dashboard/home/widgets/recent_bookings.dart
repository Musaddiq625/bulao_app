import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/view_model/controllers/booking_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class RecentBookings extends StatefulWidget {
  const RecentBookings({super.key});

  @override
  State<RecentBookings> createState() => _RecentBookingsState();
}

class _RecentBookingsState extends State<RecentBookings> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingController>().fetchUserBookings();
    });
  }

  Map<String, dynamic> _getServiceStyle(String serviceName, int index) {
    final name = serviceName.toLowerCase();

    IconData icon = Icons.handyman_outlined;
    Color color = AppColors.primary;

    if (name.contains('clean')) {
      icon = Icons.cleaning_services_outlined;
      color = AppColors.secondary;
    } else if (name.contains('electric')) {
      icon = Icons.electrical_services_outlined;
      color = Colors.orangeAccent;
    } else if (name.contains('plumb')) {
      icon = Icons.plumbing_outlined;
      color = Colors.blueAccent;
    } else if (name.contains('paint')) {
      icon = Icons.format_paint_outlined;
      color = Colors.purpleAccent;
    } else if (name.contains('repair') || name.contains('ac')) {
      icon = Icons.build_outlined;
      color = Colors.teal;
    } else {
      final colors = [
        AppColors.primary,
        const Color(0xFFF1F1F1),
        AppColors.secondary,
      ];
      color = colors[index % colors.length];
      if (color == const Color(0xFFF1F1F1)) {
        icon = Icons.home_repair_service_outlined;
      }
    }

    final isLight = color == const Color(0xFFF1F1F1);
    final iconColor = isLight ? Colors.black87 : Colors.white;

    return {'icon': icon, 'color': color, 'iconColor': iconColor};
  }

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
          'Recent Bookings',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: () {
            HapticsUtils.lightImpact();
            Navigator.pushNamed(context, RouteConstants.bookings);
          },
          child: Text(
            'See All',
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
    return Consumer<BookingController>(
      builder: (context, provider, child) {
        if (provider.status == BookingUIStatus.loading &&
            provider.userBookings.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (provider.userBookings.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32),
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
            child: Column(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 48,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 16),
                Text(
                  'No recent bookings',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }

        final recentBookings = provider.userBookings.take(4).toList();

        return Column(
          children: recentBookings.asMap().entries.map((entry) {
            final index = entry.key;
            final booking = entry.value;
            final style = _getServiceStyle(booking.serviceName, index);

            return GestureDetector(
              onTap: () {
                HapticsUtils.lightImpact();
                Navigator.pushNamed(
                  context,
                  RouteConstants.bookingDetail,
                  arguments: booking,
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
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
                        color: style['color'],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        style['icon'],
                        size: 20,
                        color: style['iconColor'],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        booking.serviceName,
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Colors.grey[300],
                      size: 20,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
