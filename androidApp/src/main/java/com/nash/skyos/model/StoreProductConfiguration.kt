package com.nash.skyos.model

/** Public references only. Validation is not store, price or entitlement verification. */
data class StoreProductConfiguration(val enabled: Boolean = false, val values: Map<String, String> = emptyMap()) {
    fun normalized() = copy(values = fields.associateWith { values[it].orEmpty().trim() })
    val issue: String? get() {
        val draft = normalized()
        for (key in fields) {
            val value = draft.values[key].orEmpty()
            if (value.isEmpty()) continue
            if (value.length > 200 || !value.matches(Regex("[A-Za-z0-9._-]+"))) return "Kennungen: höchstens 200 ASCII-Zeichen, ohne Leerzeichen oder URLs."
            if (key == "iosAppAppleId" && (!value.all { it in '0'..'9' } || value.all { it == '0' })) return "Apple App ID muss eine positive Ziffernfolge sein."
            if (key.endsWith("PriceId") && (!value.startsWith("price_") || value.length <= 6)) return "Stripe-Preiskennungen müssen mit price_ beginnen."
        }
        if (draft.enabled && fields.take(5).any { draft.values[it].isNullOrEmpty() }) return "Vor Freigabe Stripe-Price-IDs, iOS-Produkt-IDs und Apple App ID eintragen."
        for (pair in listOf(fields.take(2), fields.slice(2..3), fields.slice(5..6), fields.slice(7..8), fields.slice(9..10))) {
            val value = draft.values[pair[0]].orEmpty()
            if (value.isNotEmpty() && value == draft.values[pair[1]]) return "Creator und Studio benötigen unterschiedliche Kennungen."
        }
        val iosIDs = fields.filter { it.startsWith("ios") && it != "iosAppAppleId" }.map { draft.values[it].orEmpty() }.filter(String::isNotEmpty)
        if (iosIDs.distinct().size != iosIDs.size) return "Jede iOS-Laufzeit benötigt eine eigene Produktkennung."
        val creatorIDs = listOf("androidCreatorProductId", "androidCreatorYearlyProductId").map { draft.values[it].orEmpty() }.filter(String::isNotEmpty).toSet()
        val studioIDs = listOf("androidStudioProductId", "androidStudioYearlyProductId").map { draft.values[it].orEmpty() }.filter(String::isNotEmpty).toSet()
        if (creatorIDs.intersect(studioIDs).isNotEmpty()) return "Eine Android-Kennung darf nicht zu zwei Plänen gehören."
        return null
    }
    companion object {
        val fields = listOf("creatorPriceId", "studioPriceId", "iosCreatorProductId", "iosStudioProductId", "iosAppAppleId", "androidCreatorProductId", "androidStudioProductId", "iosCreatorYearlyProductId", "iosStudioYearlyProductId", "androidCreatorYearlyProductId", "androidStudioYearlyProductId")
        val labels = listOf("Creator Price ID", "Studio Price ID", "iOS Creator · monatlich", "iOS Studio · monatlich", "Apple App ID", "Android Creator · monatlich", "Android Studio · monatlich", "iOS Creator · jährlich (optional)", "iOS Studio · jährlich (optional)", "Android Creator · jährlich (optional)", "Android Studio · jährlich (optional)")
        fun decode(data: Map<*, *>): StoreProductConfiguration {
            check(!data.containsKey("enabled") || data["enabled"] is Boolean) { "Unbekanntes Abo-Konfigurationsformat. Nicht überschreiben." }
            val values = fields.associateWith { key ->
                when (val value = data[key]) {
                    null -> { check(!data.containsKey(key)) { "Unbekanntes Kennungsformat: $key." }; "" }
                    is String -> value
                    is Number -> { check(key == "iosAppAppleId") { "Unbekanntes Kennungsformat: $key." }; value.toString() }
                    else -> error("Unbekanntes Kennungsformat: $key. Nicht überschreiben.")
                }
            }
            return StoreProductConfiguration(data["enabled"] as? Boolean ?: false, values)
        }
    }
}
data class StoreProductConfigurationSnapshot(val draft: StoreProductConfiguration, val token: String)
interface StoreProductConfigurationServing {
    suspend fun load(): StoreProductConfigurationSnapshot
    suspend fun save(draft: StoreProductConfiguration, expectedToken: String)
}
