package godai.local

import android.content.Context
import android.os.PowerManager
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.isActive
import kotlinx.coroutines.withContext
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex

internal object GodaiDeviceModel {
    private val active = Mutex()

    suspend fun prepareChi(context: Context) {
        delay(350)
        if (!active.tryLock()) return
        try {
            withContext(Dispatchers.IO) {
                val app = context.applicationContext
                val power = app.getSystemService(PowerManager::class.java) ?: return@withContext
                fun allowed() = !power.isPowerSaveMode &&
                    (android.os.Build.VERSION.SDK_INT < 29 ||
                        power.currentThermalStatus == PowerManager.THERMAL_STATUS_NONE) &&
                    isSupported(app) && GodaiProfile.current(app) == GodaiProfile.Lite
                if (!allowed()) return@withContext
                val base = GodaiAssets.prepare(app, 0)
                ensureActive()
                if (allowed()) GodaiGGUF.prepareChi(base) { !isActive }
            }
        } catch (cancelled: CancellationException) {
            throw cancelled
        } catch (_: Exception) {
            // Optional preparation; the real request still runs all checks.
        } catch (_: LinkageError) {
            // Missing native support is handled by the normal request path.
        } finally {
            active.unlock()
        }
    }

    fun isSupported(context: Context) =
        android.os.Process.is64Bit() && GodaiProfile.current(context) != null

    suspend fun generate(context: Context, prompt: String,
                         previous: List<Pair<String, String>> = emptyList(),
                         preview: suspend (String, String) -> Unit): String =
        coroutineScope {
            active.lock()
            try {
                val updates = Channel<Pair<String, String>>(Channel.CONFLATED)
                val consumer = launch {
                    for ((text, name) in updates) preview(text, name)
                }
                val result = try {
                    GodaiNativeTurn.answer(context, prompt, previous) { text, label ->
                        updates.trySend(text to label).isSuccess
                    }
                } finally {
                    updates.close()
                }
                consumer.join()
                result.orEmpty()
            } finally {
                active.unlock()
            }
        }
}
