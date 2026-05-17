package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.R
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppRequestSubmissionClient
import com.nash.skyos.data.AppTextResolver
import com.nash.skyos.data.ProductionConsultationSubmission
import com.nash.skyos.data.toAppCheckVerificationMessage
import com.nash.skyos.ui.model.ProductionCalculatorCatalog
import com.nash.skyos.ui.model.ProductionCalculatorStep
import com.nash.skyos.ui.model.ProductionCalculatorUiState
import com.nash.skyos.ui.model.canAdvanceFromCurrentStep
import com.nash.skyos.ui.model.selectedExtras
import com.nash.skyos.ui.model.selectedProjectOption
import com.nash.skyos.ui.model.totalPrice
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

class ProductionCalculatorViewModel(
    private val submissionClient: AppRequestSubmissionClient = AppRequestSubmissionClient(),
) : ViewModel() {
    private val _uiState = MutableStateFlow(ProductionCalculatorUiState())
    val uiState: StateFlow<ProductionCalculatorUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            AppContainer.currentUser.collectLatest { user ->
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
        _uiState.update { it.copy(contactName = value, feedbackMessage = null) }
    }

    fun updateContactEmail(value: String) {
        _uiState.update { it.copy(contactEmail = value, feedbackMessage = null) }
    }

    fun updateContactCompany(value: String) {
        _uiState.update { it.copy(contactCompany = value, feedbackMessage = null) }
    }

    fun updateContactPhone(value: String) {
        _uiState.update { it.copy(contactPhone = value, feedbackMessage = null) }
    }

    fun updateContactMessage(value: String) {
        _uiState.update { it.copy(contactMessage = value, feedbackMessage = null) }
    }

    fun toggleAcceptsContact() {
        _uiState.update {
            it.copy(
                acceptsContact = !it.acceptsContact,
                feedbackMessage = null,
            )
        }
    }

    fun nextStep() {
        val state = _uiState.value
        if (!state.canAdvanceFromCurrentStep()) {
            showFeedback(
                message = if (state.step == ProductionCalculatorStep.CLIENT) {
                    AppTextResolver.string(R.string.production_calculator_validation_segment)
                } else {
                    AppTextResolver.string(R.string.production_calculator_validation_project)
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
        val state = _uiState.value
        val project = state.selectedProjectOption()
        val segmentId = state.selectedSegmentId ?: project?.segmentId
        when {
            segmentId == null -> {
                showFeedback(AppTextResolver.string(R.string.production_calculator_validation_segment), true)
                return
            }
            project == null -> {
                showFeedback(AppTextResolver.string(R.string.production_calculator_validation_project), true)
                return
            }
            state.contactName.trim().isBlank() -> {
                showFeedback(AppTextResolver.string(R.string.production_calculator_validation_name), true)
                return
            }
            !state.contactEmail.trim().isValidEmail() -> {
                showFeedback(AppTextResolver.string(R.string.production_calculator_validation_email), true)
                return
            }
            !state.acceptsContact -> {
                showFeedback(AppTextResolver.string(R.string.production_calculator_validation_consent), true)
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

        viewModelScope.launch {
            runCatching {
                submissionClient.submitProductionConsultation(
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
                _uiState.update {
                    it.copy(
                        isSubmitting = false,
                        submittedRequestId = result.requestId,
                        feedbackMessage = AppTextResolver.string(R.string.production_calculator_success),
                        feedbackIsError = false,
                    )
                }
            }.onFailure { error ->
                val message = error.toAppCheckVerificationMessage(
                    AppTextResolver.string(R.string.production_calculator_retry_action),
                ) ?: error.localizedMessage
                ?: AppTextResolver.string(R.string.production_calculator_error_submit)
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
}

private fun String.isValidEmail(): Boolean {
    val value = trim()
    return value.contains("@") && value.substringAfter("@").contains(".")
}
