import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class BackgroundGradient extends StatelessWidget {
  final Widget child;
  final bool showGradient;

  const BackgroundGradient({
    Key? key,
    required this.child,
    this.showGradient = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: showGradient
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.bgGradientStart,
                  AppColors.bgGradientMid1,
                  AppColors.bgGradientMid2,
                  AppColors.bgGradientEnd,
                ],
                stops: const [0.1, 0.4, 0.7, 1.0],
              )
            : null,
        color: showGradient ? null : AppColors.background,
      ),
      child: child,
    );
  }
}
