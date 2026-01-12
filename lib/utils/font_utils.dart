import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class FontUtils {
  // ─────────────────────────────────────────────────────────
  // Base Styles
  // ─────────────────────────────────────────────────────────

  static TextStyle regular({
    double size = 14,
    Color? color,
    double? height,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return GoogleFonts.roboto(
      fontSize: size,
      color: color ?? AppColors.textSecondary,
      fontWeight: fontWeight,
      height: height,
    );
  }

  static TextStyle medium({
    double size = 14,
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return GoogleFonts.roboto(
      fontSize: size,
      color: color ?? AppColors.textPrimary,
      fontWeight: fontWeight,
    );
  }

  static TextStyle semiBold({
    double size = 14,
    Color? color,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.roboto(
      fontSize: size,
      color: color ?? AppColors.textPrimary,
      fontWeight: fontWeight,
    );
  }

  static TextStyle bold({
    double size = 14,
    Color? color,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return GoogleFonts.roboto(
      fontSize: size,
      color: color ?? AppColors.textPrimary,
      fontWeight: fontWeight,
    );
  }

  static TextStyle light({
    double size = 14,
    Color? color,
    FontWeight fontWeight = FontWeight.w300,
  }) {
    return GoogleFonts.roboto(
      fontSize: size,
      color: color ?? AppColors.textSecondary,
      fontWeight: fontWeight,
    );
  }

  static TextStyle italic({
    double size = 14,
    Color? color,
    double? height,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return GoogleFonts.roboto(
      fontSize: size,
      color: color ?? AppColors.textSecondary,
      fontWeight: fontWeight,
      fontStyle: FontStyle.italic,
      height: height,
    );
  }

  // ─────────────────────────────────────────────────────────
  // Material-compatible aliases (NEW)
  // ─────────────────────────────────────────────────────────

  /// Equivalent to Material headline6
  static TextStyle get headline6 =>
      semiBold(size: 20, color: AppColors.textPrimary);

  /// Equivalent to Material bodyMedium
  static TextStyle get bodyMedium =>
      regular(size: 14, color: AppColors.textSecondary);

  // ─────────────────────────────────────────────────────────
  // Titles
  // ─────────────────────────────────────────────────────────

  static TextStyle titleXL({Color? color}) {
    return semiBold(size: 32, color: color ?? AppColors.textPrimary);
  }

  static TextStyle titleL({Color? color}) {
    return semiBold(size: 28, color: color ?? AppColors.textPrimary);
  }

  static TextStyle titleM({Color? color}) {
    return semiBold(size: 24, color: color ?? AppColors.textPrimary);
  }

  static TextStyle titleS({Color? color}) {
    return semiBold(size: 20, color: color ?? AppColors.textPrimary);
  }

  // ─────────────────────────────────────────────────────────
  // Subtitle
  // ─────────────────────────────────────────────────────────

  static TextStyle subtitle({Color? color}) {
    return medium(size: 18, color: color ?? AppColors.textSecondary);
  }

  // ─────────────────────────────────────────────────────────
  // Body / Caption
  // ─────────────────────────────────────────────────────────

  static TextStyle body({
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return regular(
      size: 16,
      color: color ?? AppColors.textSecondary,
      fontWeight: fontWeight,
      height: 1.5,
    );
  }

  static TextStyle bodyBold({Color? color}) {
    return semiBold(size: 16, color: color ?? AppColors.textPrimary);
  }

  static TextStyle small({
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return regular(
      size: 14,
      color: color ?? AppColors.textSecondary,
      fontWeight: fontWeight,
      height: 1.5,
    );
  }

  static TextStyle caption({
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return regular(
      size: 12,
      color: color ?? AppColors.textTertiary,
      fontWeight: fontWeight,
      height: 1.4,
    );
  }

  // ─────────────────────────────────────────────────────────
  // Buttons
  // ─────────────────────────────────────────────────────────

  static TextStyle button({Color? color}) {
    return semiBold(size: 18, color: color ?? AppColors.white);
  }

  static TextStyle buttonLink({Color? color}) {
    return semiBold(size: 16, color: color ?? AppColors.brandBlue);
  }

  // ─────────────────────────────────────────────────────────
  // Chips
  // ─────────────────────────────────────────────────────────

  static TextStyle chip({Color? color}) {
    return medium(size: 13, color: color ?? AppColors.textSecondary);
  }

  // ─────────────────────────────────────────────────────────
  // Inputs
  // ─────────────────────────────────────────────────────────

  static TextStyle input({Color? color}) {
    return regular(size: 16, color: color ?? AppColors.textPrimary);
  }

  static TextStyle inputPlaceholder({Color? color}) {
    return regular(size: 16, color: color ?? AppColors.placeholder);
  }

  // ─────────────────────────────────────────────────────────
  // Status
  // ─────────────────────────────────────────────────────────

  static TextStyle success({Color? color}) {
    return medium(size: 14, color: color ?? AppColors.success);
  }

  static TextStyle error({Color? color}) {
    return medium(size: 14, color: color ?? AppColors.error);
  }

  static TextStyle warning({Color? color}) {
    return medium(size: 14, color: color ?? AppColors.warning);
  }

  // ─────────────────────────────────────────────────────────
  // Additional Text Styles
  // ─────────────────────────────────────────────────────────

  static TextStyle get textSmallRegular =>
      regular(size: 14, color: AppColors.textSecondary);

  static TextStyle get textMediumSemiBold =>
      semiBold(size: 16, color: AppColors.textPrimary);

  static TextStyle get textTinyRegular =>
      regular(size: 12, color: AppColors.textTertiary);

  static TextStyle get textLargeSemiBold =>
      semiBold(size: 20, color: AppColors.textPrimary);
}
