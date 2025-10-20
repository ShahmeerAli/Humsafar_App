import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:hamsafar/viewmodels/onboarding_viewmodel.dart';
import 'package:hamsafar/screens/onboarding/lifestyle_screen.dart';

// --- Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

class ImageSelectionScreen extends StatefulWidget {
  const ImageSelectionScreen({super.key});

  @override
  State<ImageSelectionScreen> createState() => _ImageSelectionScreenState();
}

class _ImageSelectionScreenState extends State<ImageSelectionScreen> {
  final ImagePicker _picker = ImagePicker();
  final bool _isLoading = false; // Note: This isn't used in _handleContinue

  // --- Image Picking Logic (Unchanged) ---
  Future<File?> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage( source: source, imageQuality: 50,);
      if (pickedFile != null) return File(pickedFile.path);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar( SnackBar(content: Text('Error picking image: $e')),);
      print('Error picking image: $e');
    }
    return null;
  }

  // --- Show Options (Gallery/Camera/Remove) ---
  void _showImageSourceActionSheet(BuildContext context, {required int gridIndex}) {
    // ... (This function is correct and unchanged) ...
    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    final bool isProfilePic = (gridIndex == 0);
    final int otherImageIndex = gridIndex - 1; 

    bool isFilled = isProfilePic
        ? viewModel.profilePic != null
        : (otherImageIndex >= 0 && otherImageIndex < viewModel.otherImages.length);

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              if (isFilled)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text('Remove Photo'),
                  onTap: () {
                    Navigator.of(context).pop();
                    if (isProfilePic) {
                      viewModel.setProfilePic(null);
                    } else {
                      viewModel.removeOtherImage(otherImageIndex);
                    }
                  },
                ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: kPrimaryPink),
                title: const Text('Photo Library'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final imageFile = await _pickImage(ImageSource.gallery);
                  if (imageFile != null) {
                    if (isProfilePic) {
                      viewModel.setProfilePic(imageFile);
                    } else if (viewModel.otherImages.length < 5) {
                      viewModel.addOtherImage(imageFile);
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera, color: kPrimaryPink),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final imageFile = await _pickImage(ImageSource.camera);
                  if (imageFile != null) {
                     if (isProfilePic) {
                      viewModel.setProfilePic(imageFile);
                    } else if (viewModel.otherImages.length < 5) {
                       viewModel.addOtherImage(imageFile);
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Continue Logic (Unchanged) ---
  void _handleContinue() {
    final viewModel = Provider.of<OnboardingViewModel>(context, listen: false);
    if (viewModel.profilePic == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a profile picture')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LifestyleScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use context.watch to rebuild when images change
    final viewModel = context.watch<OnboardingViewModel>();
    final bool canContinue = viewModel.profilePic != null;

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
      // --- Use SingleChildScrollView for the whole body ---
      body: SingleChildScrollView(
        // Use standard Padding
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Align titles left
          children: [
            // --- Progress Indicator ---
            Container(
              height: 8,
              decoration: BoxDecoration( color: kLightPlaceholder, borderRadius: BorderRadius.circular(10),),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.5, // Step 5 / 10
                child: Container( decoration: BoxDecoration( color: kPrimaryPink, borderRadius: BorderRadius.circular(10),),),
              ),
            ),
            const SizedBox(height: 40),

            // --- Titles ---
            const Text(
              'Upload Your Photos',
              style: TextStyle( fontSize: 28, fontWeight: FontWeight.w700, color: Colors.black87,),
            ),
            const SizedBox(height: 8),
            Text(
              "Add a profile picture and up to 5 other photos.",
              style: TextStyle( fontSize: 15, color: Colors.grey.shade700, height: 1.4,),
            ),
            const SizedBox(height: 30),

            // --- Image Grid Section ---
            const Text(
              "Profile Picture (Required)",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 10),
            // Main profile picture slot
            AspectRatio(
              aspectRatio: 1.0, // Make it square
              child: _buildImageSlot(context: context, gridIndex: 0, viewModel: viewModel),
            ),
            const SizedBox(height: 25),
            Text(
              "Other Photos (${viewModel.otherImages.length} / 5)", // Dynamic count
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 10),

            // Grid for remaining photos
            GridView.builder(
              shrinkWrap: true, // Needs this inside SingleChildScrollView
              physics: const NeverScrollableScrollPhysics(), // Parent scrolls
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // 3 columns
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.0, // Square items
              ),
              itemCount: 5, // Always show 5 slots for "other photos"
              itemBuilder: (context, index) {
                // gridIndex 1-5
                final gridIndex = index + 1;
                // otherImageIndex 0-4
                final otherImageIndex = index;

                // Show filled slot
                if (otherImageIndex < viewModel.otherImages.length) {
                  return _buildImageSlot(context: context, gridIndex: gridIndex, viewModel: viewModel);
                }
                // Show add button if this is the next available slot
                else if (otherImageIndex == viewModel.otherImages.length) {
                  return _buildAddSlot(context: context, gridIndex: gridIndex);
                }
                // Show empty placeholder
                else {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  );
                }
              },
            ),
            // --- End Image Grid ---

            const SizedBox(height: 40), // Space above button

            // --- Continue Button ---
            SizedBox(
              width: double.infinity, // Full width button
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading || !canContinue ? null : _handleContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryPink,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: canContinue ? kAccentPink.withOpacity(0.5) : Colors.grey.shade300,
                  disabledForegroundColor: canContinue ? Colors.white.withOpacity(0.7) : Colors.grey.shade500,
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
    );
  }

  // --- Helper Widget to build each image slot ---
  Widget _buildImageSlot({
    required BuildContext context,
    required int gridIndex,
    required OnboardingViewModel viewModel,
  }) {
    final bool isProfilePic = (gridIndex == 0);
    final int otherImageIndex = gridIndex - 1;
    File? imageFile = isProfilePic
        ? viewModel.profilePic
        : (otherImageIndex < viewModel.otherImages.length ? viewModel.otherImages[otherImageIndex] : null);
    bool isFilled = imageFile != null;

    return GestureDetector(
      onTap: () => _showImageSourceActionSheet(context, gridIndex: gridIndex),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isProfilePic && !isFilled ? kPrimaryPink.withOpacity(0.6) : Colors.grey.shade300,
            width: isProfilePic && !isFilled ? 2 : 1,
          ),
        ),
        // Use ClipRRect to contain the image
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11.0), // Slightly smaller than container
          child: isFilled
              ? Image.file(
                  imageFile,
                  fit: BoxFit.cover,
                  width: double.infinity, // Fill the container
                  height: double.infinity,
                )
              : Center( // Show Add icon if empty
                  child: Icon(
                    isProfilePic ? Icons.add_a_photo_outlined : Icons.add_circle_outline,
                    size: isProfilePic ? 50 : 30,
                    color: Colors.grey.shade500,
                  ),
                ),
        ),
      ),
    );
  }

  // --- Helper Widget for the "Add More" slot ---
  Widget _buildAddSlot({ required BuildContext context, required int gridIndex,}) {
    return GestureDetector(
      onTap: () => _showImageSourceActionSheet(context, gridIndex: gridIndex),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade300,
            width: 1,
            style: BorderStyle.solid
          ),
        ),
        child: Icon(
          Icons.add,
          size: 30,
          color: Colors.grey.shade500,
        ),
      ),
    );
  }
}