import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import 'auth_wrapper.dart';
import 'google_auth_service.dart';
import 'facebook_auth_service.dart';
import 'complete_profile_screen.dart';
import '../dashboard/main_tab.dart';
import 'enter_mobile_number.dart';

class WelcomeScreen extends StatefulWidget {
  final Function()? onContinueWithMobile;
  final Function(String) onSocialLogin;
  final bool isOver18;
  final Function(bool) onAgeVerified;

  const WelcomeScreen({
    super.key,
    this.onContinueWithMobile,
    required this.onSocialLogin,
    required this.isOver18,
    required this.onAgeVerified,
  });

  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late bool _isOver18;

  @override
  void initState() {
    super.initState();
    _isOver18 = widget.isOver18;
  }

  void _onAgeCheckboxChanged(bool? value) {
    final v = value ?? false;
    setState(() => _isOver18 = v);
    widget.onAgeVerified(v);
  }

  /// MOBILE BUTTON TAP → SIGN OUT → AUTH WRAPPER → ENTER MOBILE (because user is not logged in)
  void _handleMobileTap() async {
    try {
      // Sign out the current user if any
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      print('Error signing out: $e');
    }

    // Navigate directly to Enter Mobile Number screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const EnterMobileNumberScreen()),
    );
  }

  /// GOOGLE BUTTON TAP → SIGN IN WITH GOOGLE → AUTH WRAPPER (handles navigation based on auth state)
  void _handleGoogleTap() async {
    if (!_isOver18) {
      _showAgeSnack();
      return;
    }

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(width: 16),
                  Text('Signing in with Google...', style: FontUtils.medium()),
                ],
              ),
            ),
          );
        },
      );

      // Attempt Google sign in (shows account picker)
      final userCredential = await GoogleAuthService.signInWithGoogle();

      // Dismiss loading dialog
      Navigator.pop(context);

      if (userCredential != null) {
        // Show CompleteProfileScreen only for new users
        if (GoogleAuthService.isNewUser(userCredential)) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => CompleteProfileScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => MainTabScreen()),
          );
        }
      } else {
        // User cancelled the sign-in process
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Google sign-in was cancelled',
              style: FontUtils.caption(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Dismiss loading dialog if still open
      if (Navigator.of(context).canPop()) {
        Navigator.pop(context);
      }

      print('Google sign-in error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Google sign-in failed: ${e.toString()}',
            style: FontUtils.caption(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// FACEBOOK BUTTON TAP → SIGN IN WITH FACEBOOK → AUTH WRAPPER (handles navigation based on auth state)
  void _handleFacebookTap() async {
    if (!_isOver18) {
      _showAgeSnack();
      return;
    }

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(width: 16),
                  Text(
                    'Signing in with Facebook...',
                    style: FontUtils.medium(),
                  ),
                ],
              ),
            ),
          );
        },
      );

      // Attempt Facebook sign in
      final userCredential = await FacebookAuthService.signInWithFacebook();

      // Dismiss loading dialog
      Navigator.pop(context);

      if (userCredential != null) {
        // Reset profile completion status to force showing profile setup screen
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isProfileCompleted', false);

        // Navigate to AuthWrapper which will show ProfileSetupScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AuthWrapper()),
        );
      } else {
        // User cancelled the sign-in process
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Facebook sign-in was cancelled',
              style: FontUtils.caption(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Dismiss loading dialog if still open
      if (Navigator.of(context).canPop()) {
        Navigator.pop(context);
      }

      print('Facebook sign-in error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Facebook sign-in failed: ${e.toString()}',
            style: FontUtils.caption(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showAgeSnack() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Please confirm you are 18+ to continue.',
          style: FontUtils.caption(color: AppColors.white),
        ),
        backgroundColor: AppColors.richBlack.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),

                  // ===== APP LOGO =====
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.bgGradientMid1,
                          AppColors.bgGradientEnd,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowPrimary.withOpacity(0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/dream_voice_logo.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Title
                  Text(
                    'Welcome to Dream Chat',
                    style: FontUtils.bold(
                      size: 22,
                      color: AppColors.textPrimary,
                    ).copyWith(height: 1.25),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),

                  // Subtitle
                  Text(
                    'Sign in with your mobile number to join\nlive audio & video rooms.',
                    style: FontUtils.regular(
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // MOBILE LOGIN BUTTON
                  _buildAuthButton(
                    icon: Icons.phone_iphone_rounded,
                    iconColor: Colors.black87,
                    label: 'Continue with Mobile Number',
                    onPressed: _handleMobileTap,
                    enabled: true,
                  ),

                  const SizedBox(height: 16),

                  // Divider with "or"
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(color: Colors.black12, thickness: 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'or',
                          style: FontUtils.small(color: Colors.black45),
                        ),
                      ),
                      const Expanded(
                        child: Divider(color: Colors.black12, thickness: 1),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Google Button (image icon)
                  _buildAuthButton(
                    iconImage: 'assets/images/google_icon.png',
                    label: 'Continue with Google',
                    onPressed: _handleGoogleTap,
                    iconColor: Colors.transparent,
                    enabled: true,
                  ),

                  const SizedBox(height: 12),

                  // Facebook Button (still disabled dummy if you want)
                  _buildAuthButton(
                    icon: Icons.facebook,
                    iconColor: const Color(0xFF1877F2),
                    label: 'Continue with Facebook',
                    onPressed: _handleFacebookTap,
                    enabled: true,
                  ),

                  const SizedBox(height: 28),

                  // AGE CHECKBOX
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(unselectedWidgetColor: Colors.black26),
                        child: Checkbox(
                          value: _isOver18,
                          onChanged: _onAgeCheckboxChanged,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          side: const BorderSide(
                            color: Colors.black26,
                            width: 1.2,
                          ),
                          fillColor: MaterialStateProperty.resolveWith<Color?>((
                            states,
                          ) {
                            if (states.contains(MaterialState.selected)) {
                              return AppColors.brandBlue;
                            }
                            return Colors.white;
                          }),
                          checkColor: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: FontUtils.regular(
                              size: 12.5,
                              color: Colors.black54,
                            ),
                            children: const [
                              TextSpan(
                                text:
                                    'I confirm I am 18+ years old and agree to the ',
                              ),
                              TextSpan(
                                text: 'Terms of Service',
                                style: TextStyle(
                                  color: Color(0xFF297BFF),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(text: ' and '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: TextStyle(
                                  color: Color(0xFF297BFF),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // BUTTON BUILDER
  Widget _buildAuthButton({
    IconData? icon,
    String? iconImage,
    required String label,
    VoidCallback? onPressed,
    required Color iconColor,
    bool enabled = true,
  }) {
    final isMobileButton = label.toLowerCase().contains('mobile');

    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: IgnorePointer(
        ignoring: !enabled,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: isMobileButton
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.brandPurple, AppColors.brandPink],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.98),
                      Colors.white.withOpacity(0.92),
                    ],
                  ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 18,
                spreadRadius: 1,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(32),
              onTap: enabled
                  ? () {
                      if (!_isOver18) {
                        _showAgeSnack();
                        return;
                      }
                      if (onPressed != null) onPressed();
                    }
                  : null,
              splashColor: isMobileButton
                  ? Colors.white.withOpacity(0.2)
                  : const Color(0x1A297BFF),
              highlightColor: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (iconImage != null)
                      Image.asset(
                        iconImage,
                        width: 22,
                        height: 22,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            isMobileButton
                                ? Icons.phone_iphone_rounded
                                : Icons.error_outline_rounded,
                            size: 22,
                            color: isMobileButton ? Colors.black87 : Colors.red,
                          );
                        },
                      )
                    else if (icon != null)
                      Icon(icon, size: 22, color: iconColor),

                    const SizedBox(width: 10),

                    Text(
                      label,
                      style: FontUtils.medium(
                        size: 15.5,
                        color: isMobileButton ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
