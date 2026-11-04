package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.R
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.AppRequestSubmissionResult
import com.skydown.shared.model.User
import com.nash.skyos.data.AppRequestSubmissionClient
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.data.ProductionConsultationSubmission
import com.nash.skyos.data.toAppCheckVerificationMessage
import com.nash.skyos.ui.model.ProductionCalculatorCatalog
import com.nash.skyos.ui.model.ProductionCalculatorStep
import com.nash.skyos.ui.model.ProductionCalculatorUiState
import com.nash.skyos.ui.model.ProductionContactReadiness
import com.nash.skyos.ui.model.canAdvanceFromCurrentStep
import com.nash.skyos.ui.model.selectedExtras
import com.nash.skyos.ui.model.selectedProjectOption
import com.nash.skyos.ui.model.totalPrice
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.Job
import kotlinx.coroutines.CancellationException

class ProductionCalculatorViewModel(
    private val submit: suspend (ProductionConsultationSubmission) -> AppRequestSubmissionResult = {
        AppRequestSubmissionClient().submitProductionConsultation(it)
    },
    private val users: StateFlow<User?> = AppSessionStore.currentUser,
    private val sessions: StateFlow<Long> = AppSessionStore.sessionGeneration,
    private val text: (Int) -> String = { AppTextResolver.string(it) },
) : ViewModel() {
    private val _uiState = MutableStateFlow(ProductionCalculatorUiState())
    val uiState: StateFlow<ProductionCalculatorUiState> = _uiState.asStateFlow()
    private var context = users.value?.id to sessions.value
    private var requestRevision = 0L
    private var submissionJob: Job? = null

    init {
        viewModelScope.launch {
            combine(users, sessions) { _, _ -> Unit }.collectLatest {
                synchronizeContext()
                val user = users.value
                if (user == null) return@collectLatest
                _uiState.update { state ->
                    state.copy(
                        contactName = state.contactName.ifBlank { user.username },
                        contactEmail = state.contactEmail.ifBlank { user.email },
                        contactPhone = state.contactPhone.ifBlank { user.whatsApp.orEmpty() },
                    )
                }
            }
        }
    }

    fun selectSegment(segmentId: String) {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update { state ->
            val selectedProject = state.selectedProjectOption()
            state.copy(
                selectedSegmentId = segmentId,
                selectedProjectId = selectedProject?.takeIf { it.segmentId == segmentId }?.id,
                feedbackMessage = null,
                submittedRequestId = null,
            )
        }
    }

    fun selectProject(projectId: String) {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        val project = ProductionCalculatorCatalog.projectOptions.firstOrNull { it.id == projectId } ?: return
        if (_uiState.value.selectedSegmentId?.let { it != project.segmentId } == true) return
        _uiState.update {
            it.copy(
                selectedSegmentId = it.selectedSegmentId
                    ?: ProductionCalculatorCatalog.projectOptions.firstOrNull { option -> option.id == projectId }?.segmentId,
                selectedProjectId = projectId,
                feedbackMessage = null,
                submittedRequestId = null,
            )
        }
    }

    fun setShootDays(days: Int) {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update {
            it.copy(
                shootDays = days.coerceIn(
                    ProductionCalculatorCatalog.minShootDays,
                    ProductionCalculatorCatalog.maxShootDays,
                ),
                feedbackMessage = null,
                submittedRequestId = null,
            )
        }
    }

    fun changeShootDays(delta: Int) {
        setShootDays(_uiState.value.shootDays + delta)
    }

    fun toggleExtra(extraId: String) {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update { state ->
            val nextExtras = if (extraId in state.selectedExtraIds) {
                state.selectedExtraIds - extraId
            } else {
                state.selectedExtraIds + extraId
            }
            state.copy(
                selectedExtraIds = nextExtras,
                feedbackMessage = null,
                submittedRequestId = null,
            )
        }
    }

    fun updateContactName(value: String) {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update { it.copy(contactName = value, feedbackMessage = null) }
    }

    fun updateContactEmail(value: String) {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update { it.copy(contactEmail = value, feedbackMessage = null) }
    }

    fun updateContactCompany(value: String) {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update { it.copy(contactCompany = value, feedbackMessage = null) }
    }

    fun updateContactPhone(value: String) {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update { it.copy(contactPhone = value, feedbackMessage = null) }
    }

    fun updateContactMessage(value: String) {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update { it.copy(contactMessage = value, feedbackMessage = null) }
    }

    fun toggleAcceptsContact() {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update {
            it.copy(
                acceptsContact = !it.acceptsContact,
                feedbackMessage = null,
            )
        }
    }

    fun nextStep() {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        val state = _uiState.value
        if (!state.canAdvanceFromCurrentStep()) {
            showFeedback(
                message = if (state.step == ProductionCalculatorStep.CLIENT) {
                    text(R.string.production_calculator_validation_segment)
                } else {
                    text(R.string.production_calculator_validation_project)
                },
                isError = true,
            )
            return
        }

        state.step.next()?.let { next ->
            _uiState.update {
                it.copy(
                    step = next,
                    feedbackMessage = null,
                )
            }
        }
    }

    fun previousStep() {
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.value.step.previous()?.let { previous ->
            _uiState.update {
                it.copy(
                    step = previous,
                    feedbackMessage = null,
                )
            }
        }
    }

    fun submitConsultation() {
        synchronizeContext()
        val state = _uiState.value
        val project = state.selectedProjectOption()
        val segmentId = state.selectedSegmentId ?: project?.segmentId
        when {
            segmentId == null -> {
                showFeedback(text(R.string.production_calculator_validation_segment), true)
                return
            }
            project == null -> {
                showFeedback(text(R.string.production_calculator_validation_project), true)
                return
            }
            state.contactName.trim().isBlank() -> {
                showFeedback(text(R.string.production_calculator_validation_name), true)
                return
            }
            !ProductionContactReadiness.isEmailValid(state.contactEmail) -> {
                showFeedback(text(R.string.production_calculator_validation_email), true)
                return
            }
            !state.acceptsContact -> {
                showFeedback(text(R.string.production_calculator_validation_consent), true)
                return
            }
            state.isSubmitting -> return
        }

        _uiState.update {
            it.copy(
                isSubmitting = true,
                feedbackMessage = null,
                submittedRequestId = null,
            )
        }

        val attempt = ++requestRevision
        val requestContext = context
        submissionJob = viewModelScope.launch {
            runCatching {
                submit(
                    ProductionConsultationSubmission(
                        clientSegmentId = segmentId,
                        projectTypeId = project.id,
                        shootDays = state.shootDays,
                        selectedExtraIds = state.selectedExtras().map { it.id },
                        totalPrice = state.totalPrice(),
                        contactName = state.contactName.trim(),
                        contactEmail = state.contactEmail.trim(),
                        contactCompany = state.contactCompany.trim(),
                        contactPhone = state.contactPhone.trim(),
                        contactMessage = state.contactMessage.trim(),
                    ),
                )
            }.onSuccess { result ->
                if (!accepts(attempt, requestContext)) return@onSuccess
                _uiState.update {
                    it.copy(
                        isSubmitting = false,
                        submittedRequestId = result.requestId,
                        feedbackMessage = text(R.string.production_calculator_success),
                        feedbackIsError = false,
                    )
                }
            }.onFailure { error ->
                if (!accepts(attempt, requestContext)) return@onFailure
                val message = if (error is CancellationException) text(R.string.production_contact_unconfirmed) else error.toAppCheckVerificationMessage(
                    text(R.string.production_calculator_retry_action),
                ) ?: error.localizedMessage
                ?: text(R.string.production_calculator_error_submit)
                _uiState.update {
                    it.copy(
                        isSubmitting = false,
                        feedbackMessage = message,
                        feedbackIsError = true,
                    )
                }
            }
        }
    }

    fun dismissFeedback() {
        _uiState.update { it.copy(feedbackMessage = null) }
    }

    fun startNewQuote() {
        cancelPending()
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update {
            ProductionCalculatorUiState(
                contactName = it.contactName,
                contactEmail = it.contactEmail,
                contactCompany = it.contactCompany,
                contactPhone = it.contactPhone,
            )
        }
    }

    fun resetAfterCompletion() {
        cancelPending()
        synchronizeContext()
        if (_uiState.value.isSubmitting) return
        _uiState.update {
            ProductionCalculatorUiState(
                contactName = it.contactName,
                contactEmail = it.contactEmail,
                contactCompany = it.contactCompany,
                contactPhone = it.contactPhone,
            )
        }
    }

    private fun showFeedback(message: String, isError: Boolean) {
        _uiState.update {
            it.copy(
                feedbackMessage = message,
                feedbackIsError = isError,
            )
        }
    }

    private fun synchronizeContext() {
        val next = users.value?.id to sessions.value
        if (context == next) return
        cancelPending()
        context = next
        _uiState.value = ProductionCalculatorUiState()
    }

    private fun cancelPending() {
        requestRevision++
        submissionJob?.cancel()
        submissionJob = null
        _uiState.update { it.copy(isSubmitting = false) }
    }

    private fun accepts(attempt: Long, captured: Pair<String?, Long>): Boolean =
        attempt == requestRevision && captured == context && captured == (users.value?.id to sessions.value)
}
