// lib/screens/wallet/recharge_coins_screen.dart
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/app_text_button.dart';

class RechargeCoinsScreen extends StatefulWidget {
  const RechargeCoinsScreen({super.key});

  @override
  State<RechargeCoinsScreen> createState() => _RechargeCoinsScreenState();
}

class _RechargeCoinsScreenState extends State<RechargeCoinsScreen> {
  int _currentBalance = 2450;

  // packs data
  final List<_CoinPack> _packs = const [
    _CoinPack(coins: 490, price: 49, bonus: 49, isPopular: false),
    _CoinPack(coins: 1100, price: 99, bonus: 110, isPopular: true),
    _CoinPack(coins: 2400, price: 199, bonus: 400, isPopular: false),
    _CoinPack(coins: 6500, price: 499, bonus: 1500, isPopular: false),
  ];

  int? _selectedPackIndex;
  String? _selectedPaymentMethod;

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: FontUtils.caption(color: Colors.white),
        ),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  _CoinPack? get _selectedPack =>
      _selectedPackIndex != null ? _packs[_selectedPackIndex!] : null;

  void _onPackTap(int index) {
    setState(() {
      _selectedPackIndex = index;
      // reset payment method selection when changing pack
      _selectedPaymentMethod = null;
    });
  }

  void _onPaymentMethodTap(String method) {
    if (_selectedPack == null) {
      _showSnack('Please select a coin pack first.');
      return;
    }

    setState(() {
      _selectedPaymentMethod = method;
    });

    _openPaymentSheet(method);
  }

  void _openPaymentSheet(String method) {
    final pack = _selectedPack!;
    final amount = pack.price;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.45,
          minChildSize: 0.35,
          maxChildSize: 0.65,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                16 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E0F5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Text(
                      '$method Payment',
                      style: FontUtils.titleM(color: AppColors.textPrimary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You are purchasing ${pack.coins} coins + ${pack.bonus} bonus',
                      style: FontUtils.small(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 18),

                    // dummy fields based on method
                    if (method == 'UPI') ...[
                      const _PaymentField(
                        label: 'UPI ID',
                        hint: 'yourid@upi',
                      ),
                    ] else if (method == 'Credit/Debit Card') ...[
                      const _PaymentField(
                        label: 'Card Number',
                        hint: 'XXXX XXXX XXXX XXXX',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: const [
                          Expanded(
                            child: _PaymentField(
                              label: 'Expiry',
                              hint: 'MM/YY',
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _PaymentField(
                              label: 'CVV',
                              hint: '***',
                              obscureText: true,
                            ),
                          ),
                        ],
                      ),
                    ] else if (method == 'Net Banking') ...[
                      const _PaymentField(
                        label: 'Bank Name',
                        hint: 'Select your bank',
                      ),
                    ] else if (method == 'Paytm Wallet') ...[
                      const _PaymentField(
                        label: 'Mobile Number',
                        hint: 'Enter Paytm number',
                      ),
                    ],

                    const SizedBox(height: 20),
                    AppTextButton(
                      text: 'Pay ₹$amount',
                      isPrimary: true,
                      height: 50,
                      borderRadius: BorderRadius.circular(24),
                      onPressed: () {
                        Navigator.pop(context); // close sheet
                        _onPaymentSuccess();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _onPaymentSuccess() {
    final pack = _selectedPack!;
    setState(() {
      _currentBalance += pack.coins + pack.bonus;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Center(
          child: Material(
            type: MaterialType.transparency,
            child: GlassCard(
              width: 280,
              borderRadius: BorderRadius.circular(26),
              padding: const EdgeInsets.all(20),
              color: Colors.white.withOpacity(0.96),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      // softer pink–purple success
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFF88AF2), // light pink
                          Color(0xFFB26CFF), // soft purple
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Payment Successful',
                    style: FontUtils.titleS(color: AppColors.textPrimary),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'You received ${pack.coins} coins\n+ ${pack.bonus} bonus coins!',
                    style: FontUtils.small(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  AppTextButton(
                    text: 'Done',
                    isPrimary: true,
                    height: 44,
                    borderRadius: BorderRadius.circular(22),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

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
              // Top row: back + centered title
              Row(
                children: [
                  _GlassBackButton(onTap: () => Navigator.pop(context)),
                  const Spacer(),
                  Text(
                    'Recharge Coins',
                    style: FontUtils.titleM(color: AppColors.textPrimary),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  const SizedBox(width: 32), // to balance back button
                ],
              ),
              const SizedBox(height: 24),

              // Current balance card
              GlassCard(
                height: 120,
                borderRadius: BorderRadius.circular(26),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Balance',
                      style: FontUtils.small(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          color: AppColors.brandOrange,
                          size: 24,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$_currentBalance',
                          style:
                              FontUtils.titleL(color: AppColors.textPrimary),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Coins',
                          style:
                              FontUtils.small(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Choose a coin pack',
                style: FontUtils.titleS(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),

              // Coin packs in 2x2 grid (2 cards per row)
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _CoinPackCard(
                          pack: _packs[0],
                          isSelected: _selectedPackIndex == 0,
                          onTap: () => _onPackTap(0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CoinPackCard(
                          pack: _packs[1],
                          isSelected: _selectedPackIndex == 1,
                          onTap: () => _onPackTap(1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _CoinPackCard(
                          pack: _packs[2],
                          isSelected: _selectedPackIndex == 2,
                          onTap: () => _onPackTap(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _CoinPackCard(
                          pack: _packs[3],
                          isSelected: _selectedPackIndex == 3,
                          onTap: () => _onPackTap(3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text(
                'Payment Methods',
                style: FontUtils.titleS(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),

              _PaymentMethodTile(
                label: 'UPI',
                isSelected: _selectedPaymentMethod == 'UPI',
                onTap: () => _onPaymentMethodTap('UPI'),
              ),
              const SizedBox(height: 10),
              _PaymentMethodTile(
                label: 'Credit/Debit Card',
                isSelected: _selectedPaymentMethod == 'Credit/Debit Card',
                onTap: () => _onPaymentMethodTap('Credit/Debit Card'),
              ),
              const SizedBox(height: 10),
              _PaymentMethodTile(
                label: 'Net Banking',
                isSelected: _selectedPaymentMethod == 'Net Banking',
                onTap: () => _onPaymentMethodTap('Net Banking'),
              ),
              const SizedBox(height: 10),
              _PaymentMethodTile(
                label: 'Paytm Wallet',
                isSelected: _selectedPaymentMethod == 'Paytm Wallet',
                onTap: () => _onPaymentMethodTap('Paytm Wallet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============== MODELS & SMALL WIDGETS ===============

class _CoinPack {
  final int coins;
  final int price;
  final int bonus;
  final bool isPopular;

  const _CoinPack({
    required this.coins,
    required this.price,
    required this.bonus,
    required this.isPopular,
  });
}

class _CoinPackCard extends StatelessWidget {
  final _CoinPack pack;
  final bool isSelected;
  final VoidCallback onTap;

  const _CoinPackCard({
    super.key,
    required this.pack,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor =
        isSelected ? AppColors.brandPurple : AppColors.stroke;
    final Color chipColor = isSelected
        ? AppColors.brandPurple
        : AppColors.brandOrange.withOpacity(0.95);

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        height: 90,
        borderRadius: BorderRadius.circular(24),
        padding: EdgeInsets.zero,
        child: Container(
          // inner border styling (no borderColor on GlassCard)
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: chipColor,
                ),
                child: const Icon(
                  Icons.monetization_on_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${pack.coins} Coins',
                      style: FontUtils.small(
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '+${pack.bonus} Bonus',
                      style: FontUtils.caption(color: AppColors.brandGreen),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (pack.isPopular)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandPurple,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'POPULAR',
                        style: FontUtils.caption(color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                      ),
                    ),
                  Text(
                    '₹${pack.price}',
                    style: FontUtils.small(color: AppColors.brandPurple),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor =
        isSelected ? AppColors.brandPurple : Colors.transparent;
    final Color iconColor =
        isSelected ? AppColors.brandPurple : AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        height: 60,
        borderRadius: BorderRadius.circular(22),
        padding: EdgeInsets.zero,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(
                Icons.payment_rounded,
                size: 20,
                color: iconColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: FontUtils.body(color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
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

class _PaymentField extends StatelessWidget {
  final String label;
  final String hint;
  final bool obscureText;

  const _PaymentField({
    super.key,
    required this.label,
    required this.hint,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: FontUtils.small(color: AppColors.textSecondary)
              .copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        GlassCard(
          height: 48,
          borderRadius: BorderRadius.circular(22),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          color: AppColors.glassSurfaceStrong,
          child: Center(
            child: TextField(
              obscureText: obscureText,
              style: FontUtils.input(),
              cursorColor: AppColors.brandPurple,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                hintStyle: FontUtils.inputPlaceholder(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
