package com.nash.skyos.ui.model

import java.io.File
import java.util.Locale
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.double
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.long
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class YouTubePlaybackFixtureTest {
    @Test fun sharedVectorsExerciseActualBoundedCheckpoint() {
        val path = "scripts/tests/fixtures/youtube-playback-resume.json"
        val file = listOf(File(path), File("../$path")).firstOrNull(File::isFile) ?: error("Missing shared fixture")
        val scenarios = Json.parseToJsonElement(file.readText()).jsonObject.getValue("scenarios").jsonArray
        assertEquals(8, scenarios.size)
        var transitions = 0
        for (scenarioRaw in scenarios) {
            val scenario = scenarioRaw.jsonObject
            val checkpoint = YouTubePlaybackCheckpoint()
            val leases = mutableMapOf<String, YouTubePlaybackCheckpoint.Lease>()
            for (actionRaw in scenario.getValue("actions").jsonArray) {
                val action = actionRaw.jsonObject
                val context = "${scenario.string("id")}/${transitions++}/${action.string("kind")}"
                var accepted: Boolean? = null
                var began: YouTubePlaybackCheckpoint.Lease? = null
                when (action.string("kind")) {
                    "begin" -> {
                        began = checkpoint.begin(action.string("videoID"), action.string("token"))
                        accepted = began != null
                        began?.let { leases[action.string("lease")] = it }
                    }
                    "receive" -> accepted = checkpoint.receive(YouTubePlaybackCheckpoint.Sample(
                        action.getValue("sequence").jsonPrimitive.long,
                        YouTubePlaybackCheckpoint.State.entries.single { it.name.lowercase(Locale.ROOT) == action.string("state") },
                        action.time("seconds"), action.time("duration")), leases.getValue(action.string("lease")))
                    "close" -> checkpoint.close(leases.getValue(action.string("lease")))
                    "reset" -> checkpoint.reset()
                    else -> error("Unknown fixture action")
                }
                action["expectedAccepted"]?.let { assertEquals(context, it.jsonPrimitive.boolean, accepted) }
                action["expectedStart"]?.let { assertEquals(context, it.jsonPrimitive.double, checkNotNull(began).startSeconds, 0.0) }
                action["expectedCount"]?.let { assertEquals(context, it.jsonPrimitive.int, checkpoint.count) }
                action["expectedSaved"]?.jsonObject?.forEach { (id, value) ->
                    if (value == JsonNull) assertNull(context, checkpoint.savedPosition(id))
                    else assertEquals(context, value.jsonPrimitive.double, checkNotNull(checkpoint.savedPosition(id)), 0.0)
                }
                action["expectedCurrent"]?.jsonObject?.forEach { (name, value) ->
                    assertEquals(context, value.jsonPrimitive.boolean, checkpoint.isCurrent(leases.getValue(name)))
                }
                action["epochAfter"]?.let { assertTrue(context, checkNotNull(began).epoch > leases.getValue(it.jsonPrimitive.content).epoch) }
            }
        }
        assertTrue("All shared transitions executed", transitions > 100)
    }
    private fun JsonObject.string(key: String) = this[key]?.jsonPrimitive?.content.orEmpty()
    private fun JsonObject.time(key: String): Double? = when (string("${key}Special")) {
        "nan" -> Double.NaN
        "infinity" -> Double.POSITIVE_INFINITY
        "negative-infinity" -> Double.NEGATIVE_INFINITY
        else -> this[key]?.takeUnless { it == JsonNull }?.jsonPrimitive?.double
    }
}
