import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    // Temporarily disabled - uncomment after adding google-services.json with correct package name
    // id("com.google.gms.google-services")
    // id("com.google.firebase.crashlytics")
}

// OneSignal plugin - can be added later if needed
// apply(plugin = "gradle.plugin.com.onesignal.onesignal-gradle-plugin")

val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localPropertiesFile.inputStream().use { localProperties.load(it) }
}

val flutterVersionCode = localProperties.getProperty("flutter.versionCode") ?: "1"
val flutterVersionName = localProperties.getProperty("flutter.versionName") ?: "1.0"

android {
    namespace = "com.usanalyticssolutionsgroup.boldcast_v3"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    lint {
        disable.add("InvalidPackage")
    }

    defaultConfig {
        applicationId = "com.usanalyticssolutionsgroup.boldcast_v3"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutterVersionCode.toInt()
        versionName = flutterVersionName
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        multiDexEnabled = true
    }

    buildTypes {
        debug {
            isMinifyEnabled = false
            isShrinkResources = false
        }
        release {
            // Signing config can be added here if needed
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}

configurations.all {
    resolutionStrategy {
        force("com.google.firebase:firebase-sessions:3.0.3")
        eachDependency {
            if (requested.group == "com.google.firebase" && requested.name == "firebase-sessions") {
                useVersion("3.0.3")
            }
        }
    }
}

dependencies {
    // ------- FOR ONESIGNAL ------- //
    // OneSignal version is managed by the onesignal_flutter plugin
    // ------- END ------- //

    // ------- FOR FIREBASE ------- //
    implementation(platform("com.google.firebase:firebase-bom:33.7.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-crashlytics")
    implementation("com.google.firebase:firebase-sessions:3.0.3")
    // ------- END ------- //

    testImplementation("junit:junit:4.13.2")
    androidTestImplementation("androidx.test:runner:1.6.2")
    androidTestImplementation("androidx.test.espresso:espresso-core:3.6.1")
}
