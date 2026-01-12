import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class GiftStoreScreen extends StatefulWidget {
  const GiftStoreScreen({super.key});

  @override
  _GiftStoreScreenState createState() => _GiftStoreScreenState();
}

class _GiftStoreScreenState extends State<GiftStoreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedGiftIndex = -1;
  int _balance = 10000; // User's coin balance

  final List<String> _categories = ['Popular', 'Luxury', 'Elite', 'Exclusive'];

  // Sample gift data
  final List<Map<String, dynamic>> _gifts = [
    {
      'name': 'Rose',
      'price': 10,
      'icon': '🌹',
      'animation': 'rose_animation.json',
    },
    {
      'name': 'Cake',
      'price': 50,
      'icon': '🎂',
      'animation': 'cake_animation.json',
    },
    {
      'name': 'Ring',
      'price': 100,
      'icon': '💍',
      'animation': 'ring_animation.json',
    },
    {
      'name': 'Car',
      'price': 500,
      'icon': '🚗',
      'animation': 'car_animation.json',
    },
    {
      'name': 'Diamond',
      'price': 1000,
      'icon': '💎',
      'animation': 'diamond_animation.json',
    },
    {
      'name': 'Rocket',
      'price': 5000,
      'icon': '🚀',
      'animation': 'rocket_animation.json',
    },
    {
      'name': 'Crown',
      'price': 10000,
      'icon': '👑',
      'animation': 'crown_animation.json',
    },
    {
      'name': 'Dragon',
      'price': 50000,
      'icon': '🐉',
      'animation': 'dragon_animation.json',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gift Store'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: Theme.of(context).primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Theme.of(context).primaryColor,
          tabs: _categories.map((category) => Tab(text: category)).toList(),
          onTap: (index) {
            // Tab selection is handled by TabController
          },
        ),
      ),
      body: Column(
        children: [
          // Gift Grid
          Expanded(
            child: AnimationLimiter(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.8,
                ),
                itemCount: _gifts.length,
                itemBuilder: (context, index) =>
                    AnimationConfiguration.staggeredGrid(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      columnCount: 4,
                      child: ScaleAnimation(
                        child: FadeInAnimation(child: _buildGiftItem(index)),
                      ),
                    ),
              ),
            ),
          ),

          // Bottom Bar with Balance and Send Button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                // User Balance
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.monetization_on,
                        color: Colors.amber,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$_balance',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Add Coins Button
                TextButton.icon(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  label: const Text('Add Coins'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: Colors.blue.shade200),
                    ),
                  ),
                  onPressed: () {
                    // Navigate to add coins screen
                  },
                ),

                const SizedBox(width: 8),

                // Send Gift Button
                ElevatedButton.icon(
                  icon: const Icon(Icons.card_giftcard, size: 20),
                  label: const Text('Send Gift'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 2,
                  ),
                  onPressed: _selectedGiftIndex == -1
                      ? null
                      : () {
                          // Handle send gift
                          _sendGift();
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftItem(int index) {
    final gift = _gifts[index];
    final isSelected = _selectedGiftIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGiftIndex = isSelected ? -1 : index;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[50] : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: Theme.of(context).primaryColor.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gift Icon/Animation
            Container(
              width: 50,
              height: 50,
              margin: const EdgeInsets.only(bottom: 8),
              child: Center(
                child: Text(gift['icon'], style: const TextStyle(fontSize: 30)),
              ),
            ),

            // Gift Name
            Text(
              gift['name'],
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // Gift Price
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.monetization_on,
                    size: 12,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '${gift['price']}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),

            // Preview Button
            if (gift['animation'] != null)
              TextButton(
                onPressed: () {
                  _previewGiftAnimation(gift);
                },
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 20),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Preview',
                  style: TextStyle(fontSize: 10, color: Colors.blue),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _previewGiftAnimation(Map<String, dynamic> gift) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${gift['name']} Preview'),
        content: SizedBox(
          width: double.maxFinite,
          height: 200,
          child: Center(
            child: Text(gift['icon'], style: const TextStyle(fontSize: 100)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _sendGift() {
    if (_selectedGiftIndex == -1) return;

    final gift = _gifts[_selectedGiftIndex];
    final giftPrice = gift['price'] as int;

    if (_balance >= giftPrice) {
      // Deduct balance
      setState(() {
        _balance -= giftPrice;
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sent ${gift['name']} gift!'),
          backgroundColor: Colors.green,
        ),
      );

      // In a real app, you would also send this gift to the server
      // and trigger the animation in the live room
    } else {
      // Not enough balance
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Not Enough Coins'),
          content: const Text(
            'You do not have enough coins to send this gift. Would you like to purchase more coins?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Navigate to add coins screen
              },
              child: const Text('Buy Coins'),
            ),
          ],
        ),
      );
    }
  }
}
