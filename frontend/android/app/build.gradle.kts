import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// Release builds must use your private upload keystore. Never use the debug key
// for a Play Store release.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

val releaseTaskRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}
val requiredSigningProperties = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")

if (releaseTaskRequested) {
    if (!keystorePropertiesFile.exists()) {
        throw GradleException(
            "Release signing is not configured. Create frontend/android/key.properties " +
                "using the instructions in docs/PLAY_STORE_RELEASE.md."
        )
    }

    val missingProperties = requiredSigningProperties.filter {
        keystoreProperties.getProperty(it).isNullOrBlank()
    }
    if (missingProperties.isNotEmpty()) {
        throw GradleException(
            "Missing release signing properties in key.properties: ${missingProperties.joinToString()}"
        )
    }

    val keystorePath = keystoreProperties.getProperty("storeFile")
    if (!file(keystorePath).isFile) {
        throw GradleException(
            "Upload keystore not found at '$keystorePath'. Check storeFile in key.properties."
        )
    }
}

android {
    // Release lint currently crashes inside the third-party firebase_core analyzer
    // (NoSuchMethodError: java.util.List.removeLast). Keep normal compilation and
    // Flutter tests enabled while bypassing this broken release-only lint task.
    lint {
        checkReleaseBuilds = false
    }

    namespace = "com.projectatlas.project_atlas"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.projectatlas.project_atlas"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    if (keystorePropertiesFile.exists()) {
        signingConfigs {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // No debug-key fallback: release signing is configured separately.
            if (keystorePropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
