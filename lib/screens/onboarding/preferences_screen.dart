import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/marital_status_screen.dart';

// --- Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen>
    with SingleTickerProviderStateMixin {
  // --- State & Animation ---
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isLoading = false;
  late RangeValues _ageRange;
  late List<String> _selectedMaritalStatus;
  late List<String> _selectedSect;

  // Options
  final List<String> _maritalStatusOptions = [
    'Never Married',
    'Divorced',
    'Widowed',
  ];
  final List<String> _sectOptions = ['Sunni', 'Shia', 'Just Muslim', 'Other'];

  @override
  void initState() {
    super.initState();
    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    List<dynamic> agePrefs =
        viewModel.preferences['ageRange'] as List<dynamic>? ?? [18, 50];
    _ageRange = RangeValues(
      (agePrefs[0] as num).toDouble(),
      (agePrefs[1] as num).toDouble(),
    );
    _selectedMaritalStatus = List<String>.from(
      viewModel.preferences['prefsMaritalStatus'] as List<dynamic>? ?? [],
    );
    _selectedSect = List<String>.from(
      viewModel.preferences['prefsSect'] as List<dynamic>? ?? [],
    );

    // Animation
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // --- Submit Logic (Renamed to _handleContinue) ---
  void _handleContinue() {
    if (_selectedMaritalStatus.isEmpty || _selectedSect.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one option in each category'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final onboardingViewModel = Provider.of<OnboardingViewModel>(
      context,
      listen: false,
    );
    onboardingViewModel.updatePreferences(
      newAgeRange: _ageRange,
      newMaritalStatus: _selectedMaritalStatus,
      newSect: _selectedSect,
    );

    // Navigate to MaritalStatusScreen
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MaritalStatusScreen()),
    );

    // Reset loading state in case user navigates back
    if (mounted) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted)
          setState(() {
            _isLoading = false;
          });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
      // --- Use SafeArea -> Padding -> Column ---
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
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
                  widthFactor: 0.9, // Step 9 / 10
                  child: Container(
                    decoration: BoxDecoration(
                      color: kPrimaryPink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // --- 2. Header Icon ---
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [kPrimaryPink.withOpacity(0.8), kPrimaryPink],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: kShadowColor,
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.favorite_border,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- 3. Titles ---
              const Text(
                'Partner Preferences',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tell us what you\'re looking for in a partner', // Tweaked subtitle
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 30),

              // --- 4. Scrolling Content ---
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      children: [
                        // --- Age Range Section ---
                        _buildSectionCard(
                          icon: Icons.calendar_today,
                          title: 'Age Range',
                          subtitle:
                              '${_ageRange.start.toInt()} - ${_ageRange.end.toInt()} years',
                          child: Column(
                            children: [
                              const SizedBox(height: 10),
                              RangeSlider(
                                values: _ageRange,
                                min: 18,
                                max: 60, // Expanded range
                                divisions: 42, // (60 - 18)
                                activeColor: kPrimaryPink,
                                inactiveColor: kPrimaryPink.withOpacity(0.2),
                                labels: RangeLabels(
                                  _ageRange.start.toInt().toString(),
                                  _ageRange.end.toInt().toString(),
                                ),
                                onChanged: (RangeValues values) {
                                  setState(() {
                                    _ageRange = values;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // --- Marital Status Section ---
                        _buildSectionCard(
                          icon: Icons.favorite_border, // Using different icon
                          title: 'Marital Status',
                          subtitle: _selectedMaritalStatus.isEmpty
                              ? 'Select preferred status'
                              : _selectedMaritalStatus.join(', '),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 0, // Reduced runSpacing
                              children: _maritalStatusOptions.map((status) {
                                final isSelected = _selectedMaritalStatus
                                    .contains(status);
                                return FilterChip(
                                  label: Text(status),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedMaritalStatus.add(status);
                                      } else {
                                        _selectedMaritalStatus.remove(status);
                                      }
                                    });
                                  },
                                  selectedColor: kPrimaryPink.withOpacity(0.1),
                                  checkmarkColor: kPrimaryPink,
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? kPrimaryPink
                                        : Colors.black87,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                  side: BorderSide(
                                    color: isSelected
                                        ? kPrimaryPink
                                        : Colors.grey.shade300,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  showCheckmark: true,
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // --- Sect Section ---
                        _buildSectionCard(
                          icon: Icons.mosque_outlined, // Using different icon
                          title: 'Sect',
                          subtitle: _selectedSect.isEmpty
                              ? 'Select preferred sects'
                              : _selectedSect.join(', '),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 0,
                              children: _sectOptions.map((sect) {
                                final isSelected = _selectedSect.contains(sect);
                                return FilterChip(
                                  label: Text(sect),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedSect.add(sect);
                                      } else {
                                        _selectedSect.remove(sect);
                                      }
                                    });
                                  },
                                  selectedColor: kPrimaryPink.withOpacity(0.1),
                                  checkmarkColor: kPrimaryPink,
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? kPrimaryPink
                                        : Colors.black87,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                  side: BorderSide(
                                    color: isSelected
                                        ? kPrimaryPink
                                        : Colors.grey.shade300,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  showCheckmark: true,
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // --- End Scrolling Content ---
              const SizedBox(height: 20), // Space above button
              // --- 5. Continue Button ---
              SizedBox(
                width: 250,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : _handleContinue, // Use renamed function
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryPink, // Solid style
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: kAccentPink.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    elevation: _isLoading ? 0 : 5,
                    shadowColor: kShadowColor,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          // Use "Continue"
                          'Continue',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 40), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }

  // --- Teammate's Helper Widget (Unchanged and Good) ---
  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: kPrimaryPink.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: kPrimaryPink, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}
