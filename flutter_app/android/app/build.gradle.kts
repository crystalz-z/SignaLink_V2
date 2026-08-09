plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.flutter_app"
    // Pinned to 36 rather than flutter.compileSdkVersion, to avoid silent
    // drift if a future Flutter SDK changes its bundled default.
    //
    // NOT 34: actually building against 34 fails — camera_android_camerax,
    // flutter_plugin_android_lifecycle, hand_landmarker, image_picker_android,
    // jni, path_provider_android, and shared_preferences_android all compile
    // against SDK 36, and Gradle refuses to build an app SDK below its
    // dependencies' (confirmed via a real `flutter run` build failure, not
    // assumed). 36 is the version Gradle's own error message recommends.
    // NOT 37: permission_handler 13.0.0 requires SDK 37, which isn't
    // published in the SDK Manager yet — see permission_handler's pubspec.yaml
    // comment. permission_handler stays pinned to ^11.3.1 for that reason;
    // don't bump compileSdk past 36 without re-checking that.
    compileSdk = 36
    // jni (a hand_landmarker dependency) requires NDK 28.2.13676358 —
    // was pinned to 27.0.12077973, which Flutter warned was a mismatch.
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.flutter_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
