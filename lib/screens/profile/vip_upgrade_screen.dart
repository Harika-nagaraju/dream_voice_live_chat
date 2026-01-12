import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/app_text_button.dart';

class VipUpgradeScreen extends StatelessWidget {
  const VipUpgradeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
              _GlassBackButton(onTap: () => Navigator.pop(context)),
              const SizedBox(height: 16),

              Text('VIP Upgrade', style: FontUtils.titleM(color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text(
                'Unlock Premium Features',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                'Get exclusive benefits and earn more',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),

              const SizedBox(height: 24),

              // VIP Silver
              VipPlanCard(
                iconBg: const Color(0xFFE4E7ED),
                crownColor: AppColors.brandPurple,
                tagLabel: '',
                isMostPopular: false,
                planName: 'VIP Silver',
                priceLabel: '₹299/month',
                benefits: const [
                  'Special Badge',
                  'Priority Support',
                  'Exclusive Emojis',
                ],
                onTap: () {},
              ),
              const SizedBox(height: 16),

              // VIP Gold
              VipPlanCard(
                iconBg: const Color(0xFFFFC24F),
                crownColor: Colors.white,
                tagLabel: 'MOST POPULAR',
                isMostPopular: true,
                planName: 'VIP Gold',
                priceLabel: '₹599/month',
                benefits: const [
                  'Gold Badge',
                  'Ad-Free Experience',
                  'Custom Room Themes',
                  '2x Earnings',
                ],
                onTap: () {},
              ),
              const SizedBox(height: 16),

              // VIP Diamond
              VipPlanCard(
                iconBg: const Color(0xFF4FA2FF),
                crownColor: Colors.white,
                tagLabel: '',
                isMostPopular: false,
                planName: 'VIP Diamond',
                priceLabel: '₹999/month',
                benefits: const [
                  'Diamond Badge',
                  'Priority Listing',
                  'All Features',
                  '3x Earnings',
                  'Exclusive Gifts',
                ],
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VipPlanCard extends StatelessWidget {
  final Color iconBg;
  final Color crownColor;
  final String tagLabel;
  final bool isMostPopular;
  final String planName;
  final String priceLabel;
  final List<String> benefits;
  final VoidCallback onTap;

  const VipPlanCard({
    super.key,
    required this.iconBg,
    required this.crownColor,
    required this.tagLabel,
    required this.isMostPopular,
    required this.planName,
    required this.priceLabel,
    required this.benefits,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // top row: icon + tag
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: iconBg,
                ),
                child: Icon(Icons.emoji_events, color: crownColor, size: 26),
              ),
              const Spacer(),
              if (isMostPopular && tagLabel.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.brandOrange,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    tagLabel,
                    style: FontUtils.caption(color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(planName, style: FontUtils.titleS(color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(
            priceLabel,
            style: FontUtils.titleS(color: AppColors.brandPurple),
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: benefits
                .map(
                  (b) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 18,
                          color: AppColors.brandGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            b,
                            style:
                                FontUtils.small(color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          AppTextButton(
            text: 'Subscribe Now',
            onPressed: onTap,
            isPrimary: false,
            height: 44,
            borderRadius: BorderRadius.circular(24),
            backgroundColor: Colors.white.withOpacity(0.94),
            textColor: AppColors.brandPurple,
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
