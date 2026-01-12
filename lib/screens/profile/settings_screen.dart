// lib/screens/profile/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';
import '../auth/welcome_screen.dart';
// ⬇ NEW: import the separate help / policy screens file
import 'help_and_policies_screens.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // ===== NOTIFICATION TOGGLES =====
  bool pushNotifications = true;
  bool messageNotifications = true;
  bool giftNotifications = true;
  bool liveRoomNotifications = false;

  // ===== PRIVACY & SECURITY STATE =====
  String profileVisibility = 'Public'; // Public / Friends / Private
  bool showOnlineStatus = true;
  String whoCanMessage = 'Everyone'; // Everyone / Friends / No one

  // ===== HELPERS =====

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: FontUtils.caption(color: Colors.white)),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: AppColors.surface,
          ),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Log out', style: FontUtils.titleS()),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to log out?',
                style: FontUtils.body(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Cancel',
                      style: FontUtils.small(color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(context); // close dialog
                      // Clear profile completed flag
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('isProfileCompleted', false);
                      // Sign out the user
                      await FirebaseAuth.instance.signOut();
                      // Navigate to WelcomeScreen
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WelcomeScreen(
                            onSocialLogin: (_) {},
                            isOver18: true,
                            onAgeVerified: (_) {},
                          ),
                        ),
                        (route) => false,
                      );
                    },
                    child: Text(
                      'Log out',
                      style: FontUtils.small(color: AppColors.error),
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

  // ===== BUILD =====

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== TOP BAR =====
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CircleIcon(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    Text('Settings', style: FontUtils.titleM()),
                    const SizedBox(width: 40), // balance
                  ],
                ),

                const SizedBox(height: 24),

                // ================== NOTIFICATIONS ==================
                const _SectionHeader(
                  icon: Icons.notifications_active_outlined,
                  label: 'Notifications',
                ),
                const SizedBox(height: 8),

                GlassCard(
                  borderRadius: BorderRadius.circular(28),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  color: Colors.white.withOpacity(0.9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SettingToggleRow(
                        title: 'Push Notifications',
                        subtitle: 'Receive push notifications',
                        value: pushNotifications,
                        onChanged: (v) {
                          setState(() => pushNotifications = v);
                          _showSnack(
                            'Push notifications ${v ? "enabled" : "disabled"}',
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      _SettingToggleRow(
                        title: 'Messages',
                        subtitle: 'Get notified when you receive messages',
                        value: messageNotifications,
                        onChanged: (v) {
                          setState(() => messageNotifications = v);
                          _showSnack(
                            'Message alerts ${v ? "enabled" : "disabled"}',
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      _SettingToggleRow(
                        title: 'Gifts',
                        subtitle: 'Get notified when you receive gifts',
                        value: giftNotifications,
                        onChanged: (v) {
                          setState(() => giftNotifications = v);
                          _showSnack(
                            'Gift notifications ${v ? "enabled" : "disabled"}',
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      _SettingToggleRow(
                        title: 'Live Rooms',
                        subtitle: 'Get notified when hosts go live',
                        value: liveRoomNotifications,
                        onChanged: (v) {
                          setState(() => liveRoomNotifications = v);
                          _showSnack(
                            'Live room alerts ${v ? "enabled" : "disabled"}',
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ================== PRIVACY & SECURITY ==================
                const _SectionHeader(
                  icon: Icons.lock_outline,
                  label: 'Privacy & Security',
                ),
                const SizedBox(height: 8),

                GlassCard(
                  borderRadius: BorderRadius.circular(28),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  color: Colors.white.withOpacity(0.9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile visibility pills
                      Text(
                        'Profile Visibility',
                        style: FontUtils.small(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _PillChoice(
                            label: 'Public',
                            selected: profileVisibility == 'Public',
                            onTap: () {
                              setState(() => profileVisibility = 'Public');
                              _showSnack('Profile visibility: Public');
                            },
                          ),
                          const SizedBox(width: 8),
                          _PillChoice(
                            label: 'Friends',
                            selected: profileVisibility == 'Friends',
                            onTap: () {
                              setState(() => profileVisibility = 'Friends');
                              _showSnack('Profile visibility: Friends');
                            },
                          ),
                          const SizedBox(width: 8),
                          _PillChoice(
                            label: 'Private',
                            selected: profileVisibility == 'Private',
                            onTap: () {
                              setState(() => profileVisibility = 'Private');
                              _showSnack('Profile visibility: Private');
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      _SettingToggleRow(
                        title: 'Show Online Status',
                        subtitle: 'Let others see when you’re online',
                        value: showOnlineStatus,
                        onChanged: (v) {
                          setState(() => showOnlineStatus = v);
                          _showSnack(
                            'Online status ${v ? "visible" : "hidden"}',
                          );
                        },
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'Who can message you',
                        style: FontUtils.small(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _PillChoice(
                            label: 'Everyone',
                            selected: whoCanMessage == 'Everyone',
                            onTap: () {
                              setState(() => whoCanMessage = 'Everyone');
                              _showSnack('Messages: Everyone can contact you');
                            },
                          ),
                          const SizedBox(width: 8),
                          _PillChoice(
                            label: 'Friends',
                            selected: whoCanMessage == 'Friends',
                            onTap: () {
                              setState(() => whoCanMessage = 'Friends');
                              _showSnack(
                                'Messages: Only friends can contact you',
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          _PillChoice(
                            label: 'No one',
                            selected: whoCanMessage == 'No one',
                            onTap: () {
                              setState(() => whoCanMessage = 'No one');
                              _showSnack('Messages: No one can contact you');
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ================== SUPPORT & LEGAL ==================
                const _SectionHeader(
                  icon: Icons.help_outline,
                  label: 'Support & Legal',
                ),
                const SizedBox(height: 8),
                GlassCard(
                  borderRadius: BorderRadius.circular(28),
                  padding: EdgeInsets.zero,
                  color: Colors.white.withOpacity(0.9),
                  child: Column(
                    children: [
                      _SettingsListTile(
                        title: 'Help Center',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HelpCenterScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, color: Color(0xFFE9E5FF)),
                      _SettingsListTile(
                        title: 'Community Guidelines',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CommunityGuidelinesScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, color: Color(0xFFE9E5FF)),
                      _SettingsListTile(
                        title: 'Terms of Service',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TermsOfServiceScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, color: Color(0xFFE9E5FF)),
                      _SettingsListTile(
                        title: 'Privacy Policy',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PrivacyPolicyScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ===== VERSION CARD + LOGOUT =====
                GlassCard(
                  borderRadius: BorderRadius.circular(24),
                  color: Colors.white.withOpacity(0.9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Dream Voice Chat',
                        style: FontUtils.small(
                          color: AppColors.textPrimary,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Version 1.0.0',
                        style: FontUtils.caption(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: _handleLogout,
                    child: Text(
                      'Log out',
                      style: FontUtils.small(
                        color: AppColors.error,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===== SMALL WIDGETS =====

class _CircleIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _CircleIcon({super.key, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.glassSurface,
          border: Border.all(color: AppColors.stroke),
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionHeader({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.brandPurple),
        const SizedBox(width: 6),
        Text(label, style: FontUtils.small(color: AppColors.textSecondary)),
      ],
    );
  }
}

class _SettingToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggleRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: FontUtils.small(
                  color: AppColors.textPrimary,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: FontUtils.caption(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.brandPurple,
          inactiveTrackColor: AppColors.disabled,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _PillChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PillChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: selected
                ? AppColors.brandPurple
                : Colors.white.withOpacity(0.92),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.shadowPrimary,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: FontUtils.small(
              color: selected ? Colors.white : AppColors.textSecondary,
            ).copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

class _SettingsListTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _SettingsListTile({
    super.key,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: FontUtils.small(color: AppColors.textPrimary),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
