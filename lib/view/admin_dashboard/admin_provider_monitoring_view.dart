import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:bulao_app/utils/toast_utils.dart';

class AdminProviderMonitoringView extends StatefulWidget {
  const AdminProviderMonitoringView({super.key});

  @override
  State<AdminProviderMonitoringView> createState() =>
      _AdminProviderMonitoringViewState();
}

class _AdminProviderMonitoringViewState
    extends State<AdminProviderMonitoringView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Provider Monitoring')),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('service_providers').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final providers =
              snapshot.data?.docs
                  .map(
                    (doc) => ServiceProviderModel.fromJson(
                      doc.data() as Map<String, dynamic>,
                      uid: doc.id,
                    ),
                  )
                  .toList() ??
              [];

          return SingleChildScrollView(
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
                _buildMetricsGrid(providers),
                const SizedBox(height: 24),
                Text(
                  'Flagged Providers',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _buildFlaggedProviderList(context, providers),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAIInsightsCard(BuildContext context) {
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
                  'AI Monitoring Insights',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: AppColors.accent),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '• The orchestrator automatically flags providers with a cancellation rate over 10% or an on-time score below 70%.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(List<ServiceProviderModel> providers) {
    if (providers.isEmpty) return const Text('No providers found.');

    double avgReliability =
        providers.map((p) => p.reliabilityScore).reduce((a, b) => a + b) /
        providers.length;
    double avgCancel =
        providers.map((p) => p.cancellationRate).reduce((a, b) => a + b) /
        providers.length;
    int lowRated = providers.where((p) => p.rating < 3.0).length;
    int suspiciousFlags = providers
        .where((p) => p.cancellationRate > 0.15 || p.onTimeScore < 0.6)
        .length;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 2,
      children: [
        _buildMetricCard(
          'Avg Reliability',
          '${(avgReliability * 100).toStringAsFixed(1)}%',
        ),
        _buildMetricCard(
          'System Cancel %',
          '${(avgCancel * 100).toStringAsFixed(1)}%',
        ),
        _buildMetricCard('Low Rated (<3*)', '$lowRated'),
        _buildMetricCard(
          'Suspicious Flags',
          '$suspiciousFlags',
          isError: suspiciousFlags > 0,
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, {bool isError = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError
            ? AppColors.error.withValues(alpha: 0.1)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError ? AppColors.error : Colors.grey.withValues(alpha: 0.2),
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

  Widget _buildFlaggedProviderList(
    BuildContext context,
    List<ServiceProviderModel> providers,
  ) {
    final flagged = providers
        .where(
          (p) =>
              p.cancellationRate > 0.1 || p.onTimeScore < 0.7 || p.rating < 3.0,
        )
        .toList();

    if (flagged.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text('No providers currently flagged.'),
      );
    }

    return Column(
      children: flagged.map((p) {
        String reason = '';
        Color flagColor = Colors.orange;
        IconData iconData = Icons.warning;

        if (p.cancellationRate > 0.15) {
          reason =
              'High cancellation rate (${(p.cancellationRate * 100).toStringAsFixed(0)}%)';
          flagColor = AppColors.error;
          iconData = Icons.block;
        } else if (p.onTimeScore < 0.7) {
          reason =
              'Low on-time score (${(p.onTimeScore * 100).toStringAsFixed(0)}%)';
        } else if (p.rating < 3.0) {
          reason = 'Low rating (${p.rating.toStringAsFixed(1)})';
        }

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: flagColor,
              child: Icon(iconData, color: Colors.white, size: 16),
            ),
            title: Text(p.name),
            subtitle: Text(reason),
            trailing: TextButton(
              onPressed: () {
                ToastUtils.show(context, 'Viewing ${p.name} details.');
              },
              child: const Text('Review'),
            ),
          ),
        );
      }).toList(),
    );
  }
}
