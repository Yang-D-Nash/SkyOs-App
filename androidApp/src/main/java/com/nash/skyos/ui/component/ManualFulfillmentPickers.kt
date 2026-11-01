package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Column
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import com.nash.skyos.data.ManualFulfillmentPresentation

/** Selection only: legal transitions still come from the existing feature policy. */
@Composable
fun ManualFulfillmentStatusPicker(value: String, saved: String?, enabled: Boolean, onChange: (String) -> Unit) {
    Column {
        Text(saved?.let { "Gespeichert: ${ManualFulfillmentPresentation.title(it)}" } ?: "Gespeicherter Status noch nicht geladen",
            style = MaterialTheme.typography.bodySmall)
        SkydownEditorChoiceField(label = "Entwurf: Bearbeitung", value = value,
            choices = ManualFulfillmentPresentation.choices(saved ?: "preparing").map { it to ManualFulfillmentPresentation.title(it) },
            enabled = enabled, onChange = onChange)
    }
}

@Composable
fun ManualFulfillmentCarrierPicker(value: String, enabled: Boolean, onChange: (String) -> Unit) {
    SkydownEditorChoiceField(label = "Versanddienstleister (optional)", value = value,
        choices = ManualFulfillmentPresentation.carriers.map { it to ManualFulfillmentPresentation.carrierTitle(it) },
        enabled = enabled, onChange = onChange)
}
