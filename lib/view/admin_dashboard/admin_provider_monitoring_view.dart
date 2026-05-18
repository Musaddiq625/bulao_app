import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AdminProviderMonitoringView extends StatelessWidget {
  const AdminProviderMonitoringView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Provider Monitoring')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAIInsightsCard(context),
            const SizedBox(height: 24),
            Text(
              'System-wide Metrics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildMetricsGrid(),
            const SizedBox(height: 24),
            Text(
              'Flagged Providers',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildFlaggedProviderList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildAIInsightsCard(BuildContext context) {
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
                  'AI Monitoring Insights',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: AppColors.accent),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '• Workload Distribution: Providers in North Zone are currently overloaded. System routing new bookings to adjacent zones.',
            ),
            const SizedBox(height: 4),
            const Text(
              '• Suspicious Behavior Flag: "Provider XYZ" has accepted and cancelled 3 high-value bookings in the last hour. Recommend review.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 2,
      children: [
        _buildMetricCard('Avg Reliability', '92%'),
        _buildMetricCard('System Cancel %', '3.5%'),
        _buildMetricCard('Low Rated (<3*)', '12'),
        _buildMetricCard('Suspicious Flags', '4', isError: true),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, {bool isError = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError ? AppColors.error.withOpacity(0.1) : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError ? AppColors.error : Colors.grey.withOpacity(0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isError ? AppColors.error : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlaggedProviderList(BuildContext context) {
    return Column(
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.orange,
              child: Icon(Icons.warning, color: Colors.white, size: 16),
            ),
            title: const Text('Provider XYZ'),
            subtitle: const Text('High cancellation rate (15%) in last 24h'),
            trailing: TextButton(onPressed: () {}, child: const Text('Review')),
          ),
        ),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.error,
              child: Icon(Icons.block, color: Colors.white, size: 16),
            ),
            title: const Text('Provider John Doe'),
            subtitle: const Text('2 consecutive no-shows today'),
            trailing: TextButton(onPressed: () {}, child: const Text('Review')),
          ),
        ),
      ],
    );
  }
}
