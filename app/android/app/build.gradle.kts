import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "app.papo.papo"
    // Plugins compile against SDK 37; the target stays at 36, what Google
    // Play asks for («أحدث API level»).
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications needs java.time on older Androids.
        isCoreLibraryDesugaringEnabled = true
    }

    // One app, one applicationId (ADR-0033: no flavors; GitHub keeps the
    // history instead).
    defaultConfig {
        applicationId = "app.papo"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // The owner's upload key lives in android/key.properties (never in the
    // repo, ADR-0013). Without it, release builds are signed with the debug
    // key: fine for trying on a phone, refused by Google Play.
    val keyFile = rootProject.file("key.properties")
    val uploadKey = Properties().apply {
        if (keyFile.exists()) keyFile.inputStream().use { load(it) }
    }
    signingConfigs {
        if (keyFile.exists()) {
            create("upload") {
                storeFile = file(uploadKey.getProperty("storeFile"))
                storePassword = uploadKey.getProperty("storePassword")
                keyAlias = uploadKey.getProperty("keyAlias")
                keyPassword = uploadKey.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("upload")
                ?: signingConfigs.getByName("debug")
        }
    }
}

// «السرعة والحجم» (30–40MB): measured 2026-11-27, the release APK carried
// x86_64 copies of ZEGO and Rive (~31MB) that no phone we ship to uses, and
// stored every .so uncompressed.
androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        // Phones are ARM; x86 builds are emulator-only (debug).
        variant.packaging.jniLibs.excludes.addAll(listOf("lib/x86_64/**", "lib/x86/**"))
        // The dev APK is side-loaded over Wi-Fi: compressed libs halve it.
        // Play builds (AAB) keep the default; Play compresses the download.
        if (variant.flavorName == "dev") {
            variant.packaging.jniLibs.useLegacyPackaging.set(true)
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
