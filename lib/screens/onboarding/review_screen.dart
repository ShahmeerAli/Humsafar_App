import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/models/user_model.dart';

// --- Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _isLoading = false;

  // --- SUBMIT PROFILE LOGIC (Unchanged) ---
  Future<void> _handleSubmitProfile() async {
    setState(() {
      _isLoading = true;
    });
    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error: Not logged in!')));
      if (mounted)
        setState(() {
          _isLoading = false;
        });
      return;
    }
    try {
      String? profilePicUrl = null; // Workaround
      List<String> otherImageUrls = []; // Workaround
      UserModel finalProfile = UserModel(
        uid: user.uid,
        name: viewModel.name ?? 'N/A',
        email: viewModel.email ?? user.email ?? 'N/A',
        phone: viewModel.phone,
        age: viewModel.age,
        gender: viewModel.gender ?? 'N/A',
        religion: viewModel.religion ?? 'N/A',
        sect: viewModel.sect ?? 'N/A',
        maritalStatus: viewModel.maritalStatus ?? 'N/A',
        prayerLevel: viewModel.prayerLevel ?? 'N/A',
        appearance: viewModel.appearance ?? 'N/A',
        familyInfo: viewModel.familyInfo ?? 'N/A',
        hobbies: viewModel.hobbies,
        preferences: viewModel.preferences,
        height: (viewModel.height != null && viewModel.height!.isNotEmpty)
            ? int.tryParse(viewModel.height!)
            : null,
        city: viewModel.city ?? 'N/A',
        country: viewModel.country ?? 'N/A',
        profession: viewModel.profession ?? 'N/A',
        education: viewModel.education ?? 'N/A',
        profilePicUrl: profilePicUrl,
        photoUrls: otherImageUrls,
        createdAt: Timestamp.now(),
        isProfileComplete: true,
      );
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(finalProfile.toMap());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile Saved Successfully!'),
            duration: Duration(milliseconds: 1500),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 50));
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    } catch (e) {
      print('Error saving profile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving profile: ${e.toString()}')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  // --- END SUBMIT LOGIC ---

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    final prefsAgeRange = viewModel.prefsAgeRangeDisplay;
    final prefsMaritalStatus = viewModel.prefsMaritalStatusDisplay;
    final prefsSect = viewModel.prefsSectDisplay;

    return Scaffold(
      backgroundColor: kSplashBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kPrimaryPink),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Review Profile',
          style: TextStyle(color: kPrimaryPink, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      // --- SIMPLE LAYOUT: Column -> Expanded -> SingleChildScrollView ---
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
                  widthFactor: 1.0, // Step 10 / 10
                  child: Container(
                    decoration: BoxDecoration(
                      color: kPrimaryPink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24), // Reduced space
              // --- 2. Titles ---
              const Text(
                'Ready to Go?', // Changed title
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please review your details one last time.', // Changed subtitle
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // --- 3. Review Sections (Scrollable) ---
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    top: 10,
                    bottom: 20,
                  ), // Add padding for scrolling
                  child: Column(
                    children: [
                      // Header Icon (moved inside scroll)
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              kPrimaryPink.withOpacity(0.8),
                              kPrimaryPink,
                            ],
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
                          Icons.check_circle_outline,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 30),

                      _buildSection('Basic Information', [
                        _buildInfoRow('Name', viewModel.name ?? 'N/A'),
                        _buildInfoRow('Email', viewModel.email ?? 'N/A'),
                        _buildInfoRow('Phone', viewModel.phone ?? 'N/A'),
                        _buildInfoRow('Age', viewModel.ageDisplay),
                        _buildInfoRow('Gender', viewModel.gender ?? 'N/A'),
                      ]),
                      const SizedBox(height: 20),

                      _buildSection('Lifestyle', [
                        _buildInfoRow('Religion', viewModel.religionDisplay),
                        _buildInfoRow('Sect', viewModel.sectDisplay),
                        _buildInfoRow(
                          'Prayer Level',
                          viewModel.prayerLevelDisplay,
                        ),
                        _buildInfoRow(
                          _getAppearanceLabel(context),
                          viewModel.appearanceDisplay,
                        ),
                      ]),
                      const SizedBox(height: 20),

                      _buildSection('Personal Details', [
                        _buildInfoRow(
                          'Height',
                          viewModel.heightDisplay +
                              ((viewModel.height != null &&
                                      viewModel.height!.isNotEmpty)
                                  ? ' cm'
                                  : ''),
                        ),
                        _buildInfoRow('City', viewModel.cityDisplay),
                        _buildInfoRow('Country', viewModel.countryDisplay),
                        _buildInfoRow(
                          'Profession',
                          viewModel.professionDisplay,
                        ),
                        _buildInfoRow('Education', viewModel.educationDisplay),
                      ]),
                      const SizedBox(height: 20),

                      _buildSection('Family & Bio', [
                        _buildInfoRow(
                          'Info',
                          viewModel.familyInfoDisplay,
                          isMultiLine: true,
                        ),
                      ]),
                      const SizedBox(height: 20),

                      _buildSection('Hobbies', [
                        _buildInfoRow(
                          'Interests',
                          viewModel.hobbiesDisplay,
                          isMultiLine: true,
                        ),
                      ]),
                      const SizedBox(height: 20),

                      _buildSection('Photos', [
                        if (viewModel.profilePic != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(
                                  width: 120,
                                  child: Text(
                                    "Profile Pic:",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    viewModel.profilePic!,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (viewModel.otherImages.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 5.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(
                                  width: 120,
                                  child: Text(
                                    "Other Pics:",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: viewModel.otherImages
                                        .map(
                                          (file) => ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Image.file(
                                              file,
                                              width: 60,
                                              height: 60,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ]),
                      const SizedBox(height: 20),

                      _buildSection('Partner Preferences', [
                        _buildInfoRow('Age Range', prefsAgeRange),
                        _buildInfoRow(
                          'Marital Status',
                          prefsMaritalStatus,
                          isMultiLine: true,
                        ),
                        _buildInfoRow('Sect', prefsSect, isMultiLine: true),
                      ]),
                    ],
                  ),
                ),
              ),

              // --- End Scrolling Content ---
              const SizedBox(height: 20), // Space above button
              // --- 5. Complete Button (Fixed at bottom) ---
              SizedBox(
                width: 250,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmitProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryPink,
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
                          'Complete Profile',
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

  // --- Helper Widgets ---
  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: kPrimaryPink,
            ),
          ),
          const Divider(height: 24, thickness: 0.5),
          ...children,
        ],
      ),
    );
  }

  // --- FIXED _buildInfoRow ---
  Widget _buildInfoRow(String label, String value, {bool isMultiLine = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110, // Adjusted width
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not specified' : value,
              // --- FIX ---
              maxLines: isMultiLine ? 10 : 1, // Allow multiple lines OR just 1
              overflow: isMultiLine
                  ? TextOverflow.clip
                  : TextOverflow.ellipsis, // Ellipsis for single line
              // --- END FIX ---
              style: TextStyle(
                fontSize: 14,
                color: value.isEmpty ? Colors.grey.shade500 : Colors.black54,
                height: isMultiLine ? 1.4 : 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
  // --- END FIX ---

  String _getAppearanceLabel(BuildContext context) {
    final gender = Provider.of<OnboardingViewModel>(
      context,
      listen: false,
    ).gender;
    return gender?.toLowerCase() == 'male' ? 'Beard' : 'Hijab/Niqab';
  }
}
