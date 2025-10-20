import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

// --- Our new files (will create/use these next) ---
import 'firebase_options.dart'; 
import 'viewmodels/onboarding_viewmodel.dart';
import 'auth_gate.dart'; // We will create this in the next step

void main() async {
  // 1. Ensure Flutter is ready
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Run your app
  runApp(
    
    ChangeNotifierProvider(
      create: (context) => OnboardingViewModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hamsafar',
      home: AuthGate(),
    );
  }
}