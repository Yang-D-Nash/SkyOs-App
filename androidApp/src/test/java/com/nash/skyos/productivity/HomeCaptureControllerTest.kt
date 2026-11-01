package com.nash.skyos.productivity

import java.io.IOException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.async
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class HomeCaptureControllerTest {
    private val a = ReminderCreationSession("A", 1)

    @Test fun waitsForAcknowledgementAndRejectsDoubleTap() = runTest {
        val gate = CompletableDeferred<Unit>(); var calls = 0
        val controller = HomeCaptureController({ a }, { calls++; gate.await() })
        val first = async(start = CoroutineStart.UNDISPATCHED) { controller.create(a, "tasks", "Title", "Detail", 100) }
        assertTrue(controller.state.value.saving)
        assertFalse(controller.create(a, "notes", "Note", "Content", null))
        assertEquals(1, calls)
        gate.complete(Unit)
        assertTrue(first.await()); assertFalse(controller.state.value.saving)
    }

    @Test fun failedNoteRetryRetainsIdPayloadAndExpiry() = runTest {
        val seen = mutableListOf<HomeCaptureRequest>(); var fail = true
        val controller = HomeCaptureController({ a }, { seen += it; if (fail) throw IOException() })
        assertFalse(controller.create(a, "notes", "Title", "Content", null))
        assertTrue(controller.state.value.failed)
        fail = false
        assertTrue(controller.create(a, "notes", "Title", "Content", null))
        assertEquals(seen[0], seen[1]); assertFalse(controller.state.value.failed)
    }

    @Test fun editedTaskGetsNewIntent() = runTest {
        val seen = mutableListOf<HomeCaptureRequest>()
        val controller = HomeCaptureController({ a }, { seen += it; throw IOException() })
        controller.create(a, "tasks", "Title", "Content", 100)
        controller.create(a, "tasks", "Title", "Content", 200)
        assertNotEquals(seen[0].id, seen[1].id)
        assertEquals(100L, seen[0].dueMillis)
    }

    @Test fun lateABACompletionCannotConfirmNewAccount() = runTest {
        var session = a
        val gate = CompletableDeferred<Unit>()
        val controller = HomeCaptureController({ session }, { gate.await() })
        val first = async(start = CoroutineStart.UNDISPATCHED) { controller.create(a, "tasks", "Title", "", null) }
        session = ReminderCreationSession("B", 2); controller.sessionChanged()
        session = ReminderCreationSession("A", 3); controller.sessionChanged()
        gate.complete(Unit)
        assertFalse(first.await()); assertFalse(controller.state.value.failed)
        assertFalse(controller.create(a, "tasks", "Old", "", null))
    }

    @Test fun lateFailureCannotOverwriteAnotherSave() = runTest {
        var session = a
        val old = CompletableDeferred<Unit>(); val fresh = CompletableDeferred<Unit>()
        val controller = HomeCaptureController({ session }, { if (it.session == a) old.await() else fresh.await() })
        val first = async(start = CoroutineStart.UNDISPATCHED) { controller.create(a, "notes", "Old", "", null) }
        session = ReminderCreationSession("B", 2); controller.sessionChanged()
        val second = async(start = CoroutineStart.UNDISPATCHED) { controller.create(session, "tasks", "New", "", null) }
        old.completeExceptionally(IOException())
        assertFalse(first.await()); assertTrue(controller.state.value.saving)
        assertEquals("tasks", controller.state.value.collection)
        fresh.complete(Unit); assertTrue(second.await())
    }

    @Test fun delayedSessionResetDoesNotEraseCurrentRequest() = runTest {
        val gate = CompletableDeferred<Unit>()
        val controller = HomeCaptureController({ a }, { gate.await() })
        val save = async(start = CoroutineStart.UNDISPATCHED) { controller.create(a, "notes", "Name", "", null) }
        controller.sessionChanged()
        assertTrue(controller.state.value.saving)
        gate.complete(Unit); assertTrue(save.await())
    }

    @Test fun cancellationUnlocksAndKeepsRetryReference() = runTest {
        val seen = mutableListOf<HomeCaptureRequest>(); var cancel = true
        val controller = HomeCaptureController({ a }, { seen += it; if (cancel) throw kotlinx.coroutines.CancellationException() })
        try { controller.create(a, "notes", "Name", "", null) } catch (_: kotlinx.coroutines.CancellationException) { }
        assertFalse(controller.state.value.saving)
        assertTrue(controller.state.value.failed)
        cancel = false
        assertTrue(controller.create(a, "notes", "Name", "", null))
        assertEquals(seen[0].id, seen[1].id)
    }

    @Test fun invalidTargetsAndMissingSessionNeverDispatch() = runTest {
        var calls = 0
        val controller = HomeCaptureController({ a }, { calls++ })
        assertFalse(controller.create(null, "notes", "Name", "", null))
        assertFalse(controller.create(a, "orders", "Name", "", null))
        assertFalse(controller.create(a, "tasks", " ", "", null))
        assertEquals(0, calls)
    }

    @Test fun signedOutSaveGetsFeedbackWithoutDispatch() = runTest {
        var calls = 0
        val controller = HomeCaptureController({ null }, { calls++ })
        assertFalse(controller.create(null, "notes", "Name", "", null))
        assertTrue(controller.state.value.failed)
        assertEquals("notes", controller.state.value.collection)
        assertEquals(0, calls)
    }
}
