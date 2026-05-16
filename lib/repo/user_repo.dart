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
      await _firestore.collection(collectionPath).doc(user.uid).set(user.toJson(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving user: $e');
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
}
