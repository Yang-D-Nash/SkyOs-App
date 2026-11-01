import org.gradle.api.tasks.AbstractCopyTask
import org.gradle.api.tasks.SourceTask
import org.gradle.api.tasks.bundling.AbstractArchiveTask

plugins {
    id("com.android.application") version "9.1.1" apply false
    id("com.android.kotlin.multiplatform.library") version "9.1.1" apply false
    id("com.google.gms.google-services") version "4.4.3" apply false
    id("com.google.firebase.crashlytics") version "3.0.4" apply false
    kotlin("multiplatform") version "2.3.20" apply false
    kotlin("plugin.serialization") version "2.3.20" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.3.20" apply false
    id("dev.detekt") version "2.0.0-alpha.2" apply false
}

// Aggregate: `./gradlew detektAll` (wired after each subproject applies the detekt plugin)
val detektAll =
    tasks.register("detektAll") {
        group = "verification"
        description = "Runs detekt on :androidApp and :shared (unused members, style, complexity)"
    }

// Native Apple filesystems support metadata without AppleDouble sidecars.
// APFS disk images on external SSDs must not be redirected back onto the Mac.
val externalCheckoutNeedsSidecarIsolation =
    System.getProperty("os.name").startsWith("Mac") &&
        rootDir.canonicalPath.startsWith("/Volumes/") &&
        java.nio.file.Files.getFileStore(rootDir.toPath()).type().lowercase() !in setOf("apfs", "hfs", "hfsplus")

subprojects {
    // AppleDouble sidecars on external macOS volumes can masquerade as .class
    // files to D8/R8. Cleanup hooks alone race with metadata recreation. Keep
    // generated artifacts on the internal filesystem only for non-native
    // external filesystems. APFS/HFS projects keep build outputs beside source.
    if (externalCheckoutNeedsSidecarIsolation) {
        val checkoutKey = java.security.MessageDigest.getInstance("SHA-256")
            .digest(rootDir.canonicalPath.toByteArray(Charsets.UTF_8))
            .take(8).joinToString("") { "%02x".format(it) }
        val internalBuildRoot = java.io.File(
            System.getProperty("user.home"), "Library/Caches/SkyOS/gradle-builds/$checkoutKey",
        )
        layout.buildDirectory.set(internalBuildRoot.resolve(project.path.trim(':').replace(':', '/')))
    }
    val cleanupRootPaths =
        listOf(
            layout.buildDirectory.get().asFile.absolutePath,
            projectDir.resolve("src").absolutePath,
        )
    val cleanAppleDoubleFiles = {
        cleanupRootPaths
            .asSequence()
            .map { path -> java.io.File(path) }
            .filter { root -> root.exists() }
            .forEach { root ->
                root.walkBottomUp()
                    .filter { file -> file.name.startsWith("._") || file.name == ".DS_Store" }
                    .forEach { file -> file.delete() }
            }
    }
    tasks.withType<SourceTask>().configureEach {
        exclude("**/._*", "**/.DS_Store")
    }
    tasks.withType<AbstractCopyTask>().configureEach {
        exclude("**/._*", "**/.DS_Store")
    }
    tasks.withType<AbstractArchiveTask>().configureEach {
        exclude("**/._*", "**/.DS_Store")
    }
    tasks.configureEach {
        val shouldCleanAppleDoubleFiles =
            (name.startsWith("compile") && name.contains("Kotlin")) ||
                name in setOf("compileAndroidMain", "compileAndroidHostTest") ||
                name.startsWith("bundleLib") ||
                name.startsWith("bundleAndroidMainClasses") ||
                name.contains("Dex") ||
                (name.startsWith("package") && name.contains("Resources")) ||
                (name.startsWith("parse") && name.endsWith("LocalResources"))
        if (shouldCleanAppleDoubleFiles) {
            if (name.startsWith("bundleLib") || name.startsWith("bundleAndroidMainClasses")) {
                outputs.upToDateWhen { false }
            }
            doFirst {
                cleanAppleDoubleFiles()
            }
        }

        // External macOS volumes can recreate AppleDouble sidecars after Kotlin compilation.
        // Lint scans compiled class directories directly, so remove those invalid `._*.class`
        // entries immediately before analysis instead of relying only on the earlier cleanup task.
        if (name.startsWith("lintAnalyze")) {
            doFirst {
                cleanAppleDoubleFiles()
            }
        }
    }

    pluginManager.withPlugin("dev.detekt") {
        detektAll.configure {
            dependsOn(tasks.named("detekt"))
        }
    }
}
