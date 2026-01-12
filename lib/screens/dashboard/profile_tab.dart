// lib/screens/dashboard/profile_tab.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

// Existing screens
import '../profile/vip_upgrade_screen.dart';
import '../profile/settings_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../wallet/transaction_history_screen.dart';
import '../profile/safety_center_screen.dart';
import '../auth/welcome_screen.dart';

// New screens
import '../gifts/gift_history_screen.dart';
import '../agency/agency_panel_screen.dart';

// Rewards screen (added)
import '../rewards/rewards_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  void _openEditProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EditProfileScreen(mobile: '+10000000000'),
      ),
    );
  }

  void _openWalletHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TransactionHistoryScreen()),
    );
  }

  void _openSafetyCenter(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SafetyCenterScreen()),
    );
  }

  void _openVipUpgradeScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VipUpgradeScreen()),
    );
  }

  void _openGiftHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GiftHistoryScreen()),
    );
  }

  void _openAgencyPanel(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AgencyPanelScreen()),
    );
  }

  // NEW: open rewards screen
  void _openRewards(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RewardsScreen()),
    );
  }

  void _shareProfile(BuildContext context) {
    const name = 'Sarah Wilson';
    const userId = '12345678';

    final text =
        '''
Check out my Dream Voice profile 🎧

$name (ID: $userId)
Come hang out in my live rooms on Dream Voice Chat!
''';

    Share.share(text.trim());
  }

  void _logout(BuildContext context) {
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
                      Navigator.pop(context);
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Profile', style: FontUtils.titleM()),
                const SizedBox(width: 36),
              ],
            ),

            const SizedBox(height: 24),

            /// MAIN PROFILE CARD
            GlassCard(
              borderRadius: BorderRadius.circular(26),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFDEAFD), Color(0xFFE4F0FF)],
                              ),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.95),
                                width: 3,
                              ),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/avatars/dj_sarah.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.glassSurface,
                                  child: Icon(
                                    Icons.person,
                                    color: AppColors.textSecondary,
                                    size: 32,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -4,
                            left: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFFF7AD9),
                                    Color(0xFF9B5BFF),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.shadowPrimary.withOpacity(
                                      0.35,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                'Lv.28',
                                style: FontUtils.caption(
                                  color: Colors.white,
                                ).copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),

                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Sarah Wilson',
                                    style: FontUtils.body(
                                      color: AppColors.textPrimary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: Color(0xFF2F80ED),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ID: 12345678',
                              style: FontUtils.caption(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Music lover | Host | Entertainer',
                                    style: FontUtils.small(
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.music_note_rounded,
                                  size: 18,
                                  color: AppColors.brandPurple,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Row(
                    children: const [
                      _ProfileChip(
                        icon: Icons.star_rate_rounded,
                        label: 'Rising Star',
                      ),
                      SizedBox(width: 8),
                      _ProfileChip(
                        icon: Icons.emoji_events_rounded,
                        label: 'Top Host',
                      ),
                      SizedBox(width: 8),
                      _ProfileChip(
                        icon: Icons.verified_rounded,
                        label: 'Verified',
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: const [
                      Flexible(
                        child: _RankStat(title: 'Global Rank', value: '#12'),
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: _RankStat(
                          title: 'Country Rank',
                          value: '#5',
                          suffix: '🇮🇳',
                        ),
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: _RankStat(title: 'Agency Rank', value: '#3'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Flexible(
                        child: _GlassPrimaryButton(
                          label: 'Edit Profile',
                          onTap: () => _openEditProfile(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: _GlassSecondaryButton(
                          label: 'Share Profile',
                          onTap: () => _shareProfile(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _ProfileMenuCard(
              iconBg: const Color(0xFFFFF1D9),
              icon: Icons.workspace_premium_rounded,
              title: 'VIP Upgrade',
              trailingChipText: 'Premium',
              onTap: () => _openVipUpgradeScreen(context),
            ),
            const SizedBox(height: 12),

            _ProfileMenuCard(
              iconBg: const Color(0xFFE5F4FF),
              icon: Icons.card_giftcard_rounded,
              title: 'Gift History',
              onTap: () => _openGiftHistory(context),
            ),
            const SizedBox(height: 12),

            // NEW: Rewards menu item
            _ProfileMenuCard(
              iconBg: const Color(0xFFF7E9FF),
              icon: Icons.redeem_rounded,
              title: 'Rewards',
              trailingChipText: 'Daily',
              onTap: () => _openRewards(context),
            ),
            const SizedBox(height: 12),

            _ProfileMenuCard(
              iconBg: const Color(0xFFFBE5F0),
              icon: Icons.receipt_long_rounded,
              title: 'Wallet History',
              onTap: () => _openWalletHistory(context),
            ),
            const SizedBox(height: 12),

            _ProfileMenuCard(
              iconBg: const Color(0xFFE6F7ED),
              icon: Icons.apartment_rounded,
              title: 'Agency Panel',
              trailingChipText: 'For Hosts',
              onTap: () => _openAgencyPanel(context),
            ),
            const SizedBox(height: 12),

            _ProfileMenuCard(
              iconBg: const Color(0xFFFFE5E5),
              icon: Icons.shield_outlined,
              title: 'Safety Center',
              onTap: () => _openSafetyCenter(context),
            ),
            const SizedBox(height: 12),

            _ProfileMenuCard(
              iconBg: const Color(0xFFE9F1FF),
              icon: Icons.settings_rounded,
              title: 'Settings',
              onTap: () => _openSettings(context),
            ),

            const SizedBox(height: 20),

            GlassCard(
              borderRadius: BorderRadius.circular(26),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              onTap: () => _logout(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.logout_rounded,
                    size: 20,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Logout',
                    style: FontUtils.body(
                      color: AppColors.error,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// CHIP UI
class _ProfileChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ProfileChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowPrimary.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.brandPurple),
          const SizedBox(width: 4),
          Text(label, style: FontUtils.caption(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

/// FIXED RANK STAT WIDGET
class _RankStat extends StatelessWidget {
  final String title;
  final String value;
  final String? suffix;

  const _RankStat({required this.title, required this.value, this.suffix});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.95),
      ),
      child: Column(
        children: [
          Text(
            value + (suffix ?? ''),
            style: FontUtils.titleS(
              color: AppColors.brandPurple,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(title, style: FontUtils.small(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

/// PRIMARY BUTTON
class _GlassPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GlassPrimaryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.brandPurple, AppColors.brandBlue],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowPrimary.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(label, style: FontUtils.button(color: Colors.white)),
      ),
    );
  }
}

/// SECONDARY BUTTON
class _GlassSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GlassSecondaryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.white.withOpacity(0.95),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowPrimary.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: FontUtils.button(
            color: AppColors.brandPurple,
          ).copyWith(fontSize: 16),
        ),
      ),
    );
  }
}

/// PROFILE MENU CARD
class _ProfileMenuCard extends StatelessWidget {
  final Color iconBg;
  final IconData icon;
  final String title;
  final String? trailingChipText;
  final VoidCallback onTap;

  const _ProfileMenuCard({
    required this.iconBg,
    required this.icon,
    required this.title,
    this.trailingChipText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(26),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: AppColors.brandPurple),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              title,
              style: FontUtils.body(color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailingChipText != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: AppColors.brandPurple.withOpacity(0.12),
              ),
              child: Text(
                trailingChipText!,
                style: FontUtils.caption(
                  color: AppColors.brandPurple,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
