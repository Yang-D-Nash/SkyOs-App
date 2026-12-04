package com.nash.skyos.data.repository

import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.FirebaseFunctionsException
import kotlinx.coroutines.CancellationException

/** No raw provider/internal errors in consumer UI. Cancellation is never converted to a retry. */
internal suspend fun <T> withChatServiceErrors(block: suspend () -> T): T = try {
    block()
} catch (cancel: CancellationException) {
    throw cancel
} catch (error: FirebaseFunctionsException) {
    val message = when (error.code) {
        // Angemeldet und trotzdem abgewiesen: Die App-Bestätigung (App Check) fehlt, nicht die Anmeldung (wie iOS).
        FirebaseFunctionsException.Code.UNAUTHENTICATED -> if (FirebaseAuth.getInstance().currentUser != null)
            "Die App konnte beim Dienst nicht bestätigt werden. Bitte versuche es gleich erneut. Hilft das nicht, aktualisiere die App."
            else "Bitte melde dich erneut an, um deine Gespräche zu öffnen."
        FirebaseFunctionsException.Code.PERMISSION_DENIED -> "Diese Aktion ist für dein Konto momentan nicht erlaubt."
        FirebaseFunctionsException.Code.UNAVAILABLE -> "Der Dienst ist momentan nicht erreichbar. Bitte später erneut versuchen."
        FirebaseFunctionsException.Code.DEADLINE_EXCEEDED -> "Der Dienst antwortet gerade nicht. Dein Entwurf bleibt erhalten. Bitte erneut versuchen."
        FirebaseFunctionsException.Code.RESOURCE_EXHAUSTED -> "Das Nutzungslimit ist erreicht. Bitte später erneut versuchen."
        FirebaseFunctionsException.Code.ABORTED -> "Der Serverstand wurde geändert. Bitte neu laden, bevor du die Aktion wiederholst."
        FirebaseFunctionsException.Code.NOT_FOUND -> "Der Kontakt oder Eintrag wurde nicht gefunden. Bitte Auswahl und Chatnamen prüfen."
        FirebaseFunctionsException.Code.ALREADY_EXISTS -> "Diese Referenz ist bereits vergeben. Bitte den Serverstand neu laden."
        FirebaseFunctionsException.Code.INVALID_ARGUMENT -> "Bitte prüfe deine Eingaben und die zulässige Textlänge."
        FirebaseFunctionsException.Code.FAILED_PRECONDITION -> "Diese Aktion ist im aktuellen Zustand noch nicht möglich. Bitte neu laden."
        else -> "Die Aktion konnte nicht abgeschlossen werden. Bitte später erneut versuchen."
    }
    throw IllegalStateException(message, error)
}
