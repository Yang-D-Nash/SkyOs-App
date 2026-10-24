package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import com.nash.skyos.data.VideoHubService
import com.nash.skyos.ui.model.VideoHubItem
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import java.text.Normalizer
import java.util.Locale
import java.util.concurrent.atomic.AtomicLong

class ArtistVideoCatalogViewModel : ViewModel() {
    private val items = MutableStateFlow<List<VideoHubItem>>(emptyList())
    val videos = items.asStateFlow()
    private val failed = MutableStateFlow(false)
    val loadFailed = failed.asStateFlow()
    private val loading = MutableStateFlow(true)
    val isLoading = loading.asStateFlow()
    private val service = VideoHubService()
    private var stop: (() -> Unit)? = null
    private val generation = AtomicLong()
    init { reload() }

    fun reload() {
        val request = generation.incrementAndGet()
        stop?.invoke()
        loading.value = true
        failed.value = false
        stop = service.observeVideos(isAdmin = false) { result ->
            if (generation.get() != request) return@observeVideos
            loading.value = false
            failed.value = result.isFailure
            items.value = result.getOrDefault(emptyList()).filter { it.isPublic && it.isYouTubeSource }
        }
    }

    override fun onCleared() {
        generation.incrementAndGet()
        stop?.invoke()
        stop = null
    }

    companion object {
        fun key(value: String): String = Normalizer.normalize(value, Normalizer.Form.NFD)
            .replace(Regex("\\p{M}+"), "").lowercase(Locale.ROOT).filter { it.isLetterOrDigit() }

        fun artistKey(value: String): String = when (val name = key(value)) {
            "mave" -> "mave040"
            "dangu61" -> "dangu"
            "tangajoe" -> "tangajoe007"
            "ydnash" -> "yangdnash"
            else -> name
        }

        fun forArtist(videos: List<VideoHubItem>, artist: String): List<VideoHubItem> = videos
            .filter { video ->
                val credits = video.catalogArtists.ifEmpty {
                    listOf("MAVE040", "JANNO", "DANGU", "Tangajoe007", "NICMA MUSIC", "ThaDude", "Yang D.Nash", "Yang D. Nash", "Adnan", "J3rry", "J3r-ry")
                        .filter { alias -> Regex("(?<![A-Za-z0-9])${Regex.escape(alias)}(?![A-Za-z0-9])",
                            RegexOption.IGNORE_CASE).containsMatchIn(video.title) }
                }
                credits.any { artistKey(it) == artistKey(artist) }
            }
            .sortedWith(compareBy<VideoHubItem> { it.catalogFormat == "shorts" }
                .thenByDescending { it.createdAtMillis }.thenBy { it.id })
    }
}
