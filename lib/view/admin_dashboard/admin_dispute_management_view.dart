import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AdminDisputeManagementView extends StatelessWidget {
  const AdminDisputeManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dispute Management')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDisputeDetailCard(context),
            const SizedBox(height: 24),
            _buildAIResolutionCard(context),
            const SizedBox(height: 24),
            Text(
              'Admin Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDisputeDetailCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dispute #9012',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Open',
                    style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            const Text(
              'Customer Complaint:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text(
              'Provider did not clean up after the repair, left a mess on the carpet.',
            ),
            const SizedBox(height: 16),
            const Text(
              'Provider Response:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text(
              'I cleaned up the main area but didn\'t have a vacuum for the small dust. I apologized to the customer.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIResolutionCard(BuildContext context) {
    return Card(
      color: AppColors.primary.withOpacity(0.3),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, color: AppColors.accent),
                const SizedBox(width: 8),
                Text(
                  'AI Recommended Resolution',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: AppColors.accent),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '• Confidence Score: 85%',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              '• Recommendation: Issue a 10% partial refund to the customer for inconvenience. Send a formal warning to the provider regarding cleanup standards.',
            ),
            const SizedBox(height: 8),
            const Text(
              '• Reasoning: Provider admitted fault regarding cleanup. Past provider history is clean, so suspension is unnecessary.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildActionBtn(context, 'Refund Customer', AppColors.success),
        _buildActionBtn(
          context,
          'Partial Compensation',
          AppColors.secondary,
          isDarkText: true,
        ),
        _buildActionBtn(context, 'Warn Provider', Colors.orange),
        _buildActionBtn(context, 'Escalate', AppColors.error),
        _buildActionBtn(context, 'Close Dispute', Colors.grey),
      ],
    );
  }

  Widget _buildActionBtn(
    BuildContext context,
    String title,
    Color color, {
    bool isDarkText = false,
  }) {
    return ElevatedButton(
      onPressed: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Action "$title" executed.')));
        Navigator.pop(context);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: isDarkText ? Colors.black : Colors.white,
      ),
      child: Text(title),
    );
  }
}
