package com.nash.skyos.model.catalog

import java.util.UUID

data class DirectOrderIntent(val owner: String, val requestID: String, val payload: String)

interface DirectOrderJournalPersistence {
    fun load(owner: String): DirectOrderIntent?
    fun save(intent: DirectOrderIntent)
    fun remove(owner: String)
}

/** Save must succeed before transport; timeout/reply never implicitly releases an intent. */
class DirectOrderJournal(private val persistence: DirectOrderJournalPersistence) {
    @Synchronized fun validateReceipt(intent: DirectOrderIntent, orderID: String, expectedOrderID: String) {
        check(expectedOrderID.isNotEmpty() && orderID == expectedOrderID && persistence.load(intent.owner) == intent)
    }
    @Synchronized fun release(owner: String, requestID: String, persistCartCompletion: () -> Unit) {
        val existing = persistence.load(owner)
        check(existing != null && existing.owner == owner && existing.requestID == requestID)
        persistCartCompletion()
        check(persistence.load(owner) == existing)
        persistence.remove(owner)
    }
    @Synchronized fun reserve(owner: String, payload: String): DirectOrderIntent {
        require(owner.isNotBlank())
        persistence.load(owner)?.let { existing ->
            check(existing.owner == owner && existing.payload == payload) {
                "Eine gesicherte Bestellanfrage benötigt zuerst eine Prüfung. Bitte Bestellungen oder Support öffnen; nicht erneut bestellen."
            }
            UUID.fromString(existing.requestID)
            return existing
        }
        val intent = DirectOrderIntent(owner, UUID.randomUUID().toString(), payload)
        persistence.save(intent)
        return intent
    }
}
