package com.nash.skyos.data

import com.nash.skyos.model.catalog.MerchPriceEditing
import com.nash.skyos.model.catalog.MerchPriceGateway
import com.nash.skyos.model.catalog.MerchPriceDocuments
import com.nash.skyos.model.catalog.MerchPriceWindow
import com.nash.skyos.model.catalog.MerchPriceDraft
import com.nash.skyos.model.catalog.MerchPriceVariant
import com.nash.skyos.model.catalog.MerchPriceAmount
import com.nash.skyos.model.catalog.MerchPriceMutation
import java.util.UUID

/** SDK-free orchestration/policy. The gateway alone owns Firebase and account observation. */
class MerchPriceEditorRepository(private val gateway: MerchPriceGateway) : MerchPriceEditing {
    private var original: MerchPriceDocuments? = null
    private var currentWindow: MerchPriceWindow? = null
    override fun observeInvalidation(onInvalidated: () -> Unit): AutoCloseable = gateway.observeInvalidation {
        original = null; currentWindow = null; onInvalidated()
    }
    override suspend fun load(id: String): MerchPriceWindow {
        require(id.matches(Regex("[A-Za-z0-9_-]{1,200}"))) { "Produktreferenz ungültig." }
        check(gateway.active) { "Konto hat sich geändert." }
        original = null; currentWindow = null
        val docs = gateway.load(id)
        check(gateway.active) { "Konto hat sich geändert." }
        val product = requireNotNull(docs.product) { "Piece wurde entfernt." }
        val currency = MerchPriceAmount.currency(product["currency"] as? String ?: "")
        val privateData = docs.costs.orEmpty()
        val hasAmounts = listOf("unitCost", "minimumProfitAmount", "variantCosts", "pricingPlan").any { privateData[it] != null }
        val costCurrency = MerchPriceAmount.currency(privateData["costCurrency"] as? String
            ?: if (!hasAmounts) currency else error("Kostenwährung fehlt. Private Daten zuerst vervollständigen."))
        val options = variants(product)
        val costs = privateData["variantCosts"] as? Map<*, *> ?: emptyMap<Any, Any>()
        val rows = options.map {
            val variantId = it["id"] as? String ?: error("Varianten-ID fehlt.")
            MerchPriceVariant(variantId, listOf(it["color"], it["size"]).filterIsInstance<String>().joinToString(" · ").ifBlank { variantId },
                MerchPriceAmount.currency(it["currency"] as? String ?: currency), it["availableForSale"] == true,
                MerchPriceAmount.text(it["price"]), MerchPriceAmount.text(costs[variantId]))
        }
        require(rows.size <= 200 && rows.map { it.id }.distinct().size == rows.size && rows.none { it.id.isBlank() }) { "Varianten sind nicht eindeutig." }
        val window = MerchPriceWindow(UUID.randomUUID().toString(), id, product["name"] as? String ?: id, currency, costCurrency,
            MerchPriceDraft(MerchPriceAmount.text(product["price"]), MerchPriceAmount.text(privateData["unitCost"]),
                MerchPriceAmount.text(privateData["minimumProfitAmount"]), rows))
        original = docs; currentWindow = window
        return window
    }
    override suspend fun save(window: MerchPriceWindow, draft: MerchPriceDraft) {
        check(gateway.active && currentWindow == window) { "Preisfenster ist veraltet. Bitte neu laden." }
        val expected = requireNotNull(original)
        val categoryId = expected.product?.get("categoryId") as? String
        // Validate before transport and again in the retryable transaction against its reads.
        MerchPriceMutation.prepare(window, expected, expected, draft, checkCategory = false)
        gateway.commit(window.id, categoryId?.takeIf { it.isNotBlank() }) { actual ->
            check(gateway.active) { "Konto hat sich geändert." }
            MerchPriceMutation.prepare(window, expected, actual, draft)
        }
        check(gateway.active) { "Konto hat sich geändert." }
        original = null; currentWindow = null // confirmed write; another edit needs fresh server data
    }
    @Suppress("UNCHECKED_CAST")
    private fun variants(product: Map<String, Any>): List<Map<String, Any>> {
        val value = product["variants"] ?: return emptyList()
        require(value is List<*> && value.all { it is Map<*, *> }) { "Variantenformat ungültig." }
        return value as List<Map<String, Any>>
    }
}
