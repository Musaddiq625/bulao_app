import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/repo/booking_repo.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';

class ProviderDashboardView extends StatefulWidget {
  const ProviderDashboardView({super.key});

  @override
  State<ProviderDashboardView> createState() => _ProviderDashboardViewState();
}

class _ProviderDashboardViewState extends State<ProviderDashboardView> {
  String _currentStatus = 'Available';
  final _bookingRepo = BookingRepo();
  final _session = SessionController();

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour)}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'PM' : 'AM'}';
  }

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final provider = _session.providerModel;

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
              _session.clearSession();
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
                _buildStatusToggle(),
                const SizedBox(height: 24),
                _buildQuickStats(
                  provider.rating,
                  provider.onTimeScore,
                  completedCount,
                  provider.cancellationRate,
                ),
                const SizedBox(height: 24),
                _buildAIReasoningCard(),
                const SizedBox(height: 24),

                Text(
                  'Today\'s Bookings',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (todaysBookings.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text('No bookings for today.'),
                  ),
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
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text('No upcoming bookings.'),
                  ),
                ...upcomingBookings.map(
                  (b) => _buildBookingCard(context, booking: b),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusToggle() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Current Status:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            DropdownButton<String>(
              value: _currentStatus,
              items: <String>['Available', 'Busy', 'Offline'].map((
                String value,
              ) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _currentStatus = newValue;
                  });
                }
              },
            ),
          ],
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

  Widget _buildAIReasoningCard() {
    return Card(
      color: AppColors.accent.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.accent),
                const SizedBox(width: 8),
                Text(
                  'AI Orchestrator Insights',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: AppColors.accent),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              '• Your profile is being matched favorably in your region due to your high On-Time score.',
            ),
            const Text(
              '• Stay available to receive upcoming dynamic surge pricing requests.',
            ),
          ],
        ),
      ),
    );
  }
}
