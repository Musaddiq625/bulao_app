import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/dispute_model.dart';
import 'package:bulao_app/repo/dispute_repo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminDisputeManagementView extends StatefulWidget {
  const AdminDisputeManagementView({super.key});

  @override
  State<AdminDisputeManagementView> createState() => _AdminDisputeManagementViewState();
}

class _AdminDisputeManagementViewState extends State<AdminDisputeManagementView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DisputeRepo _disputeRepo = DisputeRepo();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dispute Management')),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('disputes')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
             return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
             return const Center(child: Text('No disputes found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final dispute = DisputeModel.fromFirestore(docs[index] as DocumentSnapshot<Map<String, dynamic>>);
              return _buildDisputeItem(context, dispute);
            },
          );
        }
      ),
    );
  }

  Widget _buildDisputeItem(BuildContext context, DisputeModel dispute) {
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDisputeDetailCard(context, dispute),
            const SizedBox(height: 16),
            if (dispute.status != DisputeStatus.resolved && dispute.status != DisputeStatus.rejected) ...[
              _buildAIResolutionCard(context, dispute),
              const SizedBox(height: 16),
              Text(
                'Admin Actions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _buildActionButtons(context, dispute),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDisputeDetailCard(BuildContext context, DisputeModel dispute) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Dispute #${dispute.uid.substring(0,5)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: dispute.status == DisputeStatus.resolved ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                dispute.status.name.toUpperCase(),
                style: TextStyle(
                  color: dispute.status == DisputeStatus.resolved ? AppColors.success : AppColors.error,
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
        Text(
          dispute.description.isNotEmpty ? dispute.description : 'No description provided.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Booking Reference:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          dispute.bookingId,
        ),
        if (dispute.resolution.isNotEmpty) ...[
           const SizedBox(height: 16),
           const Text(
             'Resolution Note:',
             style: TextStyle(fontWeight: FontWeight.bold),
           ),
           Text(
             dispute.resolution,
           ),
        ]
      ],
    );
  }

  Widget _buildAIResolutionCard(BuildContext context, DisputeModel dispute) {
    return Card(
      color: AppColors.primary.withValues(alpha: 0.1),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, color: AppColors.accent),
                const SizedBox(width: 8),
                Text(
                  'AI Recommendation',
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: AppColors.accent),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Based on sentiment analysis and historical data, AI recommends processing a partial refund or escalating if the provider history indicates repeated offenses.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, DisputeModel dispute) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildActionBtn(context, dispute, 'Refund Customer', AppColors.success, () async {
          await _disputeRepo.updateDisputeResolution(dispute.uid, status: DisputeStatus.resolved, resolution: 'Customer fully refunded.');
        }),
        _buildActionBtn(
          context,
          dispute,
          'Partial Comp',
          AppColors.secondary,
          () async {
            await _disputeRepo.updateDisputeResolution(dispute.uid, status: DisputeStatus.resolved, resolution: 'Partial compensation provided.');
          },
          isDarkText: true,
        ),
        _buildActionBtn(context, dispute, 'Escalate', AppColors.error, () async {
          await _disputeRepo.transferDisputeToSupport(dispute.uid, 'admin_agent');
        }),
        _buildActionBtn(context, dispute, 'Close', Colors.grey, () async {
           await _disputeRepo.updateDisputeResolution(dispute.uid, status: DisputeStatus.resolved, resolution: 'Closed without action.');
        }),
      ],
    );
  }

  Widget _buildActionBtn(
    BuildContext context,
    DisputeModel dispute,
    String title,
    Color color,
    Future<void> Function() onAction,
    {
    bool isDarkText = false,
  }) {
    return ElevatedButton(
      onPressed: () async {
        await onAction();
        if (context.mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Action "$title" executed for Dispute #${dispute.uid.substring(0,5)}.')));
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: isDarkText ? Colors.black : Colors.white,
      ),
      child: Text(title),
    );
  }
}
