package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.unit.dp
import com.nash.skyos.ui.theme.SkydownFieldLabelTextStyle

/** Menu state is transient; selected values belong to the feature's draft. */
@Composable
fun SkydownEditorChoiceField(label: String, value: String, choices: List<Pair<String, String>>,
    modifier: Modifier = Modifier, enabled: Boolean = true, onChange: (String) -> Unit) {
    var open by remember { mutableStateOf(false) }
    LaunchedEffect(value, enabled, choices, label) { open = false }
    val currentChoices by rememberUpdatedState(choices)
    val currentEnabled by rememberUpdatedState(enabled)
    val currentValue by rememberUpdatedState(value)
    val currentTitle = choices.firstOrNull { it.first == value }?.second ?: value
    val scheme = MaterialTheme.colorScheme
    Box(modifier.fillMaxWidth()) {
        OutlinedButton(onClick = { open = true }, enabled = enabled,
            shape = RoundedCornerShape(SkydownUiTokens.elevatedPanelRadius),
            contentPadding = PaddingValues(horizontal = 12.dp, vertical = 8.dp),
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)
                .skydownPanelSurface(cornerRadius = SkydownUiTokens.elevatedPanelRadius,
                    appearance = SkydownPanelAppearance.Quiet)
                .semantics { stateDescription = currentTitle }) {
            Row(Modifier.fillMaxWidth().heightIn(min = 48.dp), verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text(label, style = SkydownFieldLabelTextStyle, color = scheme.onSurface.copy(alpha = if (enabled) .92f else .38f))
                    Text(currentTitle, style = MaterialTheme.typography.bodyLarge, color = scheme.onSurface.copy(alpha = if (enabled) 1f else .38f))
                }
                Icon(Icons.Default.ExpandMore, contentDescription = null, modifier = Modifier.size(20.dp),
                    tint = scheme.onSurfaceVariant.copy(alpha = if (enabled) 1f else .38f))
            }
        }
        DropdownMenu(expanded = open && enabled, onDismissRequest = { open = false }) {
            choices.forEach { (id, title) ->
                DropdownMenuItem(text = { Text(title) }, onClick = {
                    open = false
                    if (currentEnabled && currentValue == value && currentChoices == choices &&
                        id != currentValue && currentChoices.any { it.first == id }) onChange(id)
                },
                    modifier = Modifier.semantics { selected = id == value },
                    trailingIcon = { if (id == value) Icon(Icons.Default.Check, contentDescription = null) })
            }
            if (choices.none { it.first == value }) {
                DropdownMenuItem(text = { Text(currentTitle) }, onClick = { open = false },
                    modifier = Modifier.semantics { selected = true },
                    trailingIcon = { Icon(Icons.Default.Check, contentDescription = null) })
            }
        }
    }
}
