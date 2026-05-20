import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:bulao_app/view/provider_dashboard/profile/simple_map_picker_view.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/utils/toast_utils.dart';

class ProviderSettingsView extends StatefulWidget {
  const ProviderSettingsView({super.key});

  @override
  State<ProviderSettingsView> createState() => _ProviderSettingsViewState();
}

class _ProviderSettingsViewState extends State<ProviderSettingsView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _basePriceController;
  late TextEditingController _hourlyRateController;
  bool _emergencyAvailable = false;
  double? _latitude;
  double? _longitude;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<SessionController>(
      context,
      listen: false,
    ).providerModel;
    _basePriceController = TextEditingController(
      text: provider?.basePrice.toString() ?? '0',
    );
    _hourlyRateController = TextEditingController(
      text: provider?.hourlyRate.toString() ?? '0',
    );
    _emergencyAvailable = provider?.emergencyAvailable ?? false;
    _latitude = provider?.latitude;
    _longitude = provider?.longitude;
  }

  @override
  void dispose() {
    _basePriceController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
        });
        if (mounted) {
          ToastUtils.show(context, 'Location updated to current position');
        }
      } else {
        if (mounted) {
          ToastUtils.show(context, 'Location permission denied', isError: true);
        }
      }
    } catch (e) {
      if (mounted) {
        ToastUtils.show(context, 'Error getting location: $e', isError: true);
      }
    } finally {
      setState(() => _isLocating = false);
    }
  }

  Future<void> _pickFromMap() async {
    final initialLatLng = _latitude != null && _longitude != null
        ? LatLng(_latitude!, _longitude!)
        : const LatLng(33.6844, 73.0479); // Default to Islamabad

    final LatLng? result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            SimpleMapPickerView(initialLocation: initialLatLng),
      ),
    );

    if (result != null) {
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
      });
      if (mounted) {
        ToastUtils.show(context, 'Location selected from map');
      }
    }
  }

  Future<void> _saveSettings() async {
    HapticsUtils.mediumImpact();
    if (_formKey.currentState!.validate()) {
      final session = Provider.of<SessionController>(context, listen: false);
      await session.updateProviderDetails(
        emergencyAvailable: _emergencyAvailable,
        basePrice: double.tryParse(_basePriceController.text) ?? 0,
        hourlyRate: double.tryParse(_hourlyRateController.text) ?? 0,
        latitude: _latitude,
        longitude: _longitude,
      );
      if (mounted) {
        ToastUtils.show(context, 'Settings saved successfully');
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            'Account Settings',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: AppColors.textPrimary,
        ),
        body: Consumer<SessionController>(
          builder: (context, session, child) {
            if (session.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Pricing Details'),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _basePriceController,
                      label: 'Base Price (Rs.)',
                      icon: Icons.money_rounded,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      controller: _hourlyRateController,
                      label: 'Hourly Rate (Rs.)',
                      icon: Icons.timer_rounded,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 32),
                    _buildSectionTitle('Service Preferences'),
                    const SizedBox(height: 16),
                    _buildSwitchTile(
                      title: 'Emergency Service Available',
                      subtitle:
                          'Show as available for immediate emergency requests',
                      value: _emergencyAvailable,
                      onChanged: (val) {
                        HapticsUtils.lightImpact();
                        setState(() => _emergencyAvailable = val);
                      },
                      icon: Icons.emergency_rounded,
                    ),
                    const SizedBox(height: 32),
                    _buildSectionTitle('Service Location'),
                    const SizedBox(height: 16),
                    _buildLocationCard(),
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _saveSettings,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Save Changes',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary.withValues(alpha: 0.6),
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.outfit(fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.accent),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.accent, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Required';
        if (double.tryParse(value) == null) return 'Invalid number';
        return null;
      },
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.accent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.location_on_rounded, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Set Location',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      _latitude != null && _longitude != null
                          ? '${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}'
                          : 'Not set',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLocating ? null : () {
                    HapticsUtils.lightImpact();
                    _getCurrentLocation();
                  },
                  icon: _isLocating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(
                    _isLocating ? 'Locating...' : 'Current',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: AppColors.accent),
                    foregroundColor: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticsUtils.lightImpact();
                    _pickFromMap();
                  },
                  icon: const Icon(Icons.map_rounded, size: 18),
                  label: Text(
                    'Pick from Map',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: AppColors.success),
                    foregroundColor: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
