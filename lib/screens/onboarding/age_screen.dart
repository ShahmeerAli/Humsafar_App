import 'dart:math'; // Needed for confetti
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/gender_screen.dart';

// --- Re-add Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1); // For progress bar background

class AgeScreen extends StatefulWidget {
  const AgeScreen({super.key});

  @override
  State<AgeScreen> createState() => _AgeScreenState();
}

class _AgeScreenState extends State<AgeScreen> with SingleTickerProviderStateMixin {
  late FixedExtentScrollController _scrollController;
  late int _selectedAge;
  bool _isLoading = false;
  late AnimationController _confettiController;
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();
    final initialAge = Provider.of<OnboardingViewModel>(context, listen: false).age;
    _selectedAge = initialAge;
    final initialIndex = initialAge - 18; // Age 18 is index 0
    _scrollController = FixedExtentScrollController(initialItem: initialIndex);
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  // --- Confetti Function (Unchanged) ---
  void _showConfettiEffect() {
     // Trigger Haptic Feedback (Optional but nice)
     // HapticFeedback.mediumImpact();
    setState(() { _showConfetti = true; });
    _confettiController.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() { _showConfetti = false; });
    });
  }

  // --- Continue Logic (Unchanged) ---
  void _handleContinue() {
    setState(() { _isLoading = true; });
    final onboardingViewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    onboardingViewModel.updateAge(_selectedAge);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GenderScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSplashBackground, // Use constant
      resizeToAvoidBottomInset: true, // Handles keyboard if needed later
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kPrimaryPink), // Use constant
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // --- Use SingleChildScrollView for the whole body ---
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 0), // Reduced vertical padding
          child: ConstrainedBox( // Ensures Column takes at least screen height
             constraints: BoxConstraints(
               minHeight: MediaQuery.of(context).size.height -
                          MediaQuery.of(context).padding.top -   // SafeArea top
                          MediaQuery.of(context).padding.bottom - // SafeArea bottom
                          kToolbarHeight, // AppBar height
             ),
             child: IntrinsicHeight( // Forces Column to fit content or minHeight
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // --- Progress Indicator ---
                    SizedBox(
                      height: 5,
                      child: _isLoading
                          ? const LinearProgressIndicator(
                              backgroundColor: kLightPlaceholder,
                              valueColor: AlwaysStoppedAnimation<Color>(kPrimaryPink),
                            )
                          : Container(color: Colors.transparent),
                    ),
                    const SizedBox(height: 20), // Spacing below AppBar/Progress

                    // --- Icon with Confetti ---
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // --- Confetti Animation ---
                        if (_showConfetti)
                          ...List.generate(30, (index) { // Increased confetti count
                            final random = Random(index * 137); // Use seeded random
                            final angle = random.nextDouble() * 2 * pi; // Random angle
                            final startRadius = 20.0;
                            final endRadius = 100.0 + random.nextDouble() * 50.0; // Random distance
                            final color = [
                                kPrimaryPink, kAccentPink, Colors.white, Colors.orangeAccent, Colors.lightBlueAccent,
                              ][random.nextInt(5)];
                            final size = 6.0 + random.nextDouble() * 6.0;
                            final shape = random.nextBool() ? BoxShape.circle : BoxShape.rectangle;

                            return AnimatedBuilder(
                              animation: _confettiController,
                              builder: (context, child) {
                                final progress = Curves.easeOutQuad.transform(_confettiController.value);
                                final currentRadius = startRadius + (endRadius - startRadius) * progress;
                                final xOffset = currentRadius * cos(angle);
                                final yOffset = currentRadius * sin(angle);
                                final opacity = 1.0 - progress;
                                final rotation = progress * pi * 2 * (random.nextBool() ? 1 : -1);

                                return Transform.translate(
                                  offset: Offset(xOffset, yOffset),
                                  child: Transform.rotate(
                                    angle: rotation,
                                    child: Opacity(
                                      opacity: opacity > 0 ? opacity : 0, // Ensure opacity isn't negative
                                      child: Container(
                                        width: size, height: size,
                                        decoration: BoxDecoration( color: color, shape: shape,),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }),
                        // --- Cake Icon ---
                        GestureDetector(
                          onTap: _showConfettiEffect,
                          child: Container(
                            width: 100, height: 100,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient( colors: [kPrimaryPink, kAccentPink], begin: Alignment.topLeft, end: Alignment.bottomRight,),
                              shape: BoxShape.circle,
                              boxShadow: [ BoxShadow( color: kShadowColor, blurRadius: 25, offset: const Offset(0, 12),),],
                            ),
                            child: const Icon( Icons.cake_outlined, size: 50, color: Colors.white,),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // --- Titles ---
                    const Text(
                      'How old are you?',
                      style: TextStyle( fontSize: 28, fontWeight: FontWeight.w700, color: Colors.black87,),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your age will be displayed on your profile',
                      textAlign: TextAlign.center,
                      style: TextStyle( fontSize: 15, color: Colors.grey.shade700, height: 1.4,),
                    ),
                    const SizedBox(height: 40), // Adjusted space

                    // --- Enhanced Age Wheel ---
                    Container(
                      height: 150, // Increased height for better visual
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                         color: Colors.white.withOpacity(0.5), // Subtle background
                         borderRadius: BorderRadius.circular(20),
                         border: Border.all(color: kPrimaryPink.withOpacity(0.2), width: 1)
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Optional: Left decorative element
                           Icon(Icons.chevron_left, color: Colors.grey.shade400, size: 30),
                           const SizedBox(width: 10),
                          // --- The Wheel ---
                          Expanded( // Allow wheel to take available width
                            child: RotatedBox(
                              quarterTurns: 3,
                              child: ListWheelScrollView.useDelegate(
                                controller: _scrollController,
                                itemExtent: 65, // Adjusted item extent
                                perspective: 0.005, // Adjusted perspective
                                diameterRatio: 2.0, // Adjusted diameter
                                physics: const FixedExtentScrollPhysics(),
                                onSelectedItemChanged: (index) {
                                  setState(() { _selectedAge = 18 + index; });
                                },
                                childDelegate: ListWheelChildBuilderDelegate(
                                  builder: (context, index) {
                                    if (index < 0 || index > 82) return const SizedBox.shrink();
                                    final age = 18 + index;
                                    final isSelected = age == _selectedAge;
                                    // Calculate opacity based on distance from selected
                                    double opacity = 1.0 - (index - _scrollController.initialItem).abs() * 0.4;
                                    opacity = opacity.clamp(0.2, 1.0); // Clamp opacity

                                    return RotatedBox(
                                      quarterTurns: 1,
                                      child: Center(
                                        child: AnimatedDefaultTextStyle(
                                          duration: const Duration(milliseconds: 150),
                                          style: TextStyle(
                                            fontSize: isSelected ? 44 : 30, // Adjusted sizes
                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                            color: isSelected ? kPrimaryPink : Colors.grey.shade600.withOpacity(opacity), // Use opacity
                                          ),
                                          child: Text('$age'),
                                        ),
                                      ),
                                    );
                                  },
                                  childCount: 83, // 18 to 100 inclusive
                                ),
                              ),
                            ),
                          ),
                          // Optional: Right decorative element
                           const SizedBox(width: 10),
                           Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 30),
                        ],
                      ),
                    ),
                    // --- End Age Wheel ---

                    const Spacer(), // Pushes content below up

                    // --- Disclaimer Text ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      child: Text(
                        'You must be 18 or older to use Hamsafar',
                        textAlign: TextAlign.center,
                        style: TextStyle( fontSize: 12, color: Colors.grey.shade600, height: 1.4,),
                      ),
                    ),
                    const SizedBox(height: 10), // Space above button

                    // --- Continue Button ---
                    SizedBox(
                      width: 250, // Consistent button width
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryPink, // Solid background
                          foregroundColor: Colors.white, // White text
                          disabledBackgroundColor: kAccentPink.withOpacity(0.5),
                          shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(50),),
                          elevation: 5,
                          shadowColor: kShadowColor,
                        ),
                        child: _isLoading
                            ? const SizedBox( height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white,),)
                            : const Text( 'Continue', style: TextStyle( fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 0.5,),),
                      ),
                    ),
                    const SizedBox(height: 40), // Bottom padding
                  ],
                ),
              ),
           ),
        ),
      ),
    );
  }
}