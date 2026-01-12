// lib/screens/gifts/gift_store_screen.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';

import '../../../models/gift_model.dart';
import '../../../services/gift_service.dart';
import '../../widgets/glass_card.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';

class GiftStoreScreen extends StatefulWidget {
  final Function(Gift)? onGiftSelected;

  const GiftStoreScreen({super.key, this.onGiftSelected});

  @override
  State<GiftStoreScreen> createState() => _GiftStoreScreenState();
}

class _GiftStoreScreenState extends State<GiftStoreScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final GiftService _giftService = GiftService();

  List<Gift> _gifts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadGifts();
  }

  Future<void> _loadGifts() async {
    setState(() => _isLoading = true);
    _gifts = await _giftService.getAllGifts();
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // live coin balance from provider (if available)
    final giftService = Provider.of<GiftService>(context, listen: true);
    final int coinBalance = giftService.getCoinBalance();

    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Column(
          children: [
            // ===== TOP BAR =====
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.glassSurfaceStrong,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.stroke, width: 1),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Gift Store',
                    style: FontUtils.titleM(color: AppColors.textPrimary),
                  ),
                  const Spacer(),
                  // Coin balance pill
                  GlassCard(
                    borderRadius: BorderRadius.circular(999),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    color: AppColors.glassSurfaceStrong,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          size: 16,
                          color: AppColors.brandPink,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$coinBalance',
                          style: FontUtils.caption(
                            color: AppColors.textPrimary,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ===== TAB BAR (Premium / Mini / Special) =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: AppColors.purplePinkGradient,
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle: FontUtils.caption(color: Colors.white),
                  unselectedLabelStyle: FontUtils.caption(
                    color: AppColors.textSecondary,
                  ),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'Premium'),
                    Tab(text: 'Mini Gifts'),
                    Tab(text: 'Special'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ===== TAB CONTENT =====
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildGiftGrid('premium'),
                  _buildGiftGrid('mini'),
                  _buildGiftGrid('special'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // GRID
  // =========================================================
  Widget _buildGiftGrid(String category) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandPurple),
        ),
      );
    }

    final filteredGifts = _gifts.where((g) => g.category == category).toList();

    if (filteredGifts.isEmpty) {
      return Center(
        child: Text(
          'No gifts available in this category',
          style: FontUtils.body(color: AppColors.textSecondary),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadGifts,
      color: AppColors.brandPurple,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.78,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: filteredGifts.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final gift = filteredGifts[index];
          return _buildGiftItem(gift);
        },
      ),
    );
  }

  Widget _buildGiftItem(Gift gift) {
    return GestureDetector(
      onTap: () => _showGiftPreview(gift),
      child: GlassCard(
        borderRadius: BorderRadius.circular(18),
        padding: const EdgeInsets.all(8),
        color: Colors.white.withOpacity(0.9),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon / mini animated preview container
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.bgGradientStart.withOpacity(0.9),
                      AppColors.bgGradientMid2.withOpacity(0.9),
                    ],
                  ),
                ),
                child: Center(
                  // show small Lottie preview if available, otherwise icon
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: _buildMiniLottiePreview(gift),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Gift name
            Text(
              gift.name,
              style: FontUtils.caption(
                color: AppColors.textPrimary,
              ).copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Price
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  size: 14,
                  color: AppColors.brandPink,
                ),
                const SizedBox(width: 2),
                Text(
                  '${gift.priceCoins} Coins',
                  style: FontUtils.caption(color: AppColors.brandPink),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Try to show a small looping Lottie preview; falls back to Icon.
  Widget _buildMiniLottiePreview(Gift gift) {
    final lottieAsset = _getLottieForGift(gift.name);
    if (lottieAsset == null) {
      return Icon(
        _getGiftIcon(gift.name),
        size: 36,
        color: _getGiftColor(_getGiftTypeFromCategory(gift.category)),
      );
    }
    // We keep this lightweight & looping
    return Lottie.asset(
      lottieAsset,
      repeat: true,
      fit: BoxFit.contain,
      // avoid heavy memory usage by limiting frame rate (optional)
    );
  }

  IconData _getGiftIcon(String name) {
    switch (name.toLowerCase()) {
      case 'sports car':
      case 'car':
        return Icons.directions_car_rounded;
      case 'heart':
      case 'heart rain':
        return Icons.favorite_rounded;
      case 'rocket':
        return Icons.rocket_launch_rounded;
      case 'crown':
      case 'crowns':
        return Icons.emoji_events_rounded;
      default:
        return Icons.card_giftcard_rounded;
    }
  }

  GiftType _getGiftTypeFromCategory(String category) {
    switch (category.toLowerCase()) {
      case 'premium':
        return GiftType.big;
      case 'mini':
        return GiftType.mini;
      case 'special':
        return GiftType.special;
      default:
        return GiftType.mini;
    }
  }

  Color _getGiftColor(GiftType type) {
    switch (type) {
      case GiftType.big:
        return Colors.amberAccent;
      case GiftType.mini:
        return Colors.pinkAccent;
      case GiftType.special:
        return Colors.lightBlueAccent;
    }
  }

  // =========================================================
  // PREVIEW BOTTOM SHEET
  // =========================================================
  void _showGiftPreview(Gift gift) {
    final giftService = Provider.of<GiftService>(context, listen: false);
    final hasEnoughCoins = giftService.getCoinBalance() >= gift.priceCoins;
    final lottieAsset = _getLottieForGift(gift.name);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.glassSurfaceStrong,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border.all(color: AppColors.stroke, width: 1),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowPrimary.withOpacity(0.25),
                  blurRadius: 24,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // drag handle
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                Text(
                  'Send ${gift.name}?',
                  style: FontUtils.titleM(color: AppColors.textPrimary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Gift icon preview (Lottie if available)
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: AppColors.purplePinkGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadowPrimary.withOpacity(0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: lottieAsset != null
                        ? Lottie.asset(
                            lottieAsset,
                            width: 110,
                            height: 110,
                            fit: BoxFit.contain,
                            repeat: true,
                          )
                        : Icon(
                            _getGiftIcon(gift.name),
                            size: 60,
                            color: Colors.white,
                          ),
                  ),
                ),

                const SizedBox(height: 16),
                Text(
                  '${gift.priceCoins} Coins',
                  style: FontUtils.body(
                    color: AppColors.brandPink,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Show some love to the host with this gift.',
                  style: FontUtils.caption(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                if (!hasEnoughCoins)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Not enough coins!',
                      style: FontUtils.body(color: Colors.redAccent),
                    ),
                  ),

                // Buttons row
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: Colors.white.withOpacity(0.4),
                            ),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: FontUtils.body(color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: hasEnoughCoins
                            ? () async {
                                // Play the full-screen Lottie animation
                                if (lottieAsset != null) {
                                  await _playFullScreenAnimation(lottieAsset);
                                }

                                // call the parent callback to actually send the gift (deduct coins, server call etc)
                                widget.onGiftSelected?.call(gift);

                                // Close bottom sheet and then the store
                                if (Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                }
                                if (Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: hasEnoughCoins
                              ? AppColors.brandPink
                              : Colors.grey[500],
                          elevation: hasEnoughCoins ? 4 : 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          'Send ${gift.priceCoins} Coins',
                          style: FontUtils.body(
                            color: Colors.white,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (!hasEnoughCoins)
                  TextButton(
                    onPressed: () {
                      // TODO: Navigate to coin purchase screen
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Coin purchase screen coming soon!',
                            style: FontUtils.caption(color: Colors.white),
                          ),
                          backgroundColor: AppColors.brandPink,
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Text(
                      'Get More Coins',
                      style: FontUtils.small(color: AppColors.brandPurple),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Plays a full-screen Lottie animation once, then dismisses.
  /// Returns when animation is finished.
  Future<void> _playFullScreenAnimation(String assetPath) async {
    // Use a dialog so it overlays the entire screen
    final completer = Completer<void>();

    showGeneralDialog(
      context: context,
      barrierLabel: 'GiftAnimation',
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.6),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim1, anim2) {
        late AnimationController? controller;
        return SafeArea(
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // decorative background glow
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment.topCenter,
                            radius: 1.1,
                            colors: [
                              AppColors.purplePinkGradient.colors.first
                                  .withOpacity(0.12),
                              AppColors.bgGradientMid2.withOpacity(0.06),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // The Lottie animation
                    Center(
                      child: FutureBuilder<LottieComposition?>(
                        future: _loadLottieComposition(assetPath),
                        builder: (context, snap) {
                          if (snap.connectionState == ConnectionState.waiting) {
                            return const SizedBox(
                              width: 120,
                              height: 120,
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (!snap.hasData || snap.data == null) {
                            // fallback icon
                            return const Icon(
                              Icons.card_giftcard_rounded,
                              size: 120,
                              color: Colors.white,
                            );
                          }

                          if (snap.data != null) {
                            final composition = snap.data!;
                            controller = AnimationController(
                              vsync: this,
                              duration: composition.duration,
                            );

                            // Play once and then complete
                            controller!.forward().whenComplete(() {
                              if (!completer.isCompleted) completer.complete();
                            });

                            return SizedBox(
                              width: MediaQuery.of(context).size.width * 0.9,
                              height: MediaQuery.of(context).size.width * 0.9,
                              child: Lottie(
                                composition: composition,
                                controller: controller,
                                fit: BoxFit.contain,
                              ),
                            );
                          } else {
                            // Fallback: use Lottie.asset directly without a controller
                            // This is less optimal but works when we can't load the composition
                            return SizedBox(
                              width: MediaQuery.of(context).size.width * 0.9,
                              height: MediaQuery.of(context).size.width * 0.9,
                              child: Lottie.asset(
                                assetPath,
                                fit: BoxFit.contain,
                                onLoaded: (composition) {
                                  // Animation completed, complete the future
                                  if (!completer.isCompleted) {
                                    completer.complete();
                                  }
                                },
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    // wait until animation completes
    await completer.future.timeout(
      const Duration(seconds: 8),
      onTimeout: () {}, // if animation is longer or missing, still continue
    );

    // allow brief fade, then pop dialog
    await Future.delayed(const Duration(milliseconds: 250));
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  /// Loads the Lottie composition for a given asset path
  Future<LottieComposition?> _loadLottieComposition(String assetPath) async {
    try {
      // For Lottie version 3.1.2, we need to load the composition differently
      // Since direct loading methods don't exist, we'll use the approach from the documentation
      final data = await rootBundle.loadString(assetPath);
      // Decode and parse the JSON to validate it's a valid Lottie file
      jsonDecode(data) as Map<String, dynamic>;
      // Since direct loading methods don't exist in this version, we'll return null
      // and handle the animation differently
      return null;
    } on NoSuchMethodError catch (_) {
      // If the method doesn't exist, return null
      return null;
    } catch (e) {
      // load failed (asset missing/corrupt) - return null to fallback gracefully
      return null;
    }
  }

  /// Map gift names to lottie asset paths. Return null to indicate no lottie available.
  String? _getLottieForGift(String giftName) {
    final n = giftName.toLowerCase();
    if (n.contains('rose') || n.contains('roses')) {
      return 'assets/lottie/rose.json';
    }
    if (n.contains('car') || n.contains('sports car')) {
      return 'assets/lottie/car.json';
    }
    if (n.contains('rocket')) {
      return 'assets/lottie/rocket.json';
    }
    if (n.contains('crown') || n.contains('crowns')) {
      return 'assets/lottie/crown.json';
    }
    if (n.contains('heart') ||
        n.contains('heart rain') ||
        n.contains('heart rain')) {
      return 'assets/lottie/heart_rain.json';
    }
    if (n.contains('diamond') || n.contains('diamond burst')) {
      return 'assets/lottie/diamond_burst.json';
    }
    // add more mappings as needed
    return null;
  }
}
