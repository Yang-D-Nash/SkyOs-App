package com.nash.skyos.ui.component

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.Image
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownCardBackground

@Composable
fun PromptStageHeader(title: String, subtitle: String, icon: ImageVector, accent: Color, onDismiss: () -> Unit) {
    val scheme = MaterialTheme.colorScheme
    Surface(color = Color.Transparent) {
        Column {
            Row(Modifier.padding(start = 20.dp, top = 20.dp, end = 20.dp),
                verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                Image(painterResource(R.drawable.skydown_brand_logo), contentDescription = null,
                    modifier = Modifier.size(52.dp), contentScale = ContentScale.Fit)
                Icon(icon, contentDescription = null, tint = accent)
                androidx.compose.foundation.layout.Spacer(Modifier.weight(1f))
                SkydownPremiumIconAction(icon = Icons.Default.Close, contentDescription = stringResource(R.string.common_close),
                    accent = scheme.onSurface, size = 44.dp, iconSize = 16.dp, onClick = onDismiss)
            }
            SkydownWorldSectionHeader(section = "SKYDOWN", title = title, message = subtitle,
                world = SkydownAtmosphereWorld.Intelligence)
        }
    }
}

/** Optional content only. Opening never changes request settings or executes anything. */
@Composable
fun PromptOptionalSection(title: String, summary: String, accent: Color, content: @Composable ColumnScope.() -> Unit) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    val reduceMotion = rememberSkydownReduceMotion()
    val state = stringResource(if (expanded) R.string.home_story_expanded else R.string.home_story_collapsed)
    Surface(shape = RoundedCornerShape(24.dp), color = MaterialTheme.colorScheme.skydownCardBackground(),
        border = BorderStroke(1.dp, accent.copy(alpha = .24f))) {
        Column(Modifier.padding(16.dp)) {
            Surface(onClick = { expanded = !expanded }, color = Color.Transparent,
                modifier = Modifier.fillMaxWidth().semantics { stateDescription = state; role = Role.Button }) {
                Row(Modifier.heightIn(min = 48.dp), verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(title, style = MaterialTheme.typography.titleSmall)
                        Text(summary, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.skydownSecondaryText())
                    }
                    SkydownAnimatedIcon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null, tint = accent)
                }
            }
            AnimatedVisibility(expanded,
                enter = expandVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240)),
                exit = shrinkVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240))) {
                Column(Modifier.padding(top = 14.dp), verticalArrangement = Arrangement.spacedBy(12.dp), content = content)
            }
        }
    }
}
