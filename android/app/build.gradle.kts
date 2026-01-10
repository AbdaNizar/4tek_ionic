plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.u_4tek_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        // ✅ mets ici ton vrai applicationId (package)
        applicationId = "com.example.u_4tek_app"

        // ✅ on force au moins 21 pour flutter_local_notifications
        minSdk = flutter.minSdkVersion
        // ou si tu veux reste sync avec Flutter :
        // minSdk = maxOf(21, flutter.minSdkVersion)

        targetSdk = 34
        // ou targetSdk = flutter.targetSdkVersion si déjà 34

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    compileOptions {
        // Tu peux rester en 1.8 si tu veux, mais comme tu as Kotlin 17,
        // on aligne tout sur Java 17 :
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17

        // 🔥 OBLIGATOIRE pour flutter_local_notifications
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        // Kotlin 17 (cohérent avec ci-dessus)
        jvmTarget = "17"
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

// ✅ ajoute ce bloc si tu ne l’as pas déjà
dependencies {
    // Nécessaire pour coreLibraryDesugaringEnabled
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
