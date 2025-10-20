import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/age_screen.dart';

// --- Re-add Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B); // Added for potential use
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

class NameEmailPhoneScreen extends StatefulWidget {
  const NameEmailPhoneScreen({super.key});

  @override
  State<NameEmailPhoneScreen> createState() => _NameEmailPhoneScreenState();
}

class _NameEmailPhoneScreenState extends State<NameEmailPhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser!;
    _nameController = TextEditingController(text: user.displayName ?? '');
    _emailController = TextEditingController(text: user.email ?? '');
    _phoneController = TextEditingController(text: user.phoneNumber ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    // --- Submit Logic (Unchanged) ---
    if (_formKey.currentState!.validate()) {
      setState(() { _isLoading = true; });
      final onboardingViewModel = Provider.of<OnboardingViewModel>(context, listen: false);
      onboardingViewModel.updateNameEmailPhone(
        n: _nameController.text.trim(),
        e: _emailController.text.trim(),
        p: _phoneController.text.trim(),
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AgeScreen()),
      );
      // No need to set isLoading false here
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSplashBackground, // Use constant
      resizeToAvoidBottomInset: true, // Default, but explicit
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      // --- Use SingleChildScrollView for the whole body ---
      body: SingleChildScrollView(
        child: Padding(
          // Consistent padding
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            // --- Use Column for layout ---
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center, // Center items horizontally
              children: [
                // --- Top Section (Icon, Titles) ---
                const SizedBox(height: 20), // Adjust top spacing as needed
                Container( // Icon Container
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kPrimaryPink, kAccentPink], // Use constants
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow( color: kShadowColor, blurRadius: 25, offset: const Offset(0, 12),),
                    ],
                  ),
                  child: const Icon( Icons.person, size: 50, color: Colors.white,),
                ),
                const SizedBox(height: 24),
                const Text( // Title
                  'Complete Your Profile',
                  style: TextStyle( fontSize: 28, fontWeight: FontWeight.w700, color: Colors.black87,),
                ),
                const SizedBox(height: 8),
                Text( // Subtitle
                  'Help us get to know you better',
                  textAlign: TextAlign.center,
                  style: TextStyle( fontSize: 15, color: Colors.grey.shade700, height: 1.4,),
                ),
                const SizedBox(height: 40),

                // --- Form Fields ---
                TextFormField(
                  controller: _nameController,
                  enabled: !_isLoading,
                  decoration: _inputDecoration(label: 'Full Name', hint: 'Enter your full name', icon: Icons.person_outline),
                  validator: (value) {
                     if (value == null || value.trim().isEmpty) return 'Please enter your name';
                     if (value.trim().length < 2) return 'Name must be at least 2 characters';
                     return null;
                   },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _emailController,
                  enabled: !_isLoading,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration(label: 'Email Address', hint: 'Enter your email', icon: Icons.email_outlined),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Please enter your email';
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) return 'Please enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _phoneController,
                  enabled: !_isLoading,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDecoration(label: 'Phone Number', hint: 'Enter your phone number', icon: Icons.phone_outlined),
                  validator: (value) {
                     if (value == null || value.trim().isEmpty) return 'Please enter your phone number';
                     if (value.trim().length < 10) return 'Please enter a valid phone number';
                     return null;
                   },
                ),
                const SizedBox(height: 40), // Space above disclaimer

                // --- Disclaimer Text ---
                Text(
                  'Your information is secure and will not be shared with third parties',
                  textAlign: TextAlign.center,
                  style: TextStyle( fontSize: 12, color: Colors.grey.shade600, height: 1.4,),
                ),
                const SizedBox(height: 30), // Space above button

                // --- Continue Button ---
                SizedBox(
                  width: 250, // Make button slightly wider
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryPink, // Changed background
                      foregroundColor: Colors.white, // Changed text color
                      disabledBackgroundColor: kAccentPink.withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                        // Removed side border, solid color looks cleaner here
                      ),
                      elevation: _isLoading ? 0 : 5, // Keep elevation
                      shadowColor: kShadowColor, // Use consistent shadow
                    ),
                    child: _isLoading
                        ? const SizedBox( // Centered Progress Indicator
                            height: 24, width: 24,
                            child: CircularProgressIndicator( strokeWidth: 2.5, color: Colors.white,),
                          )
                        : const Text(
                            'Continue',
                            style: TextStyle( fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 0.5,),
                          ),
                  ),
                ),
                const SizedBox(height: 40), // Add padding at the bottom for scroll space
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper function for consistent InputDecoration
  InputDecoration _inputDecoration({required String label, required String hint, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon( icon, color: kPrimaryPink,), // Use constant color
      border: OutlineInputBorder( borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300),),
      enabledBorder: OutlineInputBorder( borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300),),
      focusedBorder: OutlineInputBorder( borderRadius: BorderRadius.circular(12), borderSide: const BorderSide( color: kPrimaryPink, width: 2,),), // Use constant
      errorBorder: OutlineInputBorder( borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red),),
      filled: true,
      fillColor: Colors.white.withOpacity(0.8), // Slightly transparent white fill
      contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0), // Adjust padding
    );
  }
}