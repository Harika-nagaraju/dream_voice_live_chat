import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class SupportAndLegalScreen extends StatelessWidget {
  const SupportAndLegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Support & Legal', style: FontUtils.titleM()),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Support', style: FontUtils.titleS()),
                    const SizedBox(height: 8),
                    Text('Contact our support team for assistance.', 
                         style: FontUtils.body()),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Legal', style: FontUtils.titleS()),
                    const SizedBox(height: 8),
                    Text('Terms of Service and Privacy Policy', 
                         style: FontUtils.body()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
