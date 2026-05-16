import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bulao_app/models/dispute_model.dart';
import 'package:flutter/foundation.dart';

class DisputeRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String collectionPath = 'disputes';

  /// Create a new dispute in Firestore
  Future<void> createDispute(DisputeModel dispute) async {
    try {
      debugPrint('Creating dispute in Firestore: ${dispute.uid}');

      // If uid is empty, let Firestore generate one, then update the document with the uid
      if (dispute.uid.isEmpty) {
        final docRef = _firestore.collection(collectionPath).doc();
        final newDispute = dispute.copyWith(uid: docRef.id);
        await docRef.set(newDispute.toJson());
      } else {
        await _firestore
            .collection(collectionPath)
            .doc(dispute.uid)
            .set(dispute.toJson());
      }
    } catch (e) {
      debugPrint('Error creating dispute: $e');
      rethrow;
    }
  }

  /// Fetch all disputes for a specific user
  Future<List<DisputeModel>> getDisputesForUser(String userId) async {
    try {
      debugPrint('Fetching disputes for user: $userId');
      final querySnapshot = await _firestore
          .collection(collectionPath)
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DisputeModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching user disputes: $e');
      rethrow;
    }
  }

  /// Fetch a single dispute by its ID
  Future<DisputeModel?> getDispute(String disputeId) async {
    try {
      debugPrint('Fetching dispute: $disputeId');
      final doc = await _firestore
          .collection(collectionPath)
          .doc(disputeId)
          .get();
      if (doc.exists) {
        return DisputeModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching dispute: $e');
      rethrow;
    }
  }

  /// Update the status of a dispute
  Future<void> updateDisputeStatus(
    String disputeId,
    DisputeStatus status, {
    String? resolution,
  }) async {
    try {
      debugPrint('Updating dispute $disputeId status to: ${status.name}');
      final Map<String, dynamic> data = {'status': status.name};

      if (status == DisputeStatus.resolved) {
        data['resolved_at'] = FieldValue.serverTimestamp();
        if (resolution != null) {
          data['resolution'] = resolution;
        }
      }

      await _firestore.collection(collectionPath).doc(disputeId).update(data);
    } catch (e) {
      debugPrint('Error updating dispute status: $e');
      rethrow;
    }
  }
}
