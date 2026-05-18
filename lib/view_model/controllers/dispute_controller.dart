import 'package:bulao_app/models/dispute_model.dart';
import 'package:bulao_app/repo/dispute_repo.dart';
import 'package:flutter/material.dart';

class DisputeController extends ChangeNotifier {
  final DisputeRepo _repo = DisputeRepo();

  List<DisputeModel> _disputes = [];
  List<DisputeModel> get disputes => _disputes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  /// Fetch all disputes for the user
  Future<void> fetchUserDisputes(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _disputes = await _repo.getDisputesForUser(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new dispute
  Future<void> createDispute(DisputeModel dispute) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repo.createDispute(dispute);
      // Refresh the list after creation
      await fetchUserDisputes(dispute.userId);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update dispute status
  Future<void> updateStatus(
    String disputeId,
    DisputeStatus status, {
    String? resolution,
    String? userId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repo.updateDisputeStatus(
        disputeId,
        status,
        resolution: resolution,
      );
      if (userId != null) {
        await fetchUserDisputes(userId);
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
