import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';


const Color kSplashBackground = Color(0xfffadede);
const Color kPrimaryPink = Color(0xFFFF5069);
const Color kAccentPink = Color(0xFFFF8A9B);
const Color kLightPlaceholder = Color(0xFFFFE9F1);

const Color kDarkPink = Color(0xFF880E4F); 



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

  
  bool _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    
    if (direction == CardSwiperDirection.right) {
      print('Liked (Dummy): ${_dummyProfiles[previousIndex].name}');
    } else if (direction == CardSwiperDirection.left) {
      print('Noped (Dummy): ${_dummyProfiles[previousIndex].name}');
    } else if (direction == CardSwiperDirection.top) {
      print('Superliked (Dummy): ${_dummyProfiles[previousIndex].name}');
    }
    return true; 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffffffff), kSplashBackground], 
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: IconButton(
                      
                      icon: Image.asset("assets/images/filter.png"),
                      onPressed: () => print("Filter pressed"),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: IconButton(
                      
                      icon: Image.asset("assets/images/heart.png"),
                      onPressed: () => print("Likes pressed"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20, width: double.infinity),

              
              Container(
                width: double.infinity,
                height: 550, 
                child: CardSwiper(
                  controller: _controller,
                  onSwipe: _onSwipe, 
                  cardsCount: _dummyProfiles.length,
                  cardBuilder:
                      (context, index, percentThresholdX, percentThresholdY) {
                        final profile =
                            _dummyProfiles[index]; 
                        return InkWell(
                          onTap: () {},
                          child: Card(
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            shadowColor: Colors.pink.shade300,
                            child: ClipRRect(
                              
                              borderRadius: BorderRadius.circular(18),
                              child: Stack(
                                fit:
                                    StackFit.expand, 
                                children: [
                                  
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
                                      size: 200, 
                                      color: kPrimaryPink.withOpacity(0.7),
                                    ),
                                  ),

                                  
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

                                  
                                  Positioned(
                                    bottom: 20, 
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
                                              profile.name, 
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
                                                  .toString(), 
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
                                                  .location, 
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

              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {}, 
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
                    onPressed: () {}, 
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
                    onPressed: () {}, 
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
