import java.io.File
import java.nio.file.Files
import java.nio.file.LinkOption
import java.security.MessageDigest
import java.util.zip.GZIPInputStream
import java.util.zip.GZIPOutputStream
import javax.inject.Inject
import org.gradle.api.file.FileSystemOperations
import org.gradle.work.DisableCachingByDefault

// Project script shared by the two Android apps. Never resolve a model or runtime from a repository.
// A present but incomplete cache is an error, not permission to fall back to another provider.
@DisableCachingByDefault(because = "The local model and inference binaries must not enter shared build caches")
abstract class StageGodaiModel : DefaultTask() {
    @get:InputFile
    @get:PathSensitive(PathSensitivity.NAME_ONLY)
    abstract val manifestFile: RegularFileProperty

    @get:InputFiles
    @get:PathSensitive(PathSensitivity.NAME_ONLY)
    abstract val runtimeFiles: ConfigurableFileCollection

    @get:InputFiles
    @get:PathSensitive(PathSensitivity.NAME_ONLY)
    abstract val modelFiles: ConfigurableFileCollection

    @get:OutputDirectory
    abstract val destination: DirectoryProperty

    @get:Inject
    abstract val fs: FileSystemOperations

    @TaskAction
    fun stage() {
        val archives = runtimeFiles.files
        val assets = modelFiles.files
        val sources = archives + assets
        val manifest = manifestFile.get().asFile
        for (file in sources + manifest) {
            check(Files.isRegularFile(file.toPath(), LinkOption.NOFOLLOW_LINKS)) {
                "Missing or invalid Godai file: ${file.name}"
            }
        }
        val manifestBytes = manifest.readBytes()
        val entry = Regex("([a-f0-9]{64})  ([A-Za-z0-9._-]+)")
        val expected = mutableMapOf<String, String>()
        manifestBytes.toString(Charsets.UTF_8).lineSequence().filter(String::isNotBlank).forEach { line ->
            val (digest, name) = requireNotNull(entry.matchEntire(line)) { "Invalid Godai checksum line" }.destructured
            check(expected.put(name, digest) == null) { "Duplicate Godai checksum: $name" }
        }
        check(expected.keys == sources.map { it.name }.toSet()) { "Godai model checksum list does not match allowlist" }

        // Restrict Sync to its own generated directory. Consumers depend on this task, never on cache paths.
        val output = destination.get().asFile
        // bundletool stores install-time AI assets verbatim. Keep large files compressed
        // even in the final split; small configuration files stay directly readable.
        val compressed = assets.filter { it.name in setOf("model.onnx", "tokenizer.json") }
        fs.sync {
            into(output)
            from(archives) { into("aar") }
            from(assets - compressed.toSet() + manifest) { into("src/main/assets/godai-qwen") }
        }
        for (file in compressed) {
            val packed = output.resolve("src/main/assets/godai-qwen/${file.name}.gzip")
            GZIPOutputStream(packed.outputStream(), 128 * 1024).use { target ->
                file.inputStream().use { it.copyTo(target, 128 * 1024) }
            }
        }
        check(output.resolve("src/main/assets/godai-qwen/model.sha256").readBytes().contentEquals(manifestBytes)) {
            "Godai checksum list changed while staging"
        }
        // Verify the exact bytes that will be consumed, not just the pre-copy cache contents.
        for (source in sources) {
            val folder = if (source in archives) "aar" else "src/main/assets/godai-qwen"
            val staged = output.resolve(folder).resolve(source.name + if (source in compressed) ".gzip" else "")
            check(sha256(staged) == expected.getValue(source.name)) {
                "Godai SHA-256 mismatch: ${source.name}"
            }
        }
    }

    private fun sha256(file: File): String {
        val digest = MessageDigest.getInstance("SHA-256")
        val buffer = ByteArray(128 * 1024)
        val stream = if (file.extension == "gzip") GZIPInputStream(file.inputStream(), buffer.size) else file.inputStream()
        stream.use { input ->
            while (true) {
                val count = input.read(buffer)
                if (count < 0) break
                digest.update(buffer, 0, count)
            }
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }
}

val overrideDirectory = providers.gradleProperty("godaiModelDir").orNull
require(overrideDirectory == null || overrideDirectory.isNotBlank()) { "godaiModelDir must not be blank" }
val cacheDirectory = rootProject.file(overrideDirectory ?: "../BuildCache/GodaiAssets")
val generated = layout.buildDirectory.dir("generated/godai_model")
val runtimeNames = listOf("genai-0.14.0.aar", "runtime.aar")
val modelNames = listOf(
    "model.onnx", "tokenizer.json", "genai_config.json", "tokenizer_config.json",
    "config.json", "chat_template.jinja",
)
val checksums = rootProject.file("godai/model.sha256")
val stage = tasks.register<StageGodaiModel>("stageGodaiModel") {
    manifestFile.set(checksums)
    runtimeFiles.from(runtimeNames.map { cacheDirectory.resolve(it) })
    modelFiles.from(modelNames.map { cacheDirectory.resolve(it) })
    destination.set(generated)
}

// AGP recognizes the pack by its <project>/src/main/assets suffix. Never generate in the source tree.
configurations.named("packElements") {
    outgoing.artifacts.clear()
    outgoing.artifact(generated.map { it.dir("src/main/assets") }) { builtBy(stage) }
}
