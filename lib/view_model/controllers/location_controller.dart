import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:bulao_app/view_model/services/session_controller.dart';

class LocationController extends ChangeNotifier {
  String _currentCity = '';
  String _currentAddress = '';
  double _latitude = 0.0;
  double _longitude = 0.0;
  bool _isLoading = false;

  String get currentCity => _currentCity;
  String get currentAddress => _currentAddress;
  double get latitude => _latitude;
  double get longitude => _longitude;
  bool get isLoading => _isLoading;

  // Google Geocoding API Key (optional - can be configured by user or empty for fallback)
  static const String googleApiKey = 'AIzaSyCsm4asmCBdKqjbhYWtBeVrYAkX3Esa1UQ';

  /// Fetch user location and address, then update both session and Firestore
  Future<void> fetchUserLocation(
    BuildContext context,
    SessionController sessionController,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      bool serviceEnabled;
      LocationPermission permission;

      // Test if location services are enabled.
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled.');
        _isLoading = false;
        notifyListeners();
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permissions are denied');
          _isLoading = false;
          notifyListeners();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied.');
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Fetch current position using the modern locationSettings parameter
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      _latitude = position.latitude;
      _longitude = position.longitude;

      debugPrint('Fetched coordinates: ($_latitude, $_longitude)');

      // Reverse geocode using Google Geocoding API if key is present, otherwise fallback to geocoding package
      await _reverseGeocode(_latitude, _longitude);

      // Update in SessionController (Local cache + Firestore)
      await sessionController.updateUserLocation(_latitude, _longitude);
    } catch (e) {
      debugPrint('Error fetching user location: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Manually set user location from specific coordinates (e.g., from Map Selection)
  Future<void> setManualLocation(
    double lat,
    double lng,
    SessionController sessionController,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      _latitude = lat;
      _longitude = lng;
      debugPrint('Manually setting coordinates: ($lat, $lng)');

      // Reverse geocode to get city and address
      await _reverseGeocode(lat, lng);

      // Update in SessionController (Local cache + Firestore)
      await sessionController.updateUserLocation(lat, lng);
    } catch (e) {
      debugPrint('Error setting manual location: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Perform reverse geocoding
  Future<void> _reverseGeocode(double lat, double lng) async {
    if (googleApiKey.isNotEmpty) {
      try {
        final url = Uri.parse(
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$googleApiKey',
        );
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['status'] == 'OK' &&
              data['results'] != null &&
              data['results'].isNotEmpty) {
            final firstResult = data['results'][0];
            _currentAddress = firstResult['formatted_address'] ?? '';

            // Find city name from address components
            final addressComponents = firstResult['address_components'] as List;
            for (var component in addressComponents) {
              final types = component['types'] as List;
              if (types.contains('locality')) {
                _currentCity = component['long_name'];
                break;
              } else if (types.contains('administrative_area_level_2')) {
                _currentCity = component['long_name'];
              }
            }
            debugPrint(
              'Resolved address from Google API: $_currentAddress, City: $_currentCity',
            );
            return;
          }
        }
      } catch (e) {
        debugPrint(
          'Error with Google Geocoding API: $e. Falling back to native geocoding.',
        );
      }
    }

    // Fallback/Default: Use standard geocoding package
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        _currentCity =
            place.locality ??
            place.subAdministrativeArea ??
            place.administrativeArea ??
            'Unknown City';
        _currentAddress =
            '${place.street ?? ''}, ${place.subLocality ?? ''}, ${place.locality ?? ''}, ${place.country ?? ''}';

        // Clean up empty or comma-only addresses
        _currentAddress = _currentAddress
            .replaceAll(RegExp(r',\s*,'), ',')
            .replaceAll(RegExp(r'^,\s*|\s*,\s*$'), '');

        debugPrint(
          'Resolved address from Geocoding Package: $_currentAddress, City: $_currentCity',
        );
      }
    } catch (e) {
      debugPrint('Error reverse geocoding with package: $e');
    }
  }

  /// Get weather/time icon based on time of day
  IconData get weatherIcon {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 18) {
      return Icons.wb_sunny_rounded;
    } else {
      return Icons.nights_stay_rounded;
    }
  }

  /// Get weather/time icon color based on time of day
  Color get weatherIconColor {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 18) {
      return Colors.orangeAccent;
    } else {
      return Colors.indigoAccent;
    }
  }
}
