import 'dart:math';
import 'package:flutter/material.dart';

class WheelSpinnerScreen extends StatefulWidget {
  const WheelSpinnerScreen({super.key});

  @override
  State<WheelSpinnerScreen> createState() => _WheelSpinnerScreenState();
}

class _WheelSpinnerScreenState extends State<WheelSpinnerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  double _angle = 0;
  bool _spinning = false;
  final Random _random = Random();

  final List<WheelItem> items = [
    WheelItem("Apple", Icons.apple, Colors.red),
    WheelItem("Banana", Icons.emoji_food_beverage, Colors.yellow),
    WheelItem("Grapes", Icons.grain, Colors.purple),
    WheelItem("Watermelon", Icons.circle, Colors.green),
    WheelItem("Orange", Icons.brightness_1, Colors.orange),
    WheelItem("Pineapple", Icons.spa, Colors.greenAccent),
    WheelItem("Apple", Icons.apple, Colors.red),
    WheelItem("Grapes", Icons.grain, Colors.purple),
    WheelItem("Orange", Icons.brightness_1, Colors.orange),
    WheelItem("Banana", Icons.emoji_food_beverage, Colors.yellow),
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _animation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    )..addListener(() => setState(() {}));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _spinning = false;
      }
    });
  }

  void spin() {
    if (_spinning) return;

    _spinning = true;
    final newAngle = _random.nextDouble() * pi * 8 + pi * 6;

    _animation = Tween<double>(
      begin: _angle,
      end: newAngle,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _angle = newAngle;
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.85;

    return Scaffold(
      backgroundColor: const Color(0xff27c7b8),
      body: SafeArea(
        child: Column(
          children: [
            /// 🔝 TOP BAR
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    "Today Round: 1919",
                    style: TextStyle(color: Colors.white),
                  ),
                  Text(
                    "Happy hour: 43:26",
                    style: TextStyle(
                      color: Colors.yellow,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            /// 🎡 WHEEL
            Flexible(
              child: Center(
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.rotate(
                        angle: _animation.value,
                        child: CustomPaint(
                          size: Size(size, size),
                          painter: WheelPainter(items),
                        ),
                      ),

                      /// CENTER TIMER
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          "0s",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      /// POINTER
                      const Positioned(
                        top: 0,
                        child: Icon(
                          Icons.arrow_drop_down,
                          size: 50,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            /// 🎰 BET BUTTONS
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  BetChip("50"),
                  BetChip("500"),
                  BetChip("5K"),
                  BetChip("50K"),
                ],
              ),
            ),

            /// 🔘 SPIN BUTTON
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: spin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  "SPIN",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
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

/// 🎨 WHEEL PAINTER
class WheelPainter extends CustomPainter {
  final List<WheelItem> items;

  WheelPainter(this.items);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final sweep = 2 * pi / items.length;

    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < items.length; i++) {
      paint.color = items[i].color.withOpacity(0.85);

      final start = i * sweep - pi / 2;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        paint,
      );

      /// ICON POSITION
      final angle = start + sweep / 2;
      final iconOffset = Offset(
        center.dx + radius * 0.6 * cos(angle),
        center.dy + radius * 0.6 * sin(angle),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(items[i].icon.codePoint),
          style: TextStyle(
            fontSize: 36,
            fontFamily: items[i].icon.fontFamily,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();
      textPainter.paint(
        canvas,
        iconOffset - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// 🎯 MODELS
class WheelItem {
  final String name;
  final IconData icon;
  final Color color;

  WheelItem(this.name, this.icon, this.color);
}

/// 💰 BET CHIP
class BetChip extends StatelessWidget {
  final String text;
  const BetChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.orange,
        ),
      ),
    );
  }
}
