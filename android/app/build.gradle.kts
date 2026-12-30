plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.app.PipSlate"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.app.PipSlate"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    val testApk = providers.environmentVariable("PIPSLATE_TEST_APK").orNull == "1"
    val uploadKey = providers.environmentVariable("PIPSLATE_KEYSTORE").orNull
    signingConfigs {
        if (!testApk && uploadKey != null) {
            create("upload") {
                storeFile = file(uploadKey)
                storePassword = providers.environmentVariable("PIPSLATE_STORE_PASSWORD").get()
                keyAlias = providers.environmentVariable("PIPSLATE_KEY_ALIAS").get()
                keyPassword = providers.environmentVariable("PIPSLATE_KEY_PASSWORD").get()
            }
        }
    }
    if (!testApk && uploadKey == null) {
        tasks.configureEach {
            if (name == "preReleaseBuild") {
                doFirst { error("Production signing requires PIPSLATE_KEYSTORE and upload credentials.") }
            }
        }
    }
    buildTypes {
        release {
            signingConfig = if (testApk) signingConfigs.getByName("debug")
                else signingConfigs.findByName("upload")
            if (testApk) versionNameSuffix = "-test"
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
