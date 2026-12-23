import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Yayın imzası: android/key.properties (depoya eklenmez). Yoksa APK debug anahtarıyla
// imzalanır (depoyu klonlayanlar deneyebilsin), mağaza paketi (AAB) ise hiç üretilmez.
val keyProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

android {
    namespace = "com.berkayduzgun.serit"
    // flutter_local_notifications en az 37 istiyor; hedef sürüm (targetSdk) bundan bağımsız.
    compileSdk = maxOf(37, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.berkayduzgun.serit"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // AdMob uygulama kimliği. Varsayılan, Google'ın herkese açık TEST kimliğidir.
        manifestPlaceholders["admobAppId"] =
            keyProps.getProperty("admobAppId") ?: "ca-app-pub-3940256099942544~3347511713"
    }

    signingConfigs {
        if (keyProps.containsKey("storeFile")) {
            create("release") {
                storeFile = rootProject.file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// Play'e yanlış imzalı paket çıkmasın diye bundleRelease imza anahtarı olmadan durur.
gradle.taskGraph.whenReady {
    if (hasTask(":app:bundleRelease") && !keyProps.containsKey("storeFile")) {
        throw GradleException("AAB için android/key.properties gerekli. Bkz. docs/play/yayin-rehberi.md")
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Zamanlanmış bildirimlerin eski Android sürümlerinde çalışması için gerekli.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
