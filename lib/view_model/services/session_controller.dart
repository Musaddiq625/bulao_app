import 'dart:convert';
import 'package:bulao_app/models/user_model.dart';
import 'package:bulao_app/view_model/services/local_storage.dart';
import 'package:bulao_app/repo/user_repo.dart';
import 'package:flutter/material.dart';

class SessionController extends ChangeNotifier {
  static final SessionController _instance = SessionController._internal();
  factory SessionController() => _instance;

  SessionController._internal() {
    initialization = _loadSessionData();
  }

  final LocalStorage _localStorage = LocalStorage();
  final UserRepo _userRepo = UserRepo();

  static const String sessionUid = '1234567890';

  UserModel _userModel = UserModel();
  UserModel get userModel => _userModel;

  final ValueNotifier<UserModel?> _userModelNotifier = ValueNotifier(null);
  ValueNotifier<UserModel?> get userModelNotifier => _userModelNotifier;

  late Future<void> initialization;

  Future<void> _loadSessionData() async {
    try {
      // 1. First try to load cached user data from local storage
      var userData = await _localStorage.readValue('user');
      if (userData != null && userData.isNotEmpty) {
        _userModel = UserModel.fromJson(jsonDecode(userData));
        _userModelNotifier.value = _userModel;
        notifyListeners();
        debugPrint("User data loaded from local storage: $_userModel");
      }

      // 2. Fetch fresh user data from Firestore using the consistent UID
      String uid = _userModel.uid.isNotEmpty ? _userModel.uid : sessionUid;

      UserModel? freshUser = await _userRepo.getUser(uid);

      if (freshUser != null) {
        _userModel = freshUser;
        _userModelNotifier.value = _userModel;

        // 3. Cache the fresh data in local storage
        await _localStorage.setValue('user', jsonEncode(_userModel.toJson()));
        debugPrint("User data updated from Firestore: $_userModel");
      } else {
        debugPrint("User document does not exist in Firestore for UID: $uid");
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Error loading user session: $e");
    }
  }

  Future<void> saveUserInPreference(UserModel userModel) async {
    try {
      _userModel = userModel;
      _userModelNotifier.value = _userModel;

      await _localStorage.setValue('user', jsonEncode(userModel.toJson()));
      debugPrint("User data saved locally: $_userModel");

      if (userModel.uid.isNotEmpty) {
        await _userRepo.saveUser(userModel);
        debugPrint("User data saved to Firestore: ${userModel.uid}");
      }

      notifyListeners();
    } catch (e) {
      debugPrint("Error saving user data: $e");
    }
  }

  /// Updates the user's location coordinates locally (in local storage and state)
  /// and remotely in Firestore using the UserRepo.
  Future<void> updateUserLocation(double latitude, double longitude) async {
    try {
      _userModel = _userModel.copyWith(latitude: latitude, longitude: longitude);
      _userModelNotifier.value = _userModel;

      // 1. Cache the updated model in local storage
      await _localStorage.setValue('user', jsonEncode(_userModel.toJson()));
      debugPrint("User location updated locally: ($latitude, $longitude)");

      // 2. Update Firestore using the UID
      String uid = _userModel.uid.isNotEmpty ? _userModel.uid : sessionUid;
      await _userRepo.updateUserLocation(uid, latitude, longitude);
      debugPrint("User location updated in Firestore for UID: $uid");

      notifyListeners();
    } catch (e) {
      debugPrint("Error updating user location: $e");
    }
  }

  Future<void> clearUserFromPreference() async {
    _userModel = UserModel();
    _userModelNotifier.value = null;
    await _localStorage.clearValue('user');
    notifyListeners();
  }
}
