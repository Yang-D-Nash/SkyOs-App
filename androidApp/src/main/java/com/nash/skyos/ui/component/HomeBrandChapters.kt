package com.nash.skyos.ui.component

import com.nash.skyos.ui.theme.SkydownHeroTitleTextStyle
import com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Checkroom
import androidx.compose.material.icons.filled.Code
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.GraphicEq
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.Remove
import androidx.compose.material.icons.filled.Tune
import androidx.compose.material.icons.filled.Videocam
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.font.FontWeight
import com.nash.skyos.R
import com.nash.skyos.ui.theme.skydownAccent
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownAccentMystic
import com.nash.skyos.ui.theme.skydownCardBackground
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownText
/** iOS HomeServicesOverview: numbered brand chapters, one open section, real destinations. */
@Composable
fun HomeBrandChapters(onOpenMerch: () -> Unit, onOpenStudio: (() -> Unit)?, onPrepareProject: () -> Unit) {
    var expanded by rememberSaveable { mutableStateOf<String?>(null) }
    var showsBrandStory by rememberSaveable { mutableStateOf(false) }
    val uriHandler = LocalUriHandler.current
    val storyState = stringResource(if (showsBrandStory) R.string.home_story_expanded else R.string.home_story_collapsed)
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val largeType = LocalDensity.current.fontScale >= 1.5f
    val ids = listOf("video", "studio", "development", "merch")
    val titles = listOf("Video", "Studio", "Apps & AI", "Merch")
    val previews = listOf("Konzept. Kamera. Schnitt.", "Dein Sound. Klar ausgearbeitet.",
        "Aus einer Idee wird ein Produkt.", "Die Marke wird tragbar.")
    val scopes = listOf("Musikvideos · Content · Schnitt", "Recording · Mixing · Mastering",
        "App-Entwicklung · KI-Expertise", "Kollektionen · Designs · Varianten")
    val details = listOf(
        "Musikvideos, Content und visuelle Projekte – vom ersten Gedanken bis zum fertigen Schnitt. Gemeinsam klären wir Format, Stil und Umfang.",
        "Recording, Mixing und Mastering. Wir arbeiten an Performance, Klang und einem Ergebnis, das zur Musik passt.",
        "App-Entwicklung und KI-Expertise für konkrete Aufgaben. Erst das Problem verstehen, dann Funktionen und Umsetzung sinnvoll aufbauen.",
        "Eigene Pieces und Kollektionen von Skydown. Entdecke verfügbare Designs, Varianten und Produktdetails direkt im Shop.")
    val accents = listOf(scheme.skydownAccentHighlight(), scheme.skydownAccent(), scheme.skydownAccentMystic(), scheme.skydownText())
    val icons = listOf(Icons.Default.Videocam, Icons.Default.GraphicEq, Icons.Default.Code, Icons.Default.Checkroom)
    Column(verticalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.testTag("home.services")) {
        Text("22KYDWN / CREATIVE STUDIO", style = MaterialTheme.typography.labelSmall, color = scheme.skydownSecondaryText())
        Text(stringResource(R.string.home_chapter_headline), style = SkydownHeroTitleTextStyle,
            modifier = Modifier.semantics { heading() })
        Text(stringResource(R.string.home_chapter_intro),
            style = MaterialTheme.typography.bodyMedium, color = scheme.skydownSecondaryText())
        ids.forEachIndexed { index, id ->
            val open = expanded == id
            val accent = accents[index]
            val chapterState = stringResource(if (open) R.string.home_story_expanded else R.string.home_story_collapsed)
            Surface(shape = RoundedCornerShape(24.dp),
                color = scheme.skydownSecondaryBackground(),
                tonalElevation = 0.dp,
                shadowElevation = if (open) 12.dp else 5.dp,
                border = BorderStroke(1.dp, accent.copy(alpha = if (open) .55f else .25f))) {
                Column(Modifier.background(Brush.linearGradient(listOf(accent.copy(alpha = if (open) .17f else .10f), Color.Transparent)))
                    .drawBehind {
                        drawRoundRect(color = accent.copy(alpha = if (open) .95f else .55f),
                            topLeft = Offset(0f, 22.dp.toPx()),
                            size = Size(4.dp.toPx(), (size.height - 44.dp.toPx()).coerceAtLeast(0f)),
                            cornerRadius = androidx.compose.ui.geometry.CornerRadius(2.dp.toPx()))
                    }) {
                    Surface(onClick = { expanded = if (open) null else id }, color = Color.Transparent,
                        modifier = Modifier.fillMaxWidth().testTag("home.services.$id")
                            .semantics { role = Role.Button; stateDescription = chapterState }) {
                        Row(Modifier.padding(if (largeType) 16.dp else 18.dp),
                            horizontalArrangement = Arrangement.spacedBy(if (largeType) 10.dp else 14.dp),
                            verticalAlignment = if (largeType) Alignment.Top else Alignment.CenterVertically) {
                            Surface(shape = RoundedCornerShape(16.dp), color = Color.Transparent,
                                border = BorderStroke(1.dp, accent.copy(alpha = .30f))) {
                                Column(Modifier.width(if (largeType) 44.dp else 54.dp).heightIn(min = if (largeType) 52.dp else 68.dp)
                                    .background(Brush.linearGradient(listOf(accent.copy(alpha = if (scheme.skydownIsDarkPalette()) .26f else .14f), accent.copy(alpha = .04f))))
                                    .padding(vertical = 10.dp),
                                    horizontalAlignment = Alignment.CenterHorizontally,
                                    verticalArrangement = Arrangement.spacedBy(8.dp, Alignment.CenterVertically)) {
                                    if (!largeType) Text("0${index + 1}", style = MaterialTheme.typography.labelSmall, color = scheme.skydownText())
                                    Icon(icons[index], contentDescription = null, tint = accent)
                                }
                            }
                            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                                Text(titles[index], style = SkydownSectionTitleTextStyle)
                                Text(scopes[index], style = MaterialTheme.typography.bodyMedium,
                                    color = scheme.skydownSecondaryText())
                            }
                            Box(Modifier.heightIn(min = 48.dp), contentAlignment = Alignment.Center) {
                                Surface(shape = CircleShape, color = accent.copy(alpha = if (open) .22f else .09f),
                                    border = BorderStroke(1.dp, accent.copy(alpha = if (open) .60f else .28f))) {
                                    Box(Modifier.size(36.dp), contentAlignment = Alignment.Center) {
                                        SkydownAnimatedIcon(if (open) Icons.Default.Remove else Icons.Default.Add,
                                            contentDescription = null, tint = accent)
                                    }
                                }
                            }
                        }
                    }
                    AnimatedVisibility(visible = open,
                        enter = androidx.compose.animation.expandVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240)) +
                            androidx.compose.animation.fadeIn(animationSpec = skydownTween(if (reduceMotion) 0 else 240)),
                        exit = androidx.compose.animation.shrinkVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240))) {
                        Column(Modifier.padding(start = if (largeType) 18.dp else 24.dp, end = if (largeType) 18.dp else 24.dp, bottom = 20.dp),
                            verticalArrangement = Arrangement.spacedBy(16.dp)) {
                            HorizontalDivider(color = accent.copy(alpha = .35f))
                            Text(previews[index], style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.SemiBold, color = scheme.skydownText())
                            Text(details[index], style = MaterialTheme.typography.bodyLarge, color = scheme.skydownSecondaryText())
                            if (id == "studio") {
                                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.Top) {
                                        Icon(Icons.Default.Mic, contentDescription = null, modifier = Modifier.size(20.dp), tint = accent)
                                        Text(stringResource(R.string.home_brand_chapters_recording_yang_d_nash), style = MaterialTheme.typography.bodyMedium,
                                            fontWeight = FontWeight.Medium, color = scheme.skydownText())
                                    }
                                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.Top) {
                                        Icon(Icons.Default.Tune, contentDescription = null, modifier = Modifier.size(20.dp), tint = accent)
                                        Text("Mixing & Mastering · Nicma", style = MaterialTheme.typography.bodyMedium,
                                            fontWeight = FontWeight.Medium, color = scheme.skydownText())
                                    }
                                }
                            }
                            FilledTonalButton(onClick = when (id) {
                                "merch" -> onOpenMerch
                                "studio" -> onOpenStudio ?: onPrepareProject
                                else -> onPrepareProject
                            }, shape = RoundedCornerShape(14.dp),
                                colors = ButtonDefaults.filledTonalButtonColors(containerColor = scheme.skydownCardBackground(), contentColor = scheme.skydownText()),
                                border = BorderStroke(1.dp, accent.copy(alpha = .45f)),
                                modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp)) {
                                Text(when {
                                    id == "merch" -> "Kollektion entdecken"
                                    id == "studio" && onOpenStudio != null -> "Studio & Leistungen entdecken"
                                    else -> "Projekt vorbereiten"
                                }, modifier = Modifier.weight(1f))
                                Icon(Icons.AutoMirrored.Filled.ArrowForward, contentDescription = null, tint = accent)
                            }
                            Text(when {
                                id == "merch" -> "Designs, Varianten und Produktdetails im Shop."
                                id == "studio" && onOpenStudio != null -> "Studio-Leistungen und Pakete ansehen."
                                else -> "Lokaler Entwurf · kein Versand, keine Buchung."
                            }, style = MaterialTheme.typography.bodySmall, color = scheme.skydownSecondaryText())
                            if (id == "studio" && onOpenStudio != null) TextButton(onClick = onPrepareProject) {
                                Text(stringResource(R.string.home_brand_chapters_prepare_your_own_project))
                            }
                        }
                    }
                }
            }
        }
        TextButton(onClick = { showsBrandStory = !showsBrandStory },
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("home.brand_story")
                .semantics { stateDescription = storyState }) {
            Text(stringResource(R.string.home_story_title), modifier = Modifier.weight(1f))
            SkydownAnimatedIcon(if (showsBrandStory) Icons.Default.ExpandLess else Icons.Default.ExpandMore,
                contentDescription = null)
        }
        AnimatedVisibility(visible = showsBrandStory,
            enter = androidx.compose.animation.expandVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240)) +
                androidx.compose.animation.fadeIn(animationSpec = skydownTween(if (reduceMotion) 0 else 240)),
            exit = androidx.compose.animation.shrinkVertically(animationSpec = skydownTween(if (reduceMotion) 0 else 240))) {
            Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Text(stringResource(R.string.home_story_metaphor_label), style = MaterialTheme.typography.labelMedium)
                Text(stringResource(R.string.home_story_metaphor), style = SkydownSectionTitleTextStyle)
                HorizontalDivider()
                Text(stringResource(R.string.home_story_fact_label), style = MaterialTheme.typography.labelMedium)
                Text(stringResource(R.string.home_story_fact), style = MaterialTheme.typography.bodyLarge)
                TextButton(onClick = { uriHandler.openUri("https://cloudatlas.wmo.int/en/mirage.html") }) {
                    Text(stringResource(R.string.home_story_source), modifier = Modifier.weight(1f, fill = false))
                    Icon(Icons.AutoMirrored.Filled.OpenInNew, contentDescription = null)
                }
            }
        }
    }
}
