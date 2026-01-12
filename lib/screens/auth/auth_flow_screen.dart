import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'welcome_screen.dart';
import 'enter_mobile_number.dart';
import 'otp_screen.dart';
import 'password_login_screen.dart';
import 'complete_profile_screen.dart';
import '../../utils/app_colors.dart';

class AuthFlowScreen extends StatefulWidget {
  final VoidCallback onAuthComplete;
  const AuthFlowScreen({super.key, required this.onAuthComplete});
  @override
  State<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends State<AuthFlowScreen> {
  final _pageController = PageController();
  static const _pageDuration = Duration(milliseconds: 300);
  static const _bgGradient = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.bgGradientStart,
        AppColors.bgGradientMid1,
        AppColors.bgGradientMid2,
        AppColors.bgGradientEnd,
      ],
    ),
  );

  int _currentStep = 0;
  bool _isOver18 = false;
  String _phoneNumber = '';

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animatePage(bool forward) {
    final method = forward
        ? _pageController.nextPage
        : _pageController.previousPage;
    method(duration: _pageDuration, curve: Curves.easeInOut);
    setState(() => _currentStep += forward ? 1 : -1);
  }

  void _nextStep() {
    if (_currentStep < 2) _animatePage(true);
  }

  void _previousStep() {
    if (_currentStep > 0)
      _animatePage(false);
    else
      Navigator.pop(context);
  }

  Future<void> _handleSocialLogin(String provider) async {
    if (!_isOver18) {
      _showSnackBar('You must be 18+ to continue');
      return;
    }
    print('Logging in with $provider');
    _nextStep();
  }

  Future<void> _handleVerifyOtp() async {
    print('OTP verified successfully');
    // After OTP verification, always go to complete profile screen
    _currentStep = 3; // Complete profile screen
    _pageController.animateToPage(
      3,
      duration: _pageDuration,
      curve: Curves.easeInOut,
    );
  }

  void _showSnackBar(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.brandPink),
      );

  Future<void> _onProfileCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    widget.onAuthComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgGradientStart,
      body: Container(
        decoration: _bgGradient,
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            WelcomeScreen(
              onContinueWithMobile: _nextStep,
              onSocialLogin: _handleSocialLogin,
              isOver18: _isOver18,
              onAgeVerified: (v) => setState(() => _isOver18 = v),
            ),
            EnterMobileNumberScreen(onBack: _previousStep),
            OtpVerificationScreen(
              phoneNumber: _phoneNumber,
              onBack: _previousStep,
              onVerified: _handleVerifyOtp,
            ),

            CompleteProfileScreen(onProfileCompleted: _onProfileCompleted),
          ],
        ),
      ),
    );
  }
}
