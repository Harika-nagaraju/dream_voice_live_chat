import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  int _streak = 1;
  int _coins = 0;
  final List<bool> _claimed = List.filled(7, false);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      _streak = p.getInt('streak') ?? 1;
      _coins = p.getInt('coins') ?? 0;
      for (int i = 0; i < 7; i++) {
        _claimed[i] = p.getBool('day_$i') ?? false;
      }
    });
  }

  Future<void> _claimReward(int dayIndex, int rewardAmount) async {
    if (dayIndex < 0 || dayIndex >= _claimed.length) return;
    if (_claimed[dayIndex]) return; // Already claimed

    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _claimed[dayIndex] = true;
      _coins += rewardAmount;
    });

    // Save to preferences
    await prefs.setBool('day_$dayIndex', true);
    await prefs.setInt('coins', _coins);

    // Show success feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Claimed ${rewardAmount} coins!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _claimWeeklyReward(
    int taskIndex,
    int rewardAmount,
    String taskName,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _coins += rewardAmount;
    });

    // Save to preferences
    await prefs.setInt('coins', _coins);

    // Show success feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Completed: $taskName - +${rewardAmount} coins!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Rewards',
          style: FontUtils.semiBold(
            size: 20,
          ).copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: AppColors.brandPurple,
            unselectedLabelColor: AppColors.textSecondary,
            indicator: UnderlineTabIndicator(
              borderSide: BorderSide(width: 3, color: AppColors.brandPurple),
            ),
            tabs: const [
              Tab(text: 'Daily'),
              Tab(text: 'Weekly'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_dailyTab(), _weeklyTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dailyTab() {
    final rewards = [100, 150, 200, 250, 300, 400, 500];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                '🔥 Current Streak',
                style: FontUtils.medium(
                  size: 14,
                ).copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                '$_streak days',
                style: FontUtils.bold(
                  size: 30,
                ).copyWith(color: AppColors.brandPurple),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 7,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.8,
          ),
          itemBuilder: (c, i) {
            return GlassCard(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${rewards[i]}',
                    style: FontUtils.semiBold(
                      size: 14,
                    ).copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => _claimReward(i, rewards[i]),
                    child: Icon(
                      _claimed[i] ? Icons.check_circle : Icons.monetization_on,
                      color: _claimed[i]
                          ? AppColors.success
                          : AppColors.brandPurple,
                      size: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (!_claimed[i])
                    TextButton(
                      onPressed: () => _claimReward(i, rewards[i]),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size(0, 20),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Claim',
                        style: FontUtils.small().copyWith(
                          color: AppColors.brandPurple,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Coins',
                style: FontUtils.medium(
                  size: 14,
                ).copyWith(color: AppColors.textPrimary),
              ),
              Text(
                '$_coins',
                style: FontUtils.bold(
                  size: 20,
                ).copyWith(color: AppColors.brandPurple),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _weeklyTab() {
    final tasks = [
      {'name': 'Complete profile', 'reward': 500, 'completed': false},
      {'name': 'Invite friends', 'reward': 1000, 'completed': true},
      {'name': 'Join rooms', 'reward': 300, 'completed': false},
      {'name': 'Send gifts', 'reward': 800, 'completed': false},
      {'name': 'Go live', 'reward': 1200, 'completed': false},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (c, i) {
        final task = tasks[i];
        final isCompleted = task['completed'] as bool;
        final reward = task['reward'] as int;
        final name = task['name'] as String;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: FontUtils.medium(
                          size: 14,
                        ).copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '+${reward} coins',
                        style: FontUtils.small().copyWith(
                          color: AppColors.brandPurple,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isCompleted)
                  TextButton(
                    onPressed: () => _claimWeeklyReward(i, reward, name),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.brandPurple,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Claim',
                      style: FontUtils.small().copyWith(color: Colors.white),
                    ),
                  ),
                if (isCompleted)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Claimed',
                      style: FontUtils.small().copyWith(
                        color: AppColors.success,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
