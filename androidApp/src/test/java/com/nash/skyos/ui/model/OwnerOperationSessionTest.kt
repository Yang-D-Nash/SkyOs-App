package com.nash.skyos.ui.model

import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.OwnerOperationSession
import com.skydown.shared.model.User
import java.io.IOException
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.async
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.ExperimentalCoroutinesApi
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class OwnerOperationSessionTest {
    private fun owner(id: String) = User(id = id, email = "$id@example.invalid", username = id,
        role = "owner", registrationDateEpochMillis = 0)
    @After fun clear() { AppSessionStore.update(null) }
    @Test fun staleReplyAfterABAIsCancelled() = runTest {
        val a = owner("A"); AppSessionStore.update(a)
        val session = OwnerOperationSession { "A" }
        val pending = CompletableDeferred<String>()
        val operation = async { runCatching { session.run { pending.await() } } }
        runCurrent()
        AppSessionStore.update(owner("B")); AppSessionStore.update(a)
        pending.complete("private result")
        assertTrue(operation.await().exceptionOrNull() is CancellationException)
    }
    @Test fun roleLossBetweenStepsBlocksSecondDispatch() = runTest {
        val a = owner("A"); AppSessionStore.update(a)
        val session = OwnerOperationSession { "A" }
        var roleWrites = 0; var profileWrites = 0
        session.run { roleWrites++ }
        AppSessionStore.update(a.copy(role = "user"))
        val result = runCatching { session.run { profileWrites++ } }
        assertTrue(result.exceptionOrNull() is CancellationException)
        assertEquals(1, roleWrites); assertEquals(0, profileWrites)
    }
    @Test fun metadataRefreshKeepsContextAndDoesNotRetryFailure() = runTest {
        val a = owner("A"); AppSessionStore.update(a)
        val session = OwnerOperationSession { "A" }
        AppSessionStore.update(a.copy(username = "New name"))
        assertEquals("valid", session.run { "valid" })
        var attempts = 0
        val result = runCatching { session.run { attempts++; throw IOException("uncertain outcome") } }
        assertTrue(result.exceptionOrNull() is IOException); assertEquals(1, attempts)
    }
    @Test fun sdkIdentityMismatchBlocksBeforeDispatch() = runTest {
        AppSessionStore.update(owner("A"))
        val session = OwnerOperationSession { "B" }
        var attempts = 0
        val result = runCatching { session.run { attempts++ } }
        assertTrue(result.exceptionOrNull() is CancellationException); assertEquals(0, attempts)
    }
    @Test fun staleErrorIsNotReportedAsCurrentFailure() = runTest {
        val a = owner("A"); AppSessionStore.update(a)
        val session = OwnerOperationSession { "A" }
        val pending = CompletableDeferred<String>()
        val operation = async { runCatching { session.run { pending.await() } } }
        runCurrent(); AppSessionStore.update(null); AppSessionStore.update(a)
        pending.completeExceptionally(IOException("old private error"))
        assertTrue(operation.await().exceptionOrNull() is CancellationException)
    }
}
