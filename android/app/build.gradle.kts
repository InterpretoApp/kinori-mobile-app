plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
//    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.flutter_kinori"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.flutter_kinori"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 25
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    buildTypes {
//        getByName("release") {
//            signingConfig = signingConfigs.getByName("prod")
//            isMinifyEnabled = false
//            isShrinkResources = false
//        }
        getByName("debug") {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    flavorDimensions += listOf("environment")

    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "Kinori Dev")
        }
        create("prod") {
            dimension = "environment"
            resValue("string", "app_name", "Kinori")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
//    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.2.10")
//    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-core:1.9.0")
//    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.1")
//    implementation("org.jetbrains.kotlinx:kotlinx-metadata-jvm:0.9.0")
//    implementation("androidx.multidex:multidex:2.0.1")
}
