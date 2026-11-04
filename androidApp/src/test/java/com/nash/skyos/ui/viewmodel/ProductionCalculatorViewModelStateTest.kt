package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModelStore
import com.nash.skyos.data.AppRequestSubmissionResult
import com.nash.skyos.data.ProductionConsultationSubmission
import com.nash.skyos.ui.model.ProductionCalculatorCatalog
import com.nash.skyos.ui.model.ProductionCalculatorStep
import com.skydown.shared.model.User
import kotlin.coroutines.Continuation
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlin.coroutines.suspendCoroutine
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/** The real ViewModel, with memory-only service/session/string inputs. No Firebase initialization. */
@OptIn(ExperimentalCoroutinesApi::class)
class ProductionCalculatorViewModelStateTest {
    private val dispatcher = StandardTestDispatcher()
    private val owners = mutableListOf<ViewModelStore>()
    @Before fun setMain() { Dispatchers.setMain(dispatcher) }
    @After fun close() { owners.forEach(ViewModelStore::clear); Dispatchers.resetMain() }

    private class MemoryRequests {
        val attempts = mutableListOf<Continuation<AppRequestSubmissionResult>>()
        suspend fun submit(@Suppress("UNUSED_PARAMETER") value: ProductionConsultationSubmission): AppRequestSubmissionResult =
            suspendCoroutine { attempts.add(it) }
        fun succeed(index: Int) { attempts[index].resume(AppRequestSubmissionResult("receipt-$index", "received", "test")) }
        fun fail(index: Int) { attempts[index].resumeWithException(IllegalStateException("memory failure")) }
        fun cancel(index: Int) { attempts[index].resumeWithException(CancellationException("memory cancellation")) }
    }
    private data class Fixture(val model: ProductionCalculatorViewModel, val service: MemoryRequests,
        val users: MutableStateFlow<User?>, val sessions: MutableStateFlow<Long>)
    private fun user(id: String) = User(id = id, email = "$id@example.test", username = id, registrationDateEpochMillis = 0)
    private fun owner(): Fixture {
        val service = MemoryRequests()
        val users = MutableStateFlow<User?>(user("A"))
        val sessions = MutableStateFlow(1L)
        val model = ProductionCalculatorViewModel(service::submit, users, sessions) { "resource-$it" }
        owners.add(ViewModelStore().also { it.put("calculator", model) })
        return Fixture(model, service, users, sessions)
    }
    private fun prepare(model: ProductionCalculatorViewModel) {
        model.selectSegment("business"); model.selectProject("imagefilm")
        model.updateContactName("Draft A"); model.updateContactEmail("a@example.test")
        model.updateContactMessage("Private plan"); model.toggleAcceptsContact()
    }

    @Test fun doubleTapIsSingleAttemptAndFailureRetainsContactAndQuote() = runTest(dispatcher) {
        val fixture = owner(); runCurrent(); val model = fixture.model; prepare(model)
        model.submitConsultation(); model.submitConsultation(); runCurrent()
        assertEquals(1, fixture.service.attempts.size)
        fixture.service.fail(0); runCurrent()
        assertFalse(model.uiState.value.isSubmitting)
        assertTrue(model.uiState.value.feedbackIsError)
        assertEquals("Draft A", model.uiState.value.contactName)
        assertEquals("Private plan", model.uiState.value.contactMessage)
        assertEquals("imagefilm", model.uiState.value.selectedProjectId)
        model.submitConsultation(); runCurrent(); fixture.service.succeed(1); runCurrent()
        assertEquals("receipt-1", model.uiState.value.submittedRequestId)
    }

    @Test fun logoutClearsPrivateDraftAndOldSuccessCannotPublish() = runTest(dispatcher) {
        val fixture = owner(); runCurrent(); prepare(fixture.model)
        fixture.model.submitConsultation(); runCurrent()
        fixture.users.value = null; fixture.sessions.value = 2
        fixture.service.succeed(0); runCurrent()
        with(fixture.model.uiState.value) {
            assertEquals("", contactName); assertEquals("", contactEmail); assertEquals("", contactMessage)
            assertFalse(acceptsContact); assertFalse(isSubmitting); assertNull(submittedRequestId)
        }
    }

    @Test fun rapidAToBToARejectsFirstAReceiptAndPrefillsOnlyCurrentProfile() = runTest(dispatcher) {
        val fixture = owner(); runCurrent(); prepare(fixture.model)
        fixture.model.submitConsultation(); runCurrent()
        fixture.users.value = user("B"); fixture.sessions.value = 2; runCurrent()
        assertEquals("B", fixture.model.uiState.value.contactName)
        assertEquals("", fixture.model.uiState.value.contactMessage)
        fixture.users.value = user("A"); fixture.sessions.value = 3; runCurrent()
        fixture.model.updateContactName("New A")
        fixture.service.succeed(0); runCurrent()
        assertEquals("New A", fixture.model.uiState.value.contactName)
        assertNull(fixture.model.uiState.value.submittedRequestId)
        assertNull(fixture.model.uiState.value.feedbackMessage)
    }

    @Test fun explicitResetInvalidatesOldAttemptWithoutPretendingToCancelTheServer() = runTest(dispatcher) {
        val fixture = owner(); runCurrent(); prepare(fixture.model)
        fixture.model.submitConsultation(); runCurrent()
        fixture.model.startNewQuote()
        fixture.model.updateContactMessage("replacement")
        fixture.service.succeed(0); runCurrent()
        assertEquals(ProductionCalculatorStep.CLIENT, fixture.model.uiState.value.step)
        assertEquals("replacement", fixture.model.uiState.value.contactMessage)
        assertNull(fixture.model.uiState.value.submittedRequestId)
        assertFalse(fixture.model.uiState.value.isSubmitting)
    }

    @Test fun pendingFormAndBackActionCannotChangeTheSentDraft() = runTest(dispatcher) {
        val fixture = owner(); runCurrent(); prepare(fixture.model)
        fixture.model.nextStep()
        val step = fixture.model.uiState.value.step
        fixture.model.submitConsultation(); runCurrent()
        fixture.model.updateContactName("Changed"); fixture.model.toggleAcceptsContact(); fixture.model.previousStep()
        assertEquals("Draft A", fixture.model.uiState.value.contactName)
        assertTrue(fixture.model.uiState.value.acceptsContact)
        assertEquals(step, fixture.model.uiState.value.step)
        fixture.service.fail(0); runCurrent()
    }

    @Test fun projectFromAnotherSegmentCannotUseTheCurrentSegmentsDayRate() = runTest(dispatcher) {
        val fixture = owner(); runCurrent(); prepare(fixture.model)
        val other = ProductionCalculatorCatalog.projectOptions.first { it.segmentId != "business" }
        fixture.model.selectProject(other.id)
        assertEquals("business", fixture.model.uiState.value.selectedSegmentId)
        assertEquals("imagefilm", fixture.model.uiState.value.selectedProjectId)
        fixture.model.previousStep()
        assertEquals("imagefilm", fixture.model.uiState.value.selectedProjectId)
    }

    @Test fun malformedEmailIsRejectedLocallyAndCorrectionKeepsTheQuote() = runTest(dispatcher) {
        val fixture = owner(); runCurrent(); prepare(fixture.model)
        fixture.model.updateContactEmail("artist@@example.test")
        fixture.model.submitConsultation(); runCurrent()
        assertTrue(fixture.service.attempts.isEmpty())
        assertTrue(fixture.model.uiState.value.feedbackIsError)
        assertEquals("artist@@example.test", fixture.model.uiState.value.contactEmail)
        fixture.model.updateContactEmail("artist+studio@example.test")
        fixture.model.submitConsultation(); runCurrent()
        assertEquals(1, fixture.service.attempts.size)
        assertEquals("imagefilm", fixture.model.uiState.value.selectedProjectId)
        fixture.service.succeed(0); runCurrent()
        assertEquals("receipt-0", fixture.model.uiState.value.submittedRequestId)
    }
    @Test fun currentCancellationReleasesOnlyItsBusyAndPreservesTheDraftWithoutRetry() = runTest(dispatcher) {
        val fixture = owner(); runCurrent(); prepare(fixture.model)
        fixture.model.submitConsultation(); runCurrent()
        fixture.service.cancel(0); runCurrent()
        assertFalse(fixture.model.uiState.value.isSubmitting)
        assertTrue(fixture.model.uiState.value.feedbackIsError)
        assertNull(fixture.model.uiState.value.submittedRequestId)
        assertEquals("Draft A", fixture.model.uiState.value.contactName)
        assertEquals("Private plan", fixture.model.uiState.value.contactMessage)
        assertEquals(1, fixture.service.attempts.size)
    }
}
