package com.nash.skyos.ui.model

import com.skydown.shared.model.Track
import java.io.File
import java.util.Locale
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.long
import org.junit.Assert.assertEquals
import org.junit.Test

/** Shared 94-transition vectors exercise the real session, not a duplicate state machine. */
class SongVideoPreviewFixtureTest {
    @Test fun commonSongVideoHandoffsPreserveExactWorkMetadataAndStableCheckpoints() {
        val path = "scripts/tests/fixtures/song-video-preview-handoff.json"
        val file = listOf(File(path), File("../$path")).firstOrNull(File::isFile) ?: error("Shared fixture missing")
        val fixture = Json.parseToJsonElement(file.readText()).jsonObject
        val tracks = fixture.getValue("tracks").jsonObject.mapValues { (_, raw) -> raw.jsonObject.let { data ->
            Track(data.getValue("trackID").jsonPrimitive.int, data.getValue("artistID").jsonPrimitive.int,
                spotifyTrackId = data.string("spotifyTrackID"), spotifyArtistId = data.string("spotifyArtistID"),
                artistName = data.string("artistName"), trackName = data.string("title"), previewUrl = data.string("url")) } }
        var transitions = 0
        assertEquals(9, fixture.getValue("scenarios").jsonArray.size)
        for (rawScenario in fixture.getValue("scenarios").jsonArray) {
            val scenario = rawScenario.jsonObject
            var epoch = 1L
            val transport = HandoffTransport()
            val session = MusicPreviewSession(transport) { epoch }
            session.bindAccount(epoch)
            for (rawAction in scenario.getValue("actions").jsonArray) {
                val action = rawAction.jsonObject
                when (action.string("kind")) {
                    "play" -> session.toggle(tracks.getValue(action.string("track")), action["artist"]?.jsonPrimitive?.content)
                    "event" -> {
                        action["positionMillis"]?.let { transport.position = it.jsonPrimitive.long }
                        val event = when (action.string("event")) {
                            "playing" -> MusicPreviewEvent.Playing
                            "waiting" -> MusicPreviewEvent.Loading
                            "failed" -> MusicPreviewEvent.Failed
                            "ended" -> MusicPreviewEvent.Ended
                            "interrupted" -> MusicPreviewEvent.Paused
                            else -> error("Unknown event")
                        }
                        val index = action["callbackIndex"]?.jsonPrimitive?.int ?: transport.callbacks.lastIndex
                        transport.callbacks[index](event)
                    }
                    "setPosition" -> transport.position = action.getValue("positionMillis").jsonPrimitive.long
                    "pause" -> session.pause()
                    "dropTransport" -> { transport.retained = null; transport.position = 0 }
                    "return" -> { session.setForeground(true); session.setMediaRootVisible(true) }
                    "foreground" -> session.setForeground(action.getValue("value").jsonPrimitive.boolean)
                    "rootVisible" -> session.setMediaRootVisible(action.getValue("value").jsonPrimitive.boolean)
                    "beginArtist" -> session.beginArtistPresentation(action.string("id"))
                    "endArtist" -> session.endArtistPresentation(action.string("id"))
                    "account" -> { epoch = action.getValue("epoch").jsonPrimitive.long; session.bindAccount(epoch) }
                    else -> error("Unknown action")
                }
                val expected = action.getValue("expected").jsonObject
                val context = "${scenario.string("id")}/${transitions++}/${action.string("kind")}"
                assertEquals(context, expected.string("phase"), session.state.value.phase.name.lowercase(Locale.ROOT))
                val expectedTrack = expected["track"]?.takeUnless { it == JsonNull }?.jsonPrimitive?.content?.let(tracks::getValue)
                assertEquals(context, expectedTrack, session.state.value.track)
                expected["positionMillis"]?.let { assertEquals(context, it.jsonPrimitive.long, session.state.value.positionMillis) }
                expected["loads"]?.let { assertEquals(context, it.jsonPrimitive.int, transport.starts) }
                expected["resumes"]?.let { assertEquals(context, it.jsonPrimitive.int, transport.resumes) }
                expected["lastStartMillis"]?.let { assertEquals(context, it.jsonPrimitive.long, transport.lastStartMillis) }
            }
        }
        assertEquals(94, transitions)
    }
    private fun JsonObject.string(key: String): String = this[key]?.jsonPrimitive?.content.orEmpty()
}
