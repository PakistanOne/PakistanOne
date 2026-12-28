import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val mapSecrets = Properties()
val mapSecretsFile = rootProject.file("maps.properties")
val firebaseConfig = Properties()
val firebaseConfigFile = rootProject.file("firebase-alerts.properties")
if (firebaseConfigFile.exists()) firebaseConfigFile.inputStream().use { firebaseConfig.load(it) }
val firebaseEnabled = listOf("APP_ID", "SENDER_ID", "API_KEY", "PROJECT_ID").all {
    !firebaseConfig.getProperty(it).isNullOrBlank()
}
if (mapSecretsFile.exists()) {
    mapSecretsFile.inputStream().use { mapSecrets.load(it) }
}

android {
    namespace = "com.example.pakistanone"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }



    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.pakistanone"
        manifestPlaceholders["allowCleartextTraffic"] = "false"
        manifestPlaceholders["GOOGLE_MAPS_API_KEY"] =
            mapSecrets.getProperty("GOOGLE_MAPS_API_KEY", "")
        if (firebaseEnabled) {
            resValue("string", "google_app_id", firebaseConfig.getProperty("APP_ID"))
            resValue("string", "gcm_defaultSenderId", firebaseConfig.getProperty("SENDER_ID"))
            resValue("string", "google_api_key", firebaseConfig.getProperty("API_KEY"))
            resValue("string", "project_id", firebaseConfig.getProperty("PROJECT_ID"))
        }
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        debug {
            manifestPlaceholders["allowCleartextTraffic"] = "true"
        }
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles("proguard-rules.pro")
        }
    }
}

kotlin {
    compilerOptions { jvmTarget.set(JvmTarget.JVM_11) }
}

flutter {
    source = "../.."
}

dependencies {
    testImplementation("junit:junit:4.13.2")
    implementation("com.google.firebase:firebase-messaging:24.1.2")
}
