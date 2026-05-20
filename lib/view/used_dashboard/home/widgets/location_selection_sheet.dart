import 'package:bulao_app/config/theme/app_theme.dart';
import 'package:bulao_app/utils/haptics_utils.dart';
import 'package:bulao_app/view_model/controllers/location_controller.dart';
import 'package:bulao_app/view_model/services/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:geocoding/geocoding.dart';

class LocationSelectionSheet extends StatefulWidget {
  final bool startWithMap;
  const LocationSelectionSheet({super.key, this.startWithMap = false});

  static Future<void> show(
    BuildContext context, {
    bool startWithMap = false,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LocationSelectionSheet(startWithMap: startWithMap),
    );
  }

  @override
  State<LocationSelectionSheet> createState() => _LocationSelectionSheetState();
}

class _LocationSelectionSheetState extends State<LocationSelectionSheet> {
  bool _showMap = false;
  LatLng? _selectedLatLng;
  String _previewAddress = 'Tapping on map will load address...';
  bool _isReversingGeocode = false;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _showMap = widget.startWithMap;
    final locationController = Provider.of<LocationController>(
      context,
      listen: false,
    );
    // Initialize with current coordinates if they exist
    if (locationController.latitude != 0 && locationController.longitude != 0) {
      _selectedLatLng = LatLng(
        locationController.latitude,
        locationController.longitude,
      );
      _previewAddress = locationController.currentAddress.isNotEmpty
          ? locationController.currentAddress
          : 'Current selected point';
    } else {
      // Default to Islamabad coordinates
      _selectedLatLng = const LatLng(33.6844, 73.0479);
    }
  }

  // Perform a quick reverse geocode to show address preview in map mode
  Future<void> _updateAddressPreview(LatLng latLng) async {
    setState(() {
      _isReversingGeocode = true;
      _previewAddress = 'Resolving address...';
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        final street = place.street ?? '';
        final locality = place.locality ?? place.subAdministrativeArea ?? '';
        final country = place.country ?? '';
        setState(() {
          _previewAddress =
              '$street${street.isNotEmpty ? ", " : ""}$locality${locality.isNotEmpty ? ", " : ""}$country';
          if (_previewAddress.trim().isEmpty) {
            _previewAddress =
                'Coordinates: ${latLng.latitude.toStringAsFixed(4)}, ${latLng.longitude.toStringAsFixed(4)}';
          }
        });
      } else {
        setState(() {
          _previewAddress =
              'Coordinates: ${latLng.latitude.toStringAsFixed(4)}, ${latLng.longitude.toStringAsFixed(4)}';
        });
      }
    } catch (e) {
      setState(() {
        _previewAddress =
            'Coordinates: ${latLng.latitude.toStringAsFixed(4)}, ${latLng.longitude.toStringAsFixed(4)}';
      });
    } finally {
      setState(() {
        _isReversingGeocode = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Container(
      height: _showMap ? mediaQuery.size.height * 0.85 : null,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _showMap ? _buildMapPicker() : _buildSelectionOptions(),
        ),
      ),
    );
  }

  Widget _buildSelectionOptions() {
    final locationController = Provider.of<LocationController>(
      context,
      listen: false,
    );
    final sessionController = Provider.of<SessionController>(
      context,
      listen: false,
    );

    return SafeArea(
      key: const ValueKey('options_view'),
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Set Your Location',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose how you want to update your address',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            // Option 1: Use Current Location
            InkWell(
              onTap: () async {
                HapticsUtils.lightImpact();
                Navigator.pop(context); // Close bottom sheet
                // Trigger GPS Fetch
                await locationController.fetchUserLocation(
                  context,
                  sessionController,
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.my_location_rounded,
                        color: AppColors.accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Use Current Location',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Fetch coordinates via device GPS',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w400,
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textHint,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Option 2: Choose from Map
            InkWell(
              onTap: () {
                HapticsUtils.lightImpact();
                setState(() {
                  _showMap = true;
                });
                if (_selectedLatLng != null) {
                  _updateAddressPreview(_selectedLatLng!);
                }
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.map_rounded,
                        color: AppColors.success,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Choose from Map',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manually tap and pick any location on map',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.w400,
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textHint,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPicker() {
    final locationController = Provider.of<LocationController>(
      context,
      listen: false,
    );
    final sessionController = Provider.of<SessionController>(
      context,
      listen: false,
    );
    final initialCenter = _selectedLatLng ?? const LatLng(33.6844, 73.0479);

    return Scaffold(
      key: const ValueKey('map_view'),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: initialCenter,
              zoom: 14.0,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onTap: (latLng) {
              HapticsUtils.selectionClick();
              setState(() {
                _selectedLatLng = latLng;
              });
              _updateAddressPreview(latLng);
              _mapController?.animateCamera(CameraUpdate.newLatLng(latLng));
            },
            markers: _selectedLatLng != null
                ? {
                    Marker(
                      markerId: const MarkerId('selected_location'),
                      position: _selectedLatLng!,
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueViolet,
                      ),
                    ),
                  }
                : {},
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            zoomGesturesEnabled: true,
            scrollGesturesEnabled: true,
            tiltGesturesEnabled: true,
            rotateGesturesEnabled: true,
            gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
              Factory<OneSequenceGestureRecognizer>(
                () => EagerGestureRecognizer(),
              ),
            },
          ),
          // Top Header Action Bar
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    HapticsUtils.lightImpact();
                    setState(() {
                      _showMap = false;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.black87,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      'Tap on map to select coordinates',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Current Location Button (Google Maps style)
          Positioned(
            bottom: 200,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'current_location_button',
              mini: false,
              onPressed: () async {
                // Get current location from controller
                await locationController.fetchUserLocation(
                  context,
                  sessionController,
                );
                // Animate map to current location
                if (locationController.latitude != 0 &&
                    locationController.longitude != 0) {
                  final currentLatLng = LatLng(
                    locationController.latitude,
                    locationController.longitude,
                  );
                  _mapController?.animateCamera(
                    CameraUpdate.newLatLngZoom(currentLatLng, 16.0),
                  );
                  setState(() {
                    _selectedLatLng = currentLatLng;
                  });
                  _updateAddressPreview(currentLatLng);
                }
              },
              backgroundColor: Colors.white,
              elevation: 4,
              shape: const CircleBorder(),
              child: const Icon(
                Icons.my_location_rounded,
                color: Colors.blue,
                size: 24,
              ),
            ),
          ),
          // Floating Bottom Panel
          Positioned(
            bottom: 24,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.pin_drop_rounded,
                        color: Colors.deepPurple[400],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Selected Address',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.grey[500],
                        ),
                      ),
                      const Spacer(),
                      if (_isReversingGeocode)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.deepPurple,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _previewAddress,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Done Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isReversingGeocode
                          ? null
                          : () async {
                              HapticsUtils.mediumImpact();
                              if (_selectedLatLng != null) {
                                // Set coordinates manually
                                await locationController.setManualLocation(
                                  _selectedLatLng!.latitude,
                                  _selectedLatLng!.longitude,
                                  sessionController,
                                );
                                if (mounted) {
                                  Navigator.pop(context); // Close sheet
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Done',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
