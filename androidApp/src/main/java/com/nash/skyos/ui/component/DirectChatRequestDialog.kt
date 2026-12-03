package com.nash.skyos.ui.component

import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.colorspace.ColorSpaces
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.DialogProperties
import com.nash.skyos.model.chat.DirectChatRecipient
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownText

@Composable
fun DirectChatRequestDialog(recipient: String, ownHandle: String?, busy: Boolean, error: String?,
    onChange: (String) -> Unit, onSend: () -> Unit, onClose: () -> Unit) {
    val issue = DirectChatRecipient.issue(recipient, ownHandle)
    val scheme = MaterialTheme.colorScheme
    val cue = if (busy) SkydownLottieCue.Pending else if (error != null || (recipient.isNotEmpty() && issue != null))
        SkydownLottieCue.Attention else SkydownLottieCue.Guidance
    val surface = scheme.primary.compositeOver(scheme.skydownSecondaryBackground().copy(alpha = 1f)).convert(ColorSpaces.Srgb)
    val ink = if (SkydownActionTokens.labelUsesWhite(surface.red, surface.green, surface.blue)) Color.White else Color.Black
    val actionInk = if (busy || issue == null) ink else scheme.onSurfaceVariant
    val sendInteraction = remember { MutableInteractionSource() }
    AlertDialog(onDismissRequest = { if (!busy) onClose() }, title = { Text("Neuer Chat", style = SkydownSectionTitleTextStyle) },
        containerColor = skydownPremiumSheetContainerColor(), titleContentColor = scheme.skydownText(), textContentColor = scheme.skydownText(),
        shape = RoundedCornerShape(SkydownUiTokens.sheetHeroRadius), tonalElevation = 0.dp,
        properties = DialogProperties(dismissOnBackPress = !busy, dismissOnClickOutside = !busy), text = {
        Column(Modifier.heightIn(max = 360.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text("Wem möchtest du schreiben?", style = MaterialTheme.typography.titleSmall)
            SkydownPremiumTextField(recipient, onChange, label = "Exakter Chatname",
                placeholderContent = { Text("@skydown_22") }, singleLine = true, enabled = !busy,
                keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.None, autoCorrectEnabled = false))
            Text("Ein führendes @ kannst du mitkopieren. Es gibt kein öffentliches Nutzerverzeichnis.", style = MaterialTheme.typography.bodySmall)
            if (recipient.isNotEmpty() && issue != null) Text(issue, style = MaterialTheme.typography.bodySmall, color = scheme.error)
            Text("Der Kontakt muss deine Anfrage annehmen, bevor Nachrichten möglich sind.", style = MaterialTheme.typography.bodyMedium)
            if (error != null) SelectionContainer { Text(error, style = MaterialTheme.typography.bodySmall, color = scheme.error) }
        }
    }, confirmButton = {
        Button(onClick = { if (!busy && DirectChatRecipient.issue(recipient, ownHandle) == null) onSend() },
            enabled = !busy && issue == null,
            modifier = Modifier.heightIn(min = 48.dp).skydownPressable(sendInteraction, enabled = !busy && issue == null),
            interactionSource = sendInteraction,
            shape = RoundedCornerShape(SkydownUiTokens.buttonCornerRadius), colors = ButtonDefaults.buttonColors(
                containerColor = surface, contentColor = ink, disabledContainerColor = if (busy) surface else scheme.skydownSecondaryBackground(),
                disabledContentColor = actionInk)) {
            SkydownLottieAccent(cue, actionInk, Modifier.size(22.dp))
            Text(if (busy) "Anfrage wird gesendet …" else "Anfrage senden", modifier = Modifier.padding(start = 10.dp))
        }
    }, dismissButton = { TextButton(onClick = { if (!busy) onClose() }, enabled = !busy,
        modifier = Modifier.heightIn(min = 48.dp)) { Text("Abbrechen") } })
}
