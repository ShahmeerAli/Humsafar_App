import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? phone; // Made nullable as Google might not provide it
  final int age;
  final String gender;
  final List<String> hobbies; // Renamed from interests for consistency
  final String? profilePicUrl; // Stores the URL after upload
  final List<String> photoUrls; // Stores URLs after upload
  final String? sect;
  final String? appearance; // hijab/beard
  final String? maritalStatus;
  final String? prayerLevel;
  final String? religion;
  final int? height; // Store as number (e.g., cm)
  final String? city;
  final String? country;
  final String? profession;
  final String? education;
  final String? familyInfo;
  final Map<String, dynamic>
  preferences; // e.g., {'ageRange': [25, 30], 'prefsSect': ['Sunni']}
  final Timestamp createdAt;
  final bool isProfileComplete;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    required this.age,
    required this.gender,
    required this.hobbies,
    this.profilePicUrl,
    required this.photoUrls,
    this.sect,
    this.appearance,
    this.maritalStatus,
    this.prayerLevel,
    this.religion,
    this.height,
    this.city,
    this.country,
    this.profession,
    this.education,
    this.familyInfo,
    required this.preferences,
    required this.createdAt,
    required this.isProfileComplete,
  });

  // --- toMap: Dart object -> Map (for sending to Firebase) ---
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'age': age,
      'gender': gender,
      'hobbies': hobbies,
      'profilePicUrl': profilePicUrl,
      'photoUrls': photoUrls,
      'sect': sect,
      'appearance': appearance,
      'maritalStatus' : maritalStatus,
      'prayerLevel': prayerLevel,
      'religion': religion,
      'height': height,
      'city': city,
      'country': country,
      'profession': profession,
      'education': education,
      'familyInfo': familyInfo,
      'preferences': preferences,
      'createdAt': createdAt,
      'isProfileComplete': isProfileComplete,
    };
  }

  // --- fromMap: Map (from Firebase) -> Dart object ---
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String?,
      age: map['age'] as int,
      gender: map['gender'] as String,
      hobbies: List<String>.from(map['hobbies'] ?? []), // Handle potential null
      profilePicUrl: map['profilePicUrl'] as String?,
      photoUrls: List<String>.from(
        map['photoUrls'] ?? [],
      ), // Handle potential null
      sect: map['sect'] as String?,
      appearance: map['appearance'] as String?,
      maritalStatus : map['maritalStatus'] as String?,
      prayerLevel: map['prayerLevel'] as String?,
      religion: map['religion'] as String?,
      height: map['height'] as int?,
      city: map['city'] as String?,
      country: map['country'] as String?,
      profession: map['profession'] as String?,
      education: map['education'] as String?,
      familyInfo: map['familyInfo'] as String?,
      preferences: Map<String, dynamic>.from(
        map['preferences'] ?? {},
      ), // Handle potential null
      // Handle potential null or incorrect type for Timestamp
      createdAt: map['createdAt'] is Timestamp
          ? map['createdAt'] as Timestamp
          : Timestamp.now(), // Default if missing/invalid
      isProfileComplete: map['isProfileComplete'] as bool? ?? false,
    );
  }
}
