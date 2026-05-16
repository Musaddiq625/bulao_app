import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String profileImage;
  final double latitude;
  final double longitude;
  final double userRating;

  const UserModel({
    this.uid = '',
    this.name = '',
    this.email = '',
    this.phone = '',
    this.profileImage = 'https://i.pravatar.cc/80?u=jordan_lume',
    this.latitude = 0,
    this.longitude = 0,
    this.userRating = 5.0,
  });

  factory UserModel.fromJson(Map<String, dynamic>? json, {String uid = ''}) {
    final id = uid.isNotEmpty ? uid : (json?['uid'] ?? '');
    return UserModel(
      uid: id,
      name: json?['name'] ?? '',
      email: json?['email'] ?? '',
      phone: json?['phone'] ?? '',
      profileImage:
          json?['profile_image'] ?? 'https://i.pravatar.cc/80?u=jordan_lume',
      latitude: (json?['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json?['longitude'] as num?)?.toDouble() ?? 0,
      userRating: (json?['user_rating'] as num?)?.toDouble() ?? 5.0,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return UserModel.fromJson(doc.data(), uid: doc.id);
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'profile_image': profileImage,
      'latitude': latitude,
      'longitude': longitude,
      'user_rating': userRating,
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    double? latitude,
    double? longitude,
    double? userRating,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      userRating: userRating ?? this.userRating,
    );
  }
}
