// Both Android hosts compile the same release adapter. Only developer debug builds may omit the pack.
val prepared = providers.gradleProperty("godaiModelDir").isPresent ||
    rootProject.file("../BuildCache/GodaiAssets").exists()
val packProject = project(":godai_model")
val generated = packProject.layout.buildDirectory.dir("generated/godai_model")
val stage = ":godai_model:stageGodaiModel"
val assetsDir = generated.get().dir("src/main/assets").asFile.path
val nativeArchives = files(listOf("genai-0.14.0.aar", "runtime.aar").map {
    generated.get().file("aar/$it").asFile
}).builtBy(stage)

// The application DSL selects asset packs per invocation, not per build type.
// A monolithic APK and a split bundle must never silently share a packaging graph.
val requested = gradle.startParameter.taskNames.map { it.substringAfterLast(':').lowercase() }
val bundleMode = providers.gradleProperty("godaiDelivery").orNull ?: when {
    requested.any { "bundle" in it || it.startsWith("sign") } -> "play"
    else -> "embedded"
}
require(bundleMode in setOf("play", "embedded")) { "Expected -PgodaiDelivery=play or embedded" }
val play = bundleMode == "play"
val qwen = rootProject.file("godai/core/android/qwen")
val nativeRoot = providers.gradleProperty("godaiNativeRoot").orNull
if (nativeRoot != null) {
    require(!play && requested.none { "bundle" in it }) { "GGUF is local APK-only" }
    val payload = file(nativeRoot).resolve("android")
    val sources = layout.buildDirectory.dir("generated/godaiNative/src")
    val syncNative = tasks.register<Sync>("prepareGodaiSources") {
        from(qwen) { include("GodaiProfile.kt") }
        from(rootProject.file("godai/native/android")) { include("*.java", "*.kt") }
        into(sources)
        doFirst {
            require(payload.resolve("assets/godai/models.json").isFile)
            for (abi in listOf("arm64-v8a", "x86_64")) {
                require(payload.resolve("jni/$abi/libgodai_native.so").isFile)
            }
        }
    }
    tasks.matching { it.name == "preBuild" }.configureEach { dependsOn(syncNative) }
    extra["godaiSourceDirs"] = mapOf(
        "release" to sources.get().asFile.path, "debug" to sources.get().asFile.path,
        "debugModel" to "true", "assets" to payload.resolve("assets").path,
        "jni" to payload.resolve("jni").path,
    )
} else {
extra["godaiSourceDirs"] = buildMap<String, String> {
    put("release", qwen.path)
    put("debug", if (prepared) qwen.path else rootProject.file("godai/core/android/guide").path)
    if (play) put("pack", ":godai_model") else put("assets", assetsDir)
    if (prepared) put("debugModel", "true")
}
dependencies.add("releaseImplementation", nativeArchives)
if (prepared) dependencies.add("debugImplementation", nativeArchives)
tasks.matching { it.name == "preReleaseBuild" || (prepared && it.name == "preDebugBuild") }
    .configureEach { dependsOn(stage) }
tasks.matching { it.name == if (play) "packageRelease" else "packageReleaseBundle" }.configureEach {
    doFirst {
        error("Use separate bundleRelease (play) and assembleRelease (embedded) invocations for Godai.")
    }
}
}
