import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class ConnectivityService with ChangeNotifier {
  final InternetConnection _internetConnection = InternetConnection();
  bool _isConnected = true;
  StreamSubscription<InternetStatus>? _subscription;

  bool get isConnected => _isConnected;

  ConnectivityService() {
    _init();
  }

  Future<void> _init() async {
    // Check initial status
    _isConnected = await _internetConnection.hasInternetAccess;
    notifyListeners();

    // Listen for changes continuously in background
    _subscription = _internetConnection.onStatusChange.listen((status) {
      final bool connected = status == InternetStatus.connected;
      if (_isConnected != connected) {
        _isConnected = connected;
        notifyListeners();
      }
    });
  }

  Future<void> checkConnection() async {
    final bool connected = await _internetConnection.hasInternetAccess;
    if (_isConnected != connected) {
      _isConnected = connected;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
