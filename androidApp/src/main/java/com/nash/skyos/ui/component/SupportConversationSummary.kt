package com.nash.skyos.ui.component

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.compose.ui.graphics.Color

@Composable
fun SupportConversationSummary(title: String, details: String, status: String) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    val reduceMotion = rememberSkydownReduceMotion()
    val scheme = MaterialTheme.colorScheme
    Surface(Modifier.fillMaxWidth().skydownPanelSurface(cornerRadius = SkydownUiTokens.elevatedPanelRadius,
        appearance = SkydownPanelAppearance.Quiet), color = Color.Transparent) {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text(title, style = MaterialTheme.typography.titleMedium, modifier = Modifier.semantics { heading() })
            Text(when (status) {
                "in_progress" -> stringResource(R.string.support_summary_active)
                "closed" -> stringResource(R.string.support_summary_closed)
                "requested", "assigned" -> stringResource(R.string.support_summary_waiting)
                else -> stringResource(R.string.support_summary_unknown)
            }, style = MaterialTheme.typography.bodySmall, color = scheme.onSurfaceVariant)
            TextButton(onClick = { expanded = !expanded }) { Text(if (expanded) stringResource(R.string.support_summary_hide) else stringResource(R.string.support_summary_show)) }
            AnimatedVisibility(expanded, enter = expandVertically(animationSpec = skydownTween(if (reduceMotion) 0 else SkydownMotionTokens.statusEnterDurationMillis)),
                exit = shrinkVertically(animationSpec = skydownTween(if (reduceMotion) 0 else SkydownMotionTokens.statusEnterDurationMillis))) {
                SelectionContainer { Text(details, style = MaterialTheme.typography.bodyLarge,
                    modifier = Modifier.heightIn(max = 160.dp).verticalScroll(rememberScrollState())) }
            }
        }
    }
}
