plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

dependencies {
    // Import the Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:34.7.0"))
    implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk7:1.9.0")
    implementation("androidx.appcompat:appcompat:1.6.1")

    // Firebase dependencies
    implementation("com.google.firebase:firebase-analytics")
}

android {
    namespace = "com.example.hotel_booking"
    compileSdk = 36  // Updated from 34 to 36
    ndkVersion = "27.0.12077973"  // Updated from 25.1.8937393 to 27.0.12077973

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.hotel_booking"
        minSdk = flutter.minSdkVersion
        targetSdk = 36  // Updated from 34 to 36
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
