package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModelStore
import com.nash.skyos.model.music.MusicCatalogSource
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageCatalog
import com.nash.skyos.ui.model.defaultZweizweiMusicArtists
import com.skydown.shared.model.Track
import kotlin.coroutines.Continuation
import kotlin.coroutines.resume
import kotlin.coroutines.suspendCoroutine
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/** Actual state owner with in-memory inputs; no AppContainer, provider, media or navigation IO. */
@OptIn(ExperimentalCoroutinesApi::class)
class MusicViewModelStateTest {
    private val dispatcher = StandardTestDispatcher()
    private val stores = mutableListOf<ViewModelStore>()
    private val sources = mutableListOf<MemoryMusicCatalogSource>()

    @Before fun setMain() { Dispatchers.setMain(dispatcher) }

    @After fun clearOwners() {
        stores.forEach(ViewModelStore::clear)
        sources.forEach { it.finishPending() }
        dispatcher.scheduler.runCurrent()
        Dispatchers.resetMain()
    }

    @Test fun lateFirstAResponseCannotOverwriteNewAAfterAToBToA() = runTest(dispatcher) {
        val (model, source) = owner()
        runCurrent()
        source.succeed(0, emptyList())
        runCurrent()
        model.selectArtist("Artist A")
        runCurrent()
        model.selectArtist("Artist B")
        runCurrent()
        model.selectArtist("Artist A")
        runCurrent()

        source.succeed(3, listOf(track(30, "Current A")))
        runCurrent()
        source.succeed(1, listOf(track(10, "Stale A")))
        source.fail(2, "Stale B failure")
        runCurrent()

        assertEquals("Artist A", model.uiState.value.selectedArtist)
        assertEquals(listOf(30), model.uiState.value.tracks.map { it.trackId })
        assertNull(model.uiState.value.errorMessage)
        assertFalse(model.uiState.value.isLoading)
    }

    @Test fun cancelledSameArtistFailureCannotReplaceSuccessfulExplicitRetry() = runTest(dispatcher) {
        val (model, source) = owner()
        runCurrent()
        model.selectArtist(model.uiState.value.selectedArtist)
        runCurrent()
        assertEquals(2, source.requests.size)

        source.succeed(1, listOf(track(2, "Retried song")))
        runCurrent()
        source.fail(0, "Late original error")
        runCurrent()

        assertEquals("JANNO", model.uiState.value.selectedArtist)
        assertEquals(2, model.uiState.value.tracks.single().trackId)
        assertNull(model.uiState.value.errorMessage)
        assertFalse(model.uiState.value.isLoading)
    }

    @Test fun pageRefreshCannotReplaceCustomSelectionOrItsLoadedSongs() = runTest(dispatcher) {
        val (model, source) = owner()
        runCurrent()
        model.selectArtist("Custom Artist")
        assertTrue(model.uiState.value.availableArtists.contains("Custom Artist"))
        runCurrent()
        source.succeed(1, listOf(track(4, "Custom release")))
        runCurrent()

        source.artistNames.value = listOf("MAVE040", "New Artist")
        runCurrent()
        source.artistNames.value = emptyList()
        runCurrent()

        assertEquals("Custom Artist", model.uiState.value.selectedArtist)
        assertEquals(4, model.uiState.value.tracks.single().trackId)
        assertTrue(model.uiState.value.availableArtists.contains("Custom Artist"))
        assertEquals(2, source.requests.size)
    }

    @Test fun renameDuringPendingLoadKeepsOneCatalogEntryAndRejectsTheLateOldSelection() = runTest(dispatcher) {
        val (model, source) = owner()
        runCurrent()
        source.catalogPages = listOf(ArtistPageUi("zweizwei-janno", ArtistPageBrand.Zweizwei, "New Name",
            catalogArtistNames = listOf("JANNO", "New Name")))
        source.artistNames.value = listOf("New Name")
        runCurrent()
        assertEquals("New Name", model.uiState.value.selectedArtist)
        assertFalse(model.uiState.value.availableArtists.contains("JANNO"))
        assertEquals(1, model.uiState.value.availableArtists.count { it == "New Name" })
        assertEquals(listOf("JANNO", "New Name"), source.requests.map { it.artist })
        source.succeed(1, listOf(track(20, "Current song")))
        runCurrent()
        source.succeed(0, listOf(track(10, "Old callback")))
        runCurrent()
        assertEquals(20, model.uiState.value.tracks.single().trackId)
        assertFalse(model.uiState.value.isLoading)
    }

    @Test fun failureKeepsFocusedArtistAndExplicitRetryRecoversIt() = runTest(dispatcher) {
        val (model, source) = owner()
        runCurrent()
        model.selectArtist("Custom Artist")
        runCurrent()
        source.fail(1, "Offline for this selection")
        runCurrent()
        source.artistNames.value = listOf("JANNO")
        runCurrent()

        assertEquals("Custom Artist", model.uiState.value.selectedArtist)
        assertEquals("Offline for this selection", model.uiState.value.errorMessage)
        assertFalse(model.uiState.value.isLoading)
        assertTrue(model.uiState.value.tracks.isEmpty())

        model.selectArtist(model.uiState.value.selectedArtist)
        assertEquals("Custom Artist", model.uiState.value.selectedArtist)
        assertTrue(model.uiState.value.isLoading)
        assertNull(model.uiState.value.errorMessage)
        runCurrent()
        source.succeed(2, listOf(track(7, "Recovered release")))
        runCurrent()
        assertEquals("Custom Artist", model.uiState.value.selectedArtist)
        assertEquals(7, model.uiState.value.tracks.single().trackId)
        assertFalse(model.uiState.value.isLoading)
    }

    @Test fun initialConnectionEmissionDoesNotStartDuplicateFetch() = runTest(dispatcher) {
        val (model, source) = owner()
        runCurrent()
        assertEquals(1, source.requests.size)
        source.succeed(0, emptyList())
        runCurrent()
        assertEquals(1, source.requests.size)

        source.spotifyConnected.value = true
        runCurrent()
        assertTrue(model.uiState.value.isSpotifyConnected)
        assertEquals(2, source.requests.size)
        assertEquals("JANNO", source.requests.last().artist)
    }

    @Test fun blankSelectionDoesNotDiscardCurrentContextOrStartFetch() = runTest(dispatcher) {
        val (model, source) = owner()
        runCurrent()
        source.succeed(0, listOf(track(8, "Current release")))
        runCurrent()
        val before = model.uiState.value
        model.selectArtist(" \n ")
        runCurrent()
        assertEquals(before, model.uiState.value)
        assertEquals(1, source.requests.size)
    }

    @Test fun clearedOwnerRejectsNonCooperativePendingCompletion() = runTest(dispatcher) {
        val (model, source) = owner()
        runCurrent()
        val before = model.uiState.value
        stores.single().clear()
        source.succeed(0, listOf(track(9, "Too late")))
        runCurrent()
        assertEquals(before, model.uiState.value)
    }

    private fun owner(): Pair<MusicViewModel, MemoryMusicCatalogSource> {
        val source = MemoryMusicCatalogSource().also(sources::add)
        val model = MusicViewModel(source)
        ViewModelStore().also { it.put("music", model); stores.add(it) }
        return model to source
    }

    private fun track(id: Int, title: String) = Track(trackId = id, artistId = 1, trackName = title)

    private class MemoryMusicCatalogSource : MusicCatalogSource {
        override val artistNames = MutableStateFlow<List<String>>(emptyList())
        override val spotifyConnected = MutableStateFlow(false)
        val requests = mutableListOf<Request>()
        var catalogPages: List<ArtistPageUi>? = null
        override fun artistOptions(names: List<String>): List<String> =
            catalogPages?.let { ArtistPageCatalog.options(it, defaultZweizweiMusicArtists) } ?: names
        override fun displayArtistName(artist: String): String =
            catalogPages?.let { ArtistPageCatalog.resolve(it, artist)?.artistName } ?: artist

        // Intentionally ignores cancellation, like a provider callback arriving after teardown.
        override suspend fun fetchTracks(artist: String): Result<List<Track>> = suspendCoroutine { continuation ->
            requests.add(Request(artist, continuation))
        }

        override fun disconnectSpotify() { spotifyConnected.value = false }
        override fun clearSpotifyError() = Unit

        fun succeed(index: Int, tracks: List<Track>) = requests[index].complete(Result.success(tracks))
        fun fail(index: Int, message: String) = requests[index].complete(Result.failure(IllegalStateException(message)))
        fun finishPending() = requests.filter { !it.completed }.forEach {
            it.complete(Result.failure(CancellationException("Test owner cleared")))
        }

        class Request(val artist: String, private val continuation: Continuation<Result<List<Track>>>) {
            var completed = false
                private set

            fun complete(result: Result<List<Track>>) {
                check(!completed)
                completed = true
                continuation.resume(result)
            }
        }
    }
}
