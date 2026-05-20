import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/repo/booking_repo.dart';
import 'package:bulao_app/view/provider_dashboard/widgets/provider_top_bar.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProviderDashboardView extends StatefulWidget {
  const ProviderDashboardView({super.key});

  @override
  State<ProviderDashboardView> createState() => _ProviderDashboardViewState();
}

class _ProviderDashboardViewState extends State<ProviderDashboardView> {
  final _bookingRepo = BookingRepo();

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour)}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'PM' : 'AM'}';
  }

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionController>(
      builder: (context, session, child) {
        final provider = session.providerModel;

        if (provider == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Provider Dashboard')),
            body: const Center(child: Text('Provider not loaded.')),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: StreamBuilder<List<BookingModel>>(
              stream: _bookingRepo.getProviderBookingsStream(provider.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allBookings = snapshot.data ?? [];

                final todaysBookings = allBookings
                    .where(
                      (b) =>
                          _isToday(b.scheduledAt) &&
                          (b.status == BookingStatus.confirmed ||
                              b.status == BookingStatus.inProgress),
                    )
                    .toList();

                final upcomingBookings = allBookings
                    .where(
                      (b) =>
                          b.scheduledAt.isAfter(DateTime.now()) &&
                          !_isToday(b.scheduledAt) &&
                          b.status == BookingStatus.confirmed,
                    )
                    .toList();

                final completedCount = allBookings
                    .where((b) => b.status == BookingStatus.completed)
                    .length;

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 16.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ProviderTopBar(),
                      const SizedBox(height: 32),
                      _buildAvailabilitySummaryCard(context, provider),
                      const SizedBox(height: 24),
                      _buildQuickStats(
                        provider.rating,
                        provider.onTimeScore,
                        completedCount,
                        provider.cancellationRate,
                      ),
                      const SizedBox(height: 24),
                      _buildAllBookingsButton(context, allBookings),
                      const SizedBox(height: 32),
                      _buildSectionHeader('Today\'s Schedule'),
                      const SizedBox(height: 16),
                      if (todaysBookings.isEmpty)
                        _buildEmptyState(
                          icon: Icons.event_busy_rounded,
                          message: 'No jobs scheduled for today.',
                        )
                      else
                        ...todaysBookings
                            .take(3)
                            .map((b) => _buildBookingCard(context, booking: b)),
                      const SizedBox(height: 32),
                      _buildSectionHeader('Upcoming'),
                      const SizedBox(height: 16),
                      if (upcomingBookings.isEmpty)
                        _buildEmptyState(
                          icon: Icons.calendar_today_rounded,
                          message: 'No upcoming jobs.',
                        )
                      else
                        ...upcomingBookings
                            .take(3)
                            .map((b) => _buildBookingCard(context, booking: b)),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvailabilitySummaryCard(
    BuildContext context,
    ServiceProviderModel provider,
  ) {
    final daysOfWeek = [
      {'short': 'M', 'full': 'Monday'},
      {'short': 'T', 'full': 'Tuesday'},
      {'short': 'W', 'full': 'Wednesday'},
      {'short': 'T', 'full': 'Thursday'},
      {'short': 'F', 'full': 'Friday'},
      {'short': 'S', 'full': 'Saturday'},
      {'short': 'S', 'full': 'Sunday'},
    ];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          HapticsUtils.lightImpact();
          Navigator.pushNamed(context, RouteConstants.providerAvailability);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'My Availability',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.accent,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Manage your active working days and time slots to receive customer bookings.',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: daysOfWeek.map((dayMap) {
                  final short = dayMap['short']!;
                  final full = dayMap['full']!;
                  final isAvailable = provider.availability.any(
                    (s) => s['day'] == full,
                  );

                  return Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isAvailable
                          ? AppColors.accent.withValues(alpha: 0.1)
                          : Colors.grey.shade100,
                      border: Border.all(
                        color: isAvailable
                            ? AppColors.accent.withValues(alpha: 0.3)
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        short,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isAvailable
                              ? AppColors.accent
                              : Colors.grey.shade400,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats(
    double rating,
    double onTime,
    int completed,
    double cancelRate,
  ) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          'Rating',
          '${rating.toStringAsFixed(1)} ⭐',
          AppColors.secondary,
        ),
        _buildStatCard(
          'On-time',
          '${(onTime * 100).toStringAsFixed(0)}%',
          AppColors.primary,
        ),
        _buildStatCard('Completed', '$completed', AppColors.primary),
        _buildStatCard(
          'Cancellation',
          '${(cancelRate * 100).toStringAsFixed(0)}%',
          AppColors.error.withValues(alpha: 0.2),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
        ],
      ),
    );
  }

  IconData _getIconForService(String serviceName) {
    final name = serviceName.toLowerCase();
    if (name.contains('clean')) return Icons.cleaning_services_outlined;
    if (name.contains('electric')) return Icons.electrical_services_outlined;
    if (name.contains('plumb')) return Icons.plumbing_outlined;
    if (name.contains('paint')) return Icons.format_paint_outlined;
    if (name.contains('repair') || name.contains('ac')) {
      return Icons.build_outlined;
    }
    return Icons.handyman_outlined;
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Colors.grey.shade700;
      case BookingStatus.confirmed:
        return AppColors.success;
      case BookingStatus.inProgress:
        return AppColors.accent;
      case BookingStatus.completed:
        return const Color(0xFFD97706); // Dark Amber/Yellow for readability
      case BookingStatus.cancelled:
        return AppColors.error;
      case BookingStatus.disputed:
        return Colors.orange.shade700;
    }
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'See All',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAllBookingsButton(
    BuildContext context,
    List<BookingModel> allBookings,
  ) {
    return InkWell(
      onTap: () {
        HapticsUtils.mediumImpact();
        _showAllBookingsSheet(context, allBookings, 'All Bookings');
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.format_list_bulleted_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'View All Bookings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.textPrimary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard(
    BuildContext context, {
    required BookingModel booking,
  }) {
    final statusColor = _getStatusColor(booking.status);
    final icon = _getIconForService(booking.serviceName);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticsUtils.lightImpact();
            Navigator.pushNamed(
              context,
              RouteConstants.providerBookingDetail,
              arguments: booking.bookingId,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: statusColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              booking.serviceName,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _capitalize(booking.status.name),
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 14,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatDateTime(booking.scheduledAt),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      if (booking.address.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                booking.address,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String message}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.08)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: AppColors.accent.withValues(alpha: 0.3)),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showAllBookingsSheet(
    BuildContext context,
    List<BookingModel> allBookings,
    String title,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      const Icon(Icons.list_alt_rounded),
                      const SizedBox(width: 12),
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: allBookings.isEmpty
                      ? const Center(child: Text('No bookings found.'))
                      : ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: allBookings.length,
                          itemBuilder: (context, index) {
                            // Sort bookings by descending date (newest first)
                            final sortedBookings =
                                List<BookingModel>.from(allBookings)..sort(
                                  (a, b) =>
                                      b.scheduledAt.compareTo(a.scheduledAt),
                                );
                            final booking = sortedBookings[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: _buildBookingCard(
                                context,
                                booking: booking,
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
