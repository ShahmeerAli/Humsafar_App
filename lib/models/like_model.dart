// lib/models/like_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class LikeModel {
  final String likerId;
  final String likedId;
  final Timestamp timestamp;

  LikeModel({
    required this.likerId,
    required this.likedId,
    required this.timestamp,
  });

  // Dart object -> JSON for Firestore
  Map<String, dynamic> toMap() {
    return {
      'likerId': likerId,
      'likedId': likedId,
      'timestamp': timestamp,
    };
  }

  // JSON from Firestore -> Dart object
  factory LikeModel.fromMap(Map<String, dynamic> map) {
    return LikeModel(
      likerId: map['likerId'] as String,
      likedId: map['likedId'] as String,
      timestamp: map['timestamp'] as Timestamp,
    );
  }
}