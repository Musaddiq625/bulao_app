import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/components/network_image_widget.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/dispute_model.dart';
import 'package:bulao_app/models/user_model.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/utils/toast_utils.dart';

import 'package:bulao_app/view_model/controllers/dispute_controller.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  // Support Email
  final String _supportEmail = 'support@bulao.app';
  final String _privacyUrl = 'https://bulao.app/privacy-policy';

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

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      query: 'subject=Support Request from Bulao App',
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (mounted) {
        ToastUtils.show(context, 'Could not launch email app', isError: true);
      }
    }
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ToastUtils.show(context, 'Could not launch browser', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<SessionController, DisputeController>(
      builder: (context, sessionController, disputeController, child) {
        final user = sessionController.userModel;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopBar(),
                    const SizedBox(height: 32),
                    _buildProfileHeader(user),
                    const SizedBox(height: 36),
                    _buildRatingCard(user),
                    const SizedBox(height: 32),
                    _buildSectionHeader('ACTIVITY'),
                    const SizedBox(height: 16),
                    _buildActivityCard(user),
                    const SizedBox(height: 32),
                    _buildSectionHeader('RESOLUTION CENTER'),
                    const SizedBox(height: 16),
                    _buildDisputeCard(disputeController),
                    const SizedBox(height: 32),
                    _buildSectionHeader('SUPPORT'),
                    const SizedBox(height: 16),
                    _buildSupportCard(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar() {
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
          'My Profile',
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: () {
            HapticsUtils.heavyImpact();
            Navigator.pushNamedAndRemoveUntil(
              context,
              RouteConstants.roleSelection,
              (route) => false,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.logout_rounded,
              size: 18,
              color: AppColors.error,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: NetworkImageWidget(
              imageUrl: user.profileImage,
              width: 108,
              height: 108,
              isCircle: true,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            user.name,
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user.phone,
            style: GoogleFonts.outfit(
              fontSize: 15,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingCard(UserModel user) {
    String statusTitle = 'Trusted Customer';
    String statusSubtitle = 'Consistency Score: 92%';
    Color cardColor = AppColors.secondary;

    if (user.userRating >= 4.5) {
      statusTitle = 'Top Rated Customer';
      statusSubtitle = 'Exemplary Service History';
      cardColor = AppColors.secondary;
    } else if (user.userRating >= 3.5) {
      statusTitle = 'Trusted Customer';
      statusSubtitle = 'Good Standing Account';
      cardColor = AppColors.primary.withValues(alpha: 0.8);
    } else {
      statusTitle = 'Attention Required';
      statusSubtitle = 'Limited Account Access';
      cardColor = AppColors.error.withValues(alpha: 0.8);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: cardColor.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.star_rounded,
              color: Colors.orangeAccent,
              size: 30,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusTitle,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  statusSubtitle,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: AppColors.textPrimary.withValues(alpha: 0.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            user.userRating.toString(),
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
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

  Widget _buildActivityCard(UserModel user) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          _buildMinimalTile(
            'My Bookings',
            Icons.history_rounded,
            () {
              HapticsUtils.lightImpact();
              Navigator.pushNamed(context, RouteConstants.bookings);
            },
          ),
          _buildDivider(),
          _buildMinimalTile(
            'Current Location',
            Icons.location_on_rounded,
            () {},
            trailing: Text(
              '${user.latitude.toStringAsFixed(2)}, ${user.longitude.toStringAsFixed(2)}',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisputeCard(DisputeController disputeController) {
    final activeDisputes = disputeController.disputes
        .where(
          (d) =>
              d.status != DisputeStatus.resolved &&
              d.status != DisputeStatus.rejected,
        )
        .length;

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
            'Open Disputes',
            Icons.gavel_rounded,
            () {
              HapticsUtils.lightImpact();
              Navigator.pushNamed(context, RouteConstants.disputes);
            },
            iconColor: activeDisputes > 0
                ? AppColors.error
                : AppColors.textPrimary,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: activeDisputes > 0
                    ? AppColors.error.withValues(alpha: 0.1)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$activeDisputes Active',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  color: activeDisputes > 0
                      ? AppColors.error
                      : AppColors.textHint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          _buildDivider(),
          _buildMinimalTile(
            'File a Dispute',
            Icons.report_gmailerrorred_rounded,
            () {
              HapticsUtils.lightImpact();
              Navigator.pushNamed(context, RouteConstants.chat);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard() {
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
            'Help Center',
            Icons.help_center_rounded,
            () {
              HapticsUtils.lightImpact();
              _launchEmail();
            },
          ),
          _buildDivider(),
          _buildMinimalTile(
            'Privacy & Terms',
            Icons.shield_rounded,
            () {
              HapticsUtils.lightImpact();
              _launchUrl(_privacyUrl);
            },
          ),
          _buildDivider(),
          _buildMinimalTile('Sign Out', Icons.logout_rounded, () {
            HapticsUtils.heavyImpact();
            Navigator.pushNamedAndRemoveUntil(
              context,
              RouteConstants.roleSelection,
              (route) => false,
            );
          }, iconColor: AppColors.error),
        ],
      ),
    );
  }

  Widget _buildMinimalTile(
    String title,
    IconData icon,
    VoidCallback onTap, {
    Widget? trailing,
    Color? iconColor,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
      trailing:
          trailing ??
          Icon(Icons.chevron_right_rounded, color: Colors.grey[300]),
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
}
