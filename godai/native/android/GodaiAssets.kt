package godai.local

import android.content.Context
import java.io.File
import java.nio.file.Files
import java.nio.file.LinkOption
import java.nio.file.StandardCopyOption
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import org.json.JSONArray

/** Caller serializes staging and inference. Only packaged weights, never prompts, reach disk. */
internal object GodaiAssets {
    suspend fun prepare(app: Context, tier: Int): File {
        val root = File(app.noBackupFilesDir.canonicalFile, "godai-gguf")
        check((root.isDirectory || root.mkdir()) && root.canonicalFile == root)
        val manifest = app.assets.open("godai/models.json").bufferedReader().use { it.readText() }
        val model = JSONArray(manifest).getJSONObject(tier)
        val name = model.getString("file")
        require(name.matches(Regex("[A-Za-z0-9._-]+[.]gguf")))
        val size = model.getLong("bytes")
        val dir = File(root, model.getString("sha256").also { require(it.matches(Regex("[a-f0-9]{64}"))) })
        check((dir.isDirectory || dir.mkdir()) && dir.canonicalFile == dir)
        val file = File(dir, name)
        if (Files.isRegularFile(file.toPath(), LinkOption.NOFOLLOW_LINKS) && file.length() == size) return dir
        check(dir.usableSpace > size + 256_000_000L)
        val temp = File.createTempFile("stage-", ".part", dir)
        try {
            val buf = ByteArray(256 * 1024)
            temp.outputStream().use { out ->
                repeat(model.getInt("parts")) { part ->
                    app.assets.open("godai/$tier-$part.gpart").use { input ->
                        while (true) {
                            currentCoroutineContext().ensureActive()
                            val n = input.read(buf)
                            if (n < 0) break
                            out.write(buf, 0, n)
                        }
                    }
                }
                out.fd.sync()
            }
            check(temp.length() == size)
            currentCoroutineContext().ensureActive()
            Files.move(temp.toPath(), file.toPath(), StandardCopyOption.ATOMIC_MOVE)
            return dir
        } finally {
            temp.delete()
        }
    }
}
