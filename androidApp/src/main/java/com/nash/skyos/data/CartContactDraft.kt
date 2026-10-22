package com.nash.skyos.data

/** Optional local contact draft. No payment method, consent or order authority. */
data class CartContactDraft(val name: String, val email: String, val whatsApp: String,
    val street: String, val extra: String, val postalCode: String, val city: String, val country: String) {
    fun validate() {
        require(listOf(name, email, whatsApp, street, extra, postalCode, city, country).all { it.length <= 500 }) {
            "Kontakt- oder Adressfeld ist zu lang."
        }
    }
}
