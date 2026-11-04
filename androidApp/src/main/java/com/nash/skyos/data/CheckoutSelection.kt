package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Source
import com.nash.skyos.data.repository.toSharedMerchandiseItem
import com.skydown.shared.model.CartItem
import com.skydown.shared.usecase.MerchandiseVariantResolver
import kotlinx.coroutines.tasks.await

/** Selection identity only: restored prices, stock and eligibility always come from server. */
data class CheckoutSelection(val productId: String, val variantId: String, val size: String,
    val color: String?, val quantity: Int) {
    fun validate() {
        require(productId.isNotBlank() && productId.length <= 200 && '/' !in productId &&
            variantId.isNotBlank() && variantId.length <= 200 && size.isNotBlank() && size.length <= 100 &&
            (color?.length ?: 0) <= 100 && quantity in 1..10) { "Gespeicherte Auswahl ist ungültig." }
    }
    companion object {
        fun from(item: CartItem) = CheckoutSelection(requireNotNull(item.item.id),
            requireNotNull(item.catalogVariantId), item.size, item.color, item.quantity).also { it.validate() }
    }
}

class CheckoutSelectionRevalidation {
    suspend fun restore(uid: String?, selection: List<CheckoutSelection>): List<CartItem> {
        require(selection.size <= 100)
        val restored = mutableListOf<CartItem>()
        val db = FirebaseFirestore.getInstance()
        for (line in selection) {
            line.validate()
            check(FirebaseAuth.getInstance().currentUser?.uid == uid) { "Konto hat sich geändert." }
            val snapshot = db.collection("merchandise").document(line.productId).get(Source.SERVER).await()
            check(FirebaseAuth.getInstance().currentUser?.uid == uid) { "Konto hat sich geändert." }
            check(!snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites()) { "Katalogstatus unklar." }
            val item = snapshot.toSharedMerchandiseItem() ?: error("Ein Piece ist nicht mehr verfügbar. Bitte Auswahl neu prüfen.")
            check(item.available && item.availableForSale && item.isVisibleInApp && !item.isArchived && item.source == "manual") {
                "Ein Piece ist aktuell nicht verkäuflich. Die alte Auswahl bleibt zur Prüfung gesichert."
            }
            val variant = MerchandiseVariantResolver.resolveVariant(item, line.size, line.color).getOrThrow()
            check(variant.availableForSale && variant.id == line.variantId && variant.price.isFinite() && variant.price > 0 &&
                (variant.price * line.quantity).isFinite() &&
                variant.currency.trim().equals(item.currency.trim(), true)) { "Variante oder Preis benötigt eine Prüfung." }
            check(!item.trackInventory || (variant.stockQuantity ?: item.stockQuantity ?: 0) >= line.quantity) { "Bestand reicht nicht aus." }
            restored += CartItem(item, line.size, line.color, line.quantity, sku = variant.sku,
                unitPrice = variant.price, catalogVariantId = variant.id)
        }
        return restored
    }
}
