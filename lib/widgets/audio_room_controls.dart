// lib/screens/home/widgets/audio_room_controls.dart
import 'package:flutter/material.dart';
import 'package:dream_voice_live_chat/models/room_model.dart';
import 'package:dream_voice_live_chat/utils/font_utils.dart';
import 'package:dream_voice_live_chat/utils/app_colors.dart';
import 'package:dream_voice_live_chat/widgets/glass_card.dart';

class AudioRoomControls extends StatelessWidget {
  final RoomModel room;
  final bool isMuted;
  final bool isHandRaised;
  final bool isLiked;
  final int likeCount;
  final VoidCallback onMuteToggle;
  final VoidCallback onHandRaise;
  final VoidCallback onLike;
  final VoidCallback onGift;
  final VoidCallback onLeave;

  const AudioRoomControls({
    super.key,
    required this.room,
    required this.isMuted,
    required this.isHandRaised,
    required this.isLiked,
    required this.likeCount,
    required this.onMuteToggle,
    required this.onHandRaise,
    required this.onLike,
    required this.onGift,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Listener count and gifts
          _buildListenerInfo(),
          const SizedBox(height: 16),
          
          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Mute/Unmute
              _ControlButton(
                icon: isMuted ? Icons.mic_off : Icons.mic,
                label: isMuted ? 'Unmute' : 'Mute',
                onPressed: onMuteToggle,
                isActive: isMuted,
              ),
              
              // Hand raise
              _ControlButton(
                icon: isHandRaised ? Icons.back_hand : Icons.back_hand_outlined,
                label: isHandRaised ? 'Hand down' : 'Raise hand',
                onPressed: onHandRaise,
                isActive: isHandRaised,
              ),
              
              // Like
              _ControlButton(
                icon: isLiked ? Icons.favorite : Icons.favorite_border,
                label: likeCount.toString(),
                onPressed: onLike,
                isActive: isLiked,
                activeColor: Colors.red,
              ),
              
              // Gift
              _ControlButton(
                icon: Icons.card_giftcard,
                label: 'Gift',
                onPressed: onGift,
              ),
              
              // Leave
              _ControlButton(
                icon: Icons.logout,
                label: 'Leave',
                onPressed: onLeave,
                isDanger: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListenerInfo() {
    return Row(
      children: [
        // Listener count
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.people_alt_rounded,
                size: 16,
                color: Colors.white70,
              ),
              const SizedBox(width: 4),
              Text(
                '${room.listenerCount}',
                style: FontUtils.caption(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        
        // Gifts received
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.card_giftcard,
                size: 16,
                color: Colors.pinkAccent,
              ),
              const SizedBox(width: 4),
              Text(
                '124',
                style: FontUtils.caption(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isActive;
  final bool isDanger;
  final Color? activeColor;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isActive = false,
    this.isDanger = false,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? (activeColor ?? const Color(0xFF6200EE))
        : isDanger
            ? Colors.red
            : Colors.white;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon, color: color),
          onPressed: onPressed,
          style: IconButton.styleFrom(
            backgroundColor: isActive ? color.withOpacity(0.2) : null,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}