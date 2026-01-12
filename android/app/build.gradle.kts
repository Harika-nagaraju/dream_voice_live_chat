plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services") // Firebase plugin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.dream_voice_chat"
    compileSdk = 36  // Update this line
    ndkVersion = "27.0.12077973"  // Update this line

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    sourceSets {
        getByName("main").java.srcDirs("src/main/kotlin")
    }

   defaultConfig {
        applicationId = "com.example.dream_voice_chat"
        minSdk = flutter.minSdkVersion
        targetSdk = 36  // Update this line
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            
            // Optimize for size with R8
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
    
    // Build configurations for size optimization
    buildFeatures {
        buildConfig = true
    }
    
    // Packaged native libraries optimization
    packaging {
        resources {
            excludes += setOf("META-INF/**")
        }
    }
    

}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:32.7.0"))
    implementation("com.google.firebase:firebase-analytics-ktx")
    // Add other Firebase dependencies here if needed
    
    // Google Play Feature Delivery (replacement for deprecated play:core)
    implementation("com.google.android.play:feature-delivery:2.1.0")
    implementation("com.google.android.play:feature-delivery-ktx:2.1.0")
    // App Update library (if needed for in-app updates)
    implementation("com.google.android.play:app-update:2.1.0")
    implementation("com.google.android.play:app-update-ktx:2.1.0")
}

// This section is handled by Flutter's Gradle plugin
flutter {
    source = "../.."
}
