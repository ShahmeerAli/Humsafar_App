import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/models/user_model.dart';
import 'face_detection_screen.dart';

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
  bool _isVerified = false; // Tracks if face detection passed

  Future<void> _handleSubmitProfile() async {
    setState(() {
      _isLoading = true;
    });

    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Not logged in!')));
      setState(() => _isLoading = false);
      return;
    }

    try {
      // 1. Upload Images to Storage
      final storageRef = FirebaseStorage.instance.ref();
      String? profilePicUrl;
      List<String> otherImageUrls = [];

      if (viewModel.profilePic != null) {
        final profileRef = storageRef.child('user_images/${user.uid}/profile.jpg');
        await profileRef.putFile(viewModel.profilePic!);
        profilePicUrl = await profileRef.getDownloadURL();
      }

      for (int i = 0; i < viewModel.otherImages.length; i++) {
        final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
        final otherRef = storageRef.child('user_images/${user.uid}/other_${i}_$timestamp.jpg');
        await otherRef.putFile(viewModel.otherImages[i]);
        String url = await otherRef.getDownloadURL();
        otherImageUrls.add(url);
      }

      // 2. Create User Model
      UserModel finalProfile = UserModel(
        uid: user.uid,
        name: viewModel.name ?? 'N/A',
        email: viewModel.email ?? user.email ?? 'N/A',
        phone: viewModel.phone,
        age: viewModel.age,
        gender: viewModel.gender ?? 'N/A',
        hobbies: viewModel.hobbies,
        profilePicUrl: profilePicUrl,
        photoUrls: otherImageUrls,
        sect: viewModel.sect ?? 'N/A',
        appearance: viewModel.appearance ?? 'N/A',
        maritalStatus: viewModel.maritalStatus ?? 'N/A',
        prayerLevel: viewModel.prayerLevel ?? 'N/A',
        religion: viewModel.religion ?? 'N/A',
        height: (viewModel.height != null && viewModel.height!.isNotEmpty)
            ? int.tryParse(viewModel.height!)
            : null,
        city: viewModel.city ?? 'N/A',
        country: viewModel.country ?? 'N/A',
        profession: viewModel.profession ?? 'N/A',
        education: viewModel.education ?? 'N/A',
        bio: viewModel.familyInfo, 
        familyInfo: viewModel.familyInfo ?? 'N/A',
        createdAt: Timestamp.now(),
        isProfileComplete: true,
        
        // Save Verification Status
        isVerified: _isVerified, 
        
        // Initialize Empty Lists
        likedBy: [], 
        matches: [],
        isPhotosBlurred: false,
      );

      // 3. Save to Firestore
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

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);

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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: kLightPlaceholder,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1.0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: kPrimaryPink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Ready to Go?',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please verify your identity to proceed.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 10, bottom: 20),
                  child: Column(
                    children: [
                      // --- EXISTING PROFILE SUMMARY ---
                      _buildSection('Basic Information', [
                        _buildInfoRow('Name', viewModel.name ?? 'N/A'),
                        _buildInfoRow('Age', viewModel.ageDisplay),
                      ]),
                      const SizedBox(height: 20),
                      
                      // --- VERIFICATION SECTION ---
                      if (!_isVerified)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            border: Border.all(color: Colors.redAccent),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.gpp_bad_rounded, size: 40, color: Colors.redAccent),
                              const SizedBox(height: 10),
                              const Text(
                                "Identity Not Verified",
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
                              ),
                              const SizedBox(height: 15),
                              ElevatedButton(
                                onPressed: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const FaceDetectionScreen()),
                                  );
                                  if (result == true) {
                                    setState(() => _isVerified = true);
                                    // ignore: use_build_context_synchronously
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Verification Successful!")),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text("Verify Identity Now"),
                              )
                            ],
                          ),
                        )
                      else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            border: Border.all(color: Colors.green),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.verified, color: Colors.green),
                              SizedBox(width: 10),
                              Text("Identity Verified", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // --- COMPLETE PROFILE BUTTON ---
              SizedBox(
                width: 250,
                height: 56,
                child: ElevatedButton(
                  onPressed: (_isLoading || !_isVerified) ? null : _handleSubmitProfile,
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
                      : Text(
                          !_isVerified ? 'Verify First' : 'Complete Profile',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryPink)),
          const Divider(height: 24, thickness: 0.5),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value.isEmpty ? 'Not specified' : value)),
        ],
      ),
    );
  }
}