import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Earnings'),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Earnings Card
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Total Earnings', style: FontUtils.small()),
                  const SizedBox(height: 8),
                  Text('\$1,245.50', style: FontUtils.titleL()),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildEarningStat('This Month', '\$245.50'),
                      _buildEarningStat('Last Month', '\$450.00'),
                      _buildEarningStat('Total', '\$1,245.50'),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Recent Transactions
            Text('Recent Transactions', style: FontUtils.titleS()),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: 10,
                itemBuilder: (context, index) {
                  return _buildTransactionItem(
                    title: 'Earning from Room #${1000 + index}',
                    date: '${index + 1} Nov 2023',
                    amount: '\$${50 + (index * 5)}.00',
                    isPositive: true,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: FontUtils.caption(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: FontUtils.body(fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildTransactionItem({
    required String title,
    required String date,
    required String amount,
    required bool isPositive,
  }) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.brandPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isPositive ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: isPositive ? AppColors.brandGreen : AppColors.error,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: FontUtils.body()),
                const SizedBox(height: 4),
                Text(date, style: FontUtils.caption(color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(
            '${isPositive ? '+' : ''}$amount',
            style: FontUtils.body(
              color: isPositive ? AppColors.brandGreen : AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
