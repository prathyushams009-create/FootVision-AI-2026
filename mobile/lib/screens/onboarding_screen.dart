
import 'package:flutter/material.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      'image': 'assets/images/onboarding_football.jpg',
      'tag': 'AI POWERED FOOTBALL ANALYSIS',
      'title': 'Football Intelligence',
      'description':
          'Transform football videos into meaningful insights using Artificial Intelligence.',
    },
    {
      'image': 'assets/images/onboarding_players.jpg',
      'tag': 'PLAYER TRACKING & PERFORMANCE',
      'title': 'Player Performance',
      'description':
          'Explore player movements, activity and individual performance through intelligent analysis.',
    },
    {
      'image': 'assets/images/onboarding_heatmap.jpg',
      'tag': 'SMART VISUAL ANALYTICS',
      'title': 'Visual Insights',
      'description':
          'Discover player and team activity through interactive football heatmaps.',
    },
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    } else {
      _goToLogin();
    }
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF100D1C);
    const purple = Color(0xFFA78BFA);
    const lavender = Color(0xFFC4B5FD);
    const mainText = Color(0xFFF7F5FF);
    const mutedText = Color(0xFFA99DBB);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 12,
          ),
          child: Column(
            children: [
              // TOP BAR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'FOOTVISION AI',
                    style: TextStyle(
                      color: lavender,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.8,
                    ),
                  ),
                  TextButton(
                    onPressed: _goToLogin,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),

              // ONBOARDING PAGES
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final page = _pages[index];

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // FOOTBALL IMAGE
                        Container(
                          width: double.infinity,
                          height: 310,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: purple.withValues(alpha: 0.55),
                              width: 1.3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: purple.withValues(alpha: 0.16),
                                blurRadius: 28,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(27),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  page['image']!,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return Container(
                                      color: const Color(0xFF211A35),
                                      child: const Icon(
                                        Icons.image_not_supported_outlined,
                                        color: purple,
                                        size: 55,
                                      ),
                                    );
                                  },
                                ),

                                // DARK IMAGE OVERLAY
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        background.withValues(alpha: 0.12),
                                        background.withValues(alpha: 0.85),
                                      ],
                                      stops: const [0.25, 0.55, 1.0],
                                    ),
                                  ),
                                ),

                                // IMAGE LABEL
                                Positioned(
                                  left: 18,
                                  bottom: 18,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: purple.withValues(alpha: 0.18),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                      border: Border.all(
                                        color: lavender.withValues(
                                          alpha: 0.55,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      page['tag']!,
                                      style: const TextStyle(
                                        color: mainText,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 38),

                        // TITLE
                        Text(
                          page['title']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: mainText,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),

                        const SizedBox(height: 15),

                        // DESCRIPTION
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          child: Text(
                            page['description']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: mutedText,
                              fontSize: 14,
                              height: 1.7,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // PAGE INDICATORS
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (index) {
                    final isActive = _currentPage == index;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      height: 7,
                      width: isActive ? 30 : 7,
                      decoration: BoxDecoration(
                        color: isActive
                            ? purple
                            : const Color(0xFF211A35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              // NEXT / GET STARTED BUTTON
              SizedBox(
                height: 56,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: background,
                    elevation: 8,
                    shadowColor: purple.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _currentPage == _pages.length - 1
                            ? 'GET STARTED'
                            : 'NEXT',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 19,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 17),

              const Text(
                'ANALYZE. UNDERSTAND. IMPROVE.',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
