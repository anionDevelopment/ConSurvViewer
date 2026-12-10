plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release-build is signed with the upload-key when the build-pipeline gives it to the build (a productive build, see
// the article "RemoteBuild" of ScriptCollection), and with the debug-key otherwise, so the app can be built and
// installed without the upload-key.
val uploadKeyStoreFile: String? = System.getenv("SC_ANDROID_SIGNING_STORE_FILE")

android {
    namespace = "com.example.con_surv_viewer"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // The app is built with java 21: the JDK is selected by "gradle/gradle-daemon-jvm.properties" of the android-project,
    // and the sourcecode is compiled for java 21 as well.
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.con_surv_viewer"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (uploadKeyStoreFile != null) {
                storeFile = file(uploadKeyStoreFile)
                storePassword = System.getenv("SC_ANDROID_SIGNING_STORE_PASSWORD")
                keyAlias = System.getenv("SC_ANDROID_SIGNING_KEY_ALIAS")
                keyPassword = System.getenv("SC_ANDROID_SIGNING_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (uploadKeyStoreFile != null) signingConfigs.getByName("release") else signingConfigs.getByName("debug")
        }
    }

    // The dependency-metadata the android-gradle-plugin otherwise puts into the apk and the app-bundle is encrypted for
    // Google. A store which builds the app from its sourcecode (for example F-Droid) rejects it, so it is not added,
    // which keeps the build reproducible for such a store.
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21
    }
}

flutter {
    source = "../.."
}
