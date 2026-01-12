// lib/screens/splash/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../onboarding/onboarding_screen.dart';
import '../dashboard/main_tab.dart';
import '../../utils/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../services/session_service.dart';
import 'package:flutter/foundation.dart';
import '../../services/jwt_token_service.dart';
import '../../services/new_auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
      ),
    );

    _controller.forward();

    // First, try to validate the existing session
    _validateSessionAndNavigate();
  }

  /// Validate the session and navigate accordingly
  void _validateSessionAndNavigate() async {
    try {
      debugPrint('Starting splash screen session validation...');

      // Check if we have a stored JWT token
      bool hasToken = await JwtTokenService.hasToken();
      debugPrint('Has token result: $hasToken');

      if (hasToken) {
        debugPrint('Token found, navigating to main screen');
        // If token exists, navigate directly to main tab screen
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            PageRouteBuilder(
              pageBuilder: (context, animation1, animation2) =>
                  const MainTabScreen(),
              transitionDuration: const Duration(milliseconds: 500),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
            ),
            (route) => false, // Remove all previous routes
          );
        }
        return; // Don't continue with the delay if token exists
      } else {
        debugPrint('No token found, proceeding to onboarding');
      }
    } catch (e, stackTrace) {
      debugPrint('Error during token check: $e');
      debugPrint('Stack trace: $stackTrace');
    }

    // If no token, navigate to onboarding after delay
    Future.delayed(const Duration(seconds: 3), () {
      debugPrint('Navigating to onboarding after delay...');
      if (!mounted) return;

      try {
        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder(
            pageBuilder: (context, animation1, animation2) =>
                const OnboardingScreen(),
            transitionDuration: const Duration(milliseconds: 500),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
          (route) => false, // Remove all previous routes
        );
      } catch (e) {
        debugPrint('Navigation error: $e');
        // Fallback navigation
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const OnboardingScreen()),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bgGradientStart,
              AppColors.bgGradientMid1,
              AppColors.bgGradientMid2,
              AppColors.bgGradientEnd,
            ],
            stops: [0.0, 0.35, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Main content
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: _buildGlassCard(),
                ),
              ),
            ),

            // Dots indicator at bottom
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: _buildDotsIndicator(),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- UPDATED: uses logo inside glass card ----------
  Widget _buildGlassCard() {
    return GlassCard(
      width: 260,
      height: 260,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset(
            'assets/images/dream_voice_logo.jpg', // your logo asset
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  Widget _buildDotsIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: index == 1
                ? AppColors.brandPurple
                : AppColors.stroke.withOpacity(0.5),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}
