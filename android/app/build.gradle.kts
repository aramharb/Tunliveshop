import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The build for the voice recognition test (P4-10) is made with
// --dart-define=VOICE_TEST=true. Flutter hands the defines over in base64.
val voiceTest =
    (findProperty("dart-defines") as String?)
        .orEmpty()
        .split(",")
        .filter { it.isNotEmpty() }
        .any { String(Base64.getDecoder().decode(it)) == "VOICE_TEST=true" }

android {
    namespace = "tn.souklive.souk_live"
    // permission_handler_android needs Android API 37 or later to compile against.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "tn.souklive.souk_live"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    androidResources {
        // The face mask models are read straight from the APK.
        noCompress += "task"
    }

    if (voiceTest) {
        // Keeps the voice recordings out of phone backups.
        listOf("debug", "release").forEach { type ->
            sourceSets.getByName(type) {
                manifest.srcFile("src/voiceTest/AndroidManifest.xml")
                res.srcDir("src/voiceTest/res")
            }
        }
    } else {
        // The speech engine (about 30 MB per phone type) is only used by the
        // voice test. Remove this when P4-11 brings voice to every seller.
        packaging {
            jniLibs {
                excludes += setOf("**/libsherpa-onnx*.so", "**/libonnxruntime.so")
            }
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Same WebRTC build as flutter_webrtc, which brings it into the app; only
    // needed here to compile the face mask's video processor.
    compileOnly("io.github.webrtc-sdk:android:150.7871.09")
    // Newest version that still installs below Android 9 (ADR 0020).
    implementation("com.google.mediapipe:tasks-vision:1.2.3")
    testImplementation("junit:junit:4.13.2")
}
