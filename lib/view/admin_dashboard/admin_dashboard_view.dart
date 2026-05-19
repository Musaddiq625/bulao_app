import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/models/dispute_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminDashboardView extends StatefulWidget {
  const AdminDashboardView({super.key});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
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
            _buildSystemOverview(),
            const SizedBox(height: 24),
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _buildActionGrid(context),
            const SizedBox(height: 24),
            _buildAlertsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'System Overview',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: _firestore.collection('bookings').snapshots(),
          builder: (context, bookingSnap) {
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('disputes').snapshots(),
              builder: (context, disputeSnap) {
                // If nested stream approach is too nested, we can just process them inside.
                return const SizedBox.shrink();
              }
            );
            return const SizedBox.shrink();
          }
        ),
        // A better approach is using multiple StreamBuilders without deep nesting the UI
        _buildStatsDashboard(),
      ],
    );
  }

  Widget _buildStatsDashboard() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('bookings').snapshots(),
      builder: (context, bookingSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: _firestore.collection('disputes').snapshots(),
          builder: (context, disputeSnap) {
            
            final bookings = bookingSnap.data?.docs.map((d) => BookingModel.fromFirestore(d as DocumentSnapshot<Map<String, dynamic>>)).toList() ?? [];
            final disputes = disputeSnap.data?.docs.map((d) => DisputeModel.fromFirestore(d as DocumentSnapshot<Map<String, dynamic>>)).toList() ?? [];

            int activeBookings = bookings.where((b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.inProgress).length;
            int failedCancelled = bookings.where((b) => b.status == BookingStatus.cancelled).length;
            
            int openDisputes = disputes.where((d) => d.status == DisputeStatus.open || d.status == DisputeStatus.underReview || d.status == DisputeStatus.transferredToSupport).length;
            int providerAlerts = disputes.where((d) => d.raisedBy == DisputeRaisedBy.provider).length;

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildOverviewCard(
                        'Active Bookings',
                        activeBookings.toString(),
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildOverviewCard(
                        'Open Disputes',
                        openDisputes.toString(),
                        AppColors.error.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildOverviewCard(
                        'Failed / Cancelled',
                        failedCancelled.toString(),
                        Colors.orange.withValues(alpha: 0.2),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildOverviewCard(
                        'Provider Alerts',
                        providerAlerts.toString(),
                        AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }
        );
      }
    );
  }

  Widget _buildOverviewCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 2.5,
      children: [
        _buildActionBtn(
          context,
          'Manage Disputes',
          Icons.gavel,
          RouteConstants.adminDisputeManagement,
        ),
      ],
    );
  }

  Widget _buildActionBtn(
    BuildContext context,
    String title,
    IconData icon,
    String route,
  ) {
    return ElevatedButton.icon(
      onPressed: () => Navigator.pushNamed(context, route),
      icon: Icon(icon, color: Colors.white, size: 20),
      label: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.textPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }

  Widget _buildAlertsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.error),
            const SizedBox(width: 8),
            Text(
              'Emergency Escalations',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: AppColors.error),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: _firestore.collection('disputes')
            .where('support_transferred', isEqualTo: true)
            .where('status', isNotEqualTo: DisputeStatus.resolved.name)
            .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final escalations = snapshot.data?.docs.map((d) => DisputeModel.fromFirestore(d as DocumentSnapshot<Map<String, dynamic>>)).toList() ?? [];
            
            if (escalations.isEmpty) {
              return Card(
                color: AppColors.success.withValues(alpha: 0.1),
                child: const ListTile(
                  title: Text('No active emergency escalations.'),
                ),
              );
            }

            return Column(
              children: escalations.map((d) {
                return Card(
                  color: AppColors.error.withValues(alpha: 0.05),
                  child: ListTile(
                    title: Text(
                      'Dispute #${d.uid.substring(0,5)} Escalated',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Type: ${d.type.name} - Action Required by Support Agent'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pushNamed(context, RouteConstants.adminDisputeManagement);
                    },
                  ),
                );
              }).toList(),
            );
          }
        ),
      ],
    );
  }
}
