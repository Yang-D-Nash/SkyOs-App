package com.nash.skyos.productivity

import java.io.IOException
import java.time.Instant
import java.util.TimeZone
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.async
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ReminderCreationControllerTest {
    private val a = ReminderCreationSession("A", 1)

    @Test fun closesOnlyAfterAcknowledgementAndRejectsDoubleTap() = runTest {
        val gate = CompletableDeferred<Unit>(); var calls = 0
        val controller = ReminderCreationController({ a }, { calls++; gate.await() }, clock = { 0 })
        val first = async(start = CoroutineStart.UNDISPATCHED) { controller.create(a, "Name", 60000, "UTC") }
        assertTrue(controller.state.value.saving)
        assertFalse(controller.create(a, "Name", 60000, "UTC"))
        assertEquals(1, calls)
        gate.complete(Unit)
        assertTrue(first.await()); assertFalse(controller.state.value.saving)
    }

    @Test fun failedWriteKeepsStableIdForExplicitRetry() = runTest {
        val seen = mutableListOf<ReminderSubmission>(); var fail = true
        val controller = ReminderCreationController({ a }, { seen += it; if (fail) throw IOException() }, clock = { 0 })
        assertFalse(controller.create(a, " Name ", 60000, "UTC"))
        assertEquals(ReminderCreationError.NotConfirmed, controller.state.value.error)
        fail = false
        assertTrue(controller.create(a, "Name", 60000, "UTC"))
        assertEquals(seen.first().id, seen.last().id)
        assertEquals("Name", seen.last().title)
    }

    @Test fun changedPayloadGetsAnotherId() = runTest {
        val seen = mutableListOf<ReminderSubmission>()
        val controller = ReminderCreationController({ a }, { seen += it; throw IOException() }, clock = { 0 })
        controller.create(a, "First", 60000, "UTC"); controller.create(a, "Second", 60000, "UTC")
        assertNotEquals(seen[0].id, seen[1].id)
    }

    @Test fun invalidDateAndOverlongTitleNeverDispatch() = runTest {
        var writes = 0
        val controller = ReminderCreationController({ a }, { writes++ }, clock = { 1000 })
        assertFalse(controller.create(a, "Name", 1000, "UTC"))
        assertFalse(controller.create(a, "x".repeat(181), 60000, "UTC"))
        assertFalse(controller.create(a, "  ", 60000, "UTC"))
        assertEquals(0, writes)
    }

    @Test fun staleDispatchAndLateABAResultAreRejected() = runTest {
        var session = a; var notifications = 0
        val gate = CompletableDeferred<Unit>()
        val controller = ReminderCreationController({ session }, { gate.await() }, { notifications++ }, clock = { 0 })
        val first = async(start = CoroutineStart.UNDISPATCHED) { controller.create(a, "Name", 60000, "UTC") }
        session = ReminderCreationSession("B", 2); controller.reset()
        session = ReminderCreationSession("A", 3); controller.reset()
        assertFalse(controller.create(a, "Old", 60000, "UTC"))
        gate.complete(Unit)
        assertFalse(first.await()); assertEquals(0, notifications)
        assertEquals(ReminderCreationState(), controller.state.value)
    }

    @Test fun oldFailureCannotReplaceNewSavingState() = runTest {
        var session = a; val old = CompletableDeferred<Unit>(); val fresh = CompletableDeferred<Unit>()
        val controller = ReminderCreationController({ session }, { if (it.session == a) { old.await(); throw IOException() } else fresh.await() }, clock = { 0 })
        val first = async(start = CoroutineStart.UNDISPATCHED) { controller.create(a, "A", 60000, "UTC") }
        session = ReminderCreationSession("B", 2); controller.reset()
        val second = async(start = CoroutineStart.UNDISPATCHED) { controller.create(session, "B", 60000, "UTC") }
        old.complete(Unit); assertFalse(first.await()); assertTrue(controller.state.value.saving)
        assertNull(controller.state.value.error)
        fresh.complete(Unit); assertTrue(second.await())
    }

    @Test fun notificationFailureDoesNotTurnStoredReminderIntoFailedWrite() = runTest {
        val controller = ReminderCreationController({ a }, {}, { throw IOException() }, clock = { 0 })
        assertTrue(controller.create(a, "Name", 60000, "UTC")); assertNull(controller.state.value.error)
    }

    @Test fun calendarPreservesSelectedDayAndLocalTimeWestOfUtc() {
        val zone = TimeZone.getTimeZone("America/New_York")
        val start = Instant.parse("2026-11-01T21:45:31Z").toEpochMilli()
        val day = Instant.parse("2026-11-02T00:00:00Z").toEpochMilli()
        assertEquals(Instant.parse("2026-11-01T00:00:00Z").toEpochMilli(), ReminderDateSelection.initialDay(start, zone))
        assertEquals(Instant.parse("2026-11-02T21:45:00Z").toEpochMilli(), ReminderDateSelection.applyingDay(start, day, zone))
    }

    @Test fun calendarPreservesSelectedDayEastOfUtc() {
        val zone = TimeZone.getTimeZone("Pacific/Kiritimati")
        val start = Instant.parse("2026-11-01T10:30:00Z").toEpochMilli()
        assertEquals(Instant.parse("2026-11-02T00:00:00Z").toEpochMilli(), ReminderDateSelection.initialDay(start, zone))
        val selected = Instant.parse("2026-11-03T00:00:00Z").toEpochMilli()
        assertEquals(Instant.parse("2026-11-02T10:30:00Z").toEpochMilli(), ReminderDateSelection.applyingDay(start, selected, zone))
    }
}
