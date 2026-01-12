// lib/widgets/gift_popup.dart
import 'package:flutter/material.dart';
import 'package:dream_voice_live_chat/models/gift_model.dart';
import 'package:dream_voice_live_chat/utils/app_colors.dart';
import 'package:dream_voice_live_chat/utils/font_utils.dart';

/// Extension on Gift model to add emoji and price properties for the popup.
extension GiftExtension on Gift {
  String get emoji {
    // Map gift IDs to emojis
    final emojiMap = {
      'rose': '🌹',
      'crown': '👑',
      'diamond': '💎',
      'car': '🚗',
      'plane': '✈️',
      'ring': '💍',
    };
    return emojiMap[id] ?? '🎁';
  }

  int get price => priceCoins;
}

/// Sample gifts data
final List<Gift> sampleGifts = [
  Gift(id: 'rose', name: 'Rose', category: 'mini', priceCoins: 10),
  Gift(id: 'crown', name: 'Crown', category: 'premium', priceCoins: 100),
  Gift(id: 'diamond', name: 'Diamond', category: 'premium', priceCoins: 50),
  Gift(id: 'car', name: 'Car', category: 'special', priceCoins: 500),
  Gift(id: 'plane', name: 'Plane', category: 'special', priceCoins: 1000),
  Gift(id: 'ring', name: 'Ring', category: 'special', priceCoins: 200),
];

class GiftPopup extends StatelessWidget {
  final Function(Gift) onGiftSelected;

  const GiftPopup({super.key, required this.onGiftSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          const Text(
            'Send a Gift',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),

          // Gifts grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.8,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: sampleGifts.length,
            itemBuilder: (context, index) {
              final gift = sampleGifts[index];
              return _GiftItem(gift: gift, onTap: () => onGiftSelected(gift));
            },
          ),

          const SizedBox(height: 16),

          // Send button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (sampleGifts.isNotEmpty) {
                  onGiftSelected(sampleGifts[0]);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6200EE),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Send Gift',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GiftItem extends StatelessWidget {
  final Gift gift;
  final VoidCallback onTap;

  const _GiftItem({required this.gift, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.stroke, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gift emoji/icon
            Text(gift.emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),

            // Gift name
            Text(
              gift.name,
              style: FontUtils.caption(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // Gift price
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.currency_bitcoin,
                  size: 12,
                  color: Colors.amber,
                ),
                const SizedBox(width: 2),
                Text(
                  '${gift.price}',
                  style: FontUtils.caption().copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
