import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class AppTextButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? textColor;
  final double? fontSize;
  final FontWeight? fontWeight;
  final EdgeInsetsGeometry? padding;
  final bool isOutlined;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final bool isPrimary;
  final bool isLoading;

  const AppTextButton({
    super.key,
    required this.text,
    this.onPressed,
    this.textColor,
    this.fontSize,
    this.fontWeight,
    this.padding,
    this.isOutlined = false,
    this.width,
    this.height,
    this.backgroundColor,
    this.borderRadius,
    this.isPrimary = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius effectiveRadius =
        borderRadius ?? BorderRadius.circular(16);

    // Use purple + pink gradient when:
    // - not outlined
    // - primary button
    // - no custom background color is passed
    final bool useGradientBackground =
        !isOutlined && isPrimary && backgroundColor == null;

    // Decide final text color
    final Color effectiveTextColor = isOutlined
        ? (textColor ?? AppColors.brandBlue)
        : (isPrimary
              ? (textColor ?? Colors.white)
              : (textColor ?? AppColors.brandBlue));

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: effectiveRadius,
          gradient: useGradientBackground ? AppColors.purplePinkGradient : null,
          color: useGradientBackground
              ? null
              : (isOutlined
                    ? Colors.transparent
                    : (backgroundColor ??
                          (isPrimary ? AppColors.brandBlue : Colors.white))),
        ),
        child: TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            padding:
                padding ??
                const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: effectiveRadius,
              side: isOutlined
                  ? BorderSide(
                      color: textColor ?? AppColors.brandBlue,
                      width: 1.5,
                    )
                  : BorderSide.none,
            ),
            // Important: keep TextButton background transparent
            // so our gradient from the DecoratedBox is visible
            backgroundColor: Colors.transparent,
            elevation: 0,
            shadowColor: Colors.transparent,
          ),
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  text,
                  style: TextStyle(
                    fontSize: fontSize ?? 16,
                    fontWeight: fontWeight ?? FontWeight.w600,
                    color: effectiveTextColor,
                    fontFamily: 'Poppins', // keep as-is for now
                  ),
                ),
        ),
      ),
    );
  }
}
