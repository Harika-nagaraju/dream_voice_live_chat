import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen>
    with TickerProviderStateMixin {
  late TabController _timeFrameController;

  // Generate different ranking lists for different time frames
  late final Map<String, List<Map<String, dynamic>>> _rankingLists = {
    'daily': _generateRankingList(14900, 100),
    'weekly': _generateRankingList(18500, 150),
    'monthly': _generateRankingList(25000, 200),
  };

  List<Map<String, dynamic>> _generateRankingList(
    int basePoints,
    int decrement,
  ) {
    return List.generate(
      20,
      (i) => {
        'rank': i + 1,
        'name': [
          'DJ Sarah',
          'ProGamer',
          'Chef Maria',
          'Alex Talks',
          'UserX',
          'UserY',
        ][i % 6],
        'avatar': ['👩', '🎮', '👩‍🍳', '🧑‍💼', '👤', '👤'][i % 6],
        'points': basePoints - (i * decrement),
        'isLive': i % 4 == 0,
      },
    )..sort((a, b) => b['points'].compareTo(a['points']));
  }

  // Top rankers for each time frame
  late final Map<String, List<Map<String, dynamic>>> _topRankersByFrame = {
    'daily': [
      {
        'rank': 1,
        'name': 'DJ Sarah',
        'avatar': '👩',
        'points': 14900,
        'isLive': true,
      },
      {
        'rank': 2,
        'name': 'ProGamer',
        'avatar': '🎮',
        'points': 13800,
        'isLive': false,
      },
      {
        'rank': 3,
        'name': 'Chef Maria',
        'avatar': '👩‍🍳',
        'points': 12700,
        'isLive': true,
      },
    ],
    'weekly': [
      {
        'rank': 1,
        'name': 'Alex Talks',
        'avatar': '🧑‍💼',
        'points': 18500,
        'isLive': true,
      },
      {
        'rank': 2,
        'name': 'UserX',
        'avatar': '👤',
        'points': 17200,
        'isLive': false,
      },
      {
        'rank': 3,
        'name': 'DJ Sarah',
        'avatar': '👩',
        'points': 15900,
        'isLive': true,
      },
    ],
    'monthly': [
      {
        'rank': 1,
        'name': 'ProGamer',
        'avatar': '🎮',
        'points': 25000,
        'isLive': true,
      },
      {
        'rank': 2,
        'name': 'Chef Maria',
        'avatar': '👩‍🍳',
        'points': 23500,
        'isLive': false,
      },
      {
        'rank': 3,
        'name': 'Alex Talks',
        'avatar': '🧑‍💼',
        'points': 22000,
        'isLive': true,
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _timeFrameController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _timeFrameController.dispose();
    super.dispose();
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
          'Rankings',
          style: FontUtils.semiBold(
            size: 20,
          ).copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TabBar(
              controller: _timeFrameController,
              labelColor: AppColors.brandPurple,
              unselectedLabelColor: AppColors.textSecondary.withOpacity(0.7),
              indicator: UnderlineTabIndicator(
                borderSide: BorderSide(width: 3, color: AppColors.brandPurple),
              ),
              labelStyle: FontUtils.medium(size: 14),
              unselectedLabelStyle: FontUtils.regular(size: 14),
              tabs: const [
                Tab(text: 'Daily'),
                Tab(text: 'Weekly'),
                Tab(text: 'Monthly'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Top 3 rankers based on current tab
          Builder(
            builder: (context) {
              String currentFrame = _getCurrentTimeFrame();
              List<Map<String, dynamic>> topRankers =
                  _topRankersByFrame[currentFrame]!;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildTopRanker(topRankers[1], 2),
                  _buildTopRanker(topRankers[0], 1),
                  _buildTopRanker(topRankers[2], 3),
                ],
              );
            },
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rankings',
                    style: FontUtils.semiBold(
                      size: 16,
                    ).copyWith(color: AppColors.textPrimary),
                  ),
                  Text(
                    'Points',
                    style: FontUtils.medium(
                      size: 14,
                    ).copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: Builder(
              builder: (context) {
                String currentFrame = _getCurrentTimeFrame();
                List<Map<String, dynamic>> rankingList =
                    _rankingLists[currentFrame]!;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: rankingList.length,
                  itemBuilder: (context, i) {
                    final item = rankingList[i];
                    final rank = i + 1;
                    final color = _rankColor(rank);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: color.withOpacity(0.15),
                                  child: Text(
                                    item['avatar'],
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                ),
                                if (item['isLive'])
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: AppColors.brandPurple,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['name'],
                                    style: FontUtils.semiBold(
                                      size: 15,
                                    ).copyWith(color: AppColors.textPrimary),
                                  ),
                                  Text(
                                    '${item['points']} points',
                                    style: FontUtils.caption().copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Add medal emojis for top 3
                            if (rank == 1) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brandPurple.withOpacity(
                                    0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '🥇',
                                  style: FontUtils.semiBold(
                                    size: 14,
                                  ).copyWith(color: AppColors.brandPurple),
                                ),
                              ),
                            ] else if (rank == 2) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.textSecondary.withOpacity(
                                    0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '🥈',
                                  style: FontUtils.semiBold(
                                    size: 14,
                                  ).copyWith(color: AppColors.textSecondary),
                                ),
                              ),
                            ] else if (rank == 3) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.stroke.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '🥉',
                                  style: FontUtils.semiBold(
                                    size: 14,
                                  ).copyWith(color: AppColors.stroke),
                                ),
                              ),
                            ] else ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '#$rank',
                                  style: FontUtils.semiBold(
                                    size: 14,
                                  ).copyWith(color: color),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getCurrentTimeFrame() {
    int index = _timeFrameController.index;
    switch (index) {
      case 0:
        return 'daily';
      case 1:
        return 'weekly';
      case 2:
        return 'monthly';
      default:
        return 'daily';
    }
  }

  Widget _buildTopRanker(Map<String, dynamic> user, int pos) {
    final color = _rankColor(pos);
    final isFirst = pos == 1;
    String medal = pos == 1
        ? '🥇'
        : pos == 2
        ? '🥈'
        : '🥉';

    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: isFirst ? 36 : 30,
              backgroundColor: color.withOpacity(0.15),
              child: Text(
                user['avatar'],
                style: TextStyle(fontSize: isFirst ? 32 : 26),
              ),
            ),
            // Medal on top of avatar
            Positioned(
              top: -5,
              right: -5,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.glassSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.stroke),
                ),
                child: Center(
                  child: Text(medal, style: const TextStyle(fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          user['name'],
          style: FontUtils.medium(
            size: 14,
          ).copyWith(color: AppColors.textPrimary),
        ),
        Text(
          '${user['points']}',
          style: FontUtils.bold(size: isFirst ? 18 : 16).copyWith(color: color),
        ),
        if (user['isLive'])
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.brandPurple.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'LIVE',
              style: FontUtils.bold(
                size: 10,
              ).copyWith(color: AppColors.brandPurple),
            ),
          ),
      ],
    );
  }

  Color _rankColor(int r) {
    if (r == 1) return AppColors.brandPurple;
    if (r == 2) return AppColors.textSecondary;
    if (r == 3) return AppColors.stroke;
    return AppColors.brandPurple;
  }
}
