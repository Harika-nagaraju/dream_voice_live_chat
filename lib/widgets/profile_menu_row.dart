// lib/widgets/profile_menu_row.dart
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/font_utils.dart';

class ProfileMenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDestructive;
  final Function(BuildContext)? onTap;

  const ProfileMenuRow({
    super.key,
    required this.icon,
    required this.label,
    this.isDestructive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap != null ? () => onTap!(context) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? AppColors.error : AppColors.textPrimary,
              size: 24,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: FontUtils.body(
                color: isDestructive ? AppColors.error : AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textTertiary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}