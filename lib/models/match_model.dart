// lib/models/match_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class MatchModel {
  final String id; // The document ID of the match
  final List<String> users; // List containing the two user UIDs
  final Timestamp createdAt;
  final String? lastMessageText; // Nullable
  final Timestamp? lastMessageTimestamp; // Nullable

  MatchModel({
    required this.id,
    required this.users,
    required this.createdAt,
    this.lastMessageText,
    this.lastMessageTimestamp,
  });

  // Dart object -> JSON for Firestore
  Map<String, dynamic> toMap() {
    return {
      'users': users,
      'createdAt': createdAt,
      'lastMessageText': lastMessageText,
      'lastMessageTimestamp': lastMessageTimestamp,
    };
  }

  // JSON from Firestore -> Dart object
  // Note: We need the documentId, so we pass it in separately
  factory MatchModel.fromMap(String id, Map<String, dynamic> map) {
    return MatchModel(
      id: id,
      users: List<String>.from(map['users']),
      createdAt: map['createdAt'] as Timestamp,
      lastMessageText: map['lastMessageText'] as String?,
      lastMessageTimestamp: map['lastMessageTimestamp'] as Timestamp?,
    );
  }
}