package godai.local

import android.content.Context
import android.content.res.AssetManager
import java.io.File
import java.io.InputStream
import java.io.OutputStream
import java.nio.file.Files
import java.nio.file.StandardCopyOption
import java.security.MessageDigest
import java.util.zip.GZIPInputStream
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.withContext

/**
 * Only model bytes are staged here. No user text enters this class. ONNX GenAI needs
 * a directory path; the APK's read-only AssetManager cannot supply that directly.
 */
internal object GodaiModelFiles {
    private const val ASSETS = "godai-qwen"
    private const val MODEL_BYTES = 524_589_133L
    private const val TOKENIZER_BYTES = 11_422_648L
    private val files = setOf(
        "model.onnx", "tokenizer.json", "genai_config.json", "tokenizer_config.json",
        "config.json", "chat_template.jinja",
    )

    private fun packedName(name: String) = when (name) {
        "model.onnx", "tokenizer.json" -> "$name.gzip"
        else -> name
    }

    // Install-time split assets can be compressed. Never inflate the graph just to show availability.
    fun present(assets: AssetManager): Boolean = try {
        assets.list(ASSETS)?.toSet()?.containsAll(files.map(::packedName) + "model.sha256") == true
    } catch (_: java.io.IOException) {
        false
    }

    /** Called under the inference mutex. Ship only a complete pack, and never load unverified files. */
    suspend fun verifiedDirectory(context: Context): File = withContext(Dispatchers.IO) {
        val assets = context.assets
        val hashes = assets.open("$ASSETS/model.sha256").bufferedReader().useLines { lines ->
            lines.associate { line -> line.substringAfter("  ") to line.substringBefore("  ") }
        }
        check(hashes.keys == files + setOf("genai-0.14.0.aar", "runtime.aar"))
        check(hashes.values.all { it.matches(Regex("[a-f0-9]{64}")) })
        val parent = context.noBackupFilesDir.canonicalFile
        val directory = File(parent, "godai-" + hashes.getValue("model.onnx").take(16))
        check(directory.canonicalFile == directory)
        check(directory.isDirectory || directory.mkdir())
        // One private staging slot under the inference mutex, even after process death.
        val part = File(directory, ".pending")
        check(part.canonicalFile == part)
        Files.deleteIfExists(part.toPath())
        val buffer = ByteArray(256 * 1024)
        for (name in files) {
            currentCoroutineContext().ensureActive()
            val target = File(directory, name)
            check(target.canonicalFile == target)
            val expected = hashes.getValue(name)
            if (target.isFile && target.inputStream().use { digest(it, buffer) } == expected) continue
            if (name == "model.onnx") check(directory.usableSpace > MODEL_BYTES + 96L * 1024 * 1024)
            try {
                val packed = packedName(name)
                val hash = assets.open("$ASSETS/$packed", AssetManager.ACCESS_STREAMING).use { raw ->
                    val limit = when (name) {
                        "model.onnx" -> MODEL_BYTES
                        "tokenizer.json" -> TOKENIZER_BYTES
                        else -> 64L * 1024
                    }
                    part.outputStream().use { output ->
                        if (packed == name) digest(raw, buffer, output, limit)
                        else GZIPInputStream(raw, 64 * 1024).use { digest(it, buffer, output, limit) }
                    }
                }
                check(hash == expected)
                currentCoroutineContext().ensureActive()
                Files.move(part.toPath(), target.toPath(), StandardCopyOption.ATOMIC_MOVE, StandardCopyOption.REPLACE_EXISTING)
            } finally {
                part.delete()
            }
        }
        directory
    }

    private suspend fun digest(
        source: InputStream,
        buffer: ByteArray,
        copy: OutputStream? = null,
        limit: Long = MODEL_BYTES,
    ): String {
        val hash = MessageDigest.getInstance("SHA-256")
        var total = 0L
        while (true) {
            currentCoroutineContext().ensureActive()
            val count = source.read(buffer)
            if (count < 0) break
            total += count
            check(total <= limit)
            hash.update(buffer, 0, count)
            copy?.write(buffer, 0, count)
        }
        return hash.digest().joinToString("") { (it.toInt() and 255).toString(16).padStart(2, '0') }
    }
}
