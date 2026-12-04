package com.nash.skyos.ui.model

/**
 * Was die Co-Writer-Karte auf Home für das aktuelle Konto tut. Reine Entscheidung ohne IO; sie gewährt keinen
 * Zugang, sie spiegelt nur `AppFeatureFlagsStore.allowsAiAccess`. iOS: `CoWriterHomeEntry.swift`.
 */
enum class CoWriterHomeEntry {
    /** KI-Zugang vorhanden: direkt in den Co-Writer. */
    Open,
    /** Gast: Anmeldung führt zur KI. */
    SignIn,
    /** Angemeldet, aber KI-Einwilligung fehlt: die KI-Seite bietet die Freischaltung an. */
    Unlock,
    /** KI pausiert, aus oder nur fürs Team: keine Karte. */
    Hidden;

    companion object {
        fun resolve(aiEnabled: Boolean, accessOff: Boolean, adminOnly: Boolean,
            signedIn: Boolean, hasConsent: Boolean, isStaff: Boolean): CoWriterHomeEntry = when {
            !aiEnabled || accessOff -> Hidden
            !signedIn -> if (adminOnly) Hidden else SignIn
            adminOnly && !isStaff -> Hidden
            !hasConsent -> Unlock
            else -> Open
        }
    }
}
