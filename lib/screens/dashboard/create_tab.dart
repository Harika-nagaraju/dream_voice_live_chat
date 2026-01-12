// lib/screens/dashboard/create_tab.dart
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

// Updated imports – creation flows
import '../create/create_audio_room_screen.dart';
import '../create/create_video_room_screen.dart';

class CreateRoomTab extends StatelessWidget {
  const CreateRoomTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Create Room', style: FontUtils.titleM()),
                  const SizedBox(height: 6),
                  Text(
                    'Choose your room type to get started',
                    style: FontUtils.small(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),

                  // Audio card
                  _buildAudioCard(context),
                  const SizedBox(height: 18),

                  // Video card
                  _buildVideoCard(context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ===== AUDIO ROOM CARD =====
  Widget _buildAudioCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CreateAudioRoomScreen(),
          ),
        );
      },
      child: GlassCard(
        borderRadius: BorderRadius.circular(30),
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon tile
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: AppColors.purplePinkGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brandPink.withOpacity(0.4),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.mic_none_rounded,
                size: 36,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text('Audio Room', style: FontUtils.titleS()),
            const SizedBox(height: 4),
            Text(
              'Create a voice-only room for audio conversations',
              style: FontUtils.small(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: const [
                CreateTag('Voice Chat'),
                CreateTag('Multi-Host'),
                CreateTag('Up to 8 Speakers'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===== VIDEO ROOM CARD =====
  Widget _buildVideoCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CreateVideoRoomScreen(),
          ),
        );
      },
      child: GlassCard(
        borderRadius: BorderRadius.circular(30),
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon tile
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  colors: [
                    AppColors.cyan,
                    AppColors.brandBlue,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cyan.withOpacity(0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.videocam_rounded,
                size: 36,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text('Video Room', style: FontUtils.titleS()),
            const SizedBox(height: 4),
            Text(
              'Go live with video streaming and interact with viewers',
              style: FontUtils.small(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: const [
                CreateTag('Live Streaming'),
                CreateTag('HD Video'),
                CreateTag('Gifts & Earnings'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CreateTag extends StatelessWidget {
  final String label;

  const CreateTag(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      borderRadius: BorderRadius.circular(16),
      color: Colors.white.withOpacity(0.9),
      child: Text(
        label,
        style: FontUtils.chip(color: AppColors.brandPurple),
      ),
    );
  }
}
