import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';
import '../explore/category_detail_screen.dart';

class CategoryItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final int color;

  CategoryItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final TextEditingController _searchController = TextEditingController();
  final List<CategoryItem> _categories = [
    CategoryItem(
      title: 'Audio Rooms',
      subtitle: '2.3K Live',
      icon: Icons.mic_none_rounded,
      color: 0xffb76bff,
    ),
    CategoryItem(
      title: 'Video Rooms',
      subtitle: '1.8K Live',
      icon: Icons.videocam_rounded,
      color: 0xff3b82ff,
    ),
    CategoryItem(
      title: 'Regional Rooms',
      subtitle: '950 Live',
      icon: Icons.public_rounded,
      color: 0xffff5b9f,
    ),
    CategoryItem(
      title: 'Popular Hosts',
      subtitle: '1.2K Live',
      icon: Icons.star_rate_rounded,
      color: 0xffffa726,
    ),
    CategoryItem(
      title: 'New Rooms',
      subtitle: '180 Fresh',
      icon: Icons.auto_awesome_rounded,
      color: 0xff22c5ff,
    ),
  ];

  late List<CategoryItem> _filteredCategories;

  @override
  void initState() {
    super.initState();
    _filteredCategories = List.from(_categories);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCategories = List.from(_categories);
      } else {
        _filteredCategories = _categories.where((category) {
          return category.title.toLowerCase().contains(query) ||
              category.subtitle.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Explore', style: FontUtils.titleM()),
            const SizedBox(height: 16),

            // Search box
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              borderRadius: BorderRadius.circular(26),
              child: TextField(
                controller: _searchController,
                style: FontUtils.small(),
                decoration: InputDecoration(
                  hintText: 'Search rooms, hosts, topics...',
                  hintStyle: FontUtils.small(color: AppColors.textSecondary),
                  border: InputBorder.none,
                  icon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged();
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onChanged: (_) => _onSearchChanged(),
              ),
            ),
            const SizedBox(height: 24),

            if (_filteredCategories.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 48.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 16),
                      Text('No results found', style: FontUtils.titleS()),
                      const SizedBox(height: 8),
                      Text(
                        'Try a different search term',
                        style: FontUtils.small(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Text('Browse by Category', style: FontUtils.titleS()),
              const SizedBox(height: 16),
              ..._filteredCategories
                  .map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ExploreCategoryRow(
                        icon: category.icon,
                        color: category.color,
                        title: category.title,
                        subtitle: category.subtitle,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CategoryDetailScreen(
                              title: category.title,
                              color: category.color,
                              icon: category.icon,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ],

            const SizedBox(height: 24),
            Text('Featured Events', style: FontUtils.titleS()),
            const SizedBox(height: 16),
            GlassCard(
              height: 140,
              borderRadius: BorderRadius.circular(26),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Special Events\nLive challenges & streaming',
                    style: FontUtils.body(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExploreCategoryRow extends StatelessWidget {
  final IconData icon;
  final int color;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const ExploreCategoryRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color mainColor = Color(color);

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        height: 72,
        borderRadius: BorderRadius.circular(22),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [mainColor, mainColor.withOpacity(0.7)],
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: FontUtils.body(),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: FontUtils.caption(color: AppColors.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
