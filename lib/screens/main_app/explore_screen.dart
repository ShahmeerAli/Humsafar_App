import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';

// --- Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kLightPlaceholder = Color(0xFFFFE9F1);
// New color for the text gradient
const Color kDarkPink = Color(0xFF880E4F); // A dark, rich pink/maroon

// --- Dummy Data Structure ---
// Using a simple class to hold the dummy data
class DummyProfile {
  final String id;
  final String name;
  final int age;
  final String location;
  final IconData icon; // Using an icon instead of an image

  DummyProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.location,
    required this.icon,
  });
}

// Renamed from DashBoard to ExploreScreen
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  // Renamed from DashBoardState
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final CardSwiperController _controller = CardSwiperController();

  // --- USE DUMMY PROFILE DATA ---
  final List<DummyProfile> _dummyProfiles = [
    DummyProfile(
      id: '1',
      name: 'Aisha K.',
      age: 26,
      location: 'Islamabad, PK',
      icon: Icons.face_3_outlined,
    ),
    DummyProfile(
      id: '2',
      name: 'Bilal M.',
      age: 29,
      location: 'Lahore, PK',
      icon: Icons.face_outlined,
    ),
    DummyProfile(
      id: '3',
      name: 'Fatima R.',
      age: 24,
      location: 'Karachi, PK',
      icon: Icons.face_retouching_natural_outlined,
    ),
    DummyProfile(
      id: '4',
      name: 'Usman S.',
      age: 31,
      location: 'Rawalpindi, PK',
      icon: Icons.face_6_outlined,
    ),
    DummyProfile(
      id: '5',
      name: 'Zoya A.',
      age: 27,
      location: 'Peshawar, PK',
      icon: Icons.face_4_outlined,
    ),
  ];

  // --- Teammate's Synchronous Swipe Logic ---
  bool _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    // Add print statements to show it's working
    if (direction == CardSwiperDirection.right) {
      print('Liked (Dummy): ${_dummyProfiles[previousIndex].name}');
    } else if (direction == CardSwiperDirection.left) {
      print('Noped (Dummy): ${_dummyProfiles[previousIndex].name}');
    } else if (direction == CardSwiperDirection.top) {
      print('Superliked (Dummy): ${_dummyProfiles[previousIndex].name}');
    }
    return true; // Return true as per teammate's code
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffffffff), kSplashBackground], // Use constant
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Top Bar (Teammate's UI) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: IconButton(
                      // Use IconButton for tap effect
                      icon: Image.asset("assets/images/filter.png"),
                      onPressed: () => print("Filter pressed"),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: IconButton(
                      // Use IconButton
                      icon: Image.asset("assets/images/heart.png"),
                      onPressed: () => print("Likes pressed"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20, width: double.infinity),

              // --- Card Swiper (Teammate's Widget) ---
              Container(
                width: double.infinity,
                height: 550, // Use teammate's fixed height
                child: CardSwiper(
                  controller: _controller,
                  onSwipe: _onSwipe, // Use our updated function
                  cardsCount: _dummyProfiles.length,
                  cardBuilder:
                      (context, index, percentThresholdX, percentThresholdY) {
                        final profile =
                            _dummyProfiles[index]; // Get current profile
                        return InkWell(
                          onTap: () {},
                          child: Card(
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            shadowColor: Colors.pink.shade300,
                            child: ClipRRect(
                              // Clip children to card's rounded border
                              borderRadius: BorderRadius.circular(18),
                              child: Stack(
                                fit:
                                    StackFit.expand, // Make stack fill the card
                                children: [
                                  // --- ENHANCED: Icon Background ---
                                  Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          kLightPlaceholder,
                                          kAccentPink,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: Icon(
                                      profile.icon, // Use IconData
                                      size: 200, // Make icon large
                                      color: kPrimaryPink.withOpacity(0.7),
                                    ),
                                  ),

                                  // --- ENHANCED: Text Gradient ---
                                  Positioned.fill(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            kDarkPink.withOpacity(0.85),
                                            Colors.transparent,
                                          ],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.center,
                                          stops: const [0.0, 0.5],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // --- FIXED: Dynamic Text Layout ---
                                  Positioned(
                                    bottom: 20, // Add padding from bottom
                                    left: 20,
                                    right: 20,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              profile.name, // Use dynamic name
                                              style: const TextStyle(
                                                fontSize: 26,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                shadows: [
                                                  Shadow(
                                                    blurRadius: 2,
                                                    color: Colors.black54,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              profile.age
                                                  .toString(), // Use dynamic age
                                              style: const TextStyle(
                                                fontSize: 24,
                                                color: Colors.white,
                                                fontWeight: FontWeight.w300,
                                                shadows: [
                                                  Shadow(
                                                    blurRadius: 2,
                                                    color: Colors.black54,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.location_on_outlined,
                                              color: Colors.white.withOpacity(
                                                0.9,
                                              ),
                                              size: 18,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              profile
                                                  .location, // Use dynamic location
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: Colors.white.withOpacity(
                                                  0.9,
                                                ),
                                                shadows: const [
                                                  Shadow(
                                                    blurRadius: 2,
                                                    color: Colors.black54,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                ),
              ),
              const SizedBox(width: double.infinity, height: 20),

              // --- Bottom Buttons (Teammate's UI, Connected Logic) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {}, // CONNECTED
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.white,
                      elevation: 10,
                      shadowColor: Colors.red.shade100,
                    ),
                    child: Image.asset(
                      "assets/images/delete.png",
                      width: 35,
                      height: 35,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {}, // CONNECTED
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(24),
                      backgroundColor: Colors.white,
                      shadowColor: Colors.pink,
                      elevation: 10,
                    ),
                    child: Image.asset(
                      "assets/images/like.png",
                      width: 45,
                      height: 45,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {}, // CONNECTED
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.white,
                      elevation: 10,
                      shadowColor: Colors.yellow.shade200,
                    ),
                    child: Image.asset(
                      "assets/images/star.png",
                      width: 35,
                      height: 35,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
