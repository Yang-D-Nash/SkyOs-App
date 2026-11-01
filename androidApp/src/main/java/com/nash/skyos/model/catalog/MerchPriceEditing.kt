package com.nash.skyos.model.catalog

import java.math.BigDecimal
import java.util.Currency

data class MerchPriceVariant(val id: String, val label: String, val currency: String, val sellable: Boolean,
    val gross: String, val cost: String)
data class MerchPriceDraft(val gross: String, val unitCost: String, val minimumContribution: String,
    val variants: List<MerchPriceVariant>)
data class MerchPriceWindow(val version: String, val id: String, val name: String, val currency: String,
    val costCurrency: String, val draft: MerchPriceDraft)
data class MerchPriceDocuments(val product: Map<String, Any>?, val costs: Map<String, Any>?, val category: Map<String, Any>? = null)
data class MerchPriceWrites(val publicValues: Map<String, Any>, val publicDeletes: Set<String>,
    val privateValues: Map<String, Any>, val privateDeletes: Set<String>)

/** Infrastructure implements source-server reads and one read-before-write transaction. */
interface MerchPriceGateway {
    val active: Boolean
    fun observeInvalidation(onInvalidated: () -> Unit): AutoCloseable
    suspend fun load(id: String): MerchPriceDocuments
    suspend fun commit(id: String, categoryId: String?, transform: (MerchPriceDocuments) -> MerchPriceWrites)
}
interface MerchPriceEditing {
    fun observeInvalidation(onInvalidated: () -> Unit): AutoCloseable
    suspend fun load(id: String): MerchPriceWindow
    suspend fun save(window: MerchPriceWindow, draft: MerchPriceDraft)
}

/** Two-decimal currencies only. No exchange rate, tax estimate or implicit unknown=zero. */
object MerchPriceAmount {
    const val maximumMinor = 100_000_000L
    fun currency(value: String): String = value.trim().uppercase(java.util.Locale.ROOT).also {
        require(Currency.getInstance(it).defaultFractionDigits == 2) { "Diese Preisverwaltung benötigt eine Währung mit zwei Nachkommastellen." }
    }
    fun minor(input: String, optional: Boolean = false): Long? {
        val text = input.trim()
        if (text.isEmpty() && optional) return null
        require(Regex("[0-9]{1,7}([.,][0-9]{1,2})?").matches(text)) { "Betrag mit maximal zwei Nachkommastellen eingeben; keine Tausendertrennzeichen." }
        return BigDecimal(text.replace(',', '.')).movePointRight(2).longValueExact().also {
            require(it in 0..maximumMinor) { "Betrag außerhalb des zulässigen Bereichs." }
        }
    }
    fun text(value: Any?): String {
        if (value == null) return ""
        require(value is Number) { "Gespeicherter Betrag ist ungültig. Bitte Bestand prüfen." }
        val decimal = BigDecimal(value.toString()).setScale(2, java.math.RoundingMode.UNNECESSARY)
        require(decimal.signum() >= 0 && decimal.movePointRight(2).longValueExact() <= maximumMinor) { "Gespeicherter Betrag außerhalb des Bereichs." }
        return decimal.toPlainString().replace('.', ',')
    }
    fun major(minor: Long): Double = BigDecimal.valueOf(minor, 2).toDouble()
}
