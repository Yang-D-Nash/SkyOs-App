package com.nash.skyos.ui.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.nash.skyos.model.catalog.MerchPriceWindow
import com.nash.skyos.model.catalog.MerchPriceDraft
import com.nash.skyos.model.catalog.MerchPriceAmount
import com.nash.skyos.model.catalog.MerchPriceEditing
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

data class MerchPriceEditorState(val window: MerchPriceWindow? = null, val draft: MerchPriceDraft? = null,
    val busy: Boolean = false, val invalidated: Boolean = false, val saved: Boolean = false, val error: String? = null) {
    val dirty: Boolean get() = window != null && draft != window.draft && !saved
}
class MerchPriceEditorViewModel(private val id: String, private val repository: MerchPriceEditing) : ViewModel() {
    private val mutable = MutableStateFlow(MerchPriceEditorState())
    val state = mutable.asStateFlow()
    private var generation = 0
    private val observation = repository.observeInvalidation {
        generation++
        mutable.value = MerchPriceEditorState(invalidated = true, error = "Konto gewechselt. Preisverwaltung bitte neu öffnen.")
    }
    init { reload() }
    fun reload() {
        if (mutable.value.busy || mutable.value.invalidated || mutable.value.dirty) return
        val token = ++generation
        mutable.value = MerchPriceEditorState(busy = true)
        viewModelScope.launch {
            try {
                val window = repository.load(id)
                if (token == generation && !mutable.value.invalidated) mutable.value = MerchPriceEditorState(window, window.draft)
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (token == generation && !mutable.value.invalidated) mutable.value = mutable.value.copy(busy = false, error = error.localizedMessage)
            }
        }
    }
    fun edit(change: (MerchPriceDraft) -> MerchPriceDraft) {
        val value = mutable.value
        if (value.busy || value.invalidated || value.saved) return
        value.draft?.let { mutable.value = value.copy(draft = change(it), error = null) }
    }
    fun applyBaseToVariants() {
        val value = mutable.value
        val window = value.window ?: return
        val draft = value.draft ?: return
        if (runCatching { MerchPriceAmount.minor(draft.gross) }.isFailure) return
        edit { it.copy(variants = it.variants.map { row -> if (row.currency == window.currency) row.copy(gross = draft.gross) else row }) }
    }
    fun discardAndReload() {
        if (mutable.value.busy || mutable.value.invalidated) return
        mutable.value = mutable.value.copy(draft = mutable.value.window?.draft)
        reload()
    }
    fun save() {
        val value = mutable.value
        val window = value.window ?: return
        val draft = value.draft ?: return
        if (value.busy || value.invalidated || value.saved || !value.dirty) return
        val token = generation
        mutable.value = value.copy(busy = true, error = null)
        viewModelScope.launch {
            try {
                repository.save(window, draft)
                if (token == generation && !mutable.value.invalidated) mutable.value = mutable.value.copy(busy = false, saved = true)
            } catch (error: Exception) {
                if (error is CancellationException) throw error
                if (token == generation && !mutable.value.invalidated) mutable.value = mutable.value.copy(busy = false,
                    error = (error.localizedMessage ?: "Speicherung nicht bestätigt.") + " Bei unklarer Antwort Serverstand neu laden; Entwurf nur nach Bestätigung verwerfen.")
            }
        }
    }
    override fun onCleared() { generation++; observation.close() }
}
