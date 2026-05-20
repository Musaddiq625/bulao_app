import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bulao_app/models/user_model.dart';
import 'package:flutter/foundation.dart';

class UserRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String collectionPath = 'users';

  /// Save or update user data in Firestore
  Future<void> saveUser(UserModel user) async {
    try {
      debugPrint('Saving user to Firestore: ${user.uid}');
      await _firestore
          .collection(collectionPath)
          .doc(user.uid)
          .set(user.toJson(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving user: $e');
      rethrow;
    }
  }

  /// Fetch all users from Firestore
  Future<List<UserModel>> getAllUsers() async {
    try {
      debugPrint('Fetching all users from Firestore');
      final snapshot = await _firestore.collection(collectionPath).get();
      return snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Error fetching all users: $e');
      rethrow;
    }
  }

  /// Fetch user data from Firestore by UID
  Future<UserModel?> getUser(String uid) async {
    try {
      debugPrint('Fetching user from Firestore: $uid');
      final doc = await _firestore.collection(collectionPath).doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching user: $e');
      rethrow;
    }
  }

  /// Real-time stream of a user's data
  Stream<UserModel?> getUserStream(String uid) {
    return _firestore.collection(collectionPath).doc(uid).snapshots().map((
      doc,
    ) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  /// Updates the user's location coordinates dynamically
  Future<void> updateUserLocation(
    String uid,
    double latitude,
    double longitude,
  ) async {
    debugPrint('Updating location for user $uid to ($latitude, $longitude)');
    try {
      await _firestore.collection(collectionPath).doc(uid).update({
        'latitude': latitude,
        'longitude': longitude,
      });
      debugPrint('User location updated successfully.');
    } catch (e) {
      debugPrint('Error updating user location: $e');
      rethrow;
    }
  }

  /// Updates the customer's average rating based on service feedback loops
  Future<void> updateUserRating(String uid, double rating) async {
    debugPrint('Updating user rating for $uid to: $rating');
    try {
      await _firestore.collection(collectionPath).doc(uid).update({
        'user_rating': rating,
      });
      debugPrint('User rating updated successfully.');
    } catch (e) {
      debugPrint('Error updating user rating: $e');
      rethrow;
    }
  }

  /// Deletes a user profile from database
  Future<void> deleteUser(String uid) async {
    debugPrint('Deleting user profile $uid from Firestore...');
    try {
      await _firestore.collection(collectionPath).doc(uid).delete();
      debugPrint('User deleted successfully.');
    } catch (e) {
      debugPrint('Error deleting user: $e');
      rethrow;
    }
  }
}
