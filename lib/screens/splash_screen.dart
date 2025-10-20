import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// --- Constants for Colors (improves readability) ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);

// Changed to StatefulWidget for animation
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// Added SingleTickerProviderStateMixin for AnimationController
class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Setup animation controller
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200), // Adjust duration as needed
      vsync: this,
    );
    // Create fade animation
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn, // Smooth fade-in curve
    );
    // Start the animation
    _animationController.forward();
  }

  @override
  void dispose() {
    // Dispose controller to prevent memory leaks
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Set status bar style (moved inside build for context if needed, but fine here)
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // Keep status bar transparent
        statusBarIconBrightness: Brightness.dark, // Dark icons for light background
      ),
    );

    return Scaffold(
      backgroundColor: kSplashBackground, // Use constant
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              // Apply fade animation to the main content
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // --- Logo Container ---
                    Container(
                      width: 150, // Kept original size
                      height: 150,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [kPrimaryPink, kAccentPink], // Use constants
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: kShadowColor, // Use constant
                            blurRadius: 25, // Slightly increased blur
                            offset: const Offset(0, 12), // Adjusted offset
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.favorite, // Kept original icon
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 30), // Slightly reduced space

                    // --- App Title ---
                    const Text(
                      'Hamsafar',
                      style: TextStyle(
                        fontSize: 44, // Slightly increased size
                        fontWeight: FontWeight.bold,
                        color: kPrimaryPink, // Use constant
                        letterSpacing: 2.5, // Slightly increased spacing
                      ),
                    ),
                    const SizedBox(height: 10), // Reduced space

                    // --- Subtitle ---
                    Text(
                      'Find Your Perfect Match',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade700, // Darker grey for better contrast
                        letterSpacing: 0.5,
                        fontWeight: FontWeight.w400, // Slightly less light weight
                      ),
                    ),
                    // Removed extra SizedBox below subtitle
                  ],
                ),
              ),
            ),

            // --- Loading Indicator ---
            const Positioned(
              left: 0,
              right: 0,
              bottom: 60, // Slightly higher position
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(kPrimaryPink), // Use constant
                  strokeWidth: 3.5, // Slightly thicker
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}