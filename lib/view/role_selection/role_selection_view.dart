import 'package:bulao_app/config/routes/route_constants.dart';
import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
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
      Navigator.pushNamed(context, RouteConstants.home);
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
      Navigator.pushNamed(context, RouteConstants.adminDashboard);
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
        onTap: () {
          HapticsUtils.mediumImpact();
          onTap();
        },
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

String _getCategoryDisplayName(ServiceCategory category) {
  switch (category) {
    case ServiceCategory.plumber:
      return 'Plumber';
    case ServiceCategory.electrician:
      return 'Electrician';
    case ServiceCategory.acTechnician:
      return 'AC Technician';
    case ServiceCategory.mechanic:
      return 'Mechanic';
    case ServiceCategory.cleaner:
      return 'Cleaner';
    case ServiceCategory.tutor:
      return 'Tutor';
    case ServiceCategory.beautician:
      return 'Beautician';
    case ServiceCategory.carpenter:
      return 'Carpenter';
    case ServiceCategory.painter:
      return 'Painter';
    case ServiceCategory.driver:
      return 'Driver';
    case ServiceCategory.applianceRepair:
      return 'Appliance Repair';
    case ServiceCategory.other:
      return 'Other';
  }
}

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
    nav.pushNamed(RouteConstants.providerDashboard);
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

                    // Group providers by their primary category
                    final grouped = <String, List<ServiceProviderModel>>{};
                    for (var p in providers) {
                      final label = p.categories.isNotEmpty
                          ? _getCategoryDisplayName(p.categories.first)
                          : 'General';
                      grouped.putIfAbsent(label, () => []).add(p);
                    }

                    final sortedCategories = grouped.keys.toList()..sort();

                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: sortedCategories.length,
                      itemBuilder: (_, catIndex) {
                        final category = sortedCategories[catIndex];
                        final categoryProviders = grouped[category]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 8,
                                top: 16,
                                bottom: 8,
                              ),
                              child: Text(
                                category.toUpperCase(),
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textSecondary,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            ...categoryProviders.map(
                              (p) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: _ProviderTile(
                                  provider: p,
                                  onTap: () => _selectProvider(p),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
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
        ? provider.categories.map((c) => _getCategoryDisplayName(c)).join(', ')
        : 'General';

    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          HapticsUtils.lightImpact();
          onTap();
        },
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
