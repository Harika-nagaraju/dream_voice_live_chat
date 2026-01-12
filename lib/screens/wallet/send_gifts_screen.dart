import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class SendGiftsScreen extends StatelessWidget {
  const SendGiftsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> gifts = [
      {'name': 'Rose', 'price': 10, 'icon': '🌹', 'color': 0xFFFF6B8B},
      {'name': 'Crown', 'price': 100, 'icon': '👑', 'color': 0xFFFFD700},
      {'name': 'Diamond', 'price': 50, 'icon': '💎', 'color': 0xFFB9F2FF},
      {'name': 'Car', 'price': 500, 'icon': '🚗', 'color': 0xFF4A90E2},
      {'name': 'Plane', 'price': 1000, 'icon': '✈️', 'color': 0xFF87CEEB},
      {'name': 'Ring', 'price': 200, 'icon': '💍', 'color': 0xFFFFD700},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Gifts'),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // User Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      color: AppColors.brandPurple.withOpacity(0.1),
                    ),
                    child: const Icon(Icons.person, size: 24, color: AppColors.brandPurple),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Send Gift To', style: FontUtils.small(color: AppColors.textSecondary)),
                        const SizedBox(height: 2),
                        Text('@username', style: FontUtils.body(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.account_balance_wallet_rounded, size: 16, color: AppColors.brandPurple),
                        const SizedBox(width: 4),
                        Text('2,450', style: FontUtils.small(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Gifts Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.9,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  mainAxisExtent: 140,
                ),
                itemCount: gifts.length,
                itemBuilder: (context, index) {
                  final gift = gifts[index];
                  return GestureDetector(
                    onTap: () {
                      // Handle gift selection
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Sending ${gift['name']} gift'),
                          behavior: SnackBarBehavior.floating,
                          margin: const EdgeInsets.all(8),
                        ),
                      );
                    },
                    child: GlassCard(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            gift['icon'],
                            style: const TextStyle(fontSize: 32),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            gift['name'],
                            style: FontUtils.small(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${gift['price']} coins',
                            style: FontUtils.caption(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
