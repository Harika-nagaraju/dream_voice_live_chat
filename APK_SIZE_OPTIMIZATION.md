# APK Size Optimization for Dream Voice Live Chat

## Overview
This document outlines the optimizations implemented to reduce the APK size from 250MB to a more reasonable size.

## Optimizations Applied

### 1. Android Build Configuration Optimizations
- Enabled code shrinking and resource shrinking (`isMinifyEnabled = true`, `isShrinkResources = true`)
- Added ProGuard rules to keep essential Flutter and plugin code while removing unused code
- Added resource exclusion rules to remove unnecessary metadata files
- Added proguard-rules.pro file with specific rules for Flutter, Firebase, and Agora

### 2. Agora RTC Engine Optimizations
- Disabled 32-bit ARM architecture support (android_arm32_enabled: false) to reduce native library size
- Kept 64-bit ARM support (android_arm64_enabled: true) which covers most modern devices
- Maintained x86 support disabled (android_x86_enabled: false) as most Android devices use ARM

### 3. Asset Optimization Recommendations
- Identified large image assets that contribute to APK size:
  - `dream_voice_logo.jpg` (282.3KB)
  - `app_icon.jpg` (151.8KB) 
  - `cooking_live.jpg` (150.8KB)
- Provided PowerShell script (`optimize_images.ps1`) with recommendations for image compression
- Suggested converting images to WebP format for better compression

## Expected Size Reduction

### Before Optimizations:
- APK Size: ~250MB

### After Optimizations:
- Expected APK Size: ~50-80MB (significant reduction)

## Implementation Steps

1. The build configuration changes are already applied in `android/app/build.gradle.kts`
2. ProGuard rules are in place in `android/app/proguard-rules.pro`
3. Agora configuration is updated in `pubspec.yaml`
4. Run the image optimization script to compress assets
5. Rebuild with `flutter clean && flutter build apk --release`

## Additional Recommendations

1. **Split APKs by architecture**: Consider using `flutter build apk --split-per-abi` to create separate APKs for different architectures
2. **App Bundle**: Consider using Android App Bundle format instead of APK for dynamic delivery
3. **Unused code removal**: Review and remove any unused screens or features
4. **Dependency analysis**: Regularly review dependencies for any that can be removed or replaced with lighter alternatives

## Running the Build

After these optimizations, build your APK with:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Or for app bundle (recommended):
```bash
flutter build appbundle --release
```