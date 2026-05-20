import 'dart:convert';
import 'package:bulao_app/models/service_provider_model.dart';
import 'package:bulao_app/models/user_model.dart';
import 'package:bulao_app/view_model/services/local_storage.dart';
import 'package:bulao_app/repo/user_repo.dart';
import 'package:bulao_app/repo/service_provider_repo.dart';
import 'package:flutter/material.dart';

enum AppRole { none, customer, provider, admin }

class SessionController extends ChangeNotifier {
  static final SessionController _instance = SessionController._internal();
  factory SessionController() => _instance;

  SessionController._internal();

  final LocalStorage _localStorage = LocalStorage();
  final UserRepo _userRepo = UserRepo();

  /// Static customer UID (existing demo user)
  static const String customerUid = '1234567890';

  /// Static admin ID
  static const String adminUid = 'admin_1234567890';

  UserModel _userModel = UserModel();
  UserModel get userModel => _userModel;

  ServiceProviderModel? _providerModel;
  ServiceProviderModel? get providerModel => _providerModel;

  AppRole _role = AppRole.none;
  AppRole get role => _role;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ─── Customer ──────────────────────────────────────────────────────────────

  Future<void> initAsCustomer() async {
    _isLoading = true;
    notifyListeners();
    try {
      _role = AppRole.customer;
      _providerModel = null;

      // Try cache first
      final cached = await _localStorage.readValue('user');
      if (cached != null && cached.isNotEmpty) {
        _userModel = UserModel.fromJson(jsonDecode(cached));
        notifyListeners();
      }

      // Fetch from Firestore
      final fresh = await _userRepo.getUser(customerUid);
      if (fresh != null) {
        _userModel = fresh;
        await _localStorage.setValue('user', jsonEncode(_userModel.toJson()));
      }
    } catch (e) {
      debugPrint('initAsCustomer error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Provider ──────────────────────────────────────────────────────────────

  Future<void> initAsProvider(ServiceProviderModel provider) async {
    _isLoading = true;
    notifyListeners();
    try {
      _role = AppRole.provider;
      _providerModel = provider;

      // Build a UserModel view from the provider doc so existing widgets
      // that rely on userModel still have a name / avatar
      _userModel = UserModel(
        uid: provider.uid,
        name: provider.name,
        email: provider.email ?? '',
        phone: provider.phone,
        profileImage: provider.profileImage,
        latitude: provider.latitude,
        longitude: provider.longitude,
        userRating: provider.rating,
      );
    } catch (e) {
      debugPrint('initAsProvider error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProviderAvailability(
    List<Map<String, dynamic>> availability,
  ) async {
    if (_providerModel == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      final updatedProvider = _providerModel!.copyWith(
        availability: availability,
      );
      final repo = ServiceProviderRepo();
      await repo.updateProviderAvailability(updatedProvider.uid, availability);
      _providerModel = updatedProvider;
    } catch (e) {
      debugPrint('updateProviderAvailability error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProviderDetails({
    bool? emergencyAvailable,
    double? basePrice,
    double? hourlyRate,
    double? latitude,
    double? longitude,
  }) async {
    if (_providerModel == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      final updatedProvider = _providerModel!.copyWith(
        emergencyAvailable: emergencyAvailable,
        basePrice: basePrice,
        hourlyRate: hourlyRate,
        latitude: latitude,
        longitude: longitude,
      );
      final repo = ServiceProviderRepo();
      await repo.updateProviderDetails(updatedProvider);
      _providerModel = updatedProvider;

      // Also update userModel view
      _userModel = _userModel.copyWith(
        latitude: latitude,
        longitude: longitude,
      );
    } catch (e) {
      debugPrint('updateProviderDetails error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Admin ─────────────────────────────────────────────────────────────────

  Future<void> initAsAdmin() async {
    _role = AppRole.admin;
    _providerModel = null;
    _userModel = const UserModel(
      uid: adminUid,
      name: 'Admin',
      email: 'admin@bulao.app',
      profileImage: 'https://i.pravatar.cc/80?u=bulao_admin',
    );
    notifyListeners();
  }

  // ─── Shared helpers ────────────────────────────────────────────────────────

  Future<void> updateUserLocation(double latitude, double longitude) async {
    try {
      _userModel = _userModel.copyWith(
        latitude: latitude,
        longitude: longitude,
      );
      await _localStorage.setValue('user', jsonEncode(_userModel.toJson()));
      if (_role == AppRole.customer) {
        await _userRepo.updateUserLocation(customerUid, latitude, longitude);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('updateUserLocation error: $e');
    }
  }

  Future<void> saveUserInPreference(UserModel userModel) async {
    try {
      _userModel = userModel;
      await _localStorage.setValue('user', jsonEncode(userModel.toJson()));
      if (userModel.uid.isNotEmpty) {
        await _userRepo.saveUser(userModel);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('saveUserInPreference error: $e');
    }
  }

  Future<void> clearSession() async {
    _userModel = UserModel();
    _providerModel = null;
    _role = AppRole.none;
    await _localStorage.clearValue('user');
    notifyListeners();
  }
}
