// ...existing code...
plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.eco_patrol"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.eco_patrol"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.12.0") // Versi core Android umum
    
    // --- FIREBASE SETUP ---
    // 1. Import Firebase BoM (Kamus Versi)
    implementation(platform("com.google.firebase:firebase-bom:33.1.0"))

    // 2. Tambahkan library Firebase yang dibutuhkan
    // (Tidak perlu tulis versi lagi karena sudah diatur oleh BoM)
    implementation("com.google.firebase:firebase-analytics")
    
    // Jika Anda butuh Auth (Login) nanti untuk Mahasiswa 1
    implementation("com.google.firebase:firebase-auth") 
}

flutter {
    source = "../.."
}