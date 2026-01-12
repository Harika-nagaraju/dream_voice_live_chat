# Flutter wrapper
-keep class io.flutter.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep native methods
-keepclasseswithmembers class * {
    native <methods>;
}

# Keep Flutter's native libraries
-keep class com.example.dream_voice_chat.** { *; }

# Keep Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Keep Agora - only keep necessary classes
-keep class io.agora.** { *; }
-keep class io.flutter.plugins.agorartcengine.** { *; }
-dontwarn io.agora.**

# Keep necessary dependencies
-keep class androidx.lifecycle.** { *; }
-keep class androidx.arch.core.** { *; }

# Keep Kotlin classes if used
-keep class kotlin.** { *; }
-dontwarn kotlin.**

# Flutter wrapper
-keep class io.flutter.plugin.common.** { *; }
-keep class io.flutter.plugin.platform.** { *; }
-keep class io.flutter.view.** { *; }

# Google Play Core
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Flutter SplitCompat
-keep class io.flutter.embedding.android.FlutterPlayStoreSplitApplication { *; }
-keep class io.flutter.embedding.engine.deferredcomponents.PlayStoreDeferredComponentManager { *; }

# Additional aggressive shrinking rules
-dontwarn org.xmlpull.v1.**
-dontwarn org.apache.http.**
-dontwarn android.net.http.**
-dontwarn javax.annotation.**
-dontwarn com.google.errorprone.annotations.**
-dontwarn com.google.j2objc.annotations.**
-dontwarn java.beans.**

# More aggressive shrinking for common libraries
-keep class androidx.** { *; }
-keep class android.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Remove logging in release builds
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
    public static *** w(...);
    public static *** e(...);
}