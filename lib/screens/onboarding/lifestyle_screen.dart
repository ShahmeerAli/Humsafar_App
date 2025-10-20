import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/personal_details_screen.dart';

// --- Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

class LifestyleScreen extends StatefulWidget {
  const LifestyleScreen({super.key});

  @override
  State<LifestyleScreen> createState() => _LifestyleScreenState();
}

class _LifestyleScreenState extends State<LifestyleScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // --- Local State ---
  String? _selectedReligion;
  String? _selectedSect;
  String? _selectedPrayerLevel;
  String? _selectedAppearance;

  // --- Dropdown Options ---
  final List<String> _religionOptions = ['Islam', 'Christianity', 'Hinduism', 'Other', 'Prefer not to say'];
  final Map<String, List<String>> _sectOptions = {
    'Islam': ['Sunni', 'Shia', 'Just Muslim', 'Other'],
  };
  final List<String> _prayerLevelOptions = ['Prays 5x', 'Prays sometimes', 'Jummah only', 'Never'];
  final List<String> _appearanceOptions = ['Yes, always', 'Sometimes', 'No'];

  @override
  void initState() {
    super.initState();
    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    _selectedReligion = viewModel.religion;
    _selectedSect = viewModel.sect;
    _selectedPrayerLevel = viewModel.prayerLevel;
    _selectedAppearance = viewModel.appearance;
  }

  // --- Dynamic labels/icons ---
  String _getAppearanceLabel(BuildContext context) {
    final gender = Provider.of<OnboardingViewModel>(context, listen: false).gender;
    return gender?.toLowerCase() == 'male' ? 'Beard' : 'Hijab/Niqab';
  }

  IconData _getAppearanceIcon(BuildContext context) {
    final gender = Provider.of<OnboardingViewModel>(context, listen: false).gender;
    return gender?.toLowerCase() == 'male' ? Icons.face_retouching_natural : Icons.face_3;
  }

  // --- Submit Logic ---
  void _handleNext() {
    if (_formKey.currentState!.validate()) {
      setState(() { _isLoading = true; });

      final onboardingViewModel = Provider.of<OnboardingViewModel>(context, listen: false);

      onboardingViewModel.updateLifestyleInfo(
        newReligion: _selectedReligion,
        newSect: _selectedReligion == 'Islam' ? _selectedSect : null,
        newPrayerLevel: _selectedReligion == 'Islam' ? _selectedPrayerLevel : null,
        newAppearance: _selectedAppearance,
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PersonalDetailsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appearanceLabel = _getAppearanceLabel(context);
    final appearanceIcon = _getAppearanceIcon(context);
    
    // Check if the selected religion is Islam
    final bool isMuslim = _selectedReligion == 'Islam';
    // Get the list of sects for the selected religion, or an empty list
    final List<String> currentSectOptions = _sectOptions[_selectedReligion] ?? [];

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- 1. Progress Indicator ---
              Container(
                height: 8,
                decoration: BoxDecoration( color: kLightPlaceholder, borderRadius: BorderRadius.circular(10),),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.6, // Step 6 / 10
                  child: Container( decoration: BoxDecoration( color: kPrimaryPink, borderRadius: BorderRadius.circular(10),),),
                ),
              ),
              const SizedBox(height: 40),

              // --- 2. Titles (Consistent) ---
              const Text(
                'Tell us about your lifestyle',
                textAlign: TextAlign.center,
                style: TextStyle( fontSize: 28, fontWeight: FontWeight.w700, color: Colors.black87,),
              ),
              const SizedBox(height: 8),
              Text(
                'This helps us find compatible matches for you.',
                textAlign: TextAlign.center,
                style: TextStyle( fontSize: 15, color: Colors.grey.shade700, height: 1.4,),
              ),
              const SizedBox(height: 30),

              // --- 3. Form Fields (in a scrollable area) ---
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Religion Dropdown ---
                        _buildDropdown(
                          label: 'Religion',
                          icon: Icons.mosque_outlined,
                          hint: 'Select your religion',
                          value: _selectedReligion,
                          items: _religionOptions,
                          onChanged: (newValue) {
                            setState(() {
                              _selectedReligion = newValue;
                              // Reset dependent fields
                              _selectedSect = null;
                              _selectedPrayerLevel = null;
                            });
                          },
                          validator: (value) => value == null ? 'Please select your religion' : null,
                        ),
                        
                        // --- Conditional Prayer Level Dropdown ---
                        if (isMuslim) ...[
                          const SizedBox(height: 20),
                          _buildDropdown(
                            label: 'Prayer Level',
                            icon: Icons.access_time,
                            hint: 'Select prayer frequency',
                            value: _selectedPrayerLevel,
                            items: _prayerLevelOptions,
                            onChanged: (newValue) {
                              setState(() { _selectedPrayerLevel = newValue; });
                            },
                            // Required only if user is Muslim
                            validator: (value) => value == null ? 'Please select prayer level' : null,
                          ),
                        ],
                        
                        // --- Conditional Sect Dropdown ---
                        if (isMuslim && currentSectOptions.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          _buildDropdown(
                            label: 'Religious Sect',
                            icon: Icons.menu_book,
                            hint: 'Select your sect',
                            value: _selectedSect,
                            items: currentSectOptions,
                            onChanged: (newValue) {
                              setState(() { _selectedSect = newValue; });
                            },
                            validator: (value) => value == null ? 'Please select your sect' : null,
                          ),
                        ],

                        // --- Appearance Dropdown (Always shows) ---
                        const SizedBox(height: 20),
                        _buildDropdown(
                          label: appearanceLabel,
                          icon: appearanceIcon,
                          hint: 'Select option',
                          value: _selectedAppearance,
                          items: _appearanceOptions,
                          onChanged: (newValue) {
                            setState(() { _selectedAppearance = newValue; });
                          },
                          validator: (value) => value == null ? 'Please select an option' : null,
                        ),
                        
                        const SizedBox(height: 40), // Padding at end of scroll
                      ],
                    ),
                  ),
                ),
              ),
              // --- End Form Fields ---

              const SizedBox(height: 20), // Space above button

              // --- 4. Continue Button (Consistent) ---
              SizedBox(
                width: 250,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryPink,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: kAccentPink.withOpacity(0.5),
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

  // --- Helper for consistent DropdownButton styling ---
  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String hint,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: kPrimaryPink),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kPrimaryPink, width: 2)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
            filled: true,
            fillColor: Colors.white.withOpacity(0.8), // Use consistent fill
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 12.0,
            ),
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: _isLoading ? null : onChanged,
          validator: validator,
        ),
      ],
    );
  }
}