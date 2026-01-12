// lib/screens/home/widgets/audio_room_speaker_grid.dart
import 'package:flutter/material.dart';
import 'package:dream_voice_live_chat/models/room_model.dart';
import 'package:dream_voice_live_chat/models/user_model.dart';
import 'package:dream_voice_live_chat/utils/font_utils.dart';
import 'package:dream_voice_live_chat/utils/app_colors.dart';

class AudioRoomSpeakerGrid extends StatelessWidget {
  final RoomModel room;
  final Function(UserModel)? onSpeakerTap;

  const AudioRoomSpeakerGrid({
    super.key,
    required this.room,
    this.onSpeakerTap,
  });

  @override
  Widget build(BuildContext context) {
    // Create a list of non-null speakers, with host first if available
    final List<UserModel> speakers = [];
    if (room.host != null) {
      speakers.add(room.host!);
    }
    speakers.addAll(room.speakers);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: speakers.length,
      itemBuilder: (context, index) {
        final speaker = speakers[index];
        return _SpeakerTile(
          user: speaker,
          isHost: room.host != null && index == 0,
          onTap: onSpeakerTap != null ? () => onSpeakerTap!(speaker) : null,
        );
      },
    );
  }
}

class _SpeakerTile extends StatelessWidget {
  final UserModel user;
  final bool isHost;
  final VoidCallback? onTap;

  const _SpeakerTile({required this.user, this.isHost = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          // Avatar with glow effect
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: isHost
                  ? [
                      BoxShadow(
                        color: AppColors.brandPurple.withOpacity(0.5),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: CircleAvatar(
              radius: 40,
              backgroundImage: NetworkImage(user.avatarUrl),
              backgroundColor: AppColors.surface2,
            ),
          ),

          // Host badge
          if (isHost)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.brandPurple,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mic, size: 16, color: Colors.white),
              ),
            ),

          // Username
          Positioned(
            left: 0,
            right: 0,
            bottom: -20,
            child: Text(
              user.displayName,
              textAlign: TextAlign.center,
              style:
                  FontUtils.caption(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ).copyWith(
                    shadows: [
                      const Shadow(
                        color: Colors.black54,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
