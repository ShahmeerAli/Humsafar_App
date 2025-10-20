import 'package:flutter/material.dart';

class UserProfileDetailScreen extends StatelessWidget {
  final String userId; // Pass the ID of the user to display

  const UserProfileDetailScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    // TODO: Fetch user details from Firestore using userId
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile Details'), // Placeholder title
      ),
      body: Center(
        child: Text('Showing details for User ID: $userId'),
      ),
    );
  }
}