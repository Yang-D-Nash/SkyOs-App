package com.nash.skyos.ui.component

import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

@Composable
internal fun DirectChatComposerField(draft: String, onDraft: (String) -> Unit, focus: MutableInteractionSource, modifier: Modifier) {
    val scheme = MaterialTheme.colorScheme
    BasicTextField(value = draft, onValueChange = onDraft, interactionSource = focus,
        modifier = modifier.padding(start = 18.dp, top = 13.dp, bottom = 13.dp, end = 4.dp),
        textStyle = MaterialTheme.typography.bodyLarge.copy(color = scheme.onSurface),
        cursorBrush = SolidColor(scheme.primary), minLines = 1, maxLines = DirectChatComposerTokens.visibleLines,
        keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
        decorationBox = { inner ->
            Box {
                if (draft.isEmpty()) Text(stringResource(R.string.chat_composer_message),
                    style = MaterialTheme.typography.bodyLarge, color = scheme.onSurfaceVariant, maxLines = 1)
                inner()
            }
        })
}
