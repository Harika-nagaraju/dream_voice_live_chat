import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';
import 'video_room_live_screen.dart';
import 'audio_room_screen.dart';

class FunCategoryScreen extends StatelessWidget {
  const FunCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> funVideos = [
      {
        'title': 'Comedy Night',
        'host': 'Fun Squad',
        'thumb': 'assets/images/talk_show.jpg',
        'video': 'assets/videos/talk_show.mp4',
        'avatar': 'assets/avatars/alex.jpg',
        'viewers': '9.3K',
      },
      {
        'title': 'Party Room',
        'host': 'DJ Fun',
        'thumb': 'assets/images/music_vibes.jpg',
        'video': 'assets/videos/music_vibes.mp4',
        'avatar': 'assets/avatars/dj_sarah.jpg',
        'viewers': '6.1K',
      },
    ];

    final List<Map<String, dynamic>> funAudioRooms = [
      {
        'title': 'Roast Room',
        'subtitle': '1.5K listening · Fun Squad',
        'avatar': 'assets/avatars/alex.jpg',
        'roomName': 'Roast Room',
        'hostName': 'Fun Squad',
        'listenerCount': '1.5K listening',
        'hostAvatar': 'assets/avatars/alex.jpg',
        'speakers': [
          {
            'name': 'Fun Squad',
            'role': 'Host',
            'avatar': 'assets/avatars/alex.jpg',
            'isSpeaking': true,
          },
          {
            'name': 'DJ Sarah',
            'role': 'Guest',
            'avatar': 'assets/avatars/dj_sarah.jpg',
            'isSpeaking': false,
          },
        ],
      },
      {
        'title': 'Fun & Chill',
        'subtitle': '932 listening · Sarah',
        'avatar': 'assets/avatars/dj_sarah.jpg',
        'roomName': 'Fun & Chill',
        'hostName': 'Sarah',
        'listenerCount': '932 listening',
        'hostAvatar': 'assets/avatars/dj_sarah.jpg',
        'speakers': [
          {
            'name': 'Sarah',
            'role': 'Host',
            'avatar': 'assets/avatars/dj_sarah.jpg',
            'isSpeaking': true,
          },
          {
            'name': 'Alex',
            'role': 'Guest',
            'avatar': 'assets/avatars/alex.jpg',
            'isSpeaking': false,
          },
        ],
      },
    ];

    return Scaffold(
      // Let gradient handle the background completely
      backgroundColor: Colors.transparent,
      body: Container(
        constraints: const BoxConstraints.expand(),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bgGradientStart,
              AppColors.bgGradientMid1,
              AppColors.bgGradientMid2,
              AppColors.bgGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _BackCircleIcon(onTap: () => Navigator.pop(context)),
                    Text('Fun', style: FontUtils.titleM()),
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 24),

                Text('Fun Video Lives', style: FontUtils.titleS()),
                const SizedBox(height: 16),

                SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: funVideos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      final data = funVideos[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VideoRoomLiveScreen(
                                roomName: data['title']!,
                                roomId:
                                    'room_${DateTime.now().millisecondsSinceEpoch}',
                              ),
                            ),
                          );
                        },
                        child: _CategoryVideoCard(
                          title: data['title']!,
                          subtitle: data['host']!,
                          image: data['thumb']!,
                          viewers: data['viewers']!,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 24),

                Text('Fun Audio Rooms', style: FontUtils.titleS()),
                const SizedBox(height: 16),

                Column(
                  children: funAudioRooms.map((room) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _AudioRoomRow(
                        title: room['title'] as String,
                        subtitle: room['subtitle'] as String,
                        avatar: room['avatar'] as String,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AudioRoomScreen(
                                roomName: room['roomName'] as String,
                                roomId:
                                    'audio_room_${DateTime.now().millisecondsSinceEpoch}',
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackCircleIcon extends StatelessWidget {
  final VoidCallback onTap;

  const _BackCircleIcon({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.glassSurface,
          border: Border.all(color: AppColors.stroke),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 18,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _CategoryVideoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String image;
  final String viewers;

  const _CategoryVideoCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.viewers,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      width: 170,
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(22),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(child: Image.asset(image, fit: BoxFit.cover)),
            // Dark overlay gradient for readability
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x66000000),
                      Color(0x22000000),
                      Color(0x99000000),
                    ],
                  ),
                ),
              ),
            ),
            // LIVE badge + viewers
            Positioned(
              top: 10,
              left: 10,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppColors.error, // themed red for LIVE
                    ),
                    child: Text(
                      'LIVE',
                      style: FontUtils.caption(color: AppColors.white),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.overlaySoft,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.visibility_outlined,
                          size: 12,
                          color: AppColors.white,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          viewers,
                          style: FontUtils.caption(color: AppColors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Title + host
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: FontUtils.small(color: AppColors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: FontUtils.caption(
                      color: AppColors.white.withOpacity(0.8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AudioRoomRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String avatar;
  final VoidCallback onTap;

  const _AudioRoomRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.avatar,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: GlassCard(
        borderRadius: BorderRadius.circular(22),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        color: AppColors.glassSurfaceStrong, // glassy instead of raw white
        child: Row(
          children: [
            CircleAvatar(radius: 20, backgroundImage: AssetImage(avatar)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: FontUtils.small(
                      color: AppColors.textPrimary,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: FontUtils.caption(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
