package com.nash.skyos.ui.model

import com.nash.skyos.data.MediaPlaybackArbitrator
import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Test

class YouTubePlaybackActivityTest {
    @Test fun sharedVectorsExerciseActualNativeActivityPolicy() {
        val path = "scripts/tests/fixtures/youtube-playback-activity.json"
        val file = listOf(File(path), File("../$path")).firstOrNull(File::isFile) ?: error("Missing shared fixture")
        val scenarios = Json.parseToJsonElement(file.readText()).jsonObject.getValue("scenarios").jsonArray
        assertEquals(6, scenarios.size)
        var transitions = 0
        for (raw in scenarios) {
            val scenario = raw.jsonObject
            val activity = YouTubePlaybackActivity()
            for (rawAction in scenario.getValue("actions").jsonArray) {
                val action = rawAction.jsonObject
                val requestID = action["requestID"]?.takeUnless { it == JsonNull }?.jsonPrimitive?.content
                val state = action["state"]?.jsonPrimitive?.content?.let { value ->
                    YouTubePlaybackCheckpoint.State.entries.single { it.name.lowercase() == value }
                }
                val context = "${scenario["name"]}/$transitions"
                when (action.getValue("action").jsonPrimitive.content) {
                    "pause" -> activity.beginPause(checkNotNull(requestID))
                    "ack" -> assertEquals(context, action.getValue("acknowledged").jsonPrimitive.boolean,
                        activity.acknowledge(requestID, checkNotNull(state)))
                    "observe" -> {
                        assertEquals(context, action.getValue("accepts").jsonPrimitive.boolean, activity.accepts(checkNotNull(state)))
                        assertEquals(context, action.getValue("transition").jsonPrimitive.content,
                            activity.observeAccepted(state).name.lowercase())
                    }
                    else -> error("Unknown action")
                }
                assertEquals(context, action.getValue("active").jsonPrimitive.boolean, activity.isActive)
                assertEquals(context, action["pending"]?.takeUnless { it == JsonNull }?.jsonPrimitive?.content, activity.pendingRequestID)
                transitions++
            }
        }
        assertEquals(36, transitions)
    }

    @Test fun twoEmbeddedOwnersDoNotReclaimFromQueuedSamplesAndResumeOnlyAfterCorrelatedPause() {
        val arbitration = MediaPlaybackArbitrator()
        val session = YouTubePlaybackSession { 1L }
        val first = MemoryOwner("AAAAAAAAAAA", session, arbitration)
        val second = MemoryOwner("BBBBBBBBBBB", session, arbitration)
        first.receive(1, YouTubePlaybackCheckpoint.State.Playing, 7.0)
        first.receive(2, YouTubePlaybackCheckpoint.State.Playing, 8.0)
        assertEquals(0, first.pauses)
        second.receive(1, YouTubePlaybackCheckpoint.State.Playing, 12.0)
        assertEquals(1, first.pauses)
        first.receive(3, YouTubePlaybackCheckpoint.State.Playing, 99.0)
        assertEquals(0, second.pauses)
        assertEquals(8.0, checkNotNull(session.savedPosition("AAAAAAAAAAA")), 0.0)
        first.receive(4, YouTubePlaybackCheckpoint.State.Paused, 8.5, "wrong")
        assertNotNull(first.activity.pendingRequestID)
        first.receive(5, YouTubePlaybackCheckpoint.State.Paused, 8.6, first.activity.pendingRequestID)
        assertNull(first.activity.pendingRequestID)
        first.receive(3, YouTubePlaybackCheckpoint.State.Playing, 99.0)
        assertEquals(0, second.pauses)
        first.receive(6, YouTubePlaybackCheckpoint.State.Playing, 8.7)
        assertEquals(1, second.pauses)
        first.registration.close(); second.registration.close()
    }

    @Test fun musicIntentPausesYouTubeWithoutStartingItOnReturnAndClosedHandlesCannotTakeOwnership() {
        val arbitration = MediaPlaybackArbitrator()
        val session = YouTubePlaybackSession { 1L }
        val video = MemoryOwner("AAAAAAAAAAA", session, arbitration)
        var musicPauses = 0
        val music = arbitration.register { musicPauses++ }
        video.receive(1, YouTubePlaybackCheckpoint.State.Playing, 4.0)
        music.activate()
        assertEquals(1, video.pauses)
        assertFalse(video.activity.isActive)
        video.receive(2, YouTubePlaybackCheckpoint.State.Playing, 90.0)
        assertEquals(0, musicPauses)
        video.receive(3, YouTubePlaybackCheckpoint.State.Paused, 4.5, video.activity.pendingRequestID)
        assertEquals(0, musicPauses)
        video.receive(4, YouTubePlaybackCheckpoint.State.Playing, 4.5)
        assertEquals(1, musicPauses)
        music.close(); music.activate()
        assertEquals(1, video.pauses)
        video.registration.close()
    }

    private class MemoryOwner(id: String, session: YouTubePlaybackSession, arbitration: MediaPlaybackArbitrator) {
        val activity = YouTubePlaybackActivity()
        private val lease = checkNotNull(session.begin(id, "$id-token"))
        private val observation = YouTubePlaybackObservation(session, lease)
        var pauses = 0
        val registration = arbitration.register { pauses++; activity.beginPause("$id-capture-$pauses") }
        fun receive(sequence: Long, state: YouTubePlaybackCheckpoint.State, seconds: Double, requestID: String? = null) {
            val message = YouTubePlaybackMessage(lease.token, lease.videoID,
                YouTubePlaybackCheckpoint.Sample(sequence, state, seconds), requestID)
            activity.acknowledge(requestID, state)
            if (!activity.accepts(state)) return
            if (observation.receive(message, true) !in setOf(YouTubePlaybackObservation.Outcome.Accepted,
                    YouTubePlaybackObservation.Outcome.Untracked)) return
            when (activity.observeAccepted(state)) {
                YouTubePlaybackActivity.Transition.Activate -> registration.activate()
                YouTubePlaybackActivity.Transition.Deactivate -> registration.deactivate()
                YouTubePlaybackActivity.Transition.None -> Unit
            }
        }
    }
}
