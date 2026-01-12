// lib/screens/profile/help_and_policies_screens.dart
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/glass_card.dart';



class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BackTitleBar(
                title: 'Help Center',
                onBack: () => Navigator.pop(context),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    GlassCard(
                      borderRadius: BorderRadius.circular(24),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How can we help you?',
                            style: FontUtils.titleM(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Find quick answers about Dream Voice Chat – account, rooms, gifts, and safety.',
                            style: FontUtils.body(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    _HelpTopicCard(
                      icon: Icons.person_outline_rounded,
                      title: 'Account & Login',
                      description:
                          'Issues with login, sign up, or updating your profile details.',
                    ),
                    const SizedBox(height: 10),

                    _HelpTopicCard(
                      icon: Icons.mic_none_rounded,
                      title: 'Rooms & Live Shows',
                      description:
                          'Problems joining, creating, or managing audio / video rooms.',
                    ),
                    const SizedBox(height: 10),

                    _HelpTopicCard(
                      icon: Icons.card_giftcard_rounded,
                      title: 'Coins & Gifts',
                      description:
                          'Questions about coins, gifting, and gift history.',
                    ),
                    const SizedBox(height: 10),

                    _HelpTopicCard(
                      icon: Icons.shield_outlined,
                      title: 'Safety & Reporting',
                      description:
                          'Report abuse, harassment, fake profiles, or unsafe behavior.',
                    ),

                    const SizedBox(height: 24),
                    Text(
                      'Contact Support',
                      style: FontUtils.titleS(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),

                    GlassCard(
                      borderRadius: BorderRadius.circular(22),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Need more help?',
                            style: FontUtils.body(
                              color: AppColors.textPrimary,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'You can send us a short message from inside the app. We usually reply within 24–48 hours.',
                            style: FontUtils.small(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _AccentButton(
                                  label: 'Message Support',
                                  onTap: () {
                                    // TODO: Hook to in-app support chat / email screen
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpTopicCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _HelpTopicCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.glassSurfaceStrong,
            ),
            child: Icon(
              icon,
              size: 20,
              color: AppColors.brandPurple,
            ),
          ),
          const SizedBox(width: 10),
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
                const SizedBox(height: 4),
                Text(
                  description,
                  style: FontUtils.caption(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class CommunityGuidelinesScreen extends StatelessWidget {
  const CommunityGuidelinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BackTitleBar(
                title: 'Community Guidelines',
                onBack: () => Navigator.pop(context),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    GlassCard(
                      borderRadius: BorderRadius.circular(24),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to Dream Voice Chat',
                            style: FontUtils.titleM(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'These rules help keep our rooms fun, safe, and respectful for everyone.',
                            style: FontUtils.body(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    _GuidelineItem(
                      icon: Icons.favorite_rounded,
                      title: 'Be respectful',
                      body:
                          'Treat all users with kindness. No bullying, hate speech, or threats are allowed.',
                    ),
                    const SizedBox(height: 10),

                    _GuidelineItem(
                      icon: Icons.no_adult_content_rounded,
                      title: 'No illegal or sexual content',
                      body:
                          'Do not share illegal content, explicit sexual content, or content involving minors.',
                    ),
                    const SizedBox(height: 10),

                    _GuidelineItem(
                      icon: Icons.emoji_people_rounded,
                      title: 'Keep rooms safe & friendly',
                      body:
                          'Avoid extreme violence, self-harm encouragement, or dangerous challenges.',
                    ),
                    const SizedBox(height: 10),

                    _GuidelineItem(
                      icon: Icons.report_gmailerrorred_rounded,
                      title: 'Report bad behavior',
                      body:
                          'Use the report or block options if you see harassment, scams, or unsafe activity.',
                    ),
                    const SizedBox(height: 10),

                    _GuidelineItem(
                      icon: Icons.verified_user_rounded,
                      title: 'Protect your privacy',
                      body:
                          'Never share passwords, OTP, or sensitive personal details in rooms or chat.',
                    ),

                    const SizedBox(height: 20),
                    Text(
                      'Enforcement',
                      style: FontUtils.titleS(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'If you violate these rules, we may mute, remove, or suspend your account or rooms. Repeated or severe violations can lead to permanent bans.',
                      style: FontUtils.small(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidelineItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _GuidelineItem({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.glassSurfaceStrong,
            ),
            child: Icon(
              icon,
              size: 18,
              color: AppColors.brandPurple,
            ),
          ),
          const SizedBox(width: 10),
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
                const SizedBox(height: 4),
                Text(
                  body,
                  style: FontUtils.caption(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BackTitleBar(
                title: 'Terms of Service',
                onBack: () => Navigator.pop(context),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    GlassCard(
                      borderRadius: BorderRadius.circular(24),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dream Voice Chat – Terms',
                            style: FontUtils.titleM(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'By creating an account or using Dream Voice Chat, you agree to these terms.',
                            style: FontUtils.body(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    _TermsSection(
                      title: '1. Your Account',
                      body:
                          'You are responsible for keeping your account secure. Do not share login details. If you think your account is compromised, change your password and contact support.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '2. Use of the Service',
                      body:
                          'You agree not to misuse the app, violate laws, spam other users, or bypass security. We may remove content or accounts that violate our policies or laws.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '3. Virtual Items & Gifts',
                      body:
                          'Coins and gifts are virtual items used inside the app. They cannot be refunded or converted to real-world currency, except where local law requires otherwise.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '4. Content & Ownership',
                      body:
                          'You keep ownership of the content you create, but you grant us a license to show, distribute, and use it inside the app to operate the service.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '5. Suspension & Termination',
                      body:
                          'We may suspend or terminate your access if you break our Terms, Community Guidelines, or applicable laws, or if needed to protect other users.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '6. Changes to These Terms',
                      body:
                          'We may update these Terms from time to time. If we make major changes, we will try to notify you in the app. Continued use means you accept the updated Terms.',
                    ),

                    const SizedBox(height: 24),
                    Text(
                      'This summary is not legal advice. For any local law requirements, please consult a legal professional.',
                      style: FontUtils.caption(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermsSection extends StatelessWidget {
  final String title;
  final String body;

  const _TermsSection({
    super.key,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(18),
      padding: const EdgeInsets.all(14),
      color: Colors.white.withOpacity(0.96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: FontUtils.small(
              color: AppColors.textPrimary,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: FontUtils.caption(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}



class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BackTitleBar(
                title: 'Privacy Policy',
                onBack: () => Navigator.pop(context),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    GlassCard(
                      borderRadius: BorderRadius.circular(24),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Privacy Matters',
                            style: FontUtils.titleM(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'This page explains what information we collect and how we use it.',
                            style: FontUtils.body(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    _TermsSection(
                      title: '1. Information We Collect',
                      body:
                          'We may collect account info (username, email), device details, usage data (rooms joined, gifts sent), and optional profile info you choose to share.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '2. How We Use Your Data',
                      body:
                          'We use your data to run the app, keep it safe, show relevant content, fight abuse, and improve features over time.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '3. Sharing of Information',
                      body:
                          'We do not sell your personal data. We may share limited info with service providers (e.g., hosting, analytics) under strict privacy agreements, or when required by law.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '4. Your Choices & Controls',
                      body:
                          'You can update or delete some profile info in settings. You may also request account deletion or data export where supported.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '5. Data Security',
                      body:
                          'We use technical and organizational measures to protect your data, but no service can guarantee 100% security.',
                    ),
                    const SizedBox(height: 12),

                    _TermsSection(
                      title: '6. Updates to This Policy',
                      body:
                          'We may update this Privacy Policy. We will update the “last updated” date, and in some cases notify you inside the app.',
                    ),

                    const SizedBox(height: 24),
                    Text(
                      'If you have privacy questions, please reach out through the Help Center.',
                      style: FontUtils.caption(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _BackTitleBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _BackTitleBar({
    super.key,
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.glassSurfaceStrong,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.stroke, width: 1),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 16,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: FontUtils.titleM(
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _AccentButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AccentButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: AppColors.purplePinkGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowPrimary.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: FontUtils.button(color: Colors.white),
        ),
      ),
    );
  }
}
