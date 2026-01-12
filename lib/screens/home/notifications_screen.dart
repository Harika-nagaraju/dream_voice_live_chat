import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String time;
  final NotificationType type;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
  });
}

enum NotificationType {
  giftReceived,
  newFollower,
  roomInvitation,
  friendRequest,
  hostLevelUp,
  agencyAlert,
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<NotificationItem> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = _buildDummyNotifications();
  }

  List<NotificationItem> _buildDummyNotifications() {
    return [
      NotificationItem(
        id: '1',
        title: '🎁 Gift Received',
        message: 'You received a Super Mic gift from @AngelQueen in Live Room.',
        time: '2 min ago',
        type: NotificationType.giftReceived,
      ),
      NotificationItem(
        id: '2',
        title: '⭐ New Follower',
        message: '@NightRider started following you. Say hi!',
        time: '10 min ago',
        type: NotificationType.newFollower,
      ),
      NotificationItem(
        id: '3',
        title: '📢 Room Invitation',
        message: '@DJMax invited you to join “Party Night Vibes” room.',
        time: '25 min ago',
        type: NotificationType.roomInvitation,
      ),
      NotificationItem(
        id: '4',
        title: '👥 Friend Request',
        message: '@SoftHeart sent you a friend request.',
        time: '1 hr ago',
        type: NotificationType.friendRequest,
      ),
      NotificationItem(
        id: '5',
        title: '🚀 Host Level Up',
        message: 'Congrats! Your Host Level is now LV 8. Keep streaming!',
        time: '3 hrs ago',
        type: NotificationType.hostLevelUp,
      ),
      NotificationItem(
        id: '6',
        title: '🏢 Agency Alert',
        message: 'Your agency “Dream Legends” has a new task update.',
        time: 'Yesterday',
        type: NotificationType.agencyAlert,
      ),
    ];
  }

  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.giftReceived:
        return Icons.card_giftcard;
      case NotificationType.newFollower:
        return Icons.person_add_alt_1;
      case NotificationType.roomInvitation:
        return Icons.mic_none;
      case NotificationType.friendRequest:
        return Icons.group_add;
      case NotificationType.hostLevelUp:
        return Icons.rocket_launch;
      case NotificationType.agencyAlert:
        return Icons.apartment;
    }
  }

  Color _iconBgColorForType(NotificationType type) {
    switch (type) {
      case NotificationType.giftReceived:
        return AppColors.brandPink; // Using existing brand pink for gifts
      case NotificationType.newFollower:
        return AppColors.brandGreen;
      case NotificationType.roomInvitation:
        return AppColors.brandPurple;
      case NotificationType.friendRequest:
        return AppColors.brandBlue;
      case NotificationType.hostLevelUp:
        return AppColors.warning;
      case NotificationType.agencyAlert:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          centerTitle: true,
          title: Text(
            'Notifications',
            style: FontUtils.textLargeSemiBold, // use your FontUtils style
          ),
        ),
        body: _notifications.isEmpty
            ? _buildEmptyState()
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                itemCount: _notifications.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = _notifications[index];
                  return Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    background: _buildDismissBackground(),
                    onDismissed: (_) {
                      setState(() {
                        _notifications.removeAt(index);
                      });
                      // You can also show a snackbar if you want
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Notification deleted',
                            style: FontUtils.textSmallRegular,
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: GlassCard(
                      borderRadius: BorderRadius.circular(24),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _iconBgColorForType(
                                item.type,
                              ).withOpacity(0.14),
                            ),
                            child: Icon(
                              _iconForType(item.type),
                              size: 22,
                              color: _iconBgColorForType(item.type),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: FontUtils.textMediumSemiBold,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.message,
                                  style: FontUtils.textSmallRegular.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.time,
                                  style: FontUtils.textTinyRegular.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFFF5F6D), Color(0xFFFFC371)],
        ),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Icon(Icons.delete_outline, size: 26, color: Colors.white),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlassCard(
              padding: const EdgeInsets.all(24),
              borderRadius: BorderRadius.circular(40),
              child: Icon(
                Icons.notifications_none,
                size: 40,
                color: AppColors.textSecondary.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 20),
            Text('No Notifications', style: FontUtils.textLargeSemiBold),
            const SizedBox(height: 6),
            Text(
              'You’re all caught up. New alerts about gifts, followers and rooms will show up here.',
              style: FontUtils.textSmallRegular.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
