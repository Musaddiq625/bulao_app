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

  /// Fetch all disputes for a specific user, sorted by creation date descending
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

  /// Fetch all disputes associated with a service provider, sorted by creation date descending
  Future<List<DisputeModel>> getDisputesForProvider(String providerId) async {
    try {
      debugPrint('Fetching disputes for provider: $providerId');
      final querySnapshot = await _firestore
          .collection(collectionPath)
          .where('provider_id', isEqualTo: providerId)
          .orderBy('created_at', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DisputeModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching provider disputes: $e');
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

  /// Real-time stream of a single dispute ticket
  Stream<DisputeModel?> getDisputeStream(String disputeId) {
    return _firestore.collection(collectionPath).doc(disputeId).snapshots().map(
      (doc) {
        if (!doc.exists) return null;
        return DisputeModel.fromFirestore(doc);
      },
    );
  }

  /// Real-time stream of all disputes for a user
  Stream<List<DisputeModel>> getDisputesStreamForUser(String userId) {
    return _firestore
        .collection(collectionPath)
        .where('user_id', isEqualTo: userId)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DisputeModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Real-time stream of all disputes for a service provider
  Stream<List<DisputeModel>> getDisputesStreamForProvider(String providerId) {
    return _firestore
        .collection(collectionPath)
        .where('provider_id', isEqualTo: providerId)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DisputeModel.fromFirestore(doc))
              .toList(),
        );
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
        data['resolved_at'] = Timestamp.fromDate(DateTime.now());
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

  /// Fully resolves a dispute, setting status, text resolution, and updating risk impact score
  Future<void> updateDisputeResolution(
    String disputeId, {
    required DisputeStatus status,
    required String resolution,
    double? riskScore,
  }) async {
    debugPrint('Resolving dispute $disputeId with outcome: $resolution');
    try {
      final updates = <String, dynamic>{
        'status': status.name,
        'resolution': resolution,
        'resolved_at': Timestamp.fromDate(DateTime.now()),
      };

      if (riskScore != null) {
        updates['risk_score'] = riskScore;
      }

      await _firestore
          .collection(collectionPath)
          .doc(disputeId)
          .update(updates);
      debugPrint('Dispute resolved and saved successfully.');
    } catch (e) {
      debugPrint('Error resolving dispute: $e');
      rethrow;
    }
  }

  /// Simulates human support escalation by transferring the dispute to an agent
  Future<void> transferDisputeToSupport(
    String disputeId,
    String supportAgentId,
  ) async {
    debugPrint(
      'Escalating dispute $disputeId to support agent $supportAgentId',
    );
    try {
      await _firestore.collection(collectionPath).doc(disputeId).update({
        'status': DisputeStatus.transferredToSupport.name,
        'support_transferred': true,
        'support_agent_id': supportAgentId,
      });
      debugPrint('Dispute escalated to support successfully.');
    } catch (e) {
      debugPrint('Error escalating dispute to support: $e');
      rethrow;
    }
  }

  /// Deletes a dispute record
  Future<void> deleteDispute(String disputeId) async {
    debugPrint('Deleting dispute record $disputeId...');
    try {
      await _firestore.collection(collectionPath).doc(disputeId).delete();
      debugPrint('Dispute record deleted successfully.');
    } catch (e) {
      debugPrint('Error deleting dispute: $e');
      rethrow;
    }
  }
}
