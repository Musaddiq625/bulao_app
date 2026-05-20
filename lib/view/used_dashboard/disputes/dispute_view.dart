import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/models/dispute_model.dart';
import 'package:bulao_app/view_model/controllers/dispute_controller.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DisputeView extends StatefulWidget {
  const DisputeView({super.key});

  @override
  State<DisputeView> createState() => _DisputeViewState();
}

class _DisputeViewState extends State<DisputeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<SessionController>(
        context,
        listen: false,
      ).userModel;
      if (user.uid.isNotEmpty) {
        Provider.of<DisputeController>(
          context,
          listen: false,
        ).fetchUserDisputes(user.uid);
      }
    });
  }

  // void _createNewDispute() {
  //   final user = Provider.of<SessionController>(
  //     context,
  //     listen: false,
  //   ).userModel;
  //   if (user.uid.isEmpty) return;

  //   final newDispute = DisputeModel(
  //     bookingId:
  //         'BK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  //     userId: user.uid,
  //     providerId: 'PV-AUTO',
  //     raisedBy: DisputeRaisedBy.user,
  //     title: 'Auto-Generated Dispute',
  //     description:
  //         'This is a sample dispute created via the action button for testing purposes.',
  //     status: DisputeStatus.open,
  //     type: DisputeType.other,
  //     createdAt: DateTime.now(),
  //   );

  //   Provider.of<DisputeController>(
  //     context,
  //     listen: false,
  //   ).createDispute(newDispute);
  // }

  @override
  Widget build(BuildContext context) {
    return Consumer<DisputeController>(
      builder: (context, disputeController, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          // floatingActionButton: FloatingActionButton(
          //   onPressed: _createNewDispute,
          //   backgroundColor: AppColors.primary,
          //   elevation: 8,
          //   shape: RoundedRectangleBorder(
          //     borderRadius: BorderRadius.circular(20),
          //   ),
          //   child: disputeController.isLoading
          //       ? const SizedBox(
          //           width: 24,
          //           height: 24,
          //           child: CircularProgressIndicator(
          //             color: Colors.white,
          //             strokeWidth: 2,
          //           ),
          //         )
          //       : const Icon(Icons.add_moderator_rounded, color: Colors.white),
          // ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                final user = Provider.of<SessionController>(
                  context,
                  listen: false,
                ).userModel;
                if (user.uid.isNotEmpty) {
                  await disputeController.fetchUserDisputes(user.uid);
                }
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 16.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopBar(context),
                      const SizedBox(height: 32),
                      _buildSectionHeader('RESOLUTION CENTER'),
                      const SizedBox(height: 8),
                      Text(
                        'Active Disputes',
                        style: GoogleFonts.outfit(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (disputeController.isLoading &&
                          disputeController.disputes.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 100),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (disputeController.disputes.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 100),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.gavel_rounded,
                                  size: 64,
                                  color: AppColors.textHint.withValues(
                                    alpha: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No disputes found',
                                  style: GoogleFonts.outfit(
                                    fontSize: 16,
                                    color: AppColors.textHint,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...disputeController.disputes.map(
                          (d) => _DisputeCard(dispute: d),
                        ),
                      const SizedBox(height: 80), // Space for FAB
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () {
            HapticsUtils.lightImpact();
            Navigator.pop(context);
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Text(
          'Support',
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 42),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary.withValues(alpha: 0.5),
        letterSpacing: 1.5,
      ),
    );
  }
}

class _DisputeCard extends StatelessWidget {
  final DisputeModel dispute;

  const _DisputeCard({required this.dispute});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(dispute.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon + IDs
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getStatusIcon(dispute.status),
                  size: 24,
                  color: statusColor,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '#${dispute.uid}',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Booking: ${dispute.bookingId}',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textHint.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Type Chip + Date
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  dispute.type.name.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${dispute.createdAt.day}/${dispute.createdAt.month}/${dispute.createdAt.year}',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  color: AppColors.textHint,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Title & Description
          Text(
            dispute.title,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            dispute.description,
            style: GoogleFonts.outfit(
              fontSize: 15,
              color: AppColors.textSecondary,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),

          // Resolution Section
          if (dispute.resolution.isNotEmpty) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.greenAccent.withValues(alpha: 0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'RESOLUTION',
                        style: GoogleFonts.outfit(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.green[700],
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dispute.resolution,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      color: Colors.green[900],
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Agent Section
          if (dispute.supportAgentId.isNotEmpty &&
              dispute.status == DisputeStatus.transferredToSupport) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.support_agent_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Agent ${dispute.supportAgentId} is handling your case',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Footer: Status + Risk
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CURRENT STATUS',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textHint.withValues(alpha: 0.5),
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dispute.status.name
                        .replaceAll(RegExp(r'(?=[A-Z])'), ' ')
                        .toUpperCase(),
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
              if (dispute.riskScore > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.analytics_rounded,
                        size: 18,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${(dispute.riskScore * 100).toInt()}% RISK',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(DisputeStatus status) {
    switch (status) {
      case DisputeStatus.open:
        return Icons.door_front_door_outlined;
      case DisputeStatus.underReview:
        return Icons.search_rounded;
      case DisputeStatus.transferredToSupport:
        return Icons.support_agent_rounded;
      case DisputeStatus.resolved:
        return Icons.check_circle_outline_rounded;
      case DisputeStatus.rejected:
        return Icons.cancel_outlined;
    }
  }

  Color _getStatusColor(DisputeStatus status) {
    switch (status) {
      case DisputeStatus.open:
        return Colors.blueAccent;
      case DisputeStatus.underReview:
        return Colors.orangeAccent;
      case DisputeStatus.transferredToSupport:
        return Colors.purpleAccent;
      case DisputeStatus.resolved:
        return Colors.greenAccent;
      case DisputeStatus.rejected:
        return Colors.redAccent;
    }
  }
}
