import 'package:flutter/material.dart';
import 'package:dream_voice_live_chat/utils/app_colors.dart';
import 'package:dream_voice_live_chat/utils/font_utils.dart';
import 'package:dream_voice_live_chat/widgets/glass_card.dart';

/// Simplified gift transaction model
class GiftTransaction {
  final String id;
  final String name;
  final String emoji;
  final int price;
  final int priceCoins;
  final String image;
  final String receiverName;
  final DateTime dateTime;

  const GiftTransaction({
    required this.id,
    required this.name,
    required this.emoji,
    required this.price,
    required this.priceCoins,
    required this.image,
    required this.receiverName,
    required this.dateTime,
  });
}

class GiftHistoryScreen extends StatelessWidget {
  const GiftHistoryScreen({super.key});

  // Dummy gift history data
  static final List<GiftTransaction> _giftHistory = [
    GiftTransaction(
      id: 'rose',
      name: 'Rose',
      emoji: '🌹',
      price: 10,
      priceCoins: 100,
      image: 'assets/gifts/rose.png',
      receiverName: 'Alex Johnson',
      dateTime: DateTime(2025, 12, 1, 20, 15),
    ),
    GiftTransaction(
      id: 'diamond',
      name: 'Diamond',
      emoji: '💎',
      price: 50,
      priceCoins: 500,
      image: 'assets/gifts/diamond.png',
      receiverName: 'Emma Stone',
      dateTime: DateTime(2025, 12, 3, 18, 40),
    ),
    GiftTransaction(
      id: 'rocket',
      name: 'Rocket',
      emoji: '🚀',
      price: 100,
      priceCoins: 1000,
      image: 'assets/gifts/rocket.png',
      receiverName: 'Liam Carter',
      dateTime: DateTime(2025, 12, 5, 22, 5),
    ),
    GiftTransaction(
      id: 'crown',
      name: 'Crown',
      emoji: '👑',
      price: 200,
      priceCoins: 2000,
      image: 'assets/gifts/crown.png',
      receiverName: 'Sophia Lee',
      dateTime: DateTime(2025, 12, 7, 21, 30),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Gift History',
          style: FontUtils.titleM(color: AppColors.textPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgGradientStart, AppColors.bgGradientEnd],
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _giftHistory.length,
          itemBuilder: (context, index) {
            return _GiftHistoryItem(transaction: _giftHistory[index]);
          },
        ),
      ),
    );
  }
}

class _GiftHistoryItem extends StatelessWidget {
  final GiftTransaction transaction;

  const _GiftHistoryItem({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final date = transaction.dateTime;
    final dateLabel =
        '${date.year}-${_two(date.month)}-${_two(date.day)} '
        '${_two(date.hour)}:${_two(date.minute)}';

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(20),
      child: Row(
        children: [
          // Gift emoji
          Container(
            width: 50,
            height: 50,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: AppColors.purplePinkGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.glassWhite,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                transaction.emoji,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Gift details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${transaction.name} sent to ${transaction.receiverName}',
                  style: FontUtils.small(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  dateLabel,
                  style: FontUtils.caption(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Coins
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brandPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.monetization_on,
                      size: 14,
                      color: AppColors.brandPurple,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '-${transaction.priceCoins}',
                      style: FontUtils.small(
                        color: AppColors.brandPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'coins',
                style: FontUtils.caption(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _two(int v) => v.toString().padLeft(2, '0');
}
