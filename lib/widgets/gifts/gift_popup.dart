// lib/widgets/gift_popup.dart
import 'package:flutter/material.dart';
import 'package:dream_voice_live_chat/utils/app_colors.dart';
import 'package:dream_voice_live_chat/utils/font_utils.dart';
import 'package:dream_voice_live_chat/widgets/glass_card.dart';

/// Simple gift model used by the popup.
class Gift {
  final String id;
  final String name;
  final String emoji;
  final int priceCoins;

  const Gift({
    required this.id,
    required this.name,
    required this.emoji,
    required this.priceCoins,
  });
}

typedef GiftSentCallback = void Function(Gift gift);

/// Gifts configured to match the design (2 rows × 3 columns).
const List<Gift> sampleGifts = [
  Gift(id: 'rose', name: 'Rose', emoji: '🌹', priceCoins: 10),
  Gift(id: 'crown', name: 'Crown', emoji: '👑', priceCoins: 100),
  Gift(id: 'diamond', name: 'Diamond', emoji: '💎', priceCoins: 50),
  Gift(id: 'car', name: 'Car', emoji: '🚗', priceCoins: 500),
  Gift(id: 'plane', name: 'Plane', emoji: '✈️', priceCoins: 1000),
  Gift(id: 'ring', name: 'Ring', emoji: '💍', priceCoins: 200),
];

class GiftPopup extends StatefulWidget {
  final GiftSentCallback? onGiftSent;

  const GiftPopup({Key? key, this.onGiftSent}) : super(key: key);

  @override
  State<GiftPopup> createState() => _GiftPopupState();
}

class _GiftPopupState extends State<GiftPopup> {
  final List<Gift> _gifts = sampleGifts;
  Gift? _selectedGift;

  @override
  void initState() {
    super.initState();
    if (_gifts.isNotEmpty) {
      _selectedGift = _gifts.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: BoxDecoration(
          color: AppColors.glassSurfaceStrong,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: AppColors.stroke, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              'Send a Gift',
              style: FontUtils.titleM(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              'Choose a gift to send to the host',
              style: FontUtils.small(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),

            // Gifts grid (3 columns × 2 rows like the design)
            SizedBox(
              height: 260,
              child: GridView.builder(
                itemCount: _gifts.length,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  // A bit taller cards to match screenshot look
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, index) {
                  final gift = _gifts[index];
                  final isSelected = _selectedGift?.id == gift.id;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedGift = gift;
                      });
                    },
                    child: GlassCard(
                      borderRadius: BorderRadius.circular(22),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 14,
                      ),
                      color: isSelected
                          ? AppColors.brandPurple.withOpacity(0.18)
                          : AppColors.glassSurface,
                      enableInkWell: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            gift.emoji,
                            style: const TextStyle(fontSize: 30),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            gift.name,
                            style: FontUtils.small(
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${gift.priceCoins} coins',
                            style: FontUtils.caption(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            if (_selectedGift != null) ...[
              Row(
                children: [
                  Text(
                    'Selected',
                    style: FontUtils.small(color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_selectedGift!.emoji} ${_selectedGift!.name}',
                    style: FontUtils.small(color: AppColors.textPrimary),
                  ),
                  const Spacer(),
                  Text(
                    '${_selectedGift!.priceCoins} coins',
                    style: FontUtils.small(color: AppColors.brandPink),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onSendPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPurple,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Send ${_selectedGift!.emoji} ${_selectedGift!.name}',
                    style: FontUtils.button(color: Colors.white),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _onSendPressed() {
    final gift = _selectedGift;
    if (gift == null) return;

    widget.onGiftSent?.call(gift);
    Navigator.of(context).pop();
  }
}
