package com.nash.skyos.data

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.FirebaseFunctions
import com.nash.skyos.model.catalog.DirectOrderIntent
import com.skydown.shared.model.CartItem
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.ensureActive
import org.json.JSONObject

/** Device read until explicit confirmation; resending may complete the original order, never confirms payment. */
object DirectOrderRecoveryClient {
    fun saved(owner: String): DirectOrderIntent? {
        check(FirebaseAuth.getInstance().currentUser?.uid == owner)
        return CheckoutPendingStore.loadDirectOrder(owner)
    }
    private fun lines(intent: DirectOrderIntent): List<JSONObject> {
        val items = JSONObject(intent.payload).getJSONArray("items")
        require(items.length() in 1..100)
        return (0 until items.length()).map(items::getJSONObject).onEach { line ->
            val quantity = line.get("quantity") as? Number ?: error("Gesicherte Menge ungültig.")
            require(quantity.toDouble() == quantity.toInt().toDouble() && quantity.toInt() in 1..10)
            require(line.getString("productId").isNotEmpty() && '/' !in line.getString("productId"))
            require(line.getString("size").isNotBlank())
        }
    }
    fun summary(intent: DirectOrderIntent): String {
        val items = lines(intent).joinToString("\n") {
        "${it.getInt("quantity")} × ${it.optString("name", "Piece").take(120)}"
        }
        val data = JSONObject(intent.payload)
        val details = listOf("customerName", "customerEmail", "shippingAddress", "paymentMethod")
            .mapNotNull { key -> (data.opt(key) as? String)?.takeIf(String::isNotBlank)?.take(1000) }.joinToString("\n")
        return if (details.isEmpty()) items else "$items\n\nGesicherte Angaben:\n$details"
    }
    fun matches(intent: DirectOrderIntent, cart: List<CartItem>): Boolean {
        val lines = lines(intent)
        if (cart.isEmpty()) return true
        if (lines.size != cart.size) return false
        val remaining = cart.toMutableList()
        fun JSONObject.optional(key: String) = if (isNull(key) || !has(key)) null else getString(key)
        for (line in lines) {
            val index = remaining.indexOfFirst {
                it.item.id == line.getString("productId") && it.catalogVariantId == line.optional("catalogVariantId") &&
                    it.size == line.getString("size") && it.color == line.optional("color") && it.quantity == line.getInt("quantity")
            }
            if (index < 0) return false
            remaining.removeAt(index)
        }
        return remaining.isEmpty()
    }
    suspend fun resume(intent: DirectOrderIntent): String {
        kotlinx.coroutines.currentCoroutineContext().ensureActive()
        check(saved(intent.owner) == intent)
        fun plain(value: Any?): Any? = when (value) {
            JSONObject.NULL -> null
            is JSONObject -> value.keys().asSequence().associateWith { plain(value.get(it)) }
            is org.json.JSONArray -> (0 until value.length()).map { plain(value.get(it)) }
            else -> value
        }
        val source = JSONObject(intent.payload).put("directOrderRequestID", intent.requestID)
        val response = FirebaseFunctions.getInstance("us-central1").getHttpsCallable("submitMerchOrder").call(plain(source)).await()
        check(FirebaseAuth.getInstance().currentUser?.uid == intent.owner)
        val order = ((response.data as? Map<*, *>)?.get("orderId") as? String)?.takeIf(String::isNotBlank)
            ?: error("Bestellzuordnung noch nicht bestätigt.")
        check(order == CheckoutPendingStore.expectedDirectOrderID(intent.owner, intent.requestID))
        return order
    }
}
