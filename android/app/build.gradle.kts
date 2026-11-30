import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val anahtarDosyasi = rootProject.file("key.properties")
val anahtarAyarlari = Properties().apply {
    if (anahtarDosyasi.exists()) anahtarDosyasi.inputStream().use { load(it) }
}

android {
    namespace = "tr.k12.meb.gundoganfimtal.hadigelbirlikteoynayalim"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "tr.k12.meb.gundoganfimtal.hadigelbirlikteoynayalim"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (anahtarDosyasi.exists()) {
            create("release") {
                keyAlias = anahtarAyarlari.getProperty("keyAlias")
                keyPassword = anahtarAyarlari.getProperty("keyPassword")
                storeFile = file(anahtarAyarlari.getProperty("storeFile"))
                storePassword = anahtarAyarlari.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // android/key.properties yoksa (yerel deneme) debug anahtarıyla imzalanır; Play'e yüklenemez.
            signingConfig = if (anahtarDosyasi.exists()) signingConfigs.getByName("release")
                else signingConfigs.getByName("debug")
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
