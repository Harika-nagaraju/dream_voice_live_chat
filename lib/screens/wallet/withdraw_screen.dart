import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/app_text_button.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _amountController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ifscController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    super.dispose();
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
              _GlassBackButton(onTap: () => Navigator.pop(context)),
              const SizedBox(height: 16),
              
              Text('Withdraw', style: FontUtils.titleM(color: AppColors.textPrimary)),
              const SizedBox(height: 20),

              // Available diamonds card
              GlassCard(
                height: 120,
                borderRadius: BorderRadius.circular(26),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Available Diamonds', 
                        style: FontUtils.small(color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Icon(Icons.diamond_rounded,
                            color: AppColors.brandPurple, size: 24),
                        const SizedBox(width: 6),
                        Text(
                          '12500',
                          style: FontUtils.titleL(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text('Withdraw Amount (Diamonds)',
                  style: FontUtils.small(color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              _GlassInputField(
                controller: _amountController,
                hintText: 'Enter amount',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 6),
              Text(
                'Minimum withdrawal: 1000 diamonds (₹100)',
                style: FontUtils.caption(color: AppColors.textSecondary),
              ),

              const SizedBox(height: 24),

              Text('Bank Details',
                  style: FontUtils.titleS(color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              _GlassInputField(
                controller: _bankNameController,
                hintText: 'Enter bank name',
              ),
              const SizedBox(height: 12),
              _GlassInputField(
                controller: _accountNumberController,
                hintText: 'Enter account number',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _GlassInputField(
                controller: _ifscController,
                hintText: 'Enter IFSC code',
              ),

              const SizedBox(height: 24),

              Text('Recent Withdrawals',
                  style: FontUtils.titleS(color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              GlassCard(
                height: 76,
                borderRadius: BorderRadius.circular(24),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('₹450',
                            style: FontUtils.body(color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text(
                          '8000 diamonds',
                          style: FontUtils.small(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.successBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'completed',
                        style: FontUtils.caption(color: AppColors.brandGreen),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '2024-01-15',
                      style: FontUtils.caption(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              AppTextButton(
                text: 'Request Withdrawal',
                onPressed: () {
                  // validation / API later
                },
                isPrimary: true,
                height: 52,
                borderRadius: BorderRadius.circular(26),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final TextInputType keyboardType;

  const _GlassInputField({
    super.key,
    required this.controller,
    required this.hintText,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      height: 52,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: FontUtils.input(),
          cursorColor: AppColors.brandPurple,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hintText,
            hintStyle: FontUtils.inputPlaceholder(),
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