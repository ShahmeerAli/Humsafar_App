import 'dart:async'; // Import Timer

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- screen files ---
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding/name_email_phone_screen.dart';

// Convert AuthGate to StatefulWidget
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Flag to track if minimum splash time has passed
  bool _minSplashTimePassed = false;

  @override
  void initState() {
    super.initState();
    // Start a timer for 2 seconds
    Timer(const Duration(seconds: 2), () {
      // After 2 seconds, set the flag to true and rebuild the widget
      if (mounted) { // Check if the widget is still in the tree
        setState(() {
          _minSplashTimePassed = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    print("--- AuthGate Rebuilding ---");
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        print("AuthGate Stream Update: ConnectionState = ${authSnapshot.connectionState}");

        // --- MODIFIED LOGIC ---
        // SHOW SPLASH IF:
        // 1. Minimum time hasn't passed OR
        // 2. Auth stream is still waiting for the first value
        if (!_minSplashTimePassed || authSnapshot.connectionState == ConnectionState.waiting) {
          print("AuthGate State: Showing Splash (MinTimePassed: $_minSplashTimePassed, AuthState: ${authSnapshot.connectionState})");
          return const SplashScreen();
        }
        // --- END MODIFICATION ---

        // If we reach here, min splash time has passed AND auth state is known (active or done)

        if (authSnapshot.data == null) {
          print("AuthGate Stream State: User is NULL -> LoginScreen");
          return const ContinueWithGoogleScreen(); // User is logged out
        }

        // User is logged in
        print("AuthGate Stream State: User is LOGGED IN (UID: ${authSnapshot.data!.uid}) -> ProfileCompletionGate");
        return ProfileCompletionGate(uid: authSnapshot.data!.uid);
      },
    );
  }
}

// --- ProfileCompletionGate remains unchanged ---
class ProfileCompletionGate extends StatelessWidget {
  final String uid;
  const ProfileCompletionGate({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
     print("--- ProfileCompletionGate Rebuilding for UID: $uid ---");

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots(),
      builder: (context, userDocSnapshot) {
        print("--- ProfileCompletionGate Stream Update ---");

        // Show Splash ONLY while actively waiting for Firestore data
        if (userDocSnapshot.connectionState == ConnectionState.waiting) {
          print("Profile Stream State: WAITING (Firestore Check)");
          return const SplashScreen(); // This splash will be quick
        }
        if (userDocSnapshot.hasError) {
           print("Profile Stream State: ERROR - ${userDocSnapshot.error}");
           return Scaffold(body: Center(child: Text("Error: ${userDocSnapshot.error}")));
        }
        if (!userDocSnapshot.hasData) {
           print("Profile Stream State: NO DATA RECEIVED YET");
           return const SplashScreen();
        }
        if (!userDocSnapshot.data!.exists) {
          print("Profile Stream State: DOCUMENT DOES NOT EXIST -> Onboarding");
          return const NameEmailPhoneScreen();
        }

        final data = userDocSnapshot.data!.data() as Map<String, dynamic>?;
        print("Profile Stream State: DATA RECEIVED -> Data: ${data.toString()}");

        if (data == null) {
           print("Profile Stream State: Data is NULL -> Onboarding");
           return const NameEmailPhoneScreen();
        }

        final bool isComplete = data['isProfileComplete'] ?? false;
        print("Profile Stream State: isProfileComplete Field Value = $isComplete");

        if (isComplete) {
          print("Profile Stream State: NAVIGATING TO -> HomeScreen");
          return const HomeScreen();
        } else {
          print("Profile Stream State: NAVIGATING TO -> NameEmailPhoneScreen");
          return const NameEmailPhoneScreen();
        }
      },
    );
  }
}