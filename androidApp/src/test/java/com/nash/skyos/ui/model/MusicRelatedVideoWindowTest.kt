package com.nash.skyos.ui.model

import java.io.File
import androidx.compose.runtime.saveable.SaverScope
import com.nash.skyos.ui.component.musicRelatedVideoWindowSaver
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual production window; shared vectors, never Compose, providers or accounts. */
class MusicRelatedVideoWindowTest {
    @Test fun sharedPresentationScenarios() {
        val path = "scripts/tests/fixtures/music-related-window.json"
        val file = listOf(File(path), File("../$path")).firstOrNull(File::isFile) ?: error("Shared fixture missing")
        val fixture = Json.parseToJsonElement(file.readText()).jsonObject
        assertEquals(1, fixture.getValue("schemaVersion").jsonPrimitive.int)
        for (raw in fixture.getValue("scenarios").jsonArray) {
            val scenario = raw.jsonObject
            var state = MusicRelatedVideoWindow.initial()
            for ((index, rawAction) in scenario.getValue("actions").jsonArray.withIndex()) {
                val action = rawAction.jsonObject
                val total = action.number("total")
                val selected = action["selectedIndex"]?.jsonPrimitive?.int
                state = when (action.text("kind")) {
                    "toggle" -> state.toggle(total, selected)
                    "enter" -> state.enter(total, selected)
                    "move" -> state.move(action.number("page"), total)
                    "restore" -> MusicRelatedVideoWindow.restore(action.getValue("expanded").jsonPrimitive.boolean, action.number("page"))
                    "reconcile" -> state.reconcile(action.strings("previous"), action.strings("current"))
                    "observe" -> state
                    else -> error("Unknown fixture action")
                }
                val expected = action.getValue("expected").jsonObject
                val context = "${scenario.text("id")}/$index"
                val range = state.visibleRange(total)
                assertEquals(context, expected.getValue("expanded").jsonPrimitive.boolean, state.expanded)
                assertEquals(context, expected.number("page"), state.currentPage(total))
                assertEquals(context, expected.number("pages"), state.pageCount(total))
                assertEquals(context, expected.getValue("range").jsonArray.map { it.jsonPrimitive.int }, listOf(range.first, range.last + 1))
                assertTrue(context, range.count() <= 3 && range.first >= 0 && range.last + 1 <= total.coerceAtLeast(0))
            }
        }
    }
    @Test fun nativeIntegerBoundsStaySmall() {
        val window = MusicRelatedVideoWindow.initial().move(Int.MAX_VALUE, Int.MAX_VALUE)
        assertTrue(window.visibleRange(Int.MAX_VALUE).count() <= 3)
        assertTrue(window.visibleRange(Int.MIN_VALUE).isEmpty())
    }
    @Test fun actualComposeSaverRestoresOnlySmallValuesAndHandlesMalformedRecords() {
        val saver = musicRelatedVideoWindowSaver()
        val scope = object : SaverScope { override fun canBeSaved(value: Any): Boolean = value is Boolean || value is Int }
        val state = MusicRelatedVideoWindow.initial().toggle(9, 7)
        val saved = with(saver) { scope.save(state) }
        assertEquals(listOf(true, 2), saved)
        assertEquals(state, saver.restore(checkNotNull(saved)))
        assertEquals(MusicRelatedVideoWindow.initial(), saver.restore(emptyList<Any>()))
        assertEquals(MusicRelatedVideoWindow.initial(), saver.restore(listOf("not-a-bool", "not-a-page")))
        assertEquals(MusicRelatedVideoWindow.initial(), saver.restore(listOf(true, -1)))
    }
    private fun JsonObject.text(key: String) = getValue(key).jsonPrimitive.content
    private fun JsonObject.number(key: String) = getValue(key).jsonPrimitive.int
    private fun JsonObject.strings(key: String) = getValue(key).jsonArray.map { it.jsonPrimitive.content }
}
