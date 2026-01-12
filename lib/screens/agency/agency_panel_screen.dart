// lib/screens/agency/agency_panel_screen.dart
import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/gradient_scaffold.dart';

class AgencyPanelScreen extends StatefulWidget {
  const AgencyPanelScreen({Key? key}) : super(key: key);

  @override
  State<AgencyPanelScreen> createState() => _AgencyPanelScreenState();
}

class _AgencyPanelScreenState extends State<AgencyPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final TextEditingController _searchController = TextEditingController();

  // Dummy host list – this is the “data source” for the UI.
  final List<Map<String, dynamic>> _hosts = List.generate(
    10,
    (index) => {
      'id': index + 1,
      'name': 'Host ${String.fromCharCode(65 + index)}',
      'earnings': 5000 + (index * 1000),
      'performance': 70 + (index * 3),
      'status': index % 3 == 0 ? 'Live' : 'Offline',
    },
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Column(
          children: [
            // ===== HEADER =====
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.glassSurfaceStrong,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.stroke, width: 1),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Agency Panel',
                    style: FontUtils.titleM(color: AppColors.textPrimary),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            // ===== TABS HEADER =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GlassCard(
                borderRadius: BorderRadius.circular(999),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                color: Colors.white.withOpacity(0.9),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicator: const UnderlineTabIndicator(
                    borderSide: BorderSide(
                      width: 3.0,
                      color: AppColors.brandPurple,
                    ),
                    insets: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  labelColor: AppColors.brandPurple,
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle: FontUtils.small(
                    color: AppColors.brandPurple,
                  ).copyWith(fontWeight: FontWeight.w600),
                  unselectedLabelStyle: FontUtils.small(
                    color: AppColors.textSecondary,
                  ).copyWith(fontWeight: FontWeight.w500),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.dashboard_rounded, size: 18),
                      text: 'Dashboard',
                    ),
                    Tab(
                      icon: Icon(Icons.people_alt_rounded, size: 18),
                      text: 'Hosts',
                    ),
                    Tab(
                      icon: Icon(Icons.timeline_rounded, size: 18),
                      text: 'Performance',
                    ),
                    Tab(
                      icon: Icon(Icons.attach_money_rounded, size: 18),
                      text: 'Earnings',
                    ),
                    Tab(
                      icon: Icon(Icons.settings_rounded, size: 18),
                      text: 'Settings',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // ===== TAB CONTENT =====
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildDashboardTab(),
                  _buildHostsTab(),
                  _buildPerformanceTab(),
                  _buildEarningsTab(),
                  _buildSettingsTab(),
                ],
              ),
            ),

            // ===== FAB-LIKE BUTTON FOR HOSTS TAB =====
            if (_tabController.index == 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 16, right: 20, left: 20),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: GestureDetector(
                    onTap: _showAddHostDialog,
                    child: GlassCard(
                      borderRadius: BorderRadius.circular(999),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      color: AppColors.brandPurple,
                      enableInkWell: false,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_add_alt_1_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Add Host',
                            style: FontUtils.small(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // DASHBOARD TAB
  // =========================================================
  Widget _buildDashboardTab() {
    final totalEarnings = _hosts.fold<int>(
      0,
      (sum, h) => sum + (h['earnings'] as int),
    );
    final activeHosts = _hosts.where((h) => h['status'] == 'Live').length;
    final avgPerformance = _hosts.isEmpty
        ? 0
        : (_hosts.fold<int>(0, (sum, h) => sum + (h['performance'] as int)) /
                  _hosts.length)
              .round();

    final activities = [
      {
        'title': 'New host added',
        'subtitle': 'Host K was added to your agency.',
        'icon': Icons.person_add_rounded,
        'color': AppColors.brandBlue,
      },
      {
        'title': 'Payout processed',
        'subtitle': 'You paid out 2 hosts today.',
        'icon': Icons.payment_rounded,
        'color': AppColors.brandGreen,
      },
      {
        'title': 'Goal updated',
        'subtitle': 'Monthly revenue goal was updated.',
        'icon': Icons.flag_rounded,
        'color': AppColors.brandPink,
      },
      {
        'title': 'Performance report',
        'subtitle': 'Weekly host performance generated.',
        'icon': Icons.bar_chart_rounded,
        'color': AppColors.brandPurple,
      },
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildStatCard(
                title: 'Total Earnings',
                value: '$totalEarnings',
                suffix: ' Coins',
                icon: Icons.attach_money_rounded,
                color: AppColors.brandGreen,
              ),
              _buildStatCard(
                title: 'Active Hosts',
                value: '$activeHosts/${_hosts.length}',
                suffix: '',
                icon: Icons.people_alt_rounded,
                color: AppColors.brandBlue,
              ),
              _buildStatCard(
                title: 'This Month',
                value: '${(totalEarnings * 0.3).round()}',
                suffix: ' Coins',
                icon: Icons.calendar_today_rounded,
                color: AppColors.brandPink,
              ),
              _buildStatCard(
                title: 'Avg. Performance',
                value: '$avgPerformance',
                suffix: '%',
                icon: Icons.trending_up_rounded,
                color: AppColors.brandPurple,
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            'Quick Actions',
            style: FontUtils.titleS(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),

          SizedBox(
            height: 110,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildActionChip(
                  label: 'Payout Hosts',
                  icon: Icons.payment_rounded,
                  onTap: _openPayoutDialog,
                ),
                _buildActionChip(
                  label: 'Broadcast Message',
                  icon: Icons.campaign_rounded,
                  onTap: _openBroadcastDialog,
                ),
                _buildActionChip(
                  label: 'View Report',
                  icon: Icons.analytics_rounded,
                  onTap: _openReportDialog,
                ),
                _buildActionChip(
                  label: 'Edit Targets',
                  icon: Icons.flag_rounded,
                  onTap: _openTargetDialog,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Recent Activity',
            style: FontUtils.titleS(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final a = activities[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  borderRadius: BorderRadius.circular(18),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  color: Colors.white.withOpacity(0.94),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (a['color'] as Color).withOpacity(0.12),
                        ),
                        child: Icon(
                          a['icon'] as IconData,
                          size: 18,
                          color: a['color'] as Color,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a['title'] as String,
                              style: FontUtils.small(
                                color: AppColors.textPrimary,
                              ).copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              a['subtitle'] as String,
                              style: FontUtils.caption(
                                color: AppColors.textSecondary,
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
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String suffix,
    required IconData icon,
    required Color color,
  }) {
    return GlassCard(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.all(14),
      color: Colors.white.withOpacity(0.96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const Spacer(),
              Icon(
                Icons.more_horiz_rounded,
                size: 18,
                color: AppColors.textSecondary.withOpacity(0.7),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: FontUtils.caption(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: FontUtils.titleS(color: AppColors.textPrimary),
                ),
                if (suffix.isNotEmpty)
                  TextSpan(
                    text: suffix,
                    style: FontUtils.caption(color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.trending_up_rounded,
                size: 14,
                color: AppColors.brandGreen,
              ),
              const SizedBox(width: 4),
              Text(
                '+12% vs last month',
                style: FontUtils.caption(color: AppColors.brandGreen),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionChip({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: onTap,
        child: GlassCard(
          borderRadius: BorderRadius.circular(18),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: Colors.white.withOpacity(0.95),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.brandPurple),
              const SizedBox(width: 6),
              Text(
                label,
                style: FontUtils.caption(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // HOSTS TAB
  // =========================================================
  Widget _buildHostsTab() {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _hosts.where((host) {
      if (query.isEmpty) return true;
      final name = (host['name'] as String).toLowerCase();
      return name.contains(query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
          child: GlassCard(
            borderRadius: BorderRadius.circular(20),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            color: AppColors.glassSurfaceStrong,
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: FontUtils.small(color: AppColors.textPrimary),
                    cursorColor: AppColors.brandPurple,
                    decoration: InputDecoration(
                      hintText: 'Search hosts by name',
                      hintStyle: FontUtils.caption(
                        color: AppColors.textSecondary,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (query.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No hosts found',
                    style: FontUtils.small(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final host = filtered[index];
                    return _buildHostItem(host);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHostItem(Map<String, dynamic> host) {
    final String status = host['status'] as String;
    final int performance = host['performance'] as int;
    final int earnings = host['earnings'] as int;

    Color perfColor;
    if (performance >= 80) {
      perfColor = AppColors.brandGreen;
    } else if (performance >= 50) {
      perfColor = Colors.orangeAccent;
    } else {
      perfColor = Colors.redAccent;
    }

    return GestureDetector(
      onLongPress: () => _showHostOptions(host),
      child: GlassCard(
        borderRadius: BorderRadius.circular(18),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        color: Colors.white.withOpacity(0.96),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.purplePinkGradient,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Center(
                child: Text(
                  (host['name'] as String).substring(0, 1),
                  style: FontUtils.titleS(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    host['name'] as String,
                    style: FontUtils.small(
                      color: AppColors.textPrimary,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: status == 'Live'
                              ? AppColors.brandGreen
                              : AppColors.textSecondary.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        status,
                        style: FontUtils.caption(
                          color: status == 'Live'
                              ? AppColors.brandGreen
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: performance / 100,
                      minHeight: 4,
                      backgroundColor: AppColors.glassSurface,
                      valueColor: AlwaysStoppedAnimation<Color>(perfColor),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Performance: $performance%',
                    style: FontUtils.caption(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$earnings',
                  style: FontUtils.small(
                    color: AppColors.brandPink,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Coins',
                  style: FontUtils.caption(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showHostOptions(Map<String, dynamic> host) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.glassSurfaceStrong,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.stroke, width: 1),
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  host['name'] as String,
                  style: FontUtils.titleS(color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 12),
              _bottomSheetItem(
                icon: Icons.person_rounded,
                label: 'View profile',
                onTap: () {
                  Navigator.pop(context);
                  _showInfoDialog(
                    title: 'Profile',
                    message:
                        'Profile details screen can be integrated here later.',
                  );
                },
              ),
              _bottomSheetItem(
                icon: Icons.analytics_rounded,
                label: 'View performance',
                onTap: () {
                  Navigator.pop(context);
                  _showInfoDialog(
                    title: 'Performance',
                    message:
                        'Detailed analytics UI can be plugged in here later.',
                  );
                },
              ),
              _bottomSheetItem(
                icon: Icons.attach_money_rounded,
                label: 'Process payout',
                onTap: () {
                  Navigator.pop(context);
                  _openSinglePayoutDialog(host);
                },
              ),
              _bottomSheetItem(
                icon: Icons.edit_rounded,
                label: 'Edit details',
                onTap: () {
                  Navigator.pop(context);
                  _openEditHostDialog(host);
                },
              ),
              const SizedBox(height: 8),
              _bottomSheetItem(
                icon: Icons.delete_forever_rounded,
                label: 'Remove from agency',
                isDestructive: true,
                onTap: () {
                  Navigator.pop(context);
                  _confirmRemoveHost(host);
                },
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: FontUtils.small(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bottomSheetItem({
    required IconData icon,
    required String label,
    bool isDestructive = false,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isDestructive ? Colors.redAccent : AppColors.brandPurple,
      ),
      title: Text(
        label,
        style: FontUtils.small(
          color: isDestructive ? Colors.redAccent : AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
    );
  }

  void _confirmRemoveHost(Map<String, dynamic> host) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'Remove Host',
            style: FontUtils.titleS(color: AppColors.textPrimary),
          ),
          content: Text(
            'Are you sure you want to remove ${host['name']} from your agency?',
            style: FontUtils.body(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _hosts.removeWhere((h) => h['id'] == host['id']);
                });
                Navigator.pop(context);
              },
              child: Text(
                'Remove',
                style: FontUtils.small(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddHostDialog() {
    final nameController = TextEditingController();
    final earningsController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'Add New Host',
            style: FontUtils.titleS(color: AppColors.textPrimary),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  style: FontUtils.small(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Host name',
                    labelStyle: FontUtils.caption(
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: earningsController,
                  keyboardType: TextInputType.number,
                  style: FontUtils.small(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Starting earnings (coins)',
                    labelStyle: FontUtils.caption(
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                final earnings =
                    int.tryParse(earningsController.text.trim()) ?? 0;

                final newHost = {
                  'id': _hosts.isEmpty ? 1 : (_hosts.last['id'] as int) + 1,
                  'name': name,
                  'earnings': earnings,
                  'performance': 0,
                  'status': 'Offline',
                };

                setState(() {
                  _hosts.add(newHost);
                });
                Navigator.pop(context);
              },
              child: Text(
                'Add',
                style: FontUtils.small(color: AppColors.brandPurple),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openSinglePayoutDialog(Map<String, dynamic> host) {
    showDialog(
      context: context,
      builder: (context) {
        final amountController = TextEditingController(
          text: host['earnings'].toString(),
        );
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'Process Payout',
            style: FontUtils.titleS(color: AppColors.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Host: ${host['name']}',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                style: FontUtils.small(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Amount (coins)',
                  labelStyle: FontUtils.caption(color: AppColors.textSecondary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                final amount = int.tryParse(amountController.text.trim()) ?? 0;
                setState(() {
                  host['earnings'] = (host['earnings'] as int) - amount;
                  if (host['earnings'] < 0) host['earnings'] = 0;
                });
                Navigator.pop(context);
              },
              child: Text(
                'Confirm',
                style: FontUtils.small(color: AppColors.brandPurple),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openPayoutDialog() {
    _showInfoDialog(
      title: 'Payout',
      message:
          'You can connect real payout logic here later. For now, use the host long-press menu → "Process payout" to adjust coins.',
    );
  }

  void _openBroadcastDialog() {
    _showInfoDialog(
      title: 'Broadcast Message',
      message:
          'A full “send announcement to hosts” screen can be attached here later.',
    );
  }

  void _openReportDialog() {
    _showInfoDialog(
      title: 'Analytics & Reports',
      message:
          'Attach your report/analytics screen here when backend is ready.',
    );
  }

  void _openTargetDialog() {
    _showInfoDialog(
      title: 'Targets & Goals',
      message:
          'This is a placeholder for target management UI (monthly goals, KPIs, etc.).',
    );
  }

  void _openEditHostDialog(Map<String, dynamic> host) {
    final nameController = TextEditingController(text: host['name'] as String);
    final perfController = TextEditingController(
      text: host['performance'].toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'Edit Host',
            style: FontUtils.titleS(color: AppColors.textPrimary),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  style: FontUtils.small(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Host name',
                    labelStyle: FontUtils.caption(
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: perfController,
                  style: FontUtils.small(color: AppColors.textPrimary),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Performance (%)',
                    labelStyle: FontUtils.caption(
                      color: AppColors.textSecondary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  host['name'] = nameController.text.trim();
                  host['performance'] =
                      int.tryParse(perfController.text.trim()) ??
                      host['performance'];
                });
                Navigator.pop(context);
              },
              child: Text(
                'Save',
                style: FontUtils.small(color: AppColors.brandPurple),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showInfoDialog({required String title, required String message}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            title,
            style: FontUtils.titleS(color: AppColors.textPrimary),
          ),
          content: Text(
            message,
            style: FontUtils.body(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close',
                style: FontUtils.small(color: AppColors.brandPurple),
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================================================
  // PERFORMANCE TAB
  // =========================================================
  Widget _buildPerformanceTab() {
    if (_hosts.isEmpty) {
      return Center(
        child: Text(
          'No performance data yet',
          style: FontUtils.small(color: AppColors.textSecondary),
        ),
      );
    }

    final sorted = [..._hosts]
      ..sort(
        (a, b) => (b['performance'] as int).compareTo(a['performance'] as int),
      );

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: sorted.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final host = sorted[index];
        final int perf = host['performance'] as int;
        final Color barColor = perf >= 80
            ? AppColors.brandGreen
            : perf >= 50
            ? Colors.orangeAccent
            : Colors.redAccent;

        return GlassCard(
          borderRadius: BorderRadius.circular(18),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: Colors.white.withOpacity(0.96),
          child: Row(
            children: [
              Text(
                '#${index + 1}',
                style: FontUtils.small(color: AppColors.textSecondary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      host['name'] as String,
                      style: FontUtils.small(
                        color: AppColors.textPrimary,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 5,
                        value: perf / 100,
                        backgroundColor: AppColors.glassSurface,
                        valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Performance: $perf%',
                      style: FontUtils.caption(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.trending_up_rounded, size: 18, color: barColor),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // EARNINGS TAB
  // =========================================================
  Widget _buildEarningsTab() {
    if (_hosts.isEmpty) {
      return Center(
        child: Text(
          'No earnings data',
          style: FontUtils.small(color: AppColors.textSecondary),
        ),
      );
    }

    final sorted = [..._hosts]
      ..sort((a, b) => (b['earnings'] as int).compareTo(a['earnings'] as int));

    final total = sorted.fold<int>(0, (sum, h) => sum + (h['earnings'] as int));

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            borderRadius: BorderRadius.circular(20),
            padding: const EdgeInsets.all(14),
            color: Colors.white.withOpacity(0.96),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.brandPink.withOpacity(0.12),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 22,
                    color: AppColors.brandPink,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Earnings',
                        style: FontUtils.caption(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$total Coins',
                        style: FontUtils.titleS(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final host = sorted[index];
              final earnings = host['earnings'] as int;
              final percent = total == 0 ? 0.0 : earnings / total.toDouble();

              return GlassCard(
                borderRadius: BorderRadius.circular(18),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                color: Colors.white.withOpacity(0.96),
                child: Row(
                  children: [
                    Text(
                      '#${index + 1}',
                      style: FontUtils.small(color: AppColors.textSecondary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            host['name'] as String,
                            style: FontUtils.small(
                              color: AppColors.textPrimary,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              minHeight: 4,
                              value: percent,
                              backgroundColor: AppColors.glassSurface,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.brandPink,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$earnings Coins · ${(percent * 100).toStringAsFixed(1)}%',
                            style: FontUtils.caption(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SETTINGS TAB
  // =========================================================
  Widget _buildSettingsTab() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        GlassCard(
          borderRadius: BorderRadius.circular(18),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: Colors.white.withOpacity(0.96),
          child: SwitchListTile(
            value: true,
            onChanged: (v) {},
            title: Text(
              'Show agency on profile',
              style: FontUtils.small(color: AppColors.textPrimary),
            ),
            subtitle: Text(
              'Let others see your agency name and stats.',
              style: FontUtils.caption(color: AppColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          borderRadius: BorderRadius.circular(18),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: Colors.white.withOpacity(0.96),
          child: SwitchListTile(
            value: true,
            onChanged: (v) {},
            title: Text(
              'Allow host applications',
              style: FontUtils.small(color: AppColors.textPrimary),
            ),
            subtitle: Text(
              'Hosts can apply to join your agency.',
              style: FontUtils.caption(color: AppColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          borderRadius: BorderRadius.circular(18),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: Colors.white.withOpacity(0.96),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.info_outline_rounded,
              color: AppColors.brandPurple,
            ),
            title: Text(
              'Agency info & rules',
              style: FontUtils.small(color: AppColors.textPrimary),
            ),
            subtitle: Text(
              'Describe your agency requirements and benefits.',
              style: FontUtils.caption(color: AppColors.textSecondary),
            ),
            onTap: () {
              _showInfoDialog(
                title: 'Agency Info',
                message:
                    'You can attach a detailed info editor screen here later.',
              );
            },
          ),
        ),
      ],
    );
  }
}
