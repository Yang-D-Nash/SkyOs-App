package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.background
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownHeroTitleTextStyle

/** Brand poetry, not a factual claim. No animation loop or remote content. */
@Composable
fun HomeHorizonStatement() {
    val scheme = MaterialTheme.colorScheme
    Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(SkydownUiTokens.heroCornerRadius))
        .background(scheme.surface).background(Brush.linearGradient(listOf(scheme.primary.copy(alpha = .16f), Color.Transparent,
            scheme.secondary.copy(alpha = .20f)))).padding(22.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            Text("22 / SKYDOWN", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            HorizontalDivider(Modifier.weight(1f), color = MaterialTheme.colorScheme.secondary.copy(alpha = .35f))
        }
        SelectionContainer { Text(stringResource(R.string.home_horizon_statement), style = SkydownHeroTitleTextStyle) }
        Text(stringResource(R.string.home_horizon_caption), style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        HorizontalDivider(Modifier.fillMaxWidth(.25f).align(Alignment.End), color = scheme.secondary.copy(alpha = .45f), thickness = 2.dp)
    }
}
