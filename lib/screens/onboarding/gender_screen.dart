import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/hobbies_screen.dart';

// --- Re-add Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B); // Added for potential use
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1); // For progress bar background
const Color kMaleBlue = Color(0xFF2196F3); // Specific color for Male button
const Color kMaleBlueLight = Color(0xFF64B5F6);
const Color kMaleShadow = Color.fromRGBO(33, 150, 243, 0.4);

class GenderScreen extends StatefulWidget {
  const GenderScreen({super.key});

  @override
  State<GenderScreen> createState() => _GenderScreenState();
}

class _GenderScreenState extends State<GenderScreen> {
  String? _selectedGender;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedGender = Provider.of<OnboardingViewModel>(context, listen: false).gender;
  }

  // --- Continue Logic (Unchanged) ---
  void _handleContinue() {
    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar( /* ... SnackBar ... */
        const SnackBar( content: Text('Please select your gender'), backgroundColor: Colors.red,),
      );
      return;
    }
    setState(() { _isLoading = true; });
    final onboardingViewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    onboardingViewModel.updateGender(_selectedGender!);
    Navigator.push( context, MaterialPageRoute(builder: (context) => const HobbiesScreen()), );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kSplashBackground, // Use constant
      resizeToAvoidBottomInset: true,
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
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 0),
          child: ConstrainedBox(
             constraints: BoxConstraints(
               minHeight: MediaQuery.of(context).size.height -
                          MediaQuery.of(context).padding.top -
                          MediaQuery.of(context).padding.bottom -
                          kToolbarHeight, // AppBar height
             ),
             child: IntrinsicHeight(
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
                    const SizedBox(height: 40), // Spacing below AppBar/Progress

                    // --- Titles (Consistent position) ---
                    const Text(
                      'I am a',
                      style: TextStyle( fontSize: 28, fontWeight: FontWeight.w700, color: Colors.black87,), // Matched NameEmailPhoneScreen
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select your gender',
                      textAlign: TextAlign.center,
                      style: TextStyle( fontSize: 15, color: Colors.grey.shade700, height: 1.4,),
                    ),
                    const SizedBox(height: 60), // Space before selection

                    // --- Gender Selection Row (Centered) ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Keeps spacing
                      children: [
                        // --- Male Button ---
                        _buildGenderButton(
                          label: 'Male',
                          icon: Icons.male,
                          isSelected: _selectedGender == 'Male',
                          gradient: const LinearGradient( colors: [kMaleBlue, kMaleBlueLight], begin: Alignment.topLeft, end: Alignment.bottomRight,),
                          borderColor: kMaleBlue,
                          shadowColor: kMaleShadow,
                          onTap: () => setState(() { _selectedGender = 'Male'; }),
                        ),
                        // --- Female Button ---
                        _buildGenderButton(
                          label: 'Female',
                          icon: Icons.female,
                          isSelected: _selectedGender == 'Female',
                          gradient: const LinearGradient( colors: [kPrimaryPink, kAccentPink], begin: Alignment.topLeft, end: Alignment.bottomRight,),
                          borderColor: kPrimaryPink,
                          shadowColor: kShadowColor,
                          onTap: () => setState(() { _selectedGender = 'Female'; }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // --- Display Selected Gender ---
                    AnimatedOpacity(
                      opacity: _selectedGender != null ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: _selectedGender != null
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12,),
                            decoration: BoxDecoration( color: kLightPlaceholder, borderRadius: BorderRadius.circular(30),),
                            child: Text( _selectedGender!, style: const TextStyle( fontSize: 18, fontWeight: FontWeight.w600, color: kPrimaryPink,),),
                          )
                        : const SizedBox(height: 42), // Keep space when hidden
                    ),

                    const Spacer(), // Pushes content below up

                    // --- Disclaimer Text ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      child: Text( 'This helps us find the best matches for you', textAlign: TextAlign.center, style: TextStyle( fontSize: 12, color: Colors.grey.shade600, height: 1.4,),),
                    ),
                    const SizedBox(height: 10), // Space above button

                    // --- Continue Button (Consistent position and style) ---
                    SizedBox(
                      width: 250,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading || _selectedGender == null ? null : _handleContinue, // Disable if none selected
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryPink,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: kAccentPink.withOpacity(0.5),
                          shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(50),),
                          elevation: _isLoading ? 0 : 5,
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

  // --- Helper Widget for Gender Button ---
  Widget _buildGenderButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required Gradient? gradient,
    required Color borderColor,
    required Color shadowColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: _isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250), // Slightly faster animation
        width: 140, // Adjusted size
        height: 140,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isSelected ? gradient : null,
          color: isSelected ? null : Colors.white, // Use white when not selected
          border: Border.all(
            color: isSelected ? borderColor.withOpacity(0.8) : Colors.grey.shade300, // Softer border when not selected
            width: isSelected ? 3 : 1.5, // Adjust border width
          ),
          boxShadow: isSelected
              ? [ BoxShadow( color: shadowColor, blurRadius: 15, offset: const Offset(0, 8),) ] // Softer shadow
              : [ BoxShadow( color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2),)], // Subtle shadow when not selected
        ),
        child: Icon(
          icon,
          size: 70, // Adjusted size
          color: isSelected ? Colors.white : Colors.grey.shade400,
        ),
      ),
    );
  }
}