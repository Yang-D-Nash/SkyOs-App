package com.nash.skyos.ui.model

import com.skydown.shared.model.Track
import java.net.URI
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/** Identity includes the provider, credited artist and exact preview source; Int hashes alone are not IDs. */
data class MusicPreviewIdentity(val track: String, val artist: String, val source: String) {
    companion object {
        fun of(track: Track): MusicPreviewIdentity = MusicPreviewIdentity(
            track.spotifyTrackId?.takeIf(String::isNotBlank)?.let { "spotify:$it" } ?: "catalog:${track.trackId}",
            track.spotifyArtistId?.takeIf(String::isNotBlank)?.let { "spotify:$it" }
                ?: track.artistId.takeIf { it > 0 }?.let { "catalog:$it" }
                ?: "unresolved-credit:${track.artistName.orEmpty().trim()}",
            track.previewUrl.orEmpty().trim(),
        )
        fun hasPreview(track: Track): Boolean = runCatching {
            val uri = URI(track.previewUrl.orEmpty().trim())
            uri.scheme.equals("https", ignoreCase = true) && !uri.host.isNullOrBlank() && uri.userInfo == null
        }.getOrDefault(false)
    }
}

enum class MusicPreviewPhase { Empty, Loading, Playing, Paused, Failed }

/** Exact public navigation contract; no URL/name/substring inference authorizes hidden playback. */
object MusicPreviewRootPolicy {
    fun isMediaRoot(route: String?, shellVisible: Boolean): Boolean =
        shellVisible && (route == "home" || route == "music")
}

data class MusicPreviewSessionState(
    val track: Track? = null,
    val identity: MusicPreviewIdentity? = null,
    /** Supplied by a verified route/selection, never inferred through fuzzy artist-name matching. */
    val artistScope: String? = null,
    val phase: MusicPreviewPhase = MusicPreviewPhase.Empty,
    val positionMillis: Long = 0,
) {
    fun isTrack(candidate: Track): Boolean = identity == MusicPreviewIdentity.of(candidate)
    fun belongsTo(artist: String, tracks: List<Track> = emptyList()): Boolean =
        track != null && (artistScope?.let { musicArtistKey(it) == musicArtistKey(artist) } == true ||
            tracks.any(::isTrack))
    val active: Boolean get() = phase == MusicPreviewPhase.Loading || phase == MusicPreviewPhase.Playing
}

sealed interface MusicPreviewEvent {
    data object Loading : MusicPreviewEvent
    data object Playing : MusicPreviewEvent
    data object Paused : MusicPreviewEvent
    data object Failed : MusicPreviewEvent
    data object Ended : MusicPreviewEvent
}

/** Platform adapter. A new observation detaches the previous one; pause never clears the media item. */
interface MusicPreviewTransport {
    fun start(identity: MusicPreviewIdentity, positionMillis: Long, observer: (MusicPreviewEvent) -> Unit)
    fun resume(observer: (MusicPreviewEvent) -> Unit)
    fun pause()
    fun positionMillis(): Long
    fun retains(identity: MusicPreviewIdentity): Boolean
    fun clear()
    fun close()
}

/** In-memory foreground session. Views borrow this owner; navigation and list disposal do not end it. */
class MusicPreviewSession(private val transport: MusicPreviewTransport,
    private val currentAccountGeneration: (() -> Long)? = null) {
    private val mutableState = MutableStateFlow(MusicPreviewSessionState())
    val state: StateFlow<MusicPreviewSessionState> = mutableState.asStateFlow()
    private var generation = 0L
    private var accountGeneration: Long? = null
    private var preparedIdentity: MusicPreviewIdentity? = null
    private var foreground = true
    private var mediaRootVisible = true
    private val artistPresentation = ArtistMediaPreviewGate()
    private val canPlay: Boolean get() = foreground && artistPresentation.allows(mediaRootVisible)
    private var closed = false

    fun bindAccount(generation: Long) {
        val current = currentAccountGeneration?.invoke() ?: generation
        if (accountGeneration != null && accountGeneration != current) { artistPresentation.reset(); clear() }
        accountGeneration = current
    }

    private fun isCurrentAccount(): Boolean {
        val current = currentAccountGeneration?.invoke() ?: return true
        if (accountGeneration == null) { accountGeneration = current; return true }
        if (accountGeneration == current) return true
        bindAccount(current)
        return false
    }

    /** Explicit work navigation may select metadata, but does not prepare/download or autoplay. */
    fun select(track: Track, artistScope: String? = null) {
        if (closed || !isCurrentAccount() || !canPlay) return
        if (state.value.isTrack(track)) {
            mutableState.value = state.value.copy(track = track, artistScope = artistScope ?: state.value.artistScope)
            return
        }
        generation++
        transport.pause()
        transport.clear()
        preparedIdentity = null
        mutableState.value = MusicPreviewSessionState(track, MusicPreviewIdentity.of(track), artistScope,
            MusicPreviewPhase.Paused)
    }

    fun toggle(track: Track, artistScope: String? = null) {
        if (closed || !isCurrentAccount() || !canPlay || !MusicPreviewIdentity.hasPreview(track)) return
        val same = state.value.isTrack(track)
        if (same && state.value.active) { pause(); return }
        if (!same) select(track, artistScope)
        else mutableState.value = state.value.copy(track = track, artistScope = artistScope ?: state.value.artistScope)
        val previous = state.value
        val identity = previous.identity ?: return
        val attempt = ++generation
        val observer: (MusicPreviewEvent) -> Unit = { event -> accept(attempt, identity, event) }
        mutableState.value = previous.copy(phase = MusicPreviewPhase.Loading)
        try {
            if (preparedIdentity == identity && previous.phase == MusicPreviewPhase.Paused && transport.retains(identity)) {
                transport.resume(observer)
            } else {
                preparedIdentity = identity
                transport.start(identity, previous.positionMillis, observer)
            }
        } catch (_: Exception) { accept(attempt, identity, MusicPreviewEvent.Failed) }
    }

    /** Video, external targets, interruption and background all pause without losing selection/position. */
    fun pause() {
        if (closed || !isCurrentAccount()) return
        generation++ // queued callbacks from the old request cannot restart or rewrite this state
        val previous = state.value
        val capturePosition = previous.active && preparedIdentity == previous.identity && previous.identity?.let(transport::retains) == true
        val position = if (capturePosition) transport.positionMillis().coerceAtLeast(0) else previous.positionMillis
        transport.pause()
        if (previous.track != null) mutableState.value = previous.copy(
            phase = if (previous.phase == MusicPreviewPhase.Failed) MusicPreviewPhase.Failed else MusicPreviewPhase.Paused,
            positionMillis = position,
        )
    }

    fun setForeground(value: Boolean) {
        if (foreground == value) return
        foreground = value
        if (!value) pause()
        // Becoming visible never resumes audio.
    }

    fun setMediaRootVisible(value: Boolean) {
        if (mediaRootVisible == value) return
        val wasAllowed = canPlay
        mediaRootVisible = value
        if (wasAllowed && !canPlay) pause()
        // Returning to Home/Music retains context, but is never a play command.
    }

    fun beginArtistPresentation(id: String) {
        if (!closed && isCurrentAccount()) artistPresentation.begin(id)
    }

    fun endArtistPresentation(id: String) {
        if (artistPresentation.end(id) && !artistPresentation.allows(mediaRootVisible)) pause()
    }

    private fun accept(attempt: Long, identity: MusicPreviewIdentity, event: MusicPreviewEvent) {
        if (closed || !isCurrentAccount() || !canPlay || attempt != generation || state.value.identity != identity) return
        when (event) {
            MusicPreviewEvent.Ended -> clear()
            MusicPreviewEvent.Paused -> pause()
            MusicPreviewEvent.Failed -> {
                val position = transport.positionMillis().coerceAtLeast(0)
                generation++
                transport.pause()
                mutableState.value = state.value.copy(phase = MusicPreviewPhase.Failed, positionMillis = position)
            }
            else -> if (foreground) mutableState.value = state.value.copy(phase = when (event) {
                MusicPreviewEvent.Playing -> MusicPreviewPhase.Playing
                else -> MusicPreviewPhase.Loading
            })
        }
    }

    fun clear() {
        if (closed) return
        generation++
        transport.clear()
        preparedIdentity = null
        mutableState.value = MusicPreviewSessionState()
    }

    fun close() {
        if (closed) return
        clear()
        artistPresentation.reset()
        closed = true
        transport.close()
    }
}
