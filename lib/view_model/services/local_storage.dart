import 'package:shared_preferences/shared_preferences.dart';

/// A class for managing local storage using SharedPreferences.
class LocalStorage {
  /// Sets a key-value pair in the local storage.
  ///
  /// Returns a `Future<bool>` indicating the success of the operation.
  Future<bool> setValue(String key, String value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString(key, value);
  }

  /// Reads the value associated with the given key from the local storage.
  ///
  /// Returns a `Future<String?>` representing the value stored for the key.
  Future<String?> readValue(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  /// Clears the value associated with the given key from the local storage.
  ///
  /// Returns a `Future<bool>` indicating the success of the operation.
  Future<bool> clearValue(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.remove(key);
  }
}
