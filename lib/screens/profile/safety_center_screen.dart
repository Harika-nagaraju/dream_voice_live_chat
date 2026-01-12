import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/glass_card.dart';

class SafetyCenterScreen extends StatefulWidget {
  const SafetyCenterScreen({super.key});

  @override
  State<SafetyCenterScreen> createState() => _SafetyCenterScreenState();
}

class _SafetyCenterScreenState extends State<SafetyCenterScreen> {
  // Add state management for the screen
  final List<String> _blockedUsers = [];

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.bgGradientStart, AppColors.bgGradientEnd],
            ),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _GlassBackButton(onTap: () => Navigator.pop(context)),
                const SizedBox(height: 16),

                Text(
                  'Safety Center',
                  style: FontUtils.titleM(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Protect your account and report issues',
                  style: FontUtils.small(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),

                _SafetyTile(
                  title: 'Block Users',
                  subtitle: 'Manage blocked accounts',
                  onTap: () {
                    _showBlockUserDialog(context);
                  },
                ),
                const SizedBox(height: 14),
                _SafetyTile(
                  title: 'Report Issue',
                  subtitle: 'Report inappropriate content or behavior',
                  onTap: () {
                    _showReportIssueDialog(context);
                  },
                ),
                const SizedBox(height: 14),
                _SafetyTile(
                  title: 'Privacy Settings',
                  subtitle: 'Control who can see your profile',
                  onTap: () {
                    _showPrivacySettingsDialog(context);
                  },
                ),
                const SizedBox(height: 14),
                _SafetyTile(
                  title: 'Two-Factor Authentication',
                  subtitle: 'Add an extra layer of security',
                  onTap: () {
                    _toggleTwoFactorAuth(context);
                  },
                ),
                const SizedBox(height: 14),
                _SafetyTile(
                  title: 'Safety Tips',
                  subtitle: 'Learn how to stay safe online',
                  onTap: () {
                    _showSafetyTips(context);
                  },
                ),

                const SizedBox(height: 24),
                Text(
                  'Blocked Users',
                  style: FontUtils.titleS(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),

                _BlockedUserRow(
                  name: 'User123',
                  onUnblock: () {
                    _unblockUser(context, 'User123');
                  },
                ),
                const SizedBox(height: 10),
                _BlockedUserRow(
                  name: 'Anonymous456',
                  onUnblock: () {
                    _unblockUser(context, 'Anonymous456');
                  },
                ),
                const SizedBox(height: 10),
                if (_blockedUsers.isNotEmpty)
                  ..._blockedUsers.map(
                    (user) => Column(
                      children: [
                        _BlockedUserRow(
                          name: user,
                          onUnblock: () {
                            _unblockUser(context, user);
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBlockUserDialog(BuildContext context) {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Block User', style: FontUtils.titleS()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: const InputDecoration(hintText: 'Enter username'),
              ),
              const SizedBox(height: 16),
              Text(
                'Blocking a user will prevent them from contacting you or viewing your profile.',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: FontUtils.button()),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  _blockUser(context, controller.text);
                  Navigator.pop(context);
                }
              },
              child: Text('Block', style: FontUtils.button()),
            ),
          ],
        );
      },
    );
  }

  void _blockUser(BuildContext context, String username) {
    _blockedUsers.add(username);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('User $username has been blocked'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _unblockUser(BuildContext context, String username) {
    _blockedUsers.remove(username);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('User $username has been unblocked'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showReportIssueDialog(BuildContext context) {
    String selectedCategory = 'Inappropriate Content';
    TextEditingController descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Report Issue', style: FontUtils.titleS()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(hintText: 'Select category'),
                items:
                    [
                      'Inappropriate Content',
                      'Harassment',
                      'Spam',
                      'Fake Account',
                      'Other',
                    ].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    selectedCategory = newValue;
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Describe the issue',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: FontUtils.button()),
            ),
            TextButton(
              onPressed: () {
                if (descriptionController.text.isNotEmpty) {
                  _submitReport(
                    context,
                    selectedCategory,
                    descriptionController.text,
                  );
                  Navigator.pop(context);
                }
              },
              child: Text('Report', style: FontUtils.button()),
            ),
          ],
        );
      },
    );
  }

  void _submitReport(
    BuildContext context,
    String category,
    String description,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Your report has been submitted successfully'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showPrivacySettingsDialog(BuildContext context) {
    bool allowStrangersToMessage = true;
    bool showMyLocation = false;
    bool allowProfileViews = true;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Privacy Settings', style: FontUtils.titleS()),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: Text(
                      'Allow strangers to message me',
                      style: FontUtils.small(),
                    ),
                    value: allowStrangersToMessage,
                    onChanged: (value) {
                      setState(() {
                        allowStrangersToMessage = value;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: Text('Show my location', style: FontUtils.small()),
                    value: showMyLocation,
                    onChanged: (value) {
                      setState(() {
                        showMyLocation = value;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: Text(
                      'Allow profile views',
                      style: FontUtils.small(),
                    ),
                    value: allowProfileViews,
                    onChanged: (value) {
                      setState(() {
                        allowProfileViews = value;
                      });
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close', style: FontUtils.button()),
            ),
          ],
        );
      },
    );
  }

  void _toggleTwoFactorAuth(BuildContext context) {
    bool isEnabled = false; // This would be tracked in real app
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Two-Factor Authentication', style: FontUtils.titleS()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.security, size: 64, color: AppColors.brandPurple),
              const SizedBox(height: 16),
              Text(
                'Enable two-factor authentication to add an extra layer of security to your account.',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Text(
                'You will need to verify your identity with both your password and a code sent to your phone.',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: FontUtils.button()),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Two-factor authentication enabled'),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pop(context);
              },
              child: Text('Enable', style: FontUtils.button()),
            ),
          ],
        );
      },
    );
  }

  void _showSafetyTips(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Safety Tips', style: FontUtils.titleS()),
          content: SizedBox(
            height: 300,
            child: ListView(
              children: [
                _SafetyTipItem(
                  icon: Icons.lock,
                  title: 'Protect Your Personal Info',
                  description:
                      'Never share personal information like your address, phone number, or financial details.',
                ),
                const SizedBox(height: 12),
                _SafetyTipItem(
                  icon: Icons.report_gmailerrorred,
                  title: 'Report Suspicious Behavior',
                  description:
                      'If someone makes you feel uncomfortable, report them immediately.',
                ),
                const SizedBox(height: 12),
                _SafetyTipItem(
                  icon: Icons.privacy_tip,
                  title: 'Use Privacy Settings',
                  description:
                      'Adjust your privacy settings to control who can contact you.',
                ),
                const SizedBox(height: 12),
                _SafetyTipItem(
                  icon: Icons.warning,
                  title: 'Trust Your Instincts',
                  description:
                      'If something feels off, it probably is. Don\'t ignore warning signs.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close', style: FontUtils.button()),
            ),
          ],
        );
      },
    );
  }
}

// Add the SafetyTipItem widget

class _SafetyTipItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _SafetyTipItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.glassSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.stroke, width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.brandPurple),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: FontUtils.small(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: FontUtils.caption(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SafetyTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      height: 82,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: FontUtils.body(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: FontUtils.small(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockedUserRow extends StatelessWidget {
  final String name;
  final VoidCallback onUnblock;

  const _BlockedUserRow({
    super.key,
    required this.name,
    required this.onUnblock,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      height: 70,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: FontUtils.body(color: AppColors.textPrimary),
            ),
          ),
          GestureDetector(
            onTap: onUnblock,
            child: Text(
              'Unblock',
              style: FontUtils.buttonLink(color: AppColors.brandBlue),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _GlassBackButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.glassSurfaceStrong,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.stroke, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
