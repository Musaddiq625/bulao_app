import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/dispute_model.dart';
import 'package:bulao_app/repo/dispute_repo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminDisputeManagementView extends StatefulWidget {
  const AdminDisputeManagementView({super.key});

  @override
  State<AdminDisputeManagementView> createState() =>
      _AdminDisputeManagementViewState();
}

class _AdminDisputeManagementViewState
    extends State<AdminDisputeManagementView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DisputeRepo _disputeRepo = DisputeRepo();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dispute Management')),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('disputes')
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
              final dispute = DisputeModel.fromFirestore(
                docs[index] as DocumentSnapshot<Map<String, dynamic>>,
              );
              return _buildDisputeItem(context, dispute);
            },
          );
        },
      ),
    );
  }

  Widget _buildDisputeItem(BuildContext context, DisputeModel dispute) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F1F1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.gavel_rounded,
                  size: 24,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Dispute #${dispute.uid.substring(0, 5).toUpperCase()}',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.bookmark_border_rounded,
                          size: 14,
                          color: AppColors.textSecondary.withValues(alpha: 0.6),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Booking ID: ${dispute.bookingId}',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.8,
                              ),
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _StatusBadge(status: dispute.status),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            'Customer Complaint',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Text(
              dispute.description.isNotEmpty
                  ? dispute.description
                  : 'No description provided.',
              style: GoogleFonts.outfit(
                color: AppColors.textPrimary,
                height: 1.4,
                fontSize: 13,
              ),
            ),
          ),
          if (dispute.resolution.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.assignment_turned_in_rounded,
                        color: AppColors.success,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Resolution Note',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dispute.resolution,
                    style: GoogleFonts.outfit(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (dispute.status == DisputeStatus.open)
            if (dispute.status != DisputeStatus.resolved &&
                dispute.status != DisputeStatus.rejected) ...[
              _buildAIResolutionCard(context, dispute),
              const SizedBox(height: 20),
              Text(
                'Admin Actions',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              _buildActionButtons(context, dispute),
            ],
        ],
      ),
    );
  }

  Widget _buildAIResolutionCard(BuildContext context, DisputeModel dispute) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.15),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.accent,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'AI Resolution Advisory',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Based on sentiment analysis and historical data, AI recommends processing a partial refund or escalating if the provider history indicates repeated offenses.',
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, DisputeModel dispute) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildActionBtn(
            context,
            dispute,
            'Refund Customer',
            AppColors.success,
            Icons.monetization_on_rounded,
            () async {
              await _disputeRepo.updateDisputeResolution(
                dispute.uid,
                status: DisputeStatus.resolved,
                resolution: 'Customer fully refunded.',
              );
            },
          ),
          _buildDivider(),
          _buildActionBtn(
            context,
            dispute,
            'Partial Comp',
            Colors.amber.shade800,
            Icons.price_change_rounded,
            () async {
              await _disputeRepo.updateDisputeResolution(
                dispute.uid,
                status: DisputeStatus.resolved,
                resolution: 'Partial compensation provided.',
              );
            },
          ),
          _buildDivider(),
          _buildActionBtn(
            context,
            dispute,
            'Escalate',
            AppColors.error,
            Icons.error_outline_rounded,
            () async {
              await _disputeRepo.transferDisputeToSupport(
                dispute.uid,
                'admin_agent',
              );
            },
          ),
          _buildDivider(),
          _buildActionBtn(
            context,
            dispute,
            'Close',
            Colors.grey.shade600,
            Icons.close_rounded,
            () async {
              await _disputeRepo.updateDisputeResolution(
                dispute.uid,
                status: DisputeStatus.resolved,
                resolution: 'Closed without action.',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(
    BuildContext context,
    DisputeModel dispute,
    String title,
    Color color,
    IconData icon,
    Future<void> Function() onAction,
  ) {
    return ListTile(
      onTap: () async {
        await onAction();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              content: Text('Action "$title" executed successfully.'),
            ),
          );
        }
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 22, color: color),
      ),
      title: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: Colors.grey[300]),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: 70,
      endIndent: 20,
      color: Colors.grey.withValues(alpha: 0.1),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final DisputeStatus status;

  const _StatusBadge({required this.status});

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case DisputeStatus.open:
        color = Colors.grey;
        break;
      case DisputeStatus.underReview:
        color = AppColors.primary;
        break;
      case DisputeStatus.transferredToSupport:
        color = Colors.orange;
        break;
      case DisputeStatus.resolved:
        color = AppColors.success;
        break;
      case DisputeStatus.rejected:
        color = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _capitalize(status.name),
        style: GoogleFonts.outfit(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
