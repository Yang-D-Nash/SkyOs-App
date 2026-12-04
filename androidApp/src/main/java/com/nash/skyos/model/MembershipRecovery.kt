package com.nash.skyos.model

enum class MembershipRecoveryPhase { Idle, Checking, None, Pending, Unresolved, Confirmed, Review, Retry }
/** `Foreground` re-checks at most every 5 min while nothing is open; purchase/store events stay immediate. */
enum class MembershipRecoveryReason { Automatic, Event, Foreground, Manual }
data class MembershipRecoveryContext(val accountID: String, val revision: String)
data class MembershipRecoveryAdmission(val status: String, val provider: String, val productID: String)
data class MembershipRecoveryReceipt(val productID: String, val proof: String, val binding: String?, val pending: Boolean)
data class MembershipRecoveryConfirmation(val status: String, val provider: String?, val plan: String?)
data class MembershipRecoveryState(val phase: MembershipRecoveryPhase = MembershipRecoveryPhase.Idle) {
    val blocksPurchase get() = phase != MembershipRecoveryPhase.None
    val title get() = when (phase) {
        MembershipRecoveryPhase.Idle, MembershipRecoveryPhase.Checking -> "Kaufstatus wird geprüft"
        MembershipRecoveryPhase.None -> "Kein offener Kauf gefunden"
        MembershipRecoveryPhase.Pending -> "Bestätigung steht aus"
        MembershipRecoveryPhase.Unresolved -> "Offenen Kauf weiter prüfen"
        MembershipRecoveryPhase.Confirmed -> "Abo serverseitig bestätigt"
        MembershipRecoveryPhase.Review -> "Storekonto prüfen"
        MembershipRecoveryPhase.Retry -> "Status gerade nicht verfügbar"
    }
    val message get() = when (phase) {
        MembershipRecoveryPhase.Idle, MembershipRecoveryPhase.Checking -> "Wir prüfen vorhandene Käufe. Es wird keine neue Zahlung gestartet."
        MembershipRecoveryPhase.None -> "Kein offener Kaufstart sichtbar. Dein geprüfter Kontostatus bleibt maßgeblich."
        MembershipRecoveryPhase.Pending -> "Der Store meldet eine ausstehende Zahlung. Nach Bestätigung wird beim nächsten Öffnen erneut geprüft. Bitte nicht erneut kaufen."
        MembershipRecoveryPhase.Unresolved -> "Der Kaufstatus ist noch nicht eindeutig. Es wird kein weiterer Kauf gestartet. Status aktualisieren oder im ursprünglichen Store bzw. über Support prüfen."
        MembershipRecoveryPhase.Confirmed -> "Der Storebeleg wurde serverseitig abgeglichen. Deinen Zugang zeigt der aktualisierte Kontostatus."
        MembershipRecoveryPhase.Review -> "Kauf, Produkt oder Storekonto sind nicht eindeutig zugeordnet. Bitte ursprüngliches Konto oder Support prüfen; keine zweite Zahlung starten."
        MembershipRecoveryPhase.Retry -> "Verbindung oder Abgleich ist fehlgeschlagen. Dein bisheriger Zugang bleibt unverändert. Status erneut prüfen, nicht erneut bezahlen."
    }
}

interface MembershipRecoveryServing {
    suspend fun inspect(accountID: String): MembershipRecoveryAdmission?
    suspend fun owned(): List<MembershipRecoveryReceipt>
    suspend fun sync(receipts: List<MembershipRecoveryReceipt>, accountID: String): MembershipRecoveryConfirmation
    suspend fun refresh(context: MembershipRecoveryContext)
}
