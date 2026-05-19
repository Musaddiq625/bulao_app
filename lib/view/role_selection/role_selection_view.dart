import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/repo/service_provider_repo.dart';
import 'package:bulao_app/view_model/controllers/location_controller.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class RoleSelectionView extends StatelessWidget {
  const RoleSelectionView({super.key});

  // ─── Customer ──────────────────────────────────────────────────────────────

  Future<void> _continueAsCustomer(BuildContext context) async {
    final session = context.read<SessionController>();
    final location = context.read<LocationController>();

    await session.initAsCustomer();

    if (context.mounted) {
      // Kick off location in background (same as before)
      location.fetchUserLocation(context, session);
      Navigator.pushNamedAndRemoveUntil(
        context,
        RouteConstants.home,
        (route) => false,
      );
    }
  }

  // ─── Provider bottom sheet ─────────────────────────────────────────────────

  void _showProviderSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ProviderSelectionSheet(),
    );
  }

  // ─── Admin ─────────────────────────────────────────────────────────────────

  Future<void> _continueAsAdmin(BuildContext context) async {
    await context.read<SessionController>().initAsAdmin();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        RouteConstants.adminDashboard,
        (route) => false,
      );
    }
  }

  // ─── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Welcome to Bulao',
                style: GoogleFonts.outfit(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Choose your role to continue',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 52),

              // Customer
              _RoleCard(
                icon: Icons.person_outline_rounded,
                title: 'Continue as Customer',
                subtitle: 'Find and book home services',
                color: AppColors.primary,
                onTap: () => _continueAsCustomer(context),
              ),
              const SizedBox(height: 16),

              // Provider
              _RoleCard(
                icon: Icons.work_outline_rounded,
                title: 'Continue as Provider',
                subtitle: 'Manage bookings & earnings',
                color: AppColors.secondary,
                onTap: () => _showProviderSheet(context),
              ),
              const SizedBox(height: 16),

              // Admin
              _RoleCard(
                icon: Icons.admin_panel_settings_outlined,
                title: 'Continue as Admin',
                subtitle: 'Disputes, oversight & analytics',
                color: AppColors.accent.withValues(alpha: 0.1),
                onTap: () => _continueAsAdmin(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Role Card ──────────────────────────────────────────────────────────────

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: AppColors.textPrimary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Provider Selection Bottom Sheet ────────────────────────────────────────

class _ProviderSelectionSheet extends StatefulWidget {
  const _ProviderSelectionSheet();

  @override
  State<_ProviderSelectionSheet> createState() =>
      _ProviderSelectionSheetState();
}

class _ProviderSelectionSheetState extends State<_ProviderSelectionSheet> {
  final ServiceProviderRepo _repo = ServiceProviderRepo();

  late Future<List<ServiceProviderModel>> _providersFuture;

  @override
  void initState() {
    super.initState();
    _providersFuture = _repo.getServiceProviders();
  }

  Future<void> _selectProvider(ServiceProviderModel provider) async {
    final nav = Navigator.of(context);
    nav.pop(); // close sheet first
    await context.read<SessionController>().initAsProvider(provider);
    nav.pushNamedAndRemoveUntil(
      RouteConstants.providerDashboard,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // Handle
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    const Icon(
                      Icons.work_outline_rounded,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Select Provider Account',
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Tap a provider to continue as them',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),

              // Provider list
              Expanded(
                child: FutureBuilder<List<ServiceProviderModel>>(
                  future: _providersFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Failed to load providers.\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      );
                    }
                    final providers = snapshot.data ?? [];
                    if (providers.isEmpty) {
                      return Center(
                        child: Text(
                          'No providers found in Firestore.',
                          style: GoogleFonts.outfit(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    }
                    return ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: providers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => _ProviderTile(
                        provider: providers[i],
                        onTap: () => _selectProvider(providers[i]),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Provider Tile ───────────────────────────────────────────────────────────

class _ProviderTile extends StatelessWidget {
  final ServiceProviderModel provider;
  final VoidCallback onTap;

  const _ProviderTile({required this.provider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final categoryLabel = provider.categories.isNotEmpty
        ? provider.categories
              .map(
                (c) => c.name
                    .replaceAllMapped(RegExp(r'[A-Z]'), (m) => ' ${m.group(0)}')
                    .trim()
                    .split(' ')
                    .map(
                      (w) => w.isEmpty
                          ? ''
                          : '${w[0].toUpperCase()}${w.substring(1)}',
                    )
                    .join(' '),
              )
              .join(', ')
        : 'General';

    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Avatar
              ClipOval(
                child: Image.network(
                  provider.profileImage,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 52,
                    height: 52,
                    color: AppColors.primary,
                    child: const Icon(Icons.person, color: AppColors.accent),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.name,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if ((provider.businessName ?? '').isNotEmpty)
                      Text(
                        provider.businessName!,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            categoryLabel,
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          provider.rating.toStringAsFixed(1),
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
