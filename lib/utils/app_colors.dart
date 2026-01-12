import 'package:flutter/material.dart';

class AppColors {
  // ======= Core Backgrounds (Dream Chat – Pearl White Glass) =======

  // Main app gradient stops (use in BoxDecoration gradients)
  static const Color bgGradientStart = Color(0xFFF8F6FF); // #F8F6FF
  static const Color bgGradientMid1 = Color(0xFFF4E9FF); // #F4E9FF
  static const Color bgGradientMid2 = Color(0xFFFDECF8); // #FDECF8
  static const Color bgGradientEnd = Color(0xFFE9F5FF); // #E9F5FF

  // Fallback solid backgrounds
  static const Color background = Color(
    0xFF121212,
  ); // Dark background for video/audio rooms
  static const Color bg = Color(
    0xFFF8F6FF,
  ); // Primary background behind screens
  static const Color surface = Color(0xFFFFFFFF); // Base white surface
  static const Color surface2 = Color(0xFFF4E9FF);
  static const Color primary = Color(0xFF6200EE); // Slightly tinted elevated bg

  // Glass stroke (hairline borders on glass)
  // rgba(255,255,255,0.45) -> 0x73FFFFFF
  static const Color stroke = Color(0x73FFFFFF);

  // ======= Glass Surfaces / Overlays =======
  // rgba(255,255,255,0.28)
  static const Color glassSurface = Color(0x47FFFFFF);
  // rgba(255,255,255,0.34)
  static const Color glassSurfaceStrong = Color(0x57FFFFFF);
  // rgba(255,255,255,0.22)
  static const Color glassSurfacePressed = Color(0x38FFFFFF);

  // For dividers inside glass
  // rgba(255,255,255,0.18)
  static const Color glassDivider = Color(0x2EFFFFFF);

  // Glass white surface (for semi-transparent white backgrounds)
  static const Color glassWhite = Color(0xFFFFFFFF);

  // ======= Brand / Accents (Dream Chat) =======
  // Primary CTA – now theming uses gradients built from these
  static const Color brandBlue = Color(0xFFA855F7);
  static const Color brandBlueLight = Color(0xFFFF6BB5); // Gradients / hover

  // Supporting accents (for gradients, chips, categories)
  static const Color brandPurple = Color(0xFFA855F7); // Violet glow
  static const Color brandPink = Color(0xFFFF6BB5); // Pink accent
  static const Color brandOrange = Color(0xFFFF9800);
  static const Color brandOrange2 = Color(0xFFFFB873); // Softer orange
  static const Color brandOrange6339 = Color(0xFFFF6339); // Strong orange/red
  static const Color brandRed = Color(0xFFEF4444);

  // ======= Purple + Pink Gradients (use instead of flat purple bg) =======

  // Main purple→pink gradient for primary buttons, chips, etc.
  static const Gradient purplePinkGradient = LinearGradient(
    colors: [brandPurple, brandPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Vertical version (nice for tall cards / backgrounds)
  static const Gradient purplePinkVerticalGradient = LinearGradient(
    colors: [brandPurple, brandPink],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Softer diagonal gradient (can use for subtle fills if needed)
  static const Gradient purplePinkSoftGradient = LinearGradient(
    colors: [brandPurple, brandPink],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Optional soft aqua/cyan accents (gradients / gifts / wallet)
  static const Color teal = Color(0xFF5EE6D0); // Aqua
  static const Color cyan = Color(0xFF4AB6FF); // Cyan

  // Legacy "brandGreen" now used as Success green (iOS style)
  // #34C759
  static const Color brandGreen = Color(0xFF34C759);
  static const Color brandGreenPressed = Color(0xFF2AA74C);
  static const Color brandGreenMuted = Color(0xE6F7FBEA); // Soft success bg

  // ======= Text =======
  static const Color textPrimary = Color(0xFF1E1E1E); // Titles / strong text
  static const Color textSecondary = Color(0xFF4A4A4A); // Body / normal text
  static const Color textTertiary = Color(0xFF6C6C6C); // Dim captions
  static const Color textDisabled = Color(0xFF9A9A9A); // Disabled text / hints

  // ======= Status =======
  static const Color success = brandGreen; // Success / available
  static const Color warning = Color(0xFFFFB020); // Warm amber
  static const Color error = brandRed; // Errors
  static const Color info = brandBlue; // Informational / links

  // Soft backgrounds for status pills (≈15% opacity on light)
  // 0x26 = ~15% alpha
  static const Color successBg = Color(0x2634C759); // 15% of success green
  static const Color warningBg = Color(0x26FFB020); // 15% of warning
  static const Color errorBg = Color(0x26EF4444); // 15% of red
  static const Color infoBg = Color(0x26007AFF); // 15% of primary blue

  // ======= Inputs / Overlays =======
  // Glassy input fill instead of flat white
  // rgba(255,255,255,0.28)
  static const Color inputFill = Color(0x47FFFFFF);
  static const Color placeholder = Color(0xFF9A9A9A); // Hint text in fields

  static const Color overlayStrong = Color(0xB3000000); // ~70% black (dialogs)
  static const Color overlaySoft = Color(0x33000000); // ~20% black

  // ======= Utility Greys =======
  static const Color gray = Color(0xFF6C6C6C); // General grey on light
  static const Color gray1 = Color(0xFF9A9A9A); // Lighter grey
  static const Color gray2 = Color(0xFFD1D5DB); // Divider grey

  // ======= Legacy aliases (kept for compatibility) =======
  static const Color black = Color(0xFF000000); // Pure black
  static const Color white = Color(0xFFFFFFFF); // Pure white

  // Map old names to new scheme
  static const Color eerieBlack = bg; // Old alias → app bg (gradient base)
  static const Color raisinBlack = surface; // Old alias → card bg (white)
  static const Color richBlack = black; // Alias to pure black

  // New colors for UI components
  static const Color shadowPrimary = Color(
    0x1A000000,
  ); // 10% black for subtle shadows
  static const Color disabled = Color(
    0xFFE0E0E0,
  ); // Light grey for disabled states

  // Map old accent names to new scheme where sensible
  static const Color jungleGreen = brandGreen; // Old name → success green
  static const Color steelBlue = brandBlue; // Old name → primary blue
  static const Color carrotOrange = warning; // Old name → warning
  static const Color fireBrick = error; // Old name → error
  static const Color mustard = warning; // Old name → warning

  static const Color goldenBrown = Color(0xFF8A6112); // Legacy preserved
  static const Color burntOrange = Color(0xFFD25120); // Optional accent

  static const Color darkGunmetal = surface2; // Old alias → elevated bg
  static const Color black1 = Color(0xFF191919); // Legacy dark
  static const Color brownish = Color(0xFF312929); // Legacy neutral
  static const Color brownish2 = Color(0xFF433B3B); // Legacy neutral

  static const Color green = success; // Legacy → success
  static const Color crimson = error; // Legacy → error
}
