
import 'dart:async';
import 'package:flutter/material.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      ),
    );

    _controller.forward();

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFFA78BFA);
    const lavender = Color(0xFFC4B5FD);
    const mainText = Color(0xFFF7F5FF);
    const mutedText = Color(0xFFC4B5D5);

    return Scaffold(
      backgroundColor: const Color(0xFF100D1C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Stadium background image
          Image.asset(
            'assets/images/splash_stadium_messi.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: const Color(0xFF100D1C),
                child: const Center(
                  child: Icon(
                    Icons.sports_soccer,
                    color: purple,
                    size: 90,
                  ),
                ),
              );
            },
          ),

          // Dark overlay for readable text
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF100D1C).withValues(alpha: 0.45),
                  const Color(0xFF100D1C).withValues(alpha: 0.55),
                  const Color(0xFF100D1C).withValues(alpha: 0.95),
                ],
              ),
            ),
          ),

          // Purple lighting effect
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              height: 280,
              width: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: purple.withValues(alpha: 0.13),
                boxShadow: [
                  BoxShadow(
                    color: purple.withValues(alpha: 0.25),
                    blurRadius: 100,
                    spreadRadius: 30,
                  ),
                ],
              ),
            ),
          ),

          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  const Text(
                    'FOOTVISION',
                    style: TextStyle(
                      color: mainText,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'AI',
                    style: TextStyle(
                      color: purple,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 9,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Container(
                    height: 3,
                    width: 65,
                    decoration: BoxDecoration(
                      color: purple,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: purple.withValues(alpha: 0.8),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'SMARTER FOOTBALL. DEEPER INSIGHTS.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: lavender,
                      fontSize: 11,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const Spacer(),

                  const SizedBox(
                    height: 28,
                    width: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: purple,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Initializing Analytics...',
                    style: TextStyle(
                      color: mutedText,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 65),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
