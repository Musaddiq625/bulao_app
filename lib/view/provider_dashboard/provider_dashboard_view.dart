import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

class ProviderDashboardView extends StatefulWidget {
  const ProviderDashboardView({super.key});

  @override
  State<ProviderDashboardView> createState() => _ProviderDashboardViewState();
}

class _ProviderDashboardViewState extends State<ProviderDashboardView> {
  String _currentStatus = 'Available';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(
              context,
              RouteConstants.roleSelection,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusToggle(),
            const SizedBox(height: 24),
            _buildQuickStats(),
            const SizedBox(height: 24),
            _buildAIReasoningCard(),
            const SizedBox(height: 24),
            Text(
              'Today\'s Bookings',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildBookingCard(
              context,
              customerName: 'Alice Smith',
              serviceType: 'AC Repair',
              time: '10:00 AM',
              status: 'Upcoming',
            ),
            const SizedBox(height: 24),
            Text(
              'Upcoming Bookings',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildBookingCard(
              context,
              customerName: 'Bob Johnson',
              serviceType: 'Plumbing',
              time: 'Tomorrow, 2:00 PM',
              status: 'Scheduled',
            ),
          ],
        ),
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

  Widget _buildQuickStats() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Rating', '4.8 ⭐', AppColors.secondary),
        _buildStatCard('On-time', '95%', AppColors.primary),
        _buildStatCard('Completed', '124', AppColors.primary),
        _buildStatCard('Cancellation', '2%', AppColors.error.withOpacity(0.2)),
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
    required String customerName,
    required String serviceType,
    required String time,
    required String status,
  }) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          '$serviceType - $customerName',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        subtitle: Text('Scheduled for: $time\nStatus: $status'),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () =>
            Navigator.pushNamed(context, RouteConstants.providerBookingDetail),
      ),
    );
  }

  Widget _buildAIReasoningCard() {
    return Card(
      color: AppColors.accent.withOpacity(0.1),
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
              '• You were selected for the 10:00 AM AC Repair due to your high AC specialization match and proximity (2km).',
            ),
            const Text(
              '• Dynamic pricing increased by 15% for upcoming slots due to high demand in your area.',
            ),
          ],
        ),
      ),
    );
  }
}
