import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> transactions = [
      {
        'type': 'Gift Received',
        'from': 'Alex',
        'amount': 120,
        'date': '2h ago',
        'isPositive': true,
      },
      {
        'type': 'Gift Sent',
        'to': 'Sophie',
        'amount': 50,
        'date': '5h ago',
        'isPositive': false,
      },
      {
        'type': 'Daily Reward',
        'from': 'System',
        'amount': 200,
        'date': '1d ago',
        'isPositive': true,
      },
      {
        'type': 'Coin Purchase',
        'from': 'Payment',
        'amount': 1100,
        'date': '2d ago',
        'isPositive': true,
      },
      {
        'type': 'Gift Received',
        'from': 'John',
        'amount': 75,
        'date': '3d ago',
        'isPositive': true,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {
              // Show filter options
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final tx = transactions[index];
          return _buildTransactionItem(
            type: tx['type'],
            description: tx['isPositive'] ? 'From: ${tx['from']}' : 'To: ${tx['to']}',
            amount: tx['amount'],
            date: tx['date'],
            isPositive: tx['isPositive'],
          );
        },
      ),
    );
  }

  Widget _buildTransactionItem({
    required String type,
    required String description,
    required int amount,
    required String date,
    required bool isPositive,
  }) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isPositive 
                  ? AppColors.brandGreen.withOpacity(0.1) 
                  : AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isPositive ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: isPositive ? AppColors.brandGreen : AppColors.error,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(type, style: FontUtils.body(fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(description, style: FontUtils.caption(color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(date, style: FontUtils.caption(color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(
            '${isPositive ? '+' : '-'}$amount',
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
