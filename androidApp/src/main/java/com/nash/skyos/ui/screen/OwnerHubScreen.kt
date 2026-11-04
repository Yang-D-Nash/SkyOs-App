package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.List
import androidx.compose.material.icons.filled.Description
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
import androidx.compose.material3.OutlinedButton
import com.nash.skyos.ui.component.SkydownWorldSectionHeader
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.skydownTween
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.skydown.shared.text.OwnerHubPrompts
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.rememberSkydownScreenSectionSpacing
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownTopBarTitle
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownContentPadding
import com.nash.skyos.ui.component.skydownPanelSurface
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.theme.SkydownPanelTitleTextStyle
import com.nash.skyos.ui.theme.SpotifyGreen
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownAccentMystic
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun OwnerHubScreen(
    onBack: () -> Unit,
    hasAiAccess: Boolean,
    onOpenAgentWithPrompt: (String) -> Unit,
) {
    val sectionSpacing = rememberSkydownScreenSectionSpacing()
    val colorScheme = MaterialTheme.colorScheme
    val scroll = rememberScrollState()

    Scaffold(
        containerColor = Color.Transparent,
        topBar = {
            TopAppBar(
                title = {
                    SkydownTopBarTitle(
                        title = stringResource(R.string.owner_hub_nav_title),
                    )
                },
                navigationIcon = {
                    SkydownPremiumIconAction(
                        icon = Icons.AutoMirrored.Filled.ArrowBack,
                        contentDescription = stringResource(R.string.common_back),
                        onClick = onBack,
                        modifier = Modifier.padding(start = 4.dp),
                        accent = MaterialTheme.colorScheme.primary,
                        size = 40.dp,
                        iconSize = 19.dp,
                    )
                },
                colors = skydownTopBarColors(),
            )
        },
    ) { innerPadding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .testTag("owner.hub.root")
                .skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Administration),
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(skydownContentPadding(innerPadding))
                    .verticalScroll(scroll),
                verticalArrangement = Arrangement.spacedBy(sectionSpacing),
            ) {
            SkydownWorldSectionHeader(section = "22KYDWN / CONTROL", title = stringResource(R.string.owner_hub_title),
                message = stringResource(R.string.owner_hub_subtitle), world = SkydownAtmosphereWorld.Administration,
                role = com.nash.skyos.ui.component.SkydownWorldHeaderRole.Workspace) {
                Text("Öffnen ist noch keine Systemänderung", style = MaterialTheme.typography.bodySmall,
                    color = colorScheme.onSurfaceVariant)
            }

            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .skydownPanelSurface(
                        accent = colorScheme.skydownAccentMystic(),
                        cornerRadius = SkydownUiTokens.cardCornerRadius,
                        shadowRadius = 8.dp,
                        shadowYOffset = 4.dp,
                    )
                    .padding(SkydownUiTokens.cardPadding),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
            ) {
                Text(
                    text = stringResource(R.string.owner_hub_briefing_title),
                    style = SkydownPanelTitleTextStyle,
                    color = colorScheme.onSurface,
                    modifier = Modifier.testTag("owner.hub.briefing.title"),
                )
                Text(
                    text = stringResource(R.string.owner_hub_briefing_body),
                    style = MaterialTheme.typography.bodySmall,
                    color = colorScheme.onSurface.copy(alpha = 0.72f),
                )
                Text("Öffnet nur einen Entwurf. Erst dein Senden startet die Anfrage und kann Kontingent verbrauchen.", style = MaterialTheme.typography.bodySmall)
                if (!hasAiAccess) Text("Der Agent-Einstieg ist für diesen Zugang gerade nicht verfügbar. Die Übersicht ändert keine Freigaben.", style = MaterialTheme.typography.bodySmall)
                HorizontalDivider()
                BrandActionButton(
                    text = stringResource(R.string.owner_hub_briefing_cta),
                    onClick = { onOpenAgentWithPrompt(OwnerHubPrompts.dailyBriefing) },
                    accent = colorScheme.skydownAccentMystic(),
                    enabled = hasAiAccess,
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("owner.hub.briefing.cta"),
                )
            }

            OwnerHubMetricsDisclosure()

            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 2.dp),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            ) {
                HorizontalDivider(modifier = Modifier.padding(bottom = SkydownUiTokens.stackSpacingMicro))
                Text(
                    text = stringResource(R.string.owner_hub_roadmap_title),
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.SemiBold,
                    color = colorScheme.onBackground,
                )
                Text("Geplant · noch nicht aktiv", style = MaterialTheme.typography.bodySmall, color = colorScheme.onSurfaceVariant)
                Row(
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.List,
                        contentDescription = null,
                        tint = colorScheme.onBackground.copy(alpha = 0.55f),
                        modifier = Modifier.padding(top = 1.dp),
                    )
                    Text(
                        text = stringResource(R.string.owner_hub_roadmap_action_queue),
                        style = MaterialTheme.typography.labelMedium,
                        color = colorScheme.onBackground.copy(alpha = 0.68f),
                    )
                }
                Row(
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(
                        imageVector = Icons.Default.Description,
                        contentDescription = null,
                        tint = colorScheme.onBackground.copy(alpha = 0.55f),
                    )
                    Text(
                        text = stringResource(R.string.owner_hub_roadmap_weekly_pdf),
                        style = MaterialTheme.typography.labelMedium,
                        color = colorScheme.onBackground.copy(alpha = 0.68f),
                    )
                }
            }
            }
        }
    }
}

@Composable
private fun OwnerHubMetricsDisclosure() {
    var expanded by rememberSaveable { mutableStateOf(false) }
    val reduceMotion = rememberSkydownReduceMotion()
    val scheme = MaterialTheme.colorScheme
    Column {
        OutlinedButton(onClick = { expanded = !expanded }, modifier = Modifier.fillMaxWidth()
            .semantics { stateDescription = if (expanded) "Ausgeklappt" else "Eingeklappt" }) {
            Text("Kennzahlen · noch nicht angebunden", modifier = Modifier.weight(1f))
            Icon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null)
        }
        AnimatedVisibility(expanded, enter = expandVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240)),
            exit = shrinkVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240))) {
            Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                SkydownPremiumStatePanel(title = "Kennzahlen noch nicht angebunden",
                    body = "Die vier Bereiche sind Orientierungspunkte, keine Live-Messwerte. Ein Strich bedeutet unbekannt, nicht null.",
                    tone = SkydownFeedbackTone.Warning)
                OwnerHubMetricGrid(listOf(
                    Triple(stringResource(R.string.owner_hub_card_health_title), stringResource(R.string.owner_hub_card_health_subtitle), scheme.primary),
                    Triple(stringResource(R.string.owner_hub_card_growth_title), stringResource(R.string.owner_hub_card_growth_subtitle), SpotifyGreen),
                    Triple(stringResource(R.string.owner_hub_card_quality_title), stringResource(R.string.owner_hub_card_quality_subtitle), scheme.skydownAccentHighlight()),
                    Triple(stringResource(R.string.owner_hub_card_release_title), stringResource(R.string.owner_hub_card_release_subtitle), scheme.skydownAccentMystic()),
                ))
            }
        }
    }
}

@Composable
private fun OwnerHubMetricGrid(items: List<Triple<String, String, Color>>) {
    val columns = if (LocalDensity.current.fontScale >= 1.3f) 1 else 2
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
        items.chunked(columns).forEach { row ->
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                row.forEach { (title, subtitle, accent) -> OwnerHubMetricCard(title, subtitle, accent, Modifier.weight(1f)) }
            }
        }
    }
}

@Composable
private fun OwnerHubMetricCard(
    title: String,
    subtitle: String,
    accent: androidx.compose.ui.graphics.Color,
    modifier: Modifier = Modifier,
) {
    val colorScheme = MaterialTheme.colorScheme
    Column(
        modifier = modifier
            .heightIn(min = 120.dp)
            .skydownPanelSurface(
                accent = accent,
                cornerRadius = 18.dp,
                shadowRadius = 7.dp,
                shadowYOffset = 3.dp,
            )
            .padding(12.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
    ) {
        Text(
            text = title,
            style = MaterialTheme.typography.labelLarge,
            fontWeight = FontWeight.Bold,
            color = accent,
        )
        Text(
            text = subtitle,
            style = MaterialTheme.typography.labelSmall,
            color = colorScheme.onSurface.copy(alpha = 0.72f),
        )
        Spacer(modifier = Modifier.height(8.dp))
        Text(
            text = stringResource(R.string.owner_hub_metric_placeholder),
            style = MaterialTheme.typography.headlineMedium,
            fontWeight = FontWeight.Bold,
            color = colorScheme.onSurface,
        )
        Text("Noch kein Messwert", style = MaterialTheme.typography.bodySmall, color = colorScheme.onSurfaceVariant)
    }
}
