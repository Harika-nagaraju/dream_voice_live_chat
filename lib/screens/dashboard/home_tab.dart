import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/host_profile_popup.dart';
import '../ranking/ranking_screen.dart';
import '../rewards/rewards_screen.dart';
import '../home/video_room_live_screen.dart';
import '../home/audio_room_screen.dart';
import '../../models/user_model.dart';
import '../../models/dashboard_models.dart';
import '../home/notifications_screen.dart';
import '../../services/jwt_token_service.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => HomeTabState();
}

class HomeTabState extends State<HomeTab> {
  bool hasUnreadNotifications = true;

  // Search inline - no separate page
  bool showSearchBar = false;
  final TextEditingController searchController = TextEditingController();
  final List<String> recentSearches = [
    'Music vibes',
    'Gaming talk',
    'Late night',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Helpers
  void showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: FontUtils.caption().copyWith(color: Colors.white),
        ),
        backgroundColor: Colors.black87,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Update the onHeroCardTap method in hometab.dart
  void onHeroCardTap(BuildContext context, int index) {
    if (index == 0) {
      showSnack(context, 'Weekend Party Night feature coming soon');
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const RewardsScreen()),
      );
    }
  }

  // Search top-left inline in this page
  void openSearch(BuildContext context) {
    setState(() {
      showSearchBar = !showSearchBar;
    });
  }

  // Notifications top-right
  void openNotifications(BuildContext context) {
    if (hasUnreadNotifications) {
      setState(() {
        hasUnreadNotifications = false;
      });
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NotificationsScreen()),
    );
  }

  // See All navigation
  void onSeeAllVideos(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AllVideoLivesScreen()),
    );
  }

  void onSeeAllAudio(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AllAudioRoomsScreen()),
    );
  }

  void openRankingScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RankingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);

    // Fetch dashboard data if not already loaded and not loading
    if (!dashboardProvider.isLoading &&
        dashboardProvider.dashboardData == null &&
        dashboardProvider.errorMessage.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        dashboardProvider.fetchDashboardHome();
      });
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleIconButton(
                    icon: showSearchBar
                        ? Icons.close_rounded
                        : Icons.search_rounded,
                    onTap: () => openSearch(context),
                  ),
                  Text('Dream Chat', style: FontUtils.titleS()),
                  NotificationIconButton(
                    hasUnread: hasUnreadNotifications,
                    onTap: () => openNotifications(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Inline search UI - no separate screen
              if (showSearchBar)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: 'Search rooms, hosts, or categories',
                        hintStyle: FontUtils.inputPlaceholder(),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(color: AppColors.gray2),
                        ),
                        filled: true,
                        fillColor: AppColors.glassSurfaceStrong,
                      ),
                      style: FontUtils.small().copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Recent searches (demo)',
                      style: FontUtils.caption().copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: recentSearches
                          .map(
                            (tag) => Chip(
                              label: Text(
                                tag,
                                style: FontUtils.caption().copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              backgroundColor: AppColors.glassSurfaceStrong,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                  ],
                )
              else
                const SizedBox(height: 8),

              // Horizontal big cards (Weekend Party, etc.)
              Container(
                height: 168,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: 2,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        if (index == 0) {
                          showSnack(
                            context,
                            'Weekend Party Night feature coming soon',
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RewardsScreen(),
                            ),
                          );
                        }
                      },
                      child: GlassCard(
                        width:
                            MediaQuery.of(context).size.width *
                            0.7, // Responsive width - 70% of screen width
                        padding: const EdgeInsets.all(20),
                        borderRadius: BorderRadius.circular(26),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              child: Text(
                                index == 0
                                    ? 'Weekend Party Night'
                                    : 'Daily Rewards',
                                style: FontUtils.titleS(),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Flexible(
                              child: Text(
                                index == 0
                                    ? 'Join live party rooms & earn coins daily'
                                    : 'Earn coins daily with games & challenges',
                                style: FontUtils.small().copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: AppColors.purplePinkGradient,
                                ),
                                child: Center(
                                  child: Text(
                                    index == 0 ? 'Join Now' : 'Earn Now',
                                    style: FontUtils.medium(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Show loader while data is loading
              if (dashboardProvider.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (dashboardProvider.errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Error: ${dashboardProvider.errorMessage}',
                    style: FontUtils.medium().copyWith(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TOP RANKERS TODAY
                    SectionHeader(
                      title: 'Top Rankers Today',
                      onSeeAll: () => openRankingScreen(context),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 120,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: dashboardProvider.topRankers.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final topRanker = dashboardProvider.topRankers[index];
                          return SizedBox(
                            width: 280, // Set a fixed width for each card
                            child: TopRankCard(
                              user: UserModel(
                                id: topRanker.id,
                                displayName: topRanker.name,
                                avatarUrl: topRanker.profileImage.isNotEmpty
                                    ? topRanker.profileImage
                                    : 'assets/avatars/sophie.jpg',
                                isOnline: true,
                              ),
                              rank: topRanker.rank,
                              score: '${topRanker.points} points',
                              tag: 'Rank ${topRanker.rank}',
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 28),

                    // TRENDING VIDEO LIVES - can be empty as per API
                    if (dashboardProvider.trendingVideo.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(
                            title: 'Trending Video Lives',
                            onSeeAll: () => onSeeAllVideos(context),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 220,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              itemCount: dashboardProvider.trendingVideo.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 16),
                              itemBuilder: (context, index) {
                                // Handle dynamic video data
                                final item =
                                    dashboardProvider.trendingVideo[index];
                                if (item is Map<String, dynamic>) {
                                  return VideoLiveCard(
                                    title: item['name'] ?? 'Unknown',
                                    subtitle: item['hostId'] ?? 'Host',
                                    image:
                                        item['coverImage'] ??
                                        'assets/images/default_thumb.jpg',
                                    avatar:
                                        item['hostAvatar'] ??
                                        'assets/avatars/sophie.jpg',
                                    viewers:
                                        item['participantCount']?.toString() ??
                                        '0',
                                  );
                                }
                                return VideoLiveCard(
                                  title: 'Unknown',
                                  subtitle: 'Host',
                                  image: 'assets/images/default_thumb.jpg',
                                  avatar: 'assets/avatars/sophie.jpg',
                                  viewers: '0',
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),

                    // TRENDING AUDIO ROOMS
                    SectionHeader(
                      title: 'Trending Audio Rooms',
                      onSeeAll: () => onSeeAllAudio(context),
                    ),
                    const SizedBox(height: 16),
                    if (dashboardProvider.trendingAudio.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'No Live Rooms Available',
                          style: FontUtils.medium().copyWith(
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      SizedBox(
                        height: 130,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              const SizedBox(width: 4),
                              ...dashboardProvider.trendingAudio.map((
                                audioRoom,
                              ) {
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AudioRoomScreen(
                                          roomId: audioRoom.id,
                                          roomName: audioRoom.name,
                                        ),
                                      ),
                                    );
                                  },
                                  child: AudioRoomAvatar(
                                    name: audioRoom.name,
                                    stat:
                                        '${audioRoom.participantCount} listening',
                                    avatar: audioRoom.coverImage.isNotEmpty
                                        ? audioRoom.coverImage
                                        : 'assets/avatars/sophie.jpg',
                                    isLive: audioRoom.status == 'live',
                                  ),
                                );
                              }).toList(),
                              const SizedBox(width: 20),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              // NOTE: Categories section removed as requested
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// SMALL WIDGETS
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const CircleIconButton({super.key, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.glassSurfaceStrong,
          border: Border.all(color: AppColors.stroke, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }
}

// Notification icon with red dot badge
class NotificationIconButton extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback onTap;

  const NotificationIconButton({
    super.key,
    required this.hasUnread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleIconButton(icon: Icons.notifications_none_rounded, onTap: onTap),
        if (hasUnread)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: FontUtils.titleS()),
        GestureDetector(
          onTap: onSeeAll,
          child: Text('See All', style: FontUtils.buttonLink()),
        ),
      ],
    );
  }
}

// TOP RANK CARD - FIXED constructor parameters
class TopRankCard extends StatelessWidget {
  final UserModel user;
  final int rank;
  final String score;
  final String? tag;

  const TopRankCard({
    super.key,
    required this.user,
    required this.rank,
    required this.score,
    this.tag,
  });

  Color get badgeColor {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return Colors.blueGrey;
    }
  }

  Widget get rankBadge {
    String medal = '';
    Color medalColor = Colors.transparent;

    if (rank == 1) {
      medal = '🥇';
      medalColor = const Color(0xFFFFD700); // Gold
    } else if (rank == 2) {
      medal = '🥈';
      medalColor = const Color(0xFFC0C0C0); // Silver
    } else if (rank == 3) {
      medal = '🥉';
      medalColor = const Color(0xFFCD7F32); // Bronze
    } else {
      // For ranks beyond 3, show the number
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle),
        child: Center(
          child: Text(
            '$rank',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(color: medalColor, shape: BoxShape.circle),
      child: Center(child: Text(medal, style: const TextStyle(fontSize: 16))),
    );
  }

  void showHostProfile(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => HostProfilePopup(
        user: user,
        followers: 12500, // You might want to make this dynamic
        bio: 'Professional Host', // You might want to make this dynamic
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showHostProfile(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            rankBadge,
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 24,
              backgroundImage: NetworkImage(user.avatarUrl),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (tag != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      tag!,
                      style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  Text(
                    score,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.amber,
                    ),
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

// VIDEO LIST ITEMS
class VideoLiveCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String image;
  final String avatar;
  final String viewers;

  const VideoLiveCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.avatar,
    required this.viewers,
  });

  @override
  State<VideoLiveCard> createState() => _VideoLiveCardState();
}

class _VideoLiveCardState extends State<VideoLiveCard>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<double> pulseAnimation;

  @override
  void initState() {
    super.initState();
    animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  void navigateToVideoRoom() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoRoomLiveScreen(
          roomId: 'room_${DateTime.now().millisecondsSinceEpoch}',
          roomName: widget.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: navigateToVideoRoom,
      child: GlassCard(
        width: 170,
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              // Background image
              Positioned.fill(
                child: Image.asset(widget.image, fit: BoxFit.cover),
              ),
              // Dark gradient overlay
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
              // LIVE + viewers
              Positioned(
                top: 10,
                left: 10,
                child: Row(
                  children: [
                    AnimatedBuilder(
                      animation: pulseAnimation,
                      builder: (context, child) => Transform.scale(
                        scale: pulseAnimation.value,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              colors: [Colors.red, Colors.redAccent],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.5),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 4),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Text(
                                'LIVE',
                                style: FontUtils.caption().copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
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
                        color: Colors.black54,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.visibility_outlined,
                            size: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            widget.viewers,
                            style: FontUtils.caption().copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Title + subtitle
              Positioned(
                left: 10,
                bottom: 10,
                right: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Music',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.title,
                      style: FontUtils.small().copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      widget.subtitle,
                      style: FontUtils.caption().copyWith(
                        color: Colors.white70,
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
      ),
    );
  }
}

// Other widgets remain the same...
class AudioRoomAvatar extends StatelessWidget {
  final String name;
  final String stat;
  final String avatar;
  final bool isLive;

  const AudioRoomAvatar({
    super.key,
    required this.name,
    required this.stat,
    required this.avatar,
    this.isLive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage(avatar),
                  fit: BoxFit.cover,
                ),
                border: Border.all(
                  color: isLive ? Colors.green : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            if (isLive)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          name,
          style: FontUtils.caption().copyWith(color: AppColors.textPrimary),
        ),
        Text(
          stat,
          style: FontUtils.caption().copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

// SEE-ALL SCREENS
class AllVideoLivesScreen extends StatelessWidget {
  const AllVideoLivesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);

    // Fetch dashboard data if not already loaded and not loading
    if (!dashboardProvider.isLoading &&
        dashboardProvider.dashboardData == null &&
        dashboardProvider.errorMessage.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        dashboardProvider.fetchDashboardHome();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'All Video Lives',
          style: FontUtils.titleS().copyWith(color: AppColors.textPrimary),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: dashboardProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : dashboardProvider.errorMessage.isNotEmpty
          ? Center(
              child: Text(
                'Error: ${dashboardProvider.errorMessage}',
                style: TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            )
          : dashboardProvider.trendingVideo.isEmpty
          ? const Center(
              child: Text(
                'No Video Lives Available',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemBuilder: (context, index) {
                final item = dashboardProvider.trendingVideo[index];
                if (item is Map<String, dynamic>) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VideoRoomLiveScreen(
                            roomId:
                                'room_${DateTime.now().millisecondsSinceEpoch}',
                            roomName: item['name'] ?? 'Unknown',
                          ),
                        ),
                      );
                    },
                    child: VideoLiveCard(
                      title: item['name'] ?? 'Unknown',
                      subtitle: item['hostId'] ?? 'Host',
                      image:
                          item['coverImage'] ??
                          'assets/images/default_thumb.jpg',
                      avatar: item['hostAvatar'] ?? 'assets/avatars/sophie.jpg',
                      viewers: item['participantCount']?.toString() ?? '0',
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemCount: dashboardProvider.trendingVideo.length,
            ),
    );
  }
}

class AllAudioRoomsScreen extends StatelessWidget {
  const AllAudioRoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);

    // Fetch dashboard data if not already loaded and not loading
    if (!dashboardProvider.isLoading &&
        dashboardProvider.dashboardData == null &&
        dashboardProvider.errorMessage.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        dashboardProvider.fetchDashboardHome();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'All Audio Rooms',
          style: FontUtils.titleS().copyWith(color: AppColors.textPrimary),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: dashboardProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : dashboardProvider.errorMessage.isNotEmpty
          ? Center(
              child: Text(
                'Error: ${dashboardProvider.errorMessage}',
                style: TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            )
          : dashboardProvider.trendingAudio.isEmpty
          ? const Center(
              child: Text(
                'No Audio Rooms Available',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemBuilder: (context, index) {
                final room = dashboardProvider.trendingAudio[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AudioRoomScreen(
                          roomId: room.id,
                          roomName: room.name,
                        ),
                      ),
                    );
                  },
                  child: GlassCard(
                    height: 80,
                    borderRadius: BorderRadius.circular(24),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    color: Colors.white.withOpacity(0.94),
                    child: Row(
                      children: [
                        Container(
                          width:
                              MediaQuery.of(context).size.width -
                              80, // adjust as needed for padding/margins
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundImage: room.coverImage.isNotEmpty
                                    ? NetworkImage(room.coverImage)
                                    : const AssetImage(
                                            'assets/avatars/sophie.jpg',
                                          )
                                          as ImageProvider,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      room.name,
                                      style: FontUtils.small().copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${room.participantCount} listening',
                                      style: FontUtils.caption().copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: dashboardProvider.trendingAudio.length,
            ),
    );
  }
}
