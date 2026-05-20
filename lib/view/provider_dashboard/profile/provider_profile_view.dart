import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/components/network_image_widget.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/utils/toast_utils.dart';

class ProviderProfileView extends StatefulWidget {
  const ProviderProfileView({super.key});

  @override
  State<ProviderProfileView> createState() => _ProviderProfileViewState();
}

class _ProviderProfileViewState extends State<ProviderProfileView> {
  final String _supportEmail = 'support@bulao.app';
  final String _privacyUrl = 'https://bulao.app/privacy-policy';

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      query: 'subject=Support Request from Bulao Provider App',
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
    return Consumer<SessionController>(
      builder: (context, sessionController, child) {
        final provider = sessionController.providerModel;

        if (provider == null) {
          return const Scaffold(
            body: Center(child: Text('Provider not loaded')),
          );
        }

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
                    _buildProfileHeader(provider),
                    const SizedBox(height: 36),
                    _buildRatingCard(provider),
                    const SizedBox(height: 32),
                    _buildSectionHeader('MANAGEMENT'),
                    const SizedBox(height: 16),
                    _buildManagementCard(),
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
          'Provider Profile',
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: () {
            HapticsUtils.heavyImpact();
            Provider.of<SessionController>(
              context,
              listen: false,
            ).clearSession();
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

  Widget _buildProfileHeader(ServiceProviderModel provider) {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: NetworkImageWidget(
              imageUrl: provider.profileImage,
              width: 108,
              height: 108,
              isCircle: true,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            provider.name,
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            provider.phone,
            style: GoogleFonts.outfit(
              fontSize: 15,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (provider.businessName != null) ...[
            const SizedBox(height: 4),
            Text(
              provider.businessName!,
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingCard(ServiceProviderModel provider) {
    String statusTitle = 'Verified Provider';
    String statusSubtitle =
        'Reliability Score: ${(provider.reliabilityScore * 100).toInt()}%';
    Color cardColor = AppColors.accent;

    if (provider.rating >= 4.5) {
      statusTitle = 'Top Rated Pro';
      statusSubtitle = 'Exceptional Service Quality';
    } else if (provider.rating >= 3.5) {
      statusTitle = 'Trusted Partner';
      statusSubtitle = 'Good Performance Record';
    } else {
      statusTitle = 'Needs Improvement';
      statusSubtitle = 'Check performance metrics';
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
                    color: Colors.white,
                  ),
                ),
                Text(
                  statusSubtitle,
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            provider.rating.toStringAsFixed(1),
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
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

  Widget _buildManagementCard() {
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
            'Account Settings',
            Icons.settings_suggest_rounded,
            () {
              HapticsUtils.lightImpact();
              Navigator.pushNamed(context, RouteConstants.providerSettings);
            },
          ),
          _buildDivider(),
          _buildMinimalTile(
            'Availability',
            Icons.calendar_month_rounded,
            () {
              HapticsUtils.lightImpact();
              Navigator.pushNamed(context, RouteConstants.providerAvailability);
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
            'Help & Support',
            Icons.help_center_rounded,
            () {
              HapticsUtils.lightImpact();
              _launchEmail();
            },
          ),
          _buildDivider(),
          _buildMinimalTile(
            'Privacy Policy',
            Icons.shield_rounded,
            () {
              HapticsUtils.lightImpact();
              _launchUrl(_privacyUrl);
            },
          ),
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
