import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/app_text_button.dart';
import '../wallet/earnings_screen.dart';
import '../wallet/send_gifts_screen.dart';
import '../wallet/transaction_history_screen.dart';
import '../wallet/recharge_coins_screen.dart';
import '../wallet/withdraw_screen.dart';

class WalletTab extends StatelessWidget {
  const WalletTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 20, // Account for padding
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Wallet', style: FontUtils.titleM()),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your coins and earnings',
                    style: FontUtils.small(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),

                  // ---------- Coin Balance Card ----------
                  GlassCard(
                    borderRadius: BorderRadius.circular(28),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Coin Balance', style: FontUtils.small()),
                        const SizedBox(height: 8),
                        Text(
                          '2450',
                          style:
                              FontUtils.titleL(color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: AppTextButton(
                            text: 'Recharge Now',
                            height: 36,
                            width: 150,
                            borderRadius: BorderRadius.circular(18),
                            isPrimary: false,
                            backgroundColor:
                                Colors.white.withOpacity(0.95),
                            textColor: AppColors.brandBlue,
                            fontSize: 13,
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RechargeCoinsScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ---------- Diamonds Earned Card ----------
                  GlassCard(
                    borderRadius: BorderRadius.circular(28),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Diamonds Earned', style: FontUtils.small()),
                        const SizedBox(height: 8),
                        Text(
                          '12500',
                          style:
                              FontUtils.titleL(color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: AppTextButton(
                            text: 'Withdraw Earnings',
                            height: 36,
                            width: 170,
                            borderRadius: BorderRadius.circular(18),
                            isPrimary: false,
                            backgroundColor:
                                Colors.white.withOpacity(0.95),
                            textColor: AppColors.brandBlue,
                            fontSize: 13,
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const WithdrawScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ---------- Quick Actions ----------
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const EarningsScreen(),
                              ),
                            );
                          },
                          child: const WalletQuickAction(
                            icon: Icons.trending_up_rounded,
                            label: 'Earnings',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SendGiftsScreen(),
                              ),
                            );
                          },
                          child: const WalletQuickAction(
                            icon: Icons.card_giftcard_rounded,
                            label: 'Send Gifts',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TransactionHistoryScreen(),
                              ),
                            );
                          },
                          child: const WalletQuickAction(
                            icon: Icons.history_rounded,
                            label: 'History',
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ---------- Recent Transactions Header ----------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Recent Transactions', style: FontUtils.titleS()),
                      Text('View All', style: FontUtils.buttonLink()),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ---------- Transaction List ----------
                  const WalletTransactionRow(
                    title: 'Gift from Alex',
                    time: '2h ago',
                    amount: '+120',
                    isPositive: true,
                  ),
                  const SizedBox(height: 10),
                  const WalletTransactionRow(
                    title: 'Gift to Sophie',
                    time: '5h ago',
                    amount: '-50',
                    isPositive: false,
                  ),
                  const SizedBox(height: 10),
                  const WalletTransactionRow(
                    title: 'Daily Challenge Reward',
                    time: '1d ago',
                    amount: '+200',
                    isPositive: true,
                  ),
                  const SizedBox(height: 10),
                  const WalletTransactionRow(
                    title: 'Coin Purchase',
                    time: '2d ago',
                    amount: '+1100',
                    isPositive: true,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class WalletQuickAction extends StatelessWidget {
  final IconData icon;
  final String label;

  const WalletQuickAction({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      // let height be intrinsic
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.brandPurple.withOpacity(0.12),
            ),
            child: Icon(
              icon,
              size: 18,
              color: AppColors.brandPurple,
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: FontUtils.small()),
        ],
      ),
    );
  }
}

class WalletTransactionRow extends StatelessWidget {
  final String title;
  final String time;
  final String amount;
  final bool isPositive;

  const WalletTransactionRow({
    super.key,
    required this.title,
    required this.time,
    required this.amount,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      // let height be intrinsic here too
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.brandPurple.withOpacity(0.15),
            ),
            child: const Icon(
              Icons.card_giftcard_rounded,
              size: 18,
              color: AppColors.brandPurple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: FontUtils.small()),
                Text(
                  time,
                  style: FontUtils.caption(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: FontUtils.small(
              color: isPositive ? AppColors.brandGreen : AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}
