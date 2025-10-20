import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
// Import placeholder detail screen if needed
// import 'package:hamsafar/screens/main_app/user_profile_detail_screen.dart';

// --- Color Constants ---
const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kShadowColor = Color.fromRGBO(255, 80, 105, 0.3);
const Color kLightPlaceholder = Color(0xFFFFE9F1);
// New color for the text gradient
const Color kDarkPink = Color(0xFF880E4F); // A dark, rich pink/maroon

// Dummy data structure
class DummyProfile {
  final String id;
  final String name;
  final int age;
  final String location;
  final IconData icon;
  DummyProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.location,
    required this.icon,
  });
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final CardSwiperController _controller = CardSwiperController();

  // --- DUMMY DATA with Icons ---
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
  // --- END DUMMY DATA ---

  // --- Simplified Swipe Logic ---
  Future<bool> _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) async {
    if (_dummyProfiles.isEmpty || previousIndex >= _dummyProfiles.length) {
      return false;
    }
    final swipedUser = _dummyProfiles[previousIndex];

    if (direction == CardSwiperDirection.right) {
      print('Liked (Dummy): ${swipedUser.name}');
    } else if (direction == CardSwiperDirection.left) {
      print('Noped (Dummy): ${swipedUser.name}');
    } else if (direction == CardSwiperDirection.top) {
      print('Superliked (Dummy): ${swipedUser.name}');
    }
    return true;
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
              // --- Top Bar (Using Teammate's Assets) ---
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ), // Standard padding
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Image.asset(
                        "assets/images/filter.png",
                        width: 28,
                        height: 28,
                      ), // Standard icon size
                      onPressed: () {
                        print("Filter Tapped (Dummy)");
                      },
                      tooltip: 'Filter',
                    ),
                    IconButton(
                      icon: Image.asset(
                        "assets/images/heart.png",
                        width: 28,
                        height: 28,
                      ), // Standard icon size
                      onPressed: () {
                        print("Likes Tapped (Dummy)");
                      },
                      tooltip: 'Likes',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10), // Reduced space
              // --- Card Swiper Area ---
              Expanded(
                child: (_dummyProfiles.isEmpty)
                    ? const Center(child: Text('No profiles loaded.'))
                    : Column(
                        children: [
                          Expanded(
                            child: CardSwiper(
                              controller: _controller,
                              cardsCount: _dummyProfiles.length,
                              onSwipe: _onSwipe,
                              numberOfCardsDisplayed: _dummyProfiles.length > 1
                                  ? 2
                                  : 1,
                              backCardOffset: const Offset(0, 30),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              cardBuilder: (context, index, percentThresholdX, percentThresholdY) {
                                final profile = _dummyProfiles[index];
                                return InkWell(
                                  onTap: () {
                                    print("Tapped on ${profile.name}");
                                    // Navigator.push(context, MaterialPageRoute(builder: (context)=>DetailsScreen()));
                                  },
                                  child: Card(
                                    elevation: 5,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    shadowColor: Colors.pink.shade100,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(18),
                                      child: Stack(
                                        fit: StackFit.expand,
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
                                              profile.icon,
                                              size: 150,
                                              color: kPrimaryPink.withOpacity(
                                                0.8,
                                              ),
                                            ),
                                          ),
                                          // --- ENHANCED: Gradient Overlay ---
                                          Positioned.fill(
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    // Use a dark pink/maroon instead of black
                                                    kDarkPink.withOpacity(0.85),
                                                    Colors.transparent,
                                                  ],
                                                  begin: Alignment.bottomCenter,
                                                  end: Alignment
                                                      .center, // Fade faster
                                                  stops: const [
                                                    0.0,
                                                    0.5,
                                                  ], // Start fade from bottom 50%
                                                ),
                                              ),
                                            ),
                                          ),
                                          // --- User Info Text ---
                                          Positioned(
                                            bottom: 20, // Increased padding
                                            left: 20,
                                            right: 20,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      profile.name,
                                                      style: const TextStyle(
                                                        fontSize:
                                                            26, // Larger font
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.white,
                                                        shadows: [
                                                          Shadow(
                                                            blurRadius: 2,
                                                            color:
                                                                Colors.black54,
                                                          ),
                                                        ],
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      profile.age.toString(),
                                                      style: const TextStyle(
                                                        fontSize:
                                                            24, // Larger font
                                                        color: Colors.white,
                                                        fontWeight: FontWeight
                                                            .w300, // Lighter weight
                                                        shadows: [
                                                          Shadow(
                                                            blurRadius: 2,
                                                            color:
                                                                Colors.black54,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(
                                                  height: 6,
                                                ), // More space
                                                Row(
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .location_on_outlined,
                                                      color: Colors.white
                                                          .withOpacity(0.9),
                                                      size: 18, // Larger icon
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      // Allow location to wrap if needed, or ellipsis
                                                      child: Text(
                                                        profile.location,
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          color: Colors.white
                                                              .withOpacity(0.9),
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          shadows: const [
                                                            Shadow(
                                                              blurRadius: 2,
                                                              color: Colors
                                                                  .black54,
                                                            ),
                                                          ],
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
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
                          // --- Action Buttons (Using Teammate's Assets) ---
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 20.0,
                              horizontal: 24.0,
                            ), // Added horizontal padding
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                // --- Nope Button ---
                                ElevatedButton(
                                  onPressed: () {}, // Connected
                                  style: ElevatedButton.styleFrom(
                                    shape: const CircleBorder(),
                                    padding: const EdgeInsets.all(
                                      16,
                                    ), // Consistent padding
                                    backgroundColor: Colors.white,
                                    elevation: 5,
                                    shadowColor: Colors.red.shade100,
                                  ),
                                  child: Image.asset(
                                    "assets/images/delete.png",
                                    width: 30,
                                    height: 30,
                                  ), // Adjusted size
                                ),
                                // --- Like Button ---
                                ElevatedButton(
                                  onPressed: () {}, // Connected
                                  style: ElevatedButton.styleFrom(
                                    shape: const CircleBorder(),
                                    padding: const EdgeInsets.all(24), // Larger
                                    backgroundColor: Colors.white,
                                    elevation: 5,
                                    shadowColor: Colors.pink.shade100,
                                  ),
                                  child: Image.asset(
                                    "assets/images/like.png",
                                    width: 40,
                                    height: 40,
                                  ), // Adjusted size
                                ),
                                // --- Superlike Button ---
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    shape: const CircleBorder(),
                                    padding: const EdgeInsets.all(
                                      16,
                                    ), // Consistent padding
                                    backgroundColor: Colors.white,
                                    elevation: 5,
                                    shadowColor: Colors.yellow.shade200,
                                  ),
                                  child: Image.asset(
                                    "assets/images/star.png",
                                    width: 30,
                                    height: 30,
                                  ), // Adjusted size
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
