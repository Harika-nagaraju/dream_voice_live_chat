import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

// Game Screens
import 'wheel_spinner_screen.dart';
import 'dice_battle_screen.dart';
import 'lucky_number_screen.dart';

class GamesCategoryScreen extends StatelessWidget {
  const GamesCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Remove dark background to let gradient show fully
      backgroundColor: Colors.transparent,
      body: Container(
        // Make sure gradient fills the whole screen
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TOP BAR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.glassSurface,
                          border: Border.all(color: AppColors.stroke),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text("Games", style: FontUtils.titleM()),
                    const SizedBox(width: 40),
                  ],
                ),

                const SizedBox(height: 24),

                _GameCard(
                  title: "Wheel Spinner",
                  description: "Spin the wheel & win rewards",
                  emoji: "🎡",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WheelSpinnerScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 18),

                _GameCard(
                  title: "Dice Battle",
                  description: "Roll dice & beat the opponent",
                  emoji: "🎲",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DiceBattleScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 18),

                _GameCard(
                  title: "Lucky Number",
                  description: "Choose number & test your luck",
                  emoji: "🍀",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LuckyNumberScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  final String title;
  final String description;
  final String emoji;
  final VoidCallback onTap;

  const _GameCard({
    required this.title,
    required this.description,
    required this.emoji,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140, // 🔹 Bigger, more square tile
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        borderRadius: BorderRadius.circular(26),
        // Use app glass color instead of raw white
        color: AppColors.glassSurfaceStrong,
        child: Row(
          children: [
            // Emoji – using your font system for consistency
            Text(emoji, style: FontUtils.titleXL().copyWith(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: FontUtils.titleS().copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: FontUtils.caption(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  // Brand primary CTA color (already suitable for app)
                  color: AppColors.brandBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  "Play",
                  style: FontUtils.caption(
                    color: AppColors.white, // no raw Colors.white
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
