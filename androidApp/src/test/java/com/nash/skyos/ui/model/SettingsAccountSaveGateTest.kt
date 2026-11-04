package com.nash.skyos.ui.model

import com.nash.skyos.data.AppSessionStore
import com.skydown.shared.model.User
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class SettingsAccountSaveGateTest {
    private fun user(id: String) = User(id = id, email = "$id@example.invalid", username = id, registrationDateEpochMillis = 0)
    @After fun clearSession() { AppSessionStore.update(null) }

    @Test fun duplicateTapCannotScheduleAnotherOperation() {
        val gate = SettingsAccountSaveGate()
        val first = requireNotNull(gate.begin(false, true))
        assertNull(gate.begin(false, true))
        assertTrue(gate.finish(first))
        assertNotNull(gate.begin(false, true))
    }

    @Test fun busyOrInvalidContextCannotBegin() {
        val gate = SettingsAccountSaveGate()
        assertNull(gate.begin(true, true))
        assertNull(gate.begin(false, false))
    }

    @Test fun lateOldAResultCannotPublishOrReleaseNewA() = runBlocking {
        val gate = SettingsAccountSaveGate()
        AppSessionStore.update(user("A"))
        val oldLease = requireNotNull(AppSessionStore.captureSession("A"))
        val oldAttempt = requireNotNull(gate.begin(false, true))
        val entered = CompletableDeferred<Unit>()
        val release = CompletableDeferred<Unit>()
        var published = false
        val old = launch {
            entered.complete(Unit); release.await()
            if (gate.accepts(oldAttempt, AppSessionStore.isCurrent(oldLease))) published = true
            gate.finish(oldAttempt)
        }
        entered.await()
        AppSessionStore.update(user("B")); gate.reset()
        AppSessionStore.update(user("A")); gate.reset()
        val newLease = requireNotNull(AppSessionStore.captureSession("A"))
        val newAttempt = requireNotNull(gate.begin(false, AppSessionStore.isCurrent(newLease)))
        release.complete(Unit); old.join()
        assertFalse(published)
        assertTrue(gate.accepts(newAttempt, AppSessionStore.isCurrent(newLease)))
        assertNull(gate.begin(false, true))
    }

    @Test fun finishedAttemptCannotReleaseAnotherAttempt() {
        val gate = SettingsAccountSaveGate()
        val attempt = requireNotNull(gate.begin(false, true))
        assertTrue(gate.accepts(attempt, true))
        assertTrue(gate.finish(attempt))
        val retry = requireNotNull(gate.begin(false, true))
        assertFalse(gate.finish(attempt))
        assertTrue(gate.accepts(retry, true))
    }
}
