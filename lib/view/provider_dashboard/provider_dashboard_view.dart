import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/repo/booking_repo.dart';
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
          appBar: AppBar(
            title: Text('Welcome, ${provider.name}'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  session.clearSession();
                  Navigator.pushReplacementNamed(
                    context,
                    RouteConstants.roleSelection,
                  );
                },
              ),
            ],
          ),
          body: StreamBuilder<List<BookingModel>>(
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
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAvailabilitySummaryCard(context, provider),
                    const SizedBox(height: 24),
                    _buildQuickStats(
                      provider.rating,
                      provider.onTimeScore,
                      completedCount,
                      provider.cancellationRate,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Today\'s Bookings',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (todaysBookings.isEmpty)
                      _buildEmptyState(
                        icon: Icons.event_busy_rounded,
                        message: 'No bookings for today.',
                      )
                    else
                      ...todaysBookings.map(
                        (b) => _buildBookingCard(context, booking: b),
                      ),
                    const SizedBox(height: 24),
                    Text(
                      'Upcoming Bookings',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (upcomingBookings.isEmpty)
                      _buildEmptyState(
                        icon: Icons.calendar_today_rounded,
                        message: 'No upcoming bookings.',
                      )
                    else
                      ...upcomingBookings.map(
                        (b) => _buildBookingCard(context, booking: b),
                      ),
                    const SizedBox(height: 24),
                    _buildSeeAllBookingsCard(context, allBookings),
                  ],
                ),
              );
            },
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
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: daysOfWeek.map((dayMap) {
                  final short = dayMap['short']!;
                  final full = dayMap['full']!;
                  final isAvailable = provider.availability.any((s) => s['day'] == full);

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

  Widget _buildBookingCard(
    BuildContext context, {
    required BookingModel booking,
  }) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          '${booking.serviceName} - Job',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        subtitle: Text(
          'Scheduled for: ${_formatDateTime(booking.scheduledAt)}\nStatus: ${booking.status.name.toUpperCase()}',
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          // Pass booking ID to detail view via arguments
          Navigator.pushNamed(
            context,
            RouteConstants.providerBookingDetail,
            arguments: booking.bookingId,
          );
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 40,
            color: AppColors.accent.withValues(alpha: 0.3),
          ),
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

  Widget _buildSeeAllBookingsCard(
    BuildContext context,
    List<BookingModel> allBookings,
  ) {
    return Card(
      elevation: 0,
      color: AppColors.primary.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: InkWell(
        onTap: () => _showAllBookingsSheet(context, allBookings),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'See All Bookings',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAllBookingsSheet(
    BuildContext context,
    List<BookingModel> allBookings,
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
                        'All Bookings',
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
                            final sortedBookings = List<BookingModel>.from(
                              allBookings,
                            )..sort(
                                (a, b) => b.scheduledAt.compareTo(
                                  a.scheduledAt,
                                ),
                              );
                            final booking = sortedBookings[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: _buildBookingCard(context, booking: booking),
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
