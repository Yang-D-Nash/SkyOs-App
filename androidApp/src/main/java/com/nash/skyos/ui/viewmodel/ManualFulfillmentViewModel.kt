package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.data.FirebaseManualFulfillmentRepository
import com.nash.skyos.data.FirebaseManualFulfillmentAccess
import com.nash.skyos.data.ManualFulfillmentAccess
import com.nash.skyos.data.ManualFulfillmentHistory
import com.nash.skyos.data.ManualFulfillmentRecord
import com.nash.skyos.data.ManualFulfillmentRepository
import com.nash.skyos.data.MerchOwnerAccessFailure
import java.math.BigDecimal
import java.net.URI
import java.util.Locale
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class ManualFulfillmentDraft(
    val status: String = "preparing", val reference: String = "", val tracking: String = "",
    val trackingURL: String = "", val currency: String = "EUR", val production: String = "",
    val shipping: String = "", val other: String = "",
    val carrier: String = "",
) {
    fun record(revision: Int): ManualFulfillmentRecord {
        require(status in listOf("preparing", "ordered", "shipped", "completed")) { "Unbekannter Bearbeitungsstatus." }
        require(carrier in com.nash.skyos.data.ManualFulfillmentPresentation.carriers) { "Unbekannter Versanddienstleister." }
        require(reference.length <= 120 && tracking.length <= 150 && trackingURL.length <= 1000) { "Referenz oder Trackingangabe ist zu lang." }
        require(listOf(reference, tracking, trackingURL).none { raw -> raw.any { it.code < 32 } }) { "Steuerzeichen sind nicht erlaubt." }
        require(status == "preparing" || reference.isNotBlank()) { "PODpartner-Bestellnummer fehlt." }
        require(status !in listOf("shipped", "completed") || tracking.isNotBlank()) { "Sendungsnummer fehlt." }
        if (trackingURL.isNotBlank()) {
            val url = try { URI(trackingURL.trim()) } catch (_: Exception) { error("Ungültiger Tracking-Link.") }
            require(url.scheme.equals("https", ignoreCase = true) && !url.host.isNullOrBlank() && url.userInfo == null) {
                "Tracking benötigt einen HTTPS-Link ohne Zugangsdaten."
            }
        }
        val code = currency.trim().uppercase(Locale.ROOT)
        require(code in listOf("EUR", "USD", "GBP", "CHF", "CAD", "AUD", "NZD", "SEK", "NOK", "DKK", "PLN", "CZK")) { "Diese Kostenwährung ist nicht freigegeben." }
        return ManualFulfillmentRecord(revision, status, reference.trim(), tracking.trim(), trackingURL.trim(), code,
            minor(production), minor(shipping), minor(other), shippingCarrier = carrier)
    }

    private fun minor(raw: String): Long? {
        if (raw.isBlank()) return null
        val value = raw.trim().replace(',', '.').toBigDecimalOrNull()
        require(value != null && value >= BigDecimal.ZERO && value <= BigDecimal("1000000")) {
            "Kosten müssen zwischen 0 und 1.000.000 liegen. Leer bedeutet unbekannt."
        }
        return try { value.movePointRight(2).longValueExact() }
        catch (_: ArithmeticException) { error("Kosten bitte mit höchstens zwei Nachkommastellen angeben.") }
    }
}

enum class ManualFulfillmentFeedback { Information, Success, Error }

data class ManualFulfillmentState(
    val draft: ManualFulfillmentDraft = ManualFulfillmentDraft(),
    val saved: ManualFulfillmentDraft? = null, val revision: Int = 0,
    val busy: Boolean = false, val loaded: Boolean = false, val invalidated: Boolean = false,
    val message: String? = null, val history: List<ManualFulfillmentHistory> = emptyList(),
    val historyMessage: String? = null, val notification: String = "Noch nicht geladen.",
    val historyBusy: Boolean = false, val notificationBusy: Boolean = false, val notificationMessage: String? = null,
    val feedback: ManualFulfillmentFeedback = ManualFulfillmentFeedback.Information,
) { val dirty get() = saved != null && draft != saved }

class ManualFulfillmentViewModel(
    private val orderID: String,
    private val repository: ManualFulfillmentRepository = FirebaseManualFulfillmentRepository(),
    private val access: ManualFulfillmentAccess = FirebaseManualFulfillmentAccess(),
    private val isAccessDenied: (Exception) -> Boolean = { MerchOwnerAccessFailure.isDenied(it) },
) : ViewModel() {
    private val mutable = MutableStateFlow(ManualFulfillmentState())
    val state = mutable.asStateFlow()
    private var operation = 0L
    private var historyRequest = 0L
    private var notificationRequest = 0L
    private var primaryJob: Job? = null
    private var historyJob: Job? = null
    private var notificationJob: Job? = null
    private val stopAccessObservation = access.observe(viewModelScope) { invalidate() }

    init { load() }

    private fun valid(error: Exception? = null): Boolean {
        if (mutable.value.invalidated) return false
        if (!access.isCurrent() || error?.let(isAccessDenied) == true) { invalidate(); return false }
        return true
    }

    private fun invalidate() {
        if (mutable.value.invalidated) return
        operation++; primaryJob?.cancel(); cancelAuxiliary()
        mutable.value = ManualFulfillmentState(invalidated = true, message = "Konto oder Rolle geändert. Ansicht schließen.", feedback = ManualFulfillmentFeedback.Error)
    }

    private fun cancelAuxiliary() {
        historyRequest++; notificationRequest++
        historyJob?.cancel(); notificationJob?.cancel()
        mutable.update { it.copy(historyBusy = false, notificationBusy = false,
            historyMessage = if (it.history.isNotEmpty()) "Angezeigte Historie kann nach diesem Abgleich veraltet sein." else it.historyMessage,
            notificationMessage = if (it.notification != "Noch nicht geladen.") "Angezeigter Zustellstatus kann nach diesem Abgleich veraltet sein." else it.notificationMessage) }
    }
    private fun current(captured: Long): Boolean = captured == operation && valid()
    private fun readCurrent(request: Long, latest: Long, captured: Long, revision: Int): Boolean =
        request == latest && mutable.value.revision == revision && current(captured)

    fun edit(change: (ManualFulfillmentDraft) -> ManualFulfillmentDraft) {
        if (valid() && !mutable.value.busy && mutable.value.loaded) mutable.update { it.copy(draft = change(it.draft)) }
    }

    fun load() {
        if (!valid() || mutable.value.busy) return
        val captured = ++operation
        cancelAuxiliary()
        mutable.update { it.copy(busy = true, loaded = false, message = null, feedback = ManualFulfillmentFeedback.Information) }
        primaryJob = viewModelScope.launch {
            var refresh = false
            try {
                val record = repository.load(orderID)
                if (!current(captured)) return@launch
                fun amount(value: Long?) = value?.let { BigDecimal.valueOf(it, 2).toPlainString() }.orEmpty()
                val draft = ManualFulfillmentDraft(record.status, record.supplierReference, record.trackingNumber,
                    record.trackingURL, record.currency, amount(record.productionMinor), amount(record.shippingMinor), amount(record.otherMinor), carrier = record.shippingCarrier)
                mutable.update { it.copy(draft = draft, saved = draft, revision = record.revision, loaded = true,
                    message = "Serverstand geladen · Revision ${record.revision}", feedback = ManualFulfillmentFeedback.Information) }
                refresh = true
            } catch (error: CancellationException) {
                if (current(captured)) mutable.update { it.copy(message = "Serverstand nicht bestätigt. Deine Eingaben bleiben erhalten; bitte bewusst erneut laden.", feedback = ManualFulfillmentFeedback.Error) }
                throw error
            } catch (error: Exception) { if (current(captured) && valid(error)) mutable.update { it.copy(message = error.localizedMessage ?: "Serverstand nicht verfügbar.", feedback = ManualFulfillmentFeedback.Error) } }
            finally {
                if (current(captured)) {
                    mutable.update { it.copy(busy = false) }
                    if (refresh) { refreshHistory(); refreshNotificationStatus() }
                }
            }
        }
    }

    fun save() {
        val snapshot = mutable.value
        if (!valid() || snapshot.busy || !snapshot.loaded) return
        val record = try { snapshot.draft.record(snapshot.revision) }
        catch (error: Exception) { mutable.update { it.copy(message = error.message, feedback = ManualFulfillmentFeedback.Error) }; return }
        val captured = ++operation
        cancelAuxiliary()
        mutable.update { it.copy(busy = true, message = null, feedback = ManualFulfillmentFeedback.Information) }
        primaryJob = viewModelScope.launch {
            var refresh = false
            try {
                val revision = repository.save(orderID, record)
                if (!current(captured)) return@launch
                mutable.update { it.copy(revision = revision, saved = snapshot.draft,
                    message = "Dokumentiert · Revision $revision. Keine Produktion oder Zahlung ausgelöst.", feedback = ManualFulfillmentFeedback.Success) }
                refresh = true
            } catch (error: CancellationException) {
                if (current(captured)) mutable.update { it.copy(loaded = false, message = "Nicht bestätigt: Der Server kann die Änderung erhalten haben. Zuerst neu laden, nicht erneut extern bestellen.", feedback = ManualFulfillmentFeedback.Error) }
                throw error
            }
            catch (error: Exception) {
                if (current(captured) && valid(error)) mutable.update { it.copy(loaded = false,
                    message = "Nicht bestätigt: ${error.localizedMessage}. Zuerst neu laden, nicht erneut extern bestellen.", feedback = ManualFulfillmentFeedback.Error) }
            } finally {
                if (current(captured)) {
                    mutable.update { it.copy(busy = false) }
                    if (refresh) { refreshHistory(); refreshNotificationStatus() }
                }
            }
        }
    }

    fun refreshHistory() {
        val snapshot = mutable.value
        if (!valid() || snapshot.busy || snapshot.historyBusy) return
        val request = ++historyRequest; val captured = operation; val revision = snapshot.revision
        mutable.update { it.copy(historyBusy = true, historyMessage = null) }
        historyJob = viewModelScope.launch {
            try {
                val entries = repository.history(orderID)
                if (readCurrent(request, historyRequest, captured, revision)) mutable.update { it.copy(history = entries,
                    historyMessage = if (entries.size == 25) "Die letzten 25 Änderungen; ältere bleiben gespeichert." else null) }
            } catch (error: CancellationException) {
                if (readCurrent(request, historyRequest, captured, revision)) mutable.update { it.copy(historyMessage = "Historie nicht bestätigt. Bitte bewusst erneut prüfen.") }
                throw error
            } catch (error: Exception) {
                if (readCurrent(request, historyRequest, captured, revision) && valid(error)) mutable.update { it.copy(historyMessage = "Historie nicht aktualisiert. Angezeigte Einträge können veraltet sein.") }
            } finally {
                if (readCurrent(request, historyRequest, captured, revision)) mutable.update { it.copy(historyBusy = false) }
            }
        }
    }

    fun refreshNotificationStatus() {
        val snapshot = mutable.value
        if (!valid() || snapshot.busy || snapshot.notificationBusy) return
        val request = ++notificationRequest; val captured = operation; val revision = snapshot.revision
        mutable.update { it.copy(notificationBusy = true, notificationMessage = null) }
        notificationJob = viewModelScope.launch {
            try {
                val status = repository.notificationStatus(orderID)
                if (readCurrent(request, notificationRequest, captured, revision)) mutable.update { it.copy(notification = status) }
            } catch (error: CancellationException) {
                if (readCurrent(request, notificationRequest, captured, revision)) mutable.update { it.copy(notificationMessage = "Zustellstatus nicht bestätigt. Bitte bewusst erneut prüfen.") }
                throw error
            } catch (error: Exception) {
                if (readCurrent(request, notificationRequest, captured, revision) && valid(error)) mutable.update { it.copy(notificationMessage = "Zustellstatus nicht aktualisiert. Angezeigte Angaben können veraltet sein.") }
            } finally {
                if (readCurrent(request, notificationRequest, captured, revision)) mutable.update { it.copy(notificationBusy = false) }
            }
        }
    }

    override fun onCleared() { stopAccessObservation(); invalidate(); super.onCleared() }
}
