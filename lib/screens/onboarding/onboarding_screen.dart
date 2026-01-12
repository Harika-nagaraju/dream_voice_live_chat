import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/welcome_screen.dart';
import '../auth/signup_screen.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  Timer? _autoScrollTimer;

  final List<Map<String, dynamic>> _onboardingPages = [
    {
      'title': 'Live Audio Rooms',
      'description':
          'Join interactive voice rooms and connect with people worldwide',
      'icon': Icons.mic_rounded,
      'color': Color(0xFF9C6CFF),
      'textColor': Colors.black,
    },
    {
      'title': 'Video Streaming',
      'description':
          'Go live with video and share your moments with your audience',
      'icon': Icons.videocam_rounded,
      'color': Color(0xFF4FA3FF),
      'textColor': Colors.black,
    },
    {
      'title': 'Gifts & VIP Levels',
      'description':
          'Send gifts, earn rewards, and unlock exclusive VIP features',
      'icon': Icons.card_giftcard_rounded,
      'color': Color(0xFFFF6DAA),
      'textColor': Colors.black,
    },
    {
      'title': 'Join Dream Voice Community',
      'description': 'Meet new friends, chat, and build your community',
      'icon': Icons.groups_rounded,
      'color': Color(0xFF3AD2FF),
      'textColor': Colors.black,
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_currentPage < _onboardingPages.length - 1) {
        _pageController.nextPage(
          duration: Duration(milliseconds: 500),
          curve: Curves.ease,
        );
      } else {
        _pageController.animateToPage(
          0,
          duration: Duration(milliseconds: 500),
          curve: Curves.ease,
        );
      }
    });
  }

  void _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isOnboardingCompleted =
        prefs.getBool('onboarding_completed') ?? false;

    if (isOnboardingCompleted) {
      // If onboarding is already completed, navigate to WelcomeScreen directly
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _navigateToWelcome();
        }
      });
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
  }

  Future<void> _navigateToWelcome() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => WelcomeScreen(
          onContinueWithMobile: () {},
          onSocialLogin: (provider) {},
          isOver18: false,
          onAgeVerified: (value) {},
        ),
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < _onboardingPages.length - 1) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToWelcome();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // ===== UPDATED BACKGROUND GRADIENT =====
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8F6FF), // Lavender white
              Color(0xFFFBE7FF), // Soft pink
              Color(0xFFE9F5FF), // Light blue
            ],
          ),
        ),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _onboardingPages.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                return OnboardingPage(
                  title: _onboardingPages[index]['title'],
                  description: _onboardingPages[index]['description'],
                  icon: _onboardingPages[index]['icon'],
                  color: _onboardingPages[index]['color'],
                  textColor: _onboardingPages[index]['textColor'],
                  scaleAnimation: _scaleAnimation,
                );
              },
            ),

            // ===== UPDATED SKIP BUTTON =========
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              right: 20,
              child: TextButton(
                onPressed: _navigateToWelcome,
                child: Text(
                  "Skip",
                  style: TextStyle(
                    color: Color(0xFF6A6A6A), // grey like screenshot
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            // ===== BOTTOM GLASS WHITE BUTTON =====
            Positioned(
              bottom: 32,
              left: 20,
              right: 20,
              child: SafeArea(
                child: Column(
                  children: [
                    // Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _onboardingPages.length,
                        (index) => AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          width: _currentPage == index ? 20 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? Color(0xFFB391FF) // active purple
                                : Color(0xFFDADADA), // inactive grey
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          if (_currentPage == _onboardingPages.length - 1) {
                            _navigateToWelcome();
                          } else {
                            _nextPage();
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentPage == _onboardingPages.length - 1
                                  ? "Get Started"
                                  : "Next",
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF297BFF), // Blue text
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: Color(0xFF297BFF),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Color textColor;
  final Animation<double> scaleAnimation;

  const OnboardingPage({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.textColor,
    required this.scaleAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Spacer(), // Top spacer for better vertical centering
          GlassCard(
            width: 220,
            height: 220,
            padding: EdgeInsets.all(24),
            borderRadius: BorderRadius.circular(40),
            child: AnimatedBuilder(
              animation: scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: scaleAnimation.value,
                  child: Icon(icon, size: 85, color: color),
                );
              },
            ),
          ),
          const SizedBox(height: 40),

          Text(
            title,
            textAlign: TextAlign.center,
            style: FontUtils.bold(size: 28, color: textColor),
          ),

          const SizedBox(height: 14),

          Text(
            description,
            textAlign: TextAlign.center,
            style: FontUtils.regular(size: 15, color: Colors.black54),
          ),
          const Spacer(), // Bottom spacer for better vertical centering
        ],
      ),
    );
  }
}
