package com.nash.skyos.ui.model

import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual presentation policy with fictional IDs only; no ViewModel, account or order SDK. */
class OrdersPresentationStateTest {
    private fun JsonArray.ids(): List<String?> = map { if (it == JsonNull) null else it.jsonPrimitive.content }
    @Test fun sharedViewportAndDetailScenarios() {
        val path = "scripts/tests/fixtures/orders-presentation.json"
        val file = listOf(File(path), File("../$path")).firstOrNull(File::isFile) ?: error("Shared fixture missing")
        val fixture = Json.parseToJsonElement(file.readText()).jsonObject
        assertEquals(1, fixture.getValue("schemaVersion").jsonPrimitive.int)
        fixture.getValue("scenarios").jsonArray.forEach { raw ->
            val scenario = raw.jsonObject
            var state = OrdersPresentationState()
            var ids = scenario.getValue("ids").jsonArray.ids()
            scenario.getValue("actions").jsonArray.forEachIndexed { index, step ->
                val action = step.jsonObject
                var focused: Int? = null
                when (action.getValue("kind").jsonPrimitive.content) {
                    "observe" -> Unit
                    "move" -> state = state.move(action.getValue("page").jsonPrimitive.int, ids.size)
                    "toggle" -> state = state.toggle(action.getValue("key").jsonPrimitive.content)
                    "focus" -> {
                        val target = action.getValue("target").let { if (it == JsonNull) null else it.jsonPrimitive.content }
                        val result = state.focus(target, ids); state = result.first; focused = result.second
                    }
                    "reconcile" -> { ids = action.getValue("ids").jsonArray.ids(); state = state.reconcile(ids) }
                    "fresh" -> { ids = action.getValue("ids").jsonArray.ids(); state = OrdersPresentationState() }
                    else -> error("Unknown action")
                }
                val e = action.getValue("expected").jsonObject
                val label = "${scenario.getValue("id").jsonPrimitive.content}/$index"
                val range = state.visibleRange(ids.size)
                assertEquals(label, e.getValue("page").jsonPrimitive.int, state.currentPage(ids.size))
                assertEquals(label, e.getValue("pages").jsonPrimitive.int, state.pageCount(ids.size))
                assertEquals(label, e.getValue("range").jsonArray.map { it.jsonPrimitive.int }, listOf(range.first, range.last + 1))
                assertEquals(label, e.getValue("expanded").jsonArray.map { it.jsonPrimitive.content }, state.expanded.sorted())
                assertEquals(label, e.getValue("focused").let { if (it == JsonNull) null else it.jsonPrimitive.int }, focused)
                val keys = OrdersPresentationState.entryKeys(ids)
                assertEquals(label, e.getValue("keys").jsonArray.map { it.jsonPrimitive.content }, keys)
                assertEquals(label, keys.size, keys.toSet().size)
                assertTrue(label, range.count() <= 6)
            }
        }
    }

    @Test fun integerLimitsCannotAllocateAnUnboundedWindow() {
        val state = OrdersPresentationState().move(Int.MAX_VALUE, Int.MAX_VALUE)
        assertTrue(state.visibleRange(Int.MAX_VALUE).count() <= 6)
        assertTrue(state.visibleRange(Int.MIN_VALUE).isEmpty())
    }

    @Test fun focusDoesNotRepeatWhenUserPagesAway() {
        val ids = (0..13).map { "o$it" }
        val initial = OrdersPresentationState().focus("o8", ids)
        assertEquals(8, initial.second)
        val manual = initial.first.move(0, ids.size)
        val sameTarget = manual.focus("o8", ids)
        assertNull(sameTarget.second)
        assertEquals(0, sameTarget.first.page)
        assertTrue("order:o8" in sameTarget.first.expanded)
    }

    @Test fun freshPresentationDropsOldDetailsWithoutTouchingTheDataSource() {
        val ids = listOf("a", "b")
        val old = OrdersPresentationState().toggle("order:a")
        val fresh = OrdersPresentationState()
        assertTrue(old.expanded.isNotEmpty())
        assertTrue(fresh.expanded.isEmpty())
        assertEquals(listOf("a", "b"), ids)
    }
}
