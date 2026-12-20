import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
}

// Doc thong tin kho khoa ky tu keystore.properties (nam trong .gitignore, KHONG commit len Git)
val khoaProps = Properties()
val khoaFile = rootProject.file("keystore.properties")
if (khoaFile.exists()) {
    FileInputStream(khoaFile).use { khoaProps.load(it) }
}

android {
    namespace = "com.nhomnoname.ecotouradmin"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.nhomnoname.ecotouradmin"
        minSdk = 24
        targetSdk = 34
        versionCode = 5
        versionName = "1.4"
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
    }

    signingConfigs {
        create("release") {
            if (khoaFile.exists()) {
                storeFile = file(khoaProps["storeFile"] as String)
                storePassword = khoaProps["storePassword"] as String
                keyAlias = khoaProps["keyAlias"] as String
                keyPassword = khoaProps["keyPassword"] as String
            }
        }
    }

    buildTypes {
        debug {
            isMinifyEnabled = false
        }
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            signingConfig = if (khoaFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    testOptions {
        unitTests.isReturnDefaultValues = true
    }
}

dependencies {
    implementation("androidx.appcompat:appcompat:1.6.1")
    implementation("com.google.android.material:material:1.11.0")
    implementation("androidx.constraintlayout:constraintlayout:2.1.4")

    // Retrofit 2 & Gson & OkHttp Logging
    implementation("com.squareup.retrofit2:retrofit:2.11.0")
    implementation("com.squareup.retrofit2:converter-gson:2.11.0")
    implementation("com.squareup.okhttp3:logging-interceptor:4.12.0")

    // MPAndroidChart cho bieu do bao cao
    implementation("com.github.PhilJay:MPAndroidChart:v3.1.0")

    // ZXing Android Embedded cho quet QR diem danh
    implementation("com.journeyapps:zxing-android-embedded:4.3.0")

    // Unit test JUnit chay tren JVM (Lab A14)
    testImplementation("junit:junit:4.13.2")
}
