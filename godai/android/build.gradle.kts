plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.compose")
}

apply(from = rootProject.file("godai/delivery.gradle.kts"))
val godaiSourceDirs: Map<String, String> by extra

// Only these offline files are compiled. Neither the host application nor its
// account, billing, network or Firebase dependencies enter Godai's classpath.
val generatedSources = layout.buildDirectory.dir("generated/godai/java")
val generatedAssets = layout.buildDirectory.dir("generated/godai/assets")
val stageGodaiSources by tasks.registering(Sync::class) {
    from(rootProject.projectDir) {
        include(
            "shared/src/commonMain/kotlin/godai/core/GuideIndex.kt",
            "androidApp/src/main/java/com/nash/skyos/ui/model/ProductionPackageCatalog.kt",
            "androidApp/src/main/java/com/nash/skyos/ui/model/ProductionPackageCopy.kt",
            "androidApp/src/main/java/com/nash/skyos/data/GodaiPublicGuide.kt",
            "androidApp/src/main/java/godai/local/GodaiLocalEngine.kt",
            "androidApp/src/main/java/godai/local/GodaiConversationMemory.kt",
            "androidApp/src/main/java/godai/local/GodaiRelationEmbedding.kt",
            "androidApp/src/main/java/godai/local/GodaiProof.kt",
            "androidApp/src/main/java/godai/local/GodaiKeypad.kt",
            "androidApp/src/main/java/godai/local/GodaiResponder.kt",
        )
    }
    includeEmptyDirs = false
    into(generatedSources)
}
val stageGodaiAssets by tasks.registering(Sync::class) {
    from(rootProject.file("androidApp/src/main/assets")) {
        include("godai-public-works.json", "production-packages.json", "production-package-copy.json")
    }
    into(generatedAssets)
}

android {
    namespace = "de.skydown.godai"
    compileSdk = 37
    defaultConfig {
        applicationId = "de.skydown.godai"
        minSdk = 26
        targetSdk = 37
        versionCode = 1
        versionName = "1.0"
    }
    sourceSets.getByName("main") {
        kotlin.directories.add(generatedSources.get().asFile.path)
        assets.directories.add(generatedAssets.get().asFile.path)
        res.directories.add(rootProject.file("godai/strings/android").path)
    }
    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), rootProject.file("godai/onnx-rules.pro"))
        }
    }
    packaging {
        jniLibs.excludes += setOf("**/armeabi-v7a/libonnxruntime*.so", "**/x86/libonnxruntime*.so")
    }
    sourceSets.getByName("main").java.directories.add(rootProject.file("godai/native/e5").path)
    providers.gradleProperty("godaiE5Lab").orNull?.let { lab ->
        sourceSets.getByName("debug") {
            assets.directories.add(rootProject.file("$lab/assets").path)
            jniLibs.directories.add(rootProject.file("$lab/jni").path)
        }
    }
    godaiSourceDirs["jni"]?.let { path ->
        sourceSets.getByName("main") {
            java.directories.add(godaiSourceDirs.getValue("debug"))
            jniLibs.directories.add(path)
        }
        androidResources.noCompress.add("gpart")
        buildTypes.getByName("release").proguardFiles(rootProject.file("godai/native/android/consumer-rules.pro"))
    }
    godaiSourceDirs["pack"]?.let { assetPacks.add(it) }
    sourceSets.getByName("release") {
        kotlin.directories.add(godaiSourceDirs.getValue("release"))
        godaiSourceDirs["assets"]?.let { assets.directories.add(it) }
    }
    sourceSets.getByName("debug") {
        kotlin.directories.add(godaiSourceDirs.getValue("debug"))
        if ("debugModel" in godaiSourceDirs) godaiSourceDirs["assets"]?.let { assets.directories.add(it) }
    }
    buildFeatures { compose = true }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

tasks.named("preBuild") { dependsOn(stageGodaiSources, stageGodaiAssets) }

dependencies {
    implementation(platform("androidx.compose:compose-bom:2026.02.01"))
    implementation("androidx.activity:activity-compose:1.10.1")
    implementation("androidx.compose.foundation:foundation")
    implementation("androidx.compose.material3:material3:1.5.0")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.9.4")
}
