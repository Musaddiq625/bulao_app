import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/booking_model.dart';
import 'package:bulao_app/models/dispute_model.dart';
import 'package:bulao_app/cache/admin_cache.dart';
import 'package:bulao_app/repo/user_repo.dart';
import 'package:bulao_app/repo/service_provider_repo.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminDashboardView extends StatefulWidget {
  const AdminDashboardView({super.key});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    _loadAndCacheData();
  }

  Future<void> _loadAndCacheData() async {
    try {
      final users = await UserRepo().getAllUsers();
      final providers = await ServiceProviderRepo().getServiceProviders();

      final cache = AdminCache();
      cache.clear();
      for (var u in users) {
        cache.users[u.uid] = u;
      }
      for (var p in providers) {
        cache.serviceProviders[p.uid] = p;
      }
    } catch (e) {
      debugPrint('Error caching admin data: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingData = false;
        });
      }
    }
  }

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
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
            final bookings =
                bookingSnap.data?.docs
                    .map(
                      (d) => BookingModel.fromFirestore(
                        d as DocumentSnapshot<Map<String, dynamic>>,
                      ),
                    )
                    .toList() ??
                [];
            final disputes =
                disputeSnap.data?.docs
                    .map(
                      (d) => DisputeModel.fromFirestore(
                        d as DocumentSnapshot<Map<String, dynamic>>,
                      ),
                    )
                    .toList() ??
                [];

            int activeBookings = bookings
                .where(
                  (b) =>
                      b.status == BookingStatus.confirmed ||
                      b.status == BookingStatus.inProgress,
                )
                .length;
            int failedCancelled = bookings
                .where((b) => b.status == BookingStatus.cancelled)
                .length;

            int openDisputes = disputes
                .where(
                  (d) =>
                      d.status == DisputeStatus.open ||
                      d.status == DisputeStatus.underReview ||
                      d.status == DisputeStatus.transferredToSupport,
                )
                .length;

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1.5,
                        child: _buildOverviewCard(
                          'Active Bookings',
                          activeBookings.toString(),
                          AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1.5,
                        child: _buildOverviewCard(
                          'Open Disputes',
                          openDisputes.toString(),
                          AppColors.error.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: AspectRatio(
                    aspectRatio: 3.15,
                    child: _buildOverviewCard(
                      'Failed / Cancelled',
                      failedCancelled.toString(),
                      Colors.orange.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMinimalTile(
            context,
            'Conflict Resolution',
            Icons.gavel_rounded,
            () => Navigator.pushNamed(
              context,
              RouteConstants.adminDisputeManagement,
            ),
            iconColor: AppColors.accent,
            subtitle: 'Manage active disputes and complaints',
          ),
          _buildDivider(),
          _buildMinimalTile(
            context,
            'Booking Oversight',
            Icons.receipt_long_rounded,
            () => Navigator.pushNamed(
              context,
              RouteConstants.adminBookingOversight,
            ),
            iconColor: Colors.orange,
            subtitle: 'Monitor booking lifecycle and logs',
          ),
        ],
      ),
    );
  }

  Widget _buildMinimalTile(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap, {
    Color? iconColor,
    String? subtitle,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 22, color: iconColor ?? AppColors.textPrimary),
      ),
      title: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: AppColors.textSecondary.withValues(alpha: 0.7),
              ),
            )
          : null,
      trailing: Icon(Icons.chevron_right_rounded, color: Colors.grey),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: 80,
      endIndent: 24,
      color: Colors.grey.withValues(alpha: 0.05),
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
          stream: _firestore
              .collection('disputes')
              .where('support_transferred', isEqualTo: true)
              .where('status', isNotEqualTo: DisputeStatus.resolved.name)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final escalations =
                snapshot.data?.docs
                    .map(
                      (d) => DisputeModel.fromFirestore(
                        d as DocumentSnapshot<Map<String, dynamic>>,
                      ),
                    )
                    .toList() ??
                [];

            if (escalations.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 32,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.02),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 40,
                      color: AppColors.success.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'System is stable. No active emergency escalations.',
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

            return Column(
              children: escalations.map((d) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.2),
                      width: 1.5,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'Dispute #${d.uid.substring(0, 5).toUpperCase()} Escalated',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Action required: Support agent review',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.error,
                    ),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        RouteConstants.adminDisputeManagement,
                      );
                    },
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
