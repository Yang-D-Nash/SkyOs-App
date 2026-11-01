package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.auth.FirebaseAuth
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.FirebaseManualFulfillmentRepository
import com.nash.skyos.data.ManualFulfillmentHistory
import com.nash.skyos.data.ManualFulfillmentRecord
import com.nash.skyos.data.ManualFulfillmentRepository
import com.nash.skyos.data.MerchOwnerAccessFailure
import com.skydown.shared.model.isPlatformOwner
import java.math.BigDecimal
import java.net.URI
import java.util.Locale
import kotlinx.coroutines.CancellationException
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

data class ManualFulfillmentState(
    val draft: ManualFulfillmentDraft = ManualFulfillmentDraft(),
    val saved: ManualFulfillmentDraft? = null, val revision: Int = 0,
    val busy: Boolean = false, val loaded: Boolean = false, val invalidated: Boolean = false,
    val message: String? = null, val history: List<ManualFulfillmentHistory> = emptyList(),
    val historyMessage: String? = null, val notification: String = "Noch nicht geladen.",
) { val dirty get() = saved != null && draft != saved }

class ManualFulfillmentViewModel(
    private val orderID: String,
    private val repository: ManualFulfillmentRepository = FirebaseManualFulfillmentRepository(),
) : ViewModel() {
    private val auth = FirebaseAuth.getInstance()
    private val openingUID = auth.currentUser?.uid
    private val openingLease = openingUID?.let(AppSessionStore::captureSession)
    private val mutable = MutableStateFlow(ManualFulfillmentState())
    val state = mutable.asStateFlow()
    private val authListener = FirebaseAuth.AuthStateListener { if (it.currentUser?.uid != openingUID) invalidate() }

    init {
        auth.addAuthStateListener(authListener)
        viewModelScope.launch {
            AppSessionStore.sessionGeneration.collect {
                if (openingLease == null || !AppSessionStore.isCurrent(openingLease)) invalidate()
            }
        }
        viewModelScope.launch {
            AppSessionStore.currentUser.collect { user ->
                if (user?.id != openingUID || user?.isPlatformOwner != true) invalidate()
            }
        }
        load()
    }

    private fun valid(error: Exception? = null): Boolean {
        if (error != null && MerchOwnerAccessFailure.isDenied(error)) invalidate()
        return !mutable.value.invalidated && openingUID != null &&
        openingLease != null && AppSessionStore.isCurrent(openingLease) &&
        auth.currentUser?.uid == openingUID && AppSessionStore.currentUser.value?.id == openingUID &&
        AppSessionStore.currentUser.value?.isPlatformOwner == true
    }

    private fun invalidate() { mutable.value = ManualFulfillmentState(invalidated = true, message = "Konto oder Rolle geändert. Ansicht schließen.") }

    fun edit(change: (ManualFulfillmentDraft) -> ManualFulfillmentDraft) {
        if (valid() && !mutable.value.busy && mutable.value.loaded) mutable.update { it.copy(draft = change(it.draft)) }
    }

    fun load() {
        if (!valid() || mutable.value.busy) return
        mutable.update { it.copy(busy = true, loaded = false, message = null) }
        viewModelScope.launch {
            try {
                val record = repository.load(orderID)
                if (!valid()) { invalidate(); return@launch }
                fun amount(value: Long?) = value?.let { BigDecimal.valueOf(it, 2).toPlainString() }.orEmpty()
                val draft = ManualFulfillmentDraft(record.status, record.supplierReference, record.trackingNumber,
                    record.trackingURL, record.currency, amount(record.productionMinor), amount(record.shippingMinor), amount(record.otherMinor), carrier = record.shippingCarrier)
                mutable.update { it.copy(draft = draft, saved = draft, revision = record.revision, loaded = true,
                    message = "Serverstand geladen · Revision ${record.revision}") }
                refreshDetails()
            } catch (error: CancellationException) { throw error }
            catch (error: Exception) { if (valid(error)) mutable.update { it.copy(message = error.localizedMessage ?: "Serverstand nicht verfügbar.") } }
            finally { if (valid()) mutable.update { it.copy(busy = false) } }
        }
    }

    fun save() {
        val current = mutable.value
        if (!valid() || current.busy || !current.loaded) return
        val record = try { current.draft.record(current.revision) }
        catch (error: Exception) { mutable.update { it.copy(message = error.message) }; return }
        mutable.update { it.copy(busy = true, message = null) }
        viewModelScope.launch {
            try {
                val revision = repository.save(orderID, record)
                if (!valid()) { invalidate(); return@launch }
                mutable.update { it.copy(revision = revision, saved = current.draft,
                    message = "Dokumentiert · Revision $revision. Keine Produktion oder Zahlung ausgelöst.") }
                refreshDetails()
            } catch (error: CancellationException) { throw error }
            catch (error: Exception) {
                if (valid(error)) mutable.update { it.copy(loaded = false,
                    message = "Nicht bestätigt: ${error.localizedMessage}. Zuerst neu laden, nicht erneut extern bestellen.") }
            } finally { if (valid()) mutable.update { it.copy(busy = false) } }
        }
    }

    private suspend fun refreshDetails() {
        try {
            val entries = repository.history(orderID)
            if (!valid()) return
            mutable.update { it.copy(history = entries, historyMessage = if (entries.size == 25) "Die letzten 25 Änderungen; ältere bleiben gespeichert." else null) }
        } catch (error: CancellationException) { throw error }
        catch (error: Exception) { if (valid(error)) mutable.update { it.copy(historyMessage = "Historie nicht aktualisiert. Angezeigte Einträge können veraltet sein.") } }
        if (!valid()) return
        try {
            val status = repository.notificationStatus(orderID)
            if (valid()) mutable.update { it.copy(notification = status) }
        } catch (error: CancellationException) { throw error }
        catch (error: Exception) { if (valid(error)) mutable.update { it.copy(notification = "Zustellstatus nicht abrufbar. Backend/Rules und Verbindung prüfen.") } }
    }

    override fun onCleared() { auth.removeAuthStateListener(authListener); super.onCleared() }
}
