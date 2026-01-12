// lib/screens/profile/profile_setup_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import 'edit_profile_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onProfileCompleted;

  const ProfileSetupScreen({
    super.key,
    required this.onBack,
    required this.onProfileCompleted,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        constraints: const BoxConstraints.expand(),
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
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar with back button and skip
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: widget.onBack,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.glassSurface,
                          border: Border.all(color: AppColors.stroke),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        // Skip profile setup and complete authentication
                        SharedPreferences prefs =
                            await SharedPreferences.getInstance();
                        await prefs.setBool('isProfileCompleted', true);
                        widget.onProfileCompleted();
                      },
                      child: Text(
                        'Skip',
                        style: FontUtils.small(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Complete your profile', style: FontUtils.titleM()),
                    const SizedBox(height: 8),
                    Text(
                      'Tell us more about yourself to get started',
                      style: FontUtils.body(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Edit Profile Screen content
              Expanded(child: EditProfileScreen(mobile: '+10000000000')),

              // Continue button
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () async {
                      // Save profile completed state
                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();
                      await prefs.setBool('isProfileCompleted', true);
                      widget.onProfileCompleted();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text('Continue', style: FontUtils.button()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
