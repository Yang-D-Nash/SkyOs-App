package com.nash.skyos.ui.model

import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** Actual production admission state, shared vectors and fake effects. No ViewModel or SDK. */
class CartReviewSubmissionStateTest {
    @Test fun sharedStateScenarios() {
        val path = "scripts/tests/fixtures/cart-review-submission.json"
        val file = listOf(File(path), File("../$path")).firstOrNull(File::isFile) ?: error("Shared fixture missing")
        val fixture = Json.parseToJsonElement(file.readText()).jsonObject
        assertEquals(1, fixture.getValue("schemaVersion").jsonPrimitive.int)
        for (raw in fixture.getValue("scenarios").jsonArray) {
            val scenario = raw.jsonObject
            var state = CartReviewSubmissionState(scenario.getValue("context").jsonPrimitive.content)
            for ((index, step) in scenario.getValue("actions").jsonArray.withIndex()) {
                val action = step.jsonObject
                fun text(key: String) = action.getValue(key).jsonPrimitive.content
                val next = when (text("kind")) {
                    "start" -> state.start(text("attempt"))
                    "finish" -> state.finish(text("context"), text("attempt"), action.getValue("completed").jsonPrimitive.boolean)
                    "invalidate" -> state.invalidate()
                    "fresh" -> CartReviewSubmissionState(text("context"))
                    else -> error("Unknown action")
                }
                val label = "${scenario.getValue("id").jsonPrimitive.content}/$index"
                assertEquals(label, action.getValue("accepted").jsonPrimitive.boolean, next != null)
                state = next ?: state
                val expected = action.getValue("expected").jsonObject
                assertEquals(label, expected.getValue("phase").jsonPrimitive.content, state.phase.name.replaceFirstChar(Char::lowercase))
                assertEquals(label, expected.getValue("canConfirm").jsonPrimitive.boolean, state.canConfirm)
                assertEquals(label, expected.getValue("isSubmitting").jsonPrimitive.boolean, state.isSubmitting)
                assertEquals(label, expected.getValue("requiresReview").jsonPrimitive.boolean, state.requiresReview)
                assertEquals(label, expected.getValue("canDismiss").jsonPrimitive.boolean, state.canDismiss)
            }
        }
    }

    private class FakePorts(context: String) {
        var state = CartReviewSubmissionState(context)
        var requests = 0
        var handoffs = 0
        fun submit(attempt: String) {
            state.start(attempt)?.let { state = it; requests += 1 }
        }
        fun settle(context: String, attempt: String, completed: Boolean) {
            state.finish(context, attempt, completed)?.let { state = it; if (completed) handoffs += 1 }
        }
    }

    @Test fun doubleTapAndFailureNeverStartAnAutomaticRetry() {
        val ports = FakePorts("A/one")
        ports.submit("one"); ports.submit("two")
        assertEquals(1, ports.requests)
        assertFalse(ports.state.canDismiss)
        ports.settle("A/one", "one", false); ports.submit("three")
        assertEquals(1, ports.requests)
        assertEquals(0, ports.handoffs)
        assertTrue(ports.state.requiresReview && ports.state.canDismiss)
    }

    @Test fun reopeningOrCancellationRejectsOldHandoffs() {
        val ports = FakePorts("A/one")
        ports.submit("one")
        ports.state = ports.state.invalidate()
        ports.settle("A/one", "one", true)
        assertEquals(0, ports.handoffs)
        ports.state = CartReviewSubmissionState("A/two")
        ports.submit("two"); ports.settle("A/one", "one", true)
        assertTrue(ports.state.isSubmitting)
        assertEquals(0, ports.handoffs)
        ports.settle("A/two", "two", true); ports.settle("A/two", "two", true)
        assertEquals(1, ports.handoffs)
    }

    @Test fun sameAccountNameIsNotTheSameReviewLifetime() {
        var state = CartReviewSubmissionState("A/epoch1").start("same")!!
        assertTrue(state.isSubmitting)
        state = CartReviewSubmissionState("B/epoch2").start("same")!!
        assertNull(state.finish("A/epoch1", "same", true))
        state = CartReviewSubmissionState("A/epoch3").start("same")!!
        assertNull(state.finish("A/epoch1", "same", true))
        assertNull(state.finish("B/epoch2", "same", true))
        assertEquals(CartReviewSubmissionState.Phase.Completed, state.finish("A/epoch3", "same", true)!!.phase)
    }
}
