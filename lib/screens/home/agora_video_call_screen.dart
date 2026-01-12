import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/gradient_scaffold.dart';
import '../../widgets/glass_card.dart';
import '../games/games_category_screen.dart';
import 'agora_call_screen.dart';

// Fallback App ID so the app works without passing --dart-define
const String kDefaultAgoraAppId = '4b094855ec5a438fbdd09127f973a446';
const String kAgoraAppId = String.fromEnvironment(
  'AGORA_APP_ID',
  defaultValue: kDefaultAgoraAppId,
);

class AgoraVideoCallScreen extends StatefulWidget {
  final String roomId;
  final String roomName;
  final String hostName;
  final String hostId;
  final String viewerCount;
  final bool isHost;

  const AgoraVideoCallScreen({
    super.key,
    required this.roomId,
    this.roomName = 'DJ Sarah Live!',
    this.hostName = 'DJ Sarah',
    this.hostId = '31537571',
    this.viewerCount = '12.5K',
    this.isHost = false,
  });

  @override
  State<AgoraVideoCallScreen> createState() => _AgoraVideoCallScreenState();
}

class _AgoraVideoCallScreenState extends State<AgoraVideoCallScreen>
    with TickerProviderStateMixin {
  bool _isFollowing = false;
  bool _showWelcomeMessage = true;
  int _likeCount = 0;
  int _giftCount = 12;
  String _currentEmoji = '❤️';

  // Agora related variables removed as we're using the new AgoraCallScreen

  late AnimationController _pulseController;
  late AnimationController _floatingEmojiController;
  late AnimationController _giftFloatController;
  late AnimationController _welcomeFadeController;

  final Random _rand = Random();
  final List<_Reaction> _reactions = [];
  final List<String> _emojis = ['❤️'];

  // Timer for welcome message
  late Timer _welcomeTimer;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _floatingEmojiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _giftFloatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _welcomeFadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();

    // Auto-hide welcome message after 3 seconds
    _welcomeTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showWelcomeMessage = false;
        });
      }
    });

    // Don't automatically connect to Agora when screen loads
    // Agora connection is handled in CallPage
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatingEmojiController.dispose();
    _giftFloatController.dispose();
    _welcomeFadeController.dispose();
    _welcomeTimer.cancel();
    super.dispose();
  }

  // Removed Agora methods as we're using the new AgoraCallScreen

  void _spawnReaction(String emoji) {
    final reaction = _Reaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      emoji: emoji,
      xFrac: 0.6 + _rand.nextDouble() * 0.3,
    );
    setState(() => _reactions.add(reaction));

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() => _reactions.removeWhere((e) => e.id == reaction.id));
      }
    });
  }

  void _onLikeTap() {
    _likeCount++;
    _spawnReaction(_currentEmoji);
    _currentEmoji = _emojis[_rand.nextInt(_emojis.length)];
  }

  void _onFollowToggle() {
    setState(() => _isFollowing = !_isFollowing);
    _showSnack(_isFollowing ? 'Following' : 'Unfollowed');
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text, style: FontUtils.body(color: Colors.black)),
        backgroundColor: Colors.white,
        duration: const Duration(milliseconds: 900),
      ),
    );
  }

  void _openGiftsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        final gifts = [
          {'label': 'Rose', 'coins': 10, 'emoji': '🌹'},
          {'label': 'Car', 'coins': 50, 'emoji': '🚗'},
          {'label': 'Rocket', 'coins': 250, 'emoji': '🚀'},
          {'label': 'Crown', 'coins': 150, 'emoji': '👑'},
          {'label': 'Diamond', 'coins': 500, 'emoji': '💎'},
          {'label': 'VIP', 'coins': 1000, 'emoji': '👑'},
        ];

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.glassSurfaceStrong,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: gifts.map((g) {
              return GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _giftCount++;
                  });
                  // Spawn reactions for gift
                  for (int i = 0; i < 3; i++) {
                    Future.delayed(Duration(milliseconds: i * 200), () {
                      if (mounted) {
                        _spawnReaction(g['emoji'] as String);
                      }
                    });
                  }
                },
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        g['emoji'] as String,
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        g['label'] as String,
                        style: FontUtils.caption(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${g['coins']} coins',
                        style: FontUtils.caption(color: AppColors.brandPink),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Background with gradient overlay
          Container(
            decoration: BoxDecoration(
              image: const DecorationImage(
                image: AssetImage(
                  'assets/images/cooking_live.jpg',
                ), // Placeholder
                fit: BoxFit.cover,
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.7),
                  Colors.black.withOpacity(0.9),
                ],
              ),
            ),
          ),

          // Agora Video View - now handled in AgoraCallScreen

          // Main content (on top of video)
          SafeArea(
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      // Back button
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: GlassCard(
                          padding: const EdgeInsets.all(8),
                          borderRadius: BorderRadius.circular(12),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Host avatar
                      GestureDetector(
                        onTap: () {
                          // Show host profile
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.purplePinkGradient,
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Host info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  widget.hostName,
                                  style: FontUtils.bodyBold(
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GlassCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Text(
                                    '⭐ Level 8',
                                    style: FontUtils.caption(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'ID: ${widget.hostId}',
                              style: FontUtils.caption(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),

                      // Follow button
                      GestureDetector(
                        onTap: _onFollowToggle,
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          child: Text(
                            _isFollowing ? 'Following' : 'Follow',
                            style: FontUtils.caption(
                              color: _isFollowing
                                  ? Colors.white
                                  : AppColors.brandPink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Menu button
                      GestureDetector(
                        onTap: () {
                          // Show menu
                        },
                        child: GlassCard(
                          padding: const EdgeInsets.all(8),
                          borderRadius: BorderRadius.circular(12),
                          child: const Icon(
                            Icons.more_vert,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Tag chips
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildTagChip('Top 19', Icons.trending_up),
                      const SizedBox(width: 8),
                      _buildTagChip('Creators', Icons.people),
                      const SizedBox(width: 8),
                      _buildTagChip('Up to 1,000,000', Icons.monetization_on),
                    ],
                  ),
                ),

                const Spacer(),

                // Welcome message
                if (_showWelcomeMessage)
                  AnimatedBuilder(
                    animation: _welcomeFadeController,
                    builder: (context, child) {
                      return Opacity(
                        opacity: 1.0 - _welcomeFadeController.value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * _welcomeFadeController.value),
                          child: child,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16, bottom: 16),
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        child: Text(
                          'Welcome everyone! 3',
                          style: FontUtils.caption(color: Colors.white),
                        ),
                      ),
                    ),
                  ),

                // Bottom controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: [
                      // Main control bar
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          borderRadius: BorderRadius.circular(28),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.mic,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.viewerCount,
                                style: FontUtils.caption(color: Colors.white),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.card_giftcard,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Gifts: $_giftCount',
                                    style: FontUtils.caption(
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Right side buttons
                      Column(
                        children: [
                          // Like button
                          GestureDetector(
                            onTap: _onLikeTap,
                            child: GlassCard(
                              padding: const EdgeInsets.all(14),
                              borderRadius: BorderRadius.circular(16),
                              child: Icon(
                                Icons.favorite,
                                color: _likeCount > 0
                                    ? AppColors.brandPink
                                    : Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Gift button
                          GestureDetector(
                            onTap: _openGiftsSheet,
                            child: GlassCard(
                              padding: const EdgeInsets.all(14),
                              borderRadius: BorderRadius.circular(16),
                              child: const Icon(
                                Icons.card_giftcard,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Agora call controls - now handled in AgoraCallScreen
                          const SizedBox(height: 8),

                          // Call button
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AgoraCallScreen(
                                    roomId: widget.roomId,
                                    rtcToken:
                                        '', // Will be updated to use actual token from backend
                                    isVideoCall: true,
                                    isHost: widget.isHost,
                                  ),
                                ),
                              );
                            },
                            child: GlassCard(
                              padding: const EdgeInsets.all(14),
                              borderRadius: BorderRadius.circular(16),
                              child: const Icon(
                                Icons.call,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Games button
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const GamesCategoryScreen(),
                                ),
                              );
                            },
                            child: GlassCard(
                              padding: const EdgeInsets.all(14),
                              borderRadius: BorderRadius.circular(16),
                              child: const Icon(
                                Icons.sports_esports,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Floating reactions
          ..._buildFloatingReactions(),
        ],
      ),
    );
  }

  Widget _buildTagChip(String text, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      borderRadius: BorderRadius.circular(16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(text, style: FontUtils.caption(color: Colors.white)),
        ],
      ),
    );
  }

  List<Widget> _buildFloatingReactions() {
    final width = MediaQuery.of(context).size.width;
    return _reactions.map((r) {
      return Positioned(
        right: (1 - r.xFrac) * width,
        bottom: 120.0 + _rand.nextInt(40).toDouble(),
        child: _FloatingReactionEmoji(emoji: r.emoji),
      );
    }).toList();
  }
}

// Helper classes
class _Reaction {
  final String id;
  final String emoji;
  final double xFrac;
  _Reaction({required this.id, required this.emoji, required this.xFrac});
}

class _FloatingReactionEmoji extends StatefulWidget {
  final String emoji;

  const _FloatingReactionEmoji({required this.emoji});

  @override
  State<_FloatingReactionEmoji> createState() => _FloatingReactionEmojiState();
}

class _FloatingReactionEmojiState extends State<_FloatingReactionEmoji>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: Text(widget.emoji, style: const TextStyle(fontSize: 28)),
      builder: (context, child) {
        return Opacity(
          opacity: 1 - _controller.value,
          child: Transform.translate(
            offset: Offset(0, -120 * _controller.value),
            child: child,
          ),
        );
      },
    );
  }
}
