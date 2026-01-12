import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/gift_model.dart';
import '../../models/user_model.dart';
import '../../providers/audio_room_provider.dart';
import '../../services/gift_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';
import '../games/games_category_screen.dart';

class AudioRoomScreen extends StatefulWidget {
  const AudioRoomScreen({
    super.key,
    required this.roomId,
    this.roomName,
    this.hostId,
    this.rtcToken,
    this.rtmToken,
    this.isHost = false,
  });

  final String roomId;
  final String? roomName;
  final String? hostId;
  final String? rtcToken;
  final String? rtmToken;
  final bool isHost;

  @override
  State<AudioRoomScreen> createState() => _AudioRoomScreenState();
}

class _AudioRoomScreenState extends State<AudioRoomScreen>
    with TickerProviderStateMixin {
  late final AudioRoomProvider _provider;
  late final GiftService _giftService;

  // Agora variables
  RtcEngine? _engine;
  bool _muted = false;
  Map<int, bool> _speakersVolume = {};

  // Animation controllers
  late AnimationController _pulseController;

  // Chat functionality
  final TextEditingController _chatController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _provider = AudioRoomProvider(roomId: widget.roomId);
    _giftService = GiftService();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Initialize provider
    _provider.initialize();

    // Initialize messages
    _messages.addAll([
      {'name': 'Mike', 'message': 'Great music! 🎵', 'time': '2 min ago'},
      {'name': 'Emma', 'message': 'Can I join the stage?', 'time': '1 min ago'},
      {'name': 'Alex', 'message': 'Welcome everyone! 👋', 'time': 'Just now'},
    ]);

    // Initialize Agora
    _initAgora();
  }

  @override
  void dispose() async {
    _pulseController.dispose();
    _chatController.dispose();
    _scrollController.dispose();
    if (!kIsWeb && _engine != null) {
      try {
        await _engine!.leaveChannel();
      } catch (e) {
        print('Error leaving channel on dispose: \$e');
      }
      _engine!.release();
    }
    super.dispose();
  }

  Future<void> _initAgora() async {
    // Only initialize Agora on mobile platforms (not on web)
    if (kIsWeb) {
      print('⚠️ Agora is not supported on web platform');
      return;
    }

    try {
      // Initialize Agora engine
      _engine = createAgoraRtcEngine();

      await _engine!.initialize(
        const RtcEngineContext(
          appId:
              '4b094855ec5a438fbdd09127f973a446', // Use the same App ID as in CallPage
        ),
      );

      // Register event handlers
      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            print('\u2705 Joined audio room: ${widget.roomId}');
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            // New user joined the room
            setState(() {
              _speakersVolume[remoteUid] = false; // Initially not speaking
            });
          },
          onUserOffline:
              (
                RtcConnection connection,
                int remoteUid,
                UserOfflineReasonType reason,
              ) {
                // User left the room
                setState(() {
                  _speakersVolume.remove(remoteUid);
                });
              },
          onAudioVolumeIndication:
              (
                RtcConnection connection,
                List<AudioVolumeInfo> speakers,
                int totalVolume,
                int channelId,
              ) {
                // Update speaking indicators
                setState(() {
                  // Reset all speakers to not speaking
                  _speakersVolume.updateAll((key, value) => false);

                  // Update speakers who are currently speaking
                  for (var speaker in speakers) {
                    if (speaker.volume != null && speaker.volume! > 10) {
                      // Threshold for speaking
                      if (speaker.uid != null)
                        _speakersVolume[speaker.uid!] = true;
                    }
                  }
                });
              },
          onError: (ErrorCodeType err, String msg) {
            print('❌ Agora Error: \$err - \$msg');
          },
        ),
      );

      // Enable audio
      await _engine!.enableAudio();

      // Join the channel
      await _engine!.joinChannel(
        token:
            widget.rtcToken ??
            '', // Use the token passed from CreateAudioRoomScreen
        channelId: widget.roomId, // Use the room ID as channel name
        uid: 0,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileCommunication,
          publishMicrophoneTrack: true,
          publishCameraTrack: false, // Audio only
        ),
      );
    } catch (e) {
      print('❌ Agora initialization error: \$e');
    }
  }

  void _toggleMute() async {
    if (!kIsWeb && _engine != null) {
      await _engine!.muteLocalAudioStream(!_muted);
      setState(() {
        _muted = !_muted;
      });

      // Update provider state
      _provider.toggleMute();
    } else if (kIsWeb) {
      // On web, show toast and toggle UI state
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Audio not supported on Web'),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() {
        _muted = !_muted;
      });
      _provider.toggleMute();
    }
  }

  void _toggleLike() {
    _provider.toggleLike();

    // Trigger flying animation in center of screen
    _showFloatingLikeAnimation();
  }

  void _sendGift(Gift gift) {
    // Deduct coins and send gift
    if (_giftService.deductCoins(gift.priceCoins)) {
      _provider.sendGift(gift);

      // Show floating gift animation in center of screen
      _showFloatingGiftAnimation(gift);
    }
  }

  void _showFloatingGiftAnimation(Gift gift) {
    // Create an overlay entry for the floating animation
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Transparent overlay to capture taps
          Positioned.fill(child: Container(color: Colors.transparent)),
          // Centered gift animation
          Positioned.fill(
            child: Center(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1 + (_pulseController.value * 0.2);
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.glassSurface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _getGiftEmoji(gift.id),
                            style: const TextStyle(fontSize: 48),
                          ),
                          const SizedBox(height: 8),
                          Text(gift.name, style: FontUtils.semiBold()),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );

    // Add the overlay to the screen
    Overlay.of(context).insert(overlayEntry);

    // Animate the pulse
    _pulseController.forward().then((_) {
      _pulseController.reverse().then((_) {
        // Remove the overlay after animation
        Future.delayed(const Duration(milliseconds: 300), () {
          if (overlayEntry != null && overlayEntry.mounted) {
            overlayEntry.remove();
          }
        });
      });
    });
  }

  void _showFloatingLikeAnimation() {
    // Create an overlay entry for the floating like animation
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Transparent overlay to capture taps
          Positioned.fill(child: Container(color: Colors.transparent)),
          // Centered like animation
          Positioned.fill(
            child: Center(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1 + (_pulseController.value * 0.2);
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.glassSurface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('❤️', style: const TextStyle(fontSize: 48)),
                          const SizedBox(height: 8),
                          Text('Like', style: FontUtils.semiBold()),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );

    // Add the overlay to the screen
    Overlay.of(context).insert(overlayEntry);

    // Animate the pulse
    _pulseController.forward().then((_) {
      _pulseController.reverse().then((_) {
        // Remove the overlay after animation
        Future.delayed(const Duration(milliseconds: 300), () {
          if (overlayEntry != null && overlayEntry.mounted) {
            overlayEntry.remove();
          }
        });
      });
    });
  }

  void _openGiftSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return _buildGiftSheet(
            onGiftSelected: _sendGift,
            coinBalance: _giftService.getCoinBalance(),
          );
        },
      ),
    );
  }

  void _leaveRoom() async {
    if (!kIsWeb && _engine != null) {
      try {
        await _engine!.leaveChannel();
      } catch (e) {
        print('Error leaving channel: \$e');
      }
    }
    Navigator.pop(context);
  }

  Widget _buildGiftSheet({
    required Function(Gift) onGiftSelected,
    required int coinBalance,
  }) {
    // Sample gifts data
    final List<Gift> sampleGifts = [
      Gift(id: 'rose', name: 'Rose', category: 'mini', priceCoins: 10),
      Gift(id: 'crown', name: 'Crown', category: 'premium', priceCoins: 100),
      Gift(id: 'diamond', name: 'Diamond', category: 'premium', priceCoins: 50),
      Gift(id: 'car', name: 'Car', category: 'special', priceCoins: 500),
      Gift(id: 'plane', name: 'Plane', category: 'special', priceCoins: 1000),
      Gift(id: 'ring', name: 'Ring', category: 'special', priceCoins: 200),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glassSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Send a Gift', style: FontUtils.titleS()),
              Text(
                'Coins: $coinBalance',
                style: FontUtils.small().copyWith(color: AppColors.brandGreen),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Gifts grid
          Expanded(
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: sampleGifts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.8,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final gift = sampleGifts[index];
                final canAfford = coinBalance >= gift.priceCoins;

                return GestureDetector(
                  onTap: canAfford ? () => onGiftSelected(gift) : null,
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    borderRadius: BorderRadius.circular(16),
                    color: canAfford
                        ? AppColors.glassSurface
                        : AppColors.disabled,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Gift emoji/icon
                        Text(
                          _getGiftEmoji(gift.id),
                          style: const TextStyle(fontSize: 32),
                        ),
                        const SizedBox(height: 8),

                        // Gift name
                        Text(
                          _getGiftEmoji(gift.id),
                          style: FontUtils.caption(),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 4),

                        // Gift price
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.currency_bitcoin,
                              size: 12,
                              color: canAfford
                                  ? AppColors.brandGreen
                                  : AppColors.textDisabled,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${gift.priceCoins}',
                              style: FontUtils.caption().copyWith(
                                color: canAfford
                                    ? AppColors.textPrimary
                                    : AppColors.textDisabled,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getGiftEmoji(String giftId) {
    final emojiMap = {
      'rose': '🌹',
      'crown': '👑',
      'diamond': '💎',
      'car': '🚗',
      'plane': '✈️',
      'ring': '💍',
    };
    return emojiMap[giftId] ?? '🎁';
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        backgroundColor: AppColors.bg, // ✅ MATCH IMAGE
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _header(),
                const SizedBox(height: 14),
                _roomInfoCard(),
                const SizedBox(height: 18),
                Flexible(child: _speakersGrid(context)),
                const SizedBox(height: 18),
                Flexible(child: _chatSection()),
                const SizedBox(height: 12),
                _chatInput(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //──────────────── HEADER ────────────────
  Widget _header() {
    return Row(
      children: [
        _circleIcon(Icons.keyboard_arrow_down, onTap: () => _leaveRoom()),
        const Spacer(),
        // Removed settings icon as requested
      ],
    );
  }

  Widget _circleIcon(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        width: 36,
        decoration: BoxDecoration(
          color: AppColors.glassSurface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.stroke),
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }

  //──────────────── ROOM INFO ────────────────
  Widget _roomInfoCard() {
    return GlassCard(
      borderRadius: BorderRadius.circular(22),
      color: AppColors.glassSurface,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              _roomAvatar(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.roomName ?? 'Music Vibes Lounge',
                      style: FontUtils.semiBold(
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hosted by DJ Sarah',
                      style: FontUtils.regular(
                        size: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _musicTag(),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _stat(Icons.group, '1,247'),
              const SizedBox(width: 16),
              _stat(Icons.favorite, '8,542'),
              const Spacer(),
              _shareButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roomAvatar() {
    return Container(
      height: 44,
      width: 44,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.purplePinkGradient, // ✅ EXACT
      ),
      child: const Icon(Icons.graphic_eq, color: Colors.white),
    );
  }

  Widget _musicTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Music',
        style: FontUtils.semiBold(size: 11, color: AppColors.info),
      ),
    );
  }

  Widget _stat(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(
          value,
          style: FontUtils.semiBold(size: 13, color: AppColors.textPrimary),
        ),
      ],
    );
  }

  Widget _shareButton() {
    return GestureDetector(
      onTap: _shareRoom,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.glassSurfaceStrong,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(Icons.share, size: 14, color: AppColors.textPrimary),
            const SizedBox(width: 6),
            Text(
              'Share',
              style: FontUtils.semiBold(size: 12, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  void _shareRoom() {
    // Share the room information
    String roomInfo =
        'Join my audio room "${widget.roomName ?? "Music Vibes Lounge"}" on Dream Voice Chat!';
    Share.share(roomInfo);
  }

  void _showHostProfile(String name, bool isHost) {
    // Show host profile popup
    // Create a dummy user for the profile popup
    final user = UserModel(
      id: 'user_${name.hashCode}',
      displayName: name,
      avatarUrl: 'assets/avatars/alex.jpg',
      isOnline: true,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.8,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.glassSurface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.stroke,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                // User profile content
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: AssetImage(user.avatarUrl),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            style: FontUtils.semiBold(size: 18),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isHost ? 'Host' : 'Listener',
                            style: FontUtils.small(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.glassSurfaceStrong,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text('Send Gift', style: FontUtils.medium()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: AppColors.purplePinkGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'Follow',
                            style: FontUtils.medium(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _sendMessage() {
    if (_chatController.text.trim().isNotEmpty) {
      // Add new message to the list
      _messages.add({
        'name': 'You',
        'message': _chatController.text.trim(),
        'time': 'Just now',
      });

      // Clear the input field
      _chatController.clear();

      // Update UI
      setState(() {});

      // Auto-scroll to the bottom
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });

      // Trigger floating animation in center of screen when message is sent
      _showFloatingMessageAnimation(_chatController.text.trim());
    }
  }

  void _showFloatingMessageAnimation(String message) {
    // Create an overlay entry for the floating message animation
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Transparent overlay to capture taps
          Positioned.fill(child: Container(color: Colors.transparent)),
          // Centered message animation
          Positioned.fill(
            child: Center(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1 + (_pulseController.value * 0.2);
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.glassSurface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            message,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );

    // Add the overlay to the screen
    Overlay.of(context).insert(overlayEntry);

    // Animate the pulse
    _pulseController.forward().then((_) {
      _pulseController.reverse().then((_) {
        // Remove the overlay after animation
        Future.delayed(const Duration(milliseconds: 300), () {
          if (overlayEntry != null && overlayEntry.mounted) {
            overlayEntry.remove();
          }
        });
      });
    });
  }

  //──────────────── SPEAKERS ────────────────
  Widget _speakersGrid(BuildContext context) {
    // Create a list of all speakers (including empty slots)
    List<Widget> allSpeakers = [
      _speaker('DJ Sarah', isHost: true, isSpeaking: true),
      _speaker('Mike', isSpeaking: true),
      _speaker('Emma'),
      _speaker('Alex', isMuted: true),
      _emptySlot(),
      _emptySlot(),
      _emptySlot(),
      _emptySlot(), // 8th slot to complete 2x4 grid
    ];

    return GlassCard(
      borderRadius: BorderRadius.circular(26),
      color: AppColors.glassSurface,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, // 4 columns
          childAspectRatio: 0.85,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: allSpeakers.length,
        itemBuilder: (context, index) {
          return allSpeakers[index];
        },
      ),
    );
  }

  Widget _speaker(
    String name, {
    bool isHost = false,
    bool isMuted = false,
    bool isSpeaking = false,
    int? speakerUid, // For Agora integration
  }) {
    // Determine if this speaker is currently speaking based on Agora volume
    bool isCurrentlySpeaking =
        speakerUid != null && _speakersVolume[speakerUid] == true;

    return GestureDetector(
      onTap: () => _showHostProfile(name, isHost),
      child: Column(
        children: [
          _PulseAvatar(
            isActive: isCurrentlySpeaking && !isMuted,
            child: Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.glassSurfacePressed,
                border: Border.all(
                  color: isMuted
                      ? AppColors.textDisabled
                      : AppColors.brandGreen,
                  width: 2,
                ),
                boxShadow: isCurrentlySpeaking
                    ? [
                        BoxShadow(
                          color: AppColors.brandGreen.withOpacity(0.4),
                          blurRadius: 14,
                          spreadRadius: 2,
                        ),
                      ]
                    : [],
                image: const DecorationImage(
                  image: AssetImage('assets/avatars/alex.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  if (isHost)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: _badge(Icons.star, AppColors.brandOrange),
                    ),
                  if (isMuted)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: _badge(Icons.mic_off, AppColors.error),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: FontUtils.regular(size: 12, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _emptySlot() {
    return Column(
      children: [
        Container(
          height: 58,
          width: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.glassSurfacePressed,
          ),
          child: const Icon(Icons.person_add, color: AppColors.textDisabled),
        ),
        const SizedBox(height: 6),
        Text(
          'Empty',
          style: FontUtils.regular(size: 12, color: AppColors.textDisabled),
        ),
      ],
    );
  }

  Widget _badge(IconData icon, Color color) {
    return Container(
      height: 18,
      width: 18,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, size: 10, color: Colors.white),
    );
  }

  //──────────────── CHAT ────────────────
  Widget _chatSection() {
    return Flexible(
      child: GlassCard(
        borderRadius: BorderRadius.circular(22),
        color: AppColors.glassSurface,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Live Chat',
                  style: FontUtils.semiBold(
                    size: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Container(
                      height: 6,
                      width: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.brandGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Live',
                      style: FontUtils.regular(
                        size: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  return _chatBubble(
                    message['name']!,
                    message['message']!,
                    message['time']!,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chatBubble(String name, String msg, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$name  ',
              style: FontUtils.semiBold(size: 13, color: AppColors.textPrimary),
            ),
            TextSpan(
              text: '$time\n',
              style: FontUtils.regular(
                size: 11,
                color: AppColors.textSecondary,
              ),
            ),
            TextSpan(
              text: msg,
              style: FontUtils.regular(size: 13, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }

  //──────────────── INPUT ────────────────
  Widget _chatInput() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          // Message input field
          Expanded(
            flex: 1,
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              borderRadius: BorderRadius.circular(20),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chatController,
                      decoration: const InputDecoration(
                        hintText: 'Send a message...',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: AppColors.placeholder),
                      ),
                      style: FontUtils.caption(color: Colors.white),
                    ),
                  ),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send, size: 18, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Action icons
          Expanded(
            flex: 1,
            child: Row(
              children: [
                // ❤️ Like
                Expanded(
                  child: GestureDetector(
                    onTap: _toggleLike,
                    child: _iconBox(
                      child: const Text('❤️', style: TextStyle(fontSize: 20)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 🎮 Games
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GamesCategoryScreen(),
                        ),
                      );
                    },
                    child: _iconBox(
                      child: const Text('🎮', style: TextStyle(fontSize: 20)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 🎁 Gifts
                Expanded(
                  child: GestureDetector(
                    onTap: _openGiftSheet,
                    child: _iconBox(
                      child: const Text('🎁', style: TextStyle(fontSize: 20)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 📞 Call
                Expanded(
                  child: GestureDetector(
                    onTap: _makeCall,
                    child: _iconBox(
                      child: const Text('📞', style: TextStyle(fontSize: 20)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // 🎤 Mic → Mute / Unmute (ONLY CHANGE)
                Expanded(
                  child: GestureDetector(
                    onTap: _toggleMute,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: _muted
                            ? AppColors.error.withOpacity(0.2)
                            : AppColors.glassSurfaceStrong,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Icon(
                          _muted ? Icons.mic_off : Icons.mic,
                          size: 20,
                          color: _muted ? Colors.red : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBox({required Widget child}) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.glassSurfaceStrong,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(child: child),
    );
  }

  void _makeCall() {
    if (kIsWeb) {
      // On web, show toast since Agora doesn't work
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Audio calls are not supported on Web'),
          backgroundColor: AppColors.error,
        ),
      );
    } else {
      // On mobile, we can make audio calls using Agora
      // For now, just show a message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Making audio call...'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}

///──────────────── PULSE ANIMATION ────────────────
class _PulseAvatar extends StatefulWidget {
  final Widget child;
  final bool isActive;

  const _PulseAvatar({required this.child, required this.isActive});

  @override
  State<_PulseAvatar> createState() => _PulseAvatarState();
}

class _PulseAvatarState extends State<_PulseAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.isActive) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _PulseAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.isActive ? _controller.repeat(reverse: true) : _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final scale = 1 + (_controller.value * 0.12);
        return Transform.scale(scale: scale, child: widget.child);
      },
    );
  }
}
