package com.nash.skyos.ui.component

import androidx.compose.runtime.Composable
import com.nash.skyos.data.AiMembershipUiState
import com.nash.skyos.data.membershipOffer

/** Price/read/verification feedback only; never confirms payment or grants an entitlement. */
@Composable
fun AiMembershipFeedback(state: AiMembershipUiState) {
    when {
        state.isPurchasing -> SkydownPremiumStatePanel(title = "Kauf oder Wiederherstellung wird geprüft",
            body = "Prüfe gegebenenfalls den Store-Dialog. Erst die Bestätigung im Konto zeigt deine Freigabe; bitte nicht erneut starten.", loading = true)
        state.isLoading -> SkydownPremiumStatePanel(title = "Store-Angebote werden geladen",
            body = "Preise und verfügbare Laufzeiten werden abgefragt. Es wird noch kein Kauf gestartet.", loading = true)
        state.errorMessage.isNotBlank() -> SkydownPremiumStatePanel(title = "Abo-Status prüfen",
            body = state.errorMessage + "\n\nPrüfe Store und Kontostatus, bevor du einen Kauf oder eine Wiederherstellung wiederholst.", tone = SkydownFeedbackTone.Error)
        state.successMessage.isNotBlank() -> SkydownPremiumStatePanel(title = "Rückmeldung zum Abo",
            body = state.successMessage + "\n\nVerbindlich bleibt der geprüfte Kontostatus.")
        state.products.none { (if (state.selectedAnnual) it.yearly else it.monthly)?.membershipOffer(state.selectedAnnual) != null } ->
            SkydownPremiumStatePanel(title = "Gewählte Laufzeit noch nicht verfügbar",
                body = "Für diese Laufzeit liegt derzeit kein Store-Angebot vor. Prüfe die andere Laufzeit oder versuche es später erneut.", tone = SkydownFeedbackTone.Warning)
    }
}
