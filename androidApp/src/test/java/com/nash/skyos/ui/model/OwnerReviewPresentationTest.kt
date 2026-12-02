package com.nash.skyos.ui.model

import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.booleanOrNull
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class OwnerReviewPresentationTest {
    private fun fixture(): JsonObject {
        val path = sequenceOf(File("scripts/tests/fixtures/owner-review-presentation.json"), File("../scripts/tests/fixtures/owner-review-presentation.json"))
            .first(File::exists)
        return Json.parseToJsonElement(path.readText()).jsonObject
    }
    @Test fun sharedSearchAndUnknownStatusVectorsMatchNativePolicy() {
        val fixture = fixture()
        val records = fixture.getValue("records").jsonArray.map { value ->
            val row = value.jsonObject
            OwnerReviewRecord(row.getValue("id").jsonPrimitive.content,
                row.getValue("values").jsonObject.mapValues { it.value.jsonPrimitive.content }, row["mode"]?.jsonPrimitive?.booleanOrNull)
        }
        fixture.getValue("searches").jsonArray.forEach { value ->
            val row = value.jsonObject
            val actual = records.filter { it.matches(row.getValue("query").jsonPrimitive.content,
                row.getValue("environment").jsonPrimitive.content, row.getValue("projectOutbox").jsonPrimitive.boolean) }.map { it.id }
            assertEquals(row.getValue("ids").jsonArray.map { it.jsonPrimitive.content }, actual)
        }
        for ((status, token) in fixture.getValue("outboxTokens").jsonObject) assertEquals(token.jsonPrimitive.content, OwnerReviewRecord("f", mapOf("status" to status), null).outboxToken)
        for ((reason, token) in fixture.getValue("reasonTokens").jsonObject) assertEquals(token.jsonPrimitive.content, OwnerReviewRecord("f", mapOf("reason" to reason), null).reasonToken)
        assertNull(records.last().text("status")); assertNull(records.last().text("eventType"))
    }
    @Test fun boundedPagesHandleEmptyShrinkingAndExtremeCounts() {
        for (total in listOf(-10, 0, 1, 6, 7, 13, Int.MAX_VALUE)) for (target in listOf(-10, 0, 1, 2, Int.MAX_VALUE)) {
            val window = OwnerReviewWindow().move(target, total)
            val range = window.visibleRange(total)
            assertTrue(window.page in 0 until window.pageCount(total))
            assertTrue(range.first >= 0 && range.last < maxOf(0, total))
            assertTrue(range.count() in 0..6)
            assertTrue(total <= 0 || !range.isEmpty())
        }
    }
    @Test fun filteringPreservesLoadedDisclosureButReloadPrunesRemovedRecords() {
        var window = OwnerReviewWindow().toggle("live").toggle("outbox").move(2, 13).move(0, 1)
        assertEquals(setOf("live", "outbox"), window.expanded)
        assertEquals(0, window.page)
        window = window.reconcile(listOf("live", "outbox"), 1)
        assertEquals(setOf("live", "outbox"), window.expanded)
        window = window.reconcile(listOf("outbox"), 0)
        assertEquals(setOf("outbox"), window.expanded); assertTrue(window.visibleRange(0).isEmpty())
        assertTrue(window.toggle("outbox").toggle("").expanded.isEmpty())
        val fresh = OwnerReviewWindow()
        assertTrue(fresh.expanded.isEmpty()); assertEquals(0, fresh.page)
    }
}
