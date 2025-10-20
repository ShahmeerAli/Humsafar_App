import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/image_selection_screen.dart';

// --- Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

class HobbiesScreen extends StatefulWidget {
  const HobbiesScreen({super.key});

  @override
  State<HobbiesScreen> createState() => _HobbiesScreenState();
}

class _HobbiesScreenState extends State<HobbiesScreen> {
  // --- Data & State ---
  final List<Map<String, String>> _interests = [
    {'name': "Reading", 'image': 'assets/images/book.png'},
    {'name': "Photography", 'image': 'assets/images/diaphragm.png'},
    {'name': "Gaming", 'image': 'assets/images/games.png'},
    {'name': "Music", 'image': 'assets/images/music.png'},
    {'name': "Travel", 'image': 'assets/images/plane.png'},
    {'name': "Painting", 'image': 'assets/images/paint.png'},
    {'name': "Politics", 'image': 'assets/images/politics.png'},
    {'name': "Cooking", 'image': 'assets/images/cooking.png'},
    {'name': "Sports", 'image': 'assets/images/basketball.png'},
    {'name': "Fashion", 'image': 'assets/images/fashion.png'},
    {'name': "Charity", 'image': 'assets/images/charity.png'},
    {'name': "Pets", 'image': 'assets/images/pawprint.png'},
  ];

  final Set<String> _selectedHobbies = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final initialHobbies = Provider.of<OnboardingViewModel>(context, listen: false).hobbies;
    _selectedHobbies.addAll(initialHobbies);
  }

  // --- Continue Logic (Unchanged) ---
  void _handleContinue() {
    if (_selectedHobbies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one interest'), duration: Duration(seconds: 1)),
      );
      return;
    }
    setState(() { _isLoading = true; });
    final onboardingViewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    onboardingViewModel.updateHobbies(_selectedHobbies.toList());
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ImageSelectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canContinue = _selectedHobbies.isNotEmpty;

    return Scaffold(
      backgroundColor: kSplashBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kPrimaryPink),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          // --- SIMPLE LAYOUT: COLUMN ---
          // This Column lays out its children vertically.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- 1. Progress Indicator ---
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: kLightPlaceholder,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.4, // Step 4 / 10
                  child: Container(
                    decoration: BoxDecoration(
                      color: kPrimaryPink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // --- 2. Titles ---
              const Text(
                "Select up to 3 interests",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Tell us what piques your curiosity and passions",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 30),

              // --- 3. Hobbies Grid (FIXED) ---
              // Expanded gives the GridView a finite, defined space
              // (all the space left in the Column).
              Expanded(
                // GridView.builder is a simple, standard widget for grids.
                // It will scroll internally if the content overflows.
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,    // 3 columns
                    crossAxisSpacing: 12, // Space between columns
                    mainAxisSpacing: 12,  // Space between rows
                    childAspectRatio: 1.0,  // Makes the items square
                  ),
                  itemCount: _interests.length,
                  itemBuilder: (context, index) {
                    final interest = _interests[index];
                    final interestName = interest['name']!;
                    final isSelected = _selectedHobbies.contains(interestName);

                    // Use GestureDetector for tap detection
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedHobbies.remove(interestName);
                          } else if (_selectedHobbies.length < 3) {
                            _selectedHobbies.add(interestName);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Maximum 3 interests allowed'), duration: Duration(seconds: 1)),
                            );
                          }
                        });
                      },
                      // Use AnimatedContainer for selection visual
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected ? kPrimaryPink : Colors.white,
                          borderRadius: BorderRadius.circular(12), // Square box
                          border: Border.all(
                            color: isSelected ? kPrimaryPink : Colors.grey.shade300,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected ? kShadowColor.withOpacity(0.5) : Colors.black.withOpacity(0.06),
                              blurRadius: isSelected ? 8 : 4,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        // Content of the box (Icon + Text)
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              interest['image']!,
                              width: 32, // Icon size
                              height: 32,
                              color: isSelected ? Colors.white : Colors.black.withOpacity(0.7),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              interestName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // --- End Interests Grid ---

              const SizedBox(height: 20), // Space above button

              // --- 4. Continue Button (at bottom) ---
              SizedBox(
                width: 250,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading || !canContinue ? null : _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryPink,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: canContinue ? kAccentPink.withOpacity(0.5) : Colors.grey.shade300,
                    disabledForegroundColor: canContinue ? Colors.white.withOpacity(0.7) : Colors.grey.shade500,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                    elevation: _isLoading ? 0 : 5,
                    shadowColor: kShadowColor,
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : const Text('Continue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                ),
              ),
              const SizedBox(height: 40), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }
}