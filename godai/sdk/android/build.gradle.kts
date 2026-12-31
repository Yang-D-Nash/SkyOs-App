plugins {
    id("com.android.library")
}

// Android Gradle Plugin 9.1.1 with built-in Kotlin, supplied by the offline host.
version = "1.0.0-RC.1"
android {
    namespace = "de.skydown.godai.sdk"
    compileSdk = 37
    ndkVersion = "29.0.14206865"
    defaultConfig {
        minSdk = 26
        ndk { abiFilters += listOf("arm64-v8a", "x86_64") }
        consumerProguardFiles("consumer-rules.pro")
    }
    externalNativeBuild {
        cmake {
            path = file("CMakeLists.txt")
            version = "3.31.6"
        }
    }
}

// Keep consumer metadata readable by the local Android 36.0.0 D8 toolchain.
kotlin {
    compilerOptions {
        languageVersion.set(org.jetbrains.kotlin.gradle.dsl.KotlinVersion.KOTLIN_2_2)
        apiVersion.set(org.jetbrains.kotlin.gradle.dsl.KotlinVersion.KOTLIN_2_2)
    }
}
