import java.io.FileInputStream
import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

val keystoreGerekliAnahtarlar = listOf(
    "keyAlias",
    "keyPassword",
    "storeFile",
    "storePassword",
)
val keystoreHazir = keystorePropertiesFile.exists() &&
    keystoreGerekliAnahtarlar.all {
        !keystoreProperties.getProperty(it).isNullOrBlank()
    }

val allowDebugSigning =
    providers.gradleProperty("allowDebugSigning").orNull == "true"
val isReleaseTask = gradle.startParameter.taskNames.any {
    it.contains("Release", ignoreCase = true)
}
if (isReleaseTask && !keystoreHazir && !allowDebugSigning) {
    logger.warn(
        "android/key.properties bulunamadı veya eksik: release APK imzasız üretilecek. " +
            "Yerel dağıtım için keystore tanımlayın veya -PallowDebugSigning=true verin."
    )
}

android {
    namespace = "com.yunsemrd.zikirmatik"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.yunsemrd.zikirmatik"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "distribution"
    productFlavors {
        create("play") {
            dimension = "distribution"
        }
        create("fdroid") {
            dimension = "distribution"
        }
    }

    signingConfigs {
        if (keystoreHazir) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias").trim()
                keyPassword = keystoreProperties.getProperty("keyPassword")
                val hamStoreFile = keystoreProperties.getProperty("storeFile").trim()
                val kokStoreFile = rootProject.file(hamStoreFile)
                val modulStoreFile = file(hamStoreFile)
                storeFile = if (kokStoreFile.exists()) kokStoreFile else modulStoreFile
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            signingConfig = when {
                keystoreHazir ->
                    signingConfigs.getByName("release")
                allowDebugSigning -> signingConfigs.getByName("debug")
                else -> null
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
