package godai.local

import android.content.Context

/** No model pack in this variant. Never attempt provider discovery or a download. */
@Suppress("UNUSED_PARAMETER")
internal object GodaiDeviceModel {
    suspend fun prepareChi(@Suppress("UNUSED_PARAMETER") context: Context) = Unit
    fun isSupported(context: Context): Boolean = false

    suspend fun generate(context: Context, prompt: String,
                         @Suppress("UNUSED_PARAMETER") previous: List<Pair<String, String>> = emptyList(),
                         preview: suspend (String, String) -> Unit): String =
        error("Local model not included")
}
