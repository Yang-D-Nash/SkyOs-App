package godai.local

import android.content.Context
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.isActive
import kotlinx.coroutines.withContext

/** Packaged-model entry. Called only after tools/guide, never as a provider retry. */
internal object GodaiNativeTurn {
    suspend fun answer(
        context: Context,
        prompt: String,
        previous: List<Pair<String, String>>,
        previewOnWorker: (String, String) -> Boolean,
    ): String? = withContext(Dispatchers.IO) {
        val app = context.applicationContext
        if (!android.os.Process.is64Bit()) return@withContext null
        val profile = GodaiProfile.current(app) ?: return@withContext null
        val (tier, label) = when (profile) {
            GodaiProfile.Lite -> 0 to "Godai Chi 地"
            GodaiProfile.Standard -> 1 to "Godai Ka 火"
            GodaiProfile.Advanced -> 2 to "Godai Kū 空"
        }
        val scope = this
        if (!previewOnWorker("", label)) return@withContext null
        val base = GodaiAssets.prepare(app, tier)
        ensureActive()
        if ((GodaiProfile.current(app)?.ordinal ?: -1) < profile.ordinal) return@withContext null
        val result = GodaiGGUF.dialogue(base, tier, prompt, previous.flatMap { listOf(it.first, it.second) }.toTypedArray(), { !scope.isActive }) { text ->
            scope.isActive && previewOnWorker(text, label)
        }
        ensureActive()
        result
    }
}
