package com.nash.skyos.model.catalog

/** Same public/private field contract as iOS. No availability, stock, order or payment writes. */
object MerchPriceMutation {
    val privateKeys = setOf("unitCost", "minimumProfitAmount", "costCurrency", "variantCosts", "pricingPlan", "costReference")
    @Suppress("UNCHECKED_CAST")
    fun prepare(window: MerchPriceWindow, expected: MerchPriceDocuments, actual: MerchPriceDocuments,
        draft: MerchPriceDraft, checkCategory: Boolean = true): MerchPriceWrites {
        check(actual.product == expected.product && actual.costs == expected.costs) { "Piece oder private Kosten inzwischen geändert. Bitte neu laden; dein Entwurf bleibt erhalten." }
        val product = requireNotNull(actual.product)
        val categoryId = product["categoryId"] as? String
        if (checkCategory && product["isVisibleInApp"] == true && !categoryId.isNullOrBlank()) {
            check(actual.category?.get("isVisibleInApp") == true) { "Kategorie fehlt oder ist ausgeblendet. Bitte Bestand prüfen." }
        }
        require(draft.variants.map { it.id } == window.draft.variants.map { it.id }) { "Variantenbestand wurde verändert." }
        require(draft.variants.zip(window.draft.variants).all { (a, b) -> a.copy(gross = b.gross, cost = b.cost) == b }) { "Nur Preise und Kosten dürfen hier bearbeitet werden." }
        val base = requireNotNull(MerchPriceAmount.minor(draft.gross))
        val unit = MerchPriceAmount.minor(draft.unitCost, optional = true)
        val minimum = MerchPriceAmount.minor(draft.minimumContribution, optional = true)
        if (product["isVisibleInApp"] == true && product["availableForSale"] == true) {
            require(base > 0 && unit != null && product["fulfillmentProvider"] == "manual" && window.currency == window.costCurrency) {
                "Verkäufliche Pieces benötigen positiven Bruttopreis, bekannte Stückkosten in Verkaufswährung und manuelle Abwicklung."
            }
        }
        val originals = (product["variants"] as? List<Map<String, Any>>).orEmpty()
        val variantCosts = actual.costs?.get("variantCosts").let { it as? Map<String, Any> }.orEmpty().toMutableMap()
        val variants = draft.variants.map { row ->
            val gross = requireNotNull(MerchPriceAmount.minor(row.gross))
            val cost = MerchPriceAmount.minor(row.cost, optional = true)
            if (cost == null) variantCosts.remove(row.id) else variantCosts[row.id] = MerchPriceAmount.major(cost)
            val old = originals.single { it["id"] == row.id }
            require(!row.sellable || gross > 0 && (old["sku"] as? String).orEmpty().isNotBlank() && (old["title"] as? String).orEmpty().isNotBlank()) {
                "Verkäufliche Varianten brauchen positiven Preis, Titel und SKU."
            }
            old.filterKeys { it !in privateKeys }.toMutableMap().apply { put("price", MerchPriceAmount.major(gross)) }
        }
        val privateValues = mutableMapOf<String, Any>("costCurrency" to window.costCurrency, "variantCosts" to variantCosts)
        val legacy = product.filterKeys { it in privateKeys }
        val legacyVariants = originals.filter { row -> row.keys.any { it in privateKeys } }.associate { row ->
            row["id"].toString() to row.filterKeys { it in privateKeys }
        }
        if ((legacy.isNotEmpty() || legacyVariants.isNotEmpty()) && actual.costs?.containsKey("legacyPublicCostBackup") != true) {
            privateValues["legacyPublicCostBackup"] = mapOf("product" to legacy, "variants" to legacyVariants)
        }
        val privateDeletes = mutableSetOf<String>()
        if (unit == null) privateDeletes.add("unitCost") else privateValues["unitCost"] = MerchPriceAmount.major(unit)
        if (minimum == null) privateDeletes.add("minimumProfitAmount") else privateValues["minimumProfitAmount"] = MerchPriceAmount.major(minimum)
        return MerchPriceWrites(mapOf("price" to MerchPriceAmount.major(base), "variants" to variants), privateKeys, privateValues, privateDeletes)
    }
}
