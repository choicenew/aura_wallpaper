plugins {
    id("com.android.application")
    id("kotlin-android")
    // Add the Google services Gradle plugin 
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "com.yours.aura_wallpaper"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    // =================================================================
    // 在这里添加 packaging 配置来解决文件冲突
    // =================================================================
    packaging {
        resources {
            excludes += "META-INF/DEPENDENCIES"
        }
    }
    // =================================================================

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                println(">>> 检测到 key.properties, 使用 CI/CD 签名配置")
                keyAlias = keystoreProperties["keyAlias"] as String?
                keyPassword = keystoreProperties["keyPassword"] as String?
                storeFile = keystoreProperties["storeFile"]?.let { file(it as String) }
                storePassword = keystoreProperties["storePassword"] as String?
            } else {
                println(">>> 未找到 key.properties, 使用本地签名配置")
                storeFile = file("C:\\Users\\Ngokel\\Desktop\\en\\designed\\wallpaper\\sign\\upload_keystore.jks")
                storePassword = "slroeeb@gmail.com"
                keyAlias = "aurawallpaper"
                keyPassword = "slroeeb@gmail.com"
            }
        }
    }

    defaultConfig {
        applicationId = "com.yours.aura_wallpaper"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}


kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation(platform("com.google.firebase:firebase-bom:34.6.0"))
    implementation("com.google.firebase:firebase-analytics")
    
}