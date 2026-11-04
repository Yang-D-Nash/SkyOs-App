package com.nash.skyos.ui.model

import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Test

/** Actual presentation policy with synthetic inputs, no Compose, database, player or accounts. */
class ArtistCatalogWorkspaceStateTest {
    @Test fun sharedScenariosUseTheProductionPolicy() {
        val path = "scripts/tests/fixtures/artist-catalog-workspace.json"
        val file = listOf(File(path), File("../$path")).firstOrNull(File::isFile) ?: error("Shared fixture missing")
        val original = file.readText()
        val fixture = Json.parseToJsonElement(original).jsonObject
        assertEquals(1, fixture.getValue("schemaVersion").jsonPrimitive.int)
        assertEquals(7, fixture.getValue("scenarios").jsonArray.size)
        var transitions = 0
        for (rawScenario in fixture.getValue("scenarios").jsonArray) {
            val scenario = rawScenario.jsonObject
            var state = ArtistCatalogWorkspaceState(scenario.string("contextID"))
            for ((index, rawAction) in scenario.getValue("actions").jsonArray.withIndex()) {
                val action = rawAction.jsonObject
                val kind = action.string("kind")
                val context = "${scenario.string("id")}/$index/$kind"
                state = when (kind) {
                    "observe" -> state // Real loading/error truth deliberately remains outside this policy.
                    "enter" -> state.enter(action.string("contextID"))
                    "select" -> state.select(ArtistCatalogPane.entries.single { it.rawValue == action.string("pane") })
                    "more" -> state.showMore(action.getValue("total").jsonPrimitive.int)
                    "fewer" -> state.showFewer()
                    "restore" -> ArtistCatalogWorkspaceState.restore(action.string("contextID"),
                        action.nullableString("paneRaw"), action.nullableInt("restoredLimit"))
                    else -> error("Unknown fixture operation: $kind")
                }
                val expected = action.getValue("expected").jsonObject
                assertEquals("$context/context", expected.string("contextID"), state.contextID)
                assertEquals("$context/pane", expected.string("pane"), state.pane.rawValue)
                assertEquals("$context/retained-limit", expected.getValue("trackLimit").jsonPrimitive.int, state.trackLimit)
                assertEquals("$context/visible-count", expected.getValue("visibleCount").jsonPrimitive.int,
                    state.visibleTrackCount(action.nullableInt("total") ?: scenario.getValue("defaultTotal").jsonPrimitive.int))
                transitions += 1
            }
        }
        assertEquals(41, transitions)
        assertEquals(original, file.readText())
    }

    @Test fun nativeIntegerBoundariesSaturateAndDoNotConsumeTheWindow() {
        var state = ArtistCatalogWorkspaceState.restore("native-boundary", "videos", Int.MAX_VALUE - 2)
        state = state.showMore(Int.MAX_VALUE)
        assertEquals(Int.MAX_VALUE, state.trackLimit)
        assertEquals(state, state.showMore(Int.MAX_VALUE))
        assertEquals(0, state.visibleTrackCount(Int.MIN_VALUE))
        assertEquals(state, state.showMore(Int.MIN_VALUE))
        assertEquals(4, state.showFewer().trackLimit)
        assertEquals(ArtistCatalogPane.Videos, state.showFewer().pane)
    }

    @Test fun defensiveRestorationRejectsUnknownPanesAndInvalidWindows() {
        for (raw in listOf(null, "songs", "videos", "unknown", "Videos")) {
            for (limit in listOf(null, Int.MIN_VALUE, -1, 0, 3, 4, 10, Int.MAX_VALUE)) {
                val state = ArtistCatalogWorkspaceState.restore("opaque:stable/page", raw, limit)
                assertEquals(if (raw == "videos") ArtistCatalogPane.Videos else ArtistCatalogPane.Songs, state.pane)
                assertEquals(limit?.takeIf { it >= 4 } ?: 4, state.trackLimit)
                assertEquals("opaque:stable/page", state.contextID)
            }
        }
    }

    @Test fun transitionsAreImmutableAndSamePaneContextIsIdempotent() {
        val original = ArtistCatalogWorkspaceState("artist-A")
        val changed = original.select(ArtistCatalogPane.Videos).showMore(20)
        assertEquals(ArtistCatalogPane.Songs, original.pane)
        assertEquals(4, original.trackLimit)
        assertEquals(changed, changed.select(ArtistCatalogPane.Videos).enter("artist-A"))
    }

    private fun JsonObject.string(key: String): String = getValue(key).jsonPrimitive.content
    private fun JsonObject.nullableString(key: String): String? = this[key]?.takeUnless { it == JsonNull }?.jsonPrimitive?.content
    private fun JsonObject.nullableInt(key: String): Int? = this[key]?.takeUnless { it == JsonNull }?.jsonPrimitive?.int
}
