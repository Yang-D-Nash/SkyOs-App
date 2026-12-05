package com.nash.skyos.ui.help

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.EnterTransition
import androidx.compose.animation.ExitTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material.icons.automirrored.filled.MenuBook
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.Icon
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.SkydownMotionTokens
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Local optional guide, never a permission prompt or an AI request. */
@Composable
fun AppQuickStartEntry(title: String = "App kennenlernen") {
    var show by rememberSaveable { mutableStateOf(false) }
    BrandActionButton(title, onClick = { show = true }, accent = MaterialTheme.colorScheme.primary, filled = false, compact = true, maxLines = 1)
    if (show) AppQuickStart { show = false }
}

@Composable
fun AppQuickStart(onClose: () -> Unit) {
    val focus = LocalFocusManager.current
    val reduceMotion = rememberSkydownReduceMotion()
    val entries = remember { AppFAQCatalog.quickStartIDs.mapNotNull { id -> AppFAQCatalog.entries.firstOrNull { it.id == id } } }
    var page by rememberSaveable { mutableIntStateOf(0) }
    var started by rememberSaveable { mutableStateOf(false) }
    var readingAll by rememberSaveable { mutableStateOf(false) }
    var showPractice by rememberSaveable { mutableStateOf(false) }
    var query by rememberSaveable { mutableStateOf("") }
    val readingPage = quickStartReadingPage(page, entries.size)
    val term = query.trim()
    val matchingIndices = entries.indices.filter { index ->
        val entry = entries[index]
        term.isEmpty() || (listOf(entry.question, entry.category) + entry.keywords).joinToString(" ").contains(term, ignoreCase = true)
    }
    Dialog(onDismissRequest = onClose, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(Modifier.fillMaxSize()) {
            Column(Modifier.safeDrawingPadding().padding(24.dp), verticalArrangement = Arrangement.spacedBy(20.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text(stringResource(R.string.app_quick_start_your_world_your_start), style = MaterialTheme.typography.titleMedium, modifier = Modifier.weight(1f))
                    BrandActionButton("Schließen", onClick = onClose, accent = MaterialTheme.colorScheme.primary, filled = false, compact = true, maxLines = 1)
                }
                if (!started && entries.isNotEmpty()) {
                    Column(Modifier.weight(1f).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(16.dp)) {
                        Text(stringResource(R.string.app_quick_start_how_would_you_like), style = MaterialTheme.typography.headlineMedium)
                        Text(stringResource(R.string.app_quick_start_let_the_app_explain), style = MaterialTheme.typography.bodyLarge)
                        BrandActionButton(if (showPractice) "KI-Übung einklappen" else "KI-Übung ansehen", onClick = { showPractice = !showPractice },
                            accent = MaterialTheme.colorScheme.primary, filled = false, icon = Icons.Default.AutoAwesome, maxLines = 1, modifier = Modifier.fillMaxWidth())
                        if (showPractice) {
                            Text(stringResource(R.string.app_quick_start_3_short_exercises_in))
                            TourPracticePreview()
                            Text(stringResource(R.string.app_quick_start_the_tour_opens_the), style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant)
                            BrandActionButton("Den KI-Chat üben", onClick = { onClose(); GuidedToolsTour.start() }, accent = MaterialTheme.colorScheme.primary,
                                icon = Icons.Default.AutoAwesome, maxLines = 1, modifier = Modifier.fillMaxWidth())
                        }
                        Text(stringResource(R.string.app_quick_start_read_at_your_own), style = MaterialTheme.typography.titleMedium, modifier = Modifier.padding(top = 8.dp))
                        BrandActionButton("Alle Themen der Reihe nach lesen", onClick = { page = 0; readingAll = true; started = true },
                            accent = MaterialTheme.colorScheme.primary, filled = false, icon = Icons.AutoMirrored.Filled.MenuBook, maxLines = 1, modifier = Modifier.fillMaxWidth())
                        Text(stringResource(R.string.app_quick_start_or_choose_directly_what))
                        SkydownPremiumTextField(value = query, onValueChange = { query = it.take(120) }, label = stringResource(R.string.support_app_quick_start_search_topic), leadingIcon = Icons.Default.Search,
                            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search), keyboardActions = KeyboardActions(onSearch = { focus.clearFocus() }), modifier = Modifier.fillMaxWidth())
                        if (query.isNotEmpty()) Row(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                            Text(stringResource(R.string.app_quick_start_matching_topics, matchingIndices.size), style = MaterialTheme.typography.bodySmall, modifier = Modifier.weight(1f))
                            BrandActionButton("Suche zurücksetzen", onClick = { query = "" }, accent = MaterialTheme.colorScheme.primary, filled = false, compact = true, maxLines = 1) }
                        if (matchingIndices.isEmpty()) Text(stringResource(R.string.app_quick_start_no_matching_topics_try))
                        matchingIndices.forEach { index ->
                            val entry = entries[index]
                            val interaction = remember(index) { MutableInteractionSource() }
                            Box(Modifier.fillMaxWidth().heightIn(min = 48.dp).skydownPressable(interactionSource = interaction, pressedScale = 0.985f)
                                .clickable(interactionSource = interaction, indication = null) { focus.clearFocus(); page = index; readingAll = false; started = true }) {
                                Row(Modifier.padding(vertical = 6.dp), horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                                    TourTopicIcon(entry.id)
                                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                        Text(entry.category, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant); Text(entry.question) }
                                    Icon(Icons.AutoMirrored.Filled.KeyboardArrowRight, null, tint = MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                        }
                    }
                } else if (entries.isNotEmpty()) {
                    TourReadingMode()
                    Text(if (readingAll) "${readingPage + 1} von ${entries.size} · ${entries[readingPage].category}" else entries[readingPage].category)
                    if (readingAll) TourProgressLine((readingPage + 1f) / entries.size)
                    AnimatedContent(targetState = readingPage, transitionSpec = {
                        if (reduceMotion) EnterTransition.None togetherWith ExitTransition.None
                        else fadeIn(tween(SkydownMotionTokens.statusEnterDurationMillis)) togetherWith
                            fadeOut(tween(SkydownMotionTokens.statusEnterDurationMillis))
                    },
                        label = "Einstieg", modifier = Modifier.weight(1f)) { index ->
                        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(20.dp)) {
                            TourTopicIcon(entries[index].id)
                            Text(entries[index].question, style = MaterialTheme.typography.headlineMedium)
                            androidx.compose.foundation.text.selection.SelectionContainer {
                                Text(entries[index].answer, style = MaterialTheme.typography.bodyLarge)
                            }
                        }
                    }
                    Text(stringResource(R.string.app_quick_start_optional_can_be_opened), style = MaterialTheme.typography.bodySmall)
                    if (readingAll) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
                            BrandActionButton("Zurück", onClick = { page = readingPage - 1 }, accent = MaterialTheme.colorScheme.primary, enabled = readingPage > 0,
                                filled = false, compact = true, maxLines = 1, icon = Icons.AutoMirrored.Filled.ArrowBack)
                            BrandActionButton(if (readingPage == entries.lastIndex) "Zur Themenauswahl" else "Nächstes Thema",
                                onClick = { if (readingPage == entries.lastIndex) started = false else page = readingPage + 1 },
                                accent = MaterialTheme.colorScheme.primary, maxLines = 1, modifier = Modifier.weight(1f))
                        }
                        BrandActionButton("Alle Themen", onClick = { started = false }, accent = MaterialTheme.colorScheme.primary, filled = false, maxLines = 1, modifier = Modifier.fillMaxWidth())
                    } else {
                        BrandActionButton("Zur Themenauswahl", onClick = { started = false }, accent = MaterialTheme.colorScheme.primary, maxLines = 1, modifier = Modifier.fillMaxWidth())
                    }
                }
            }
        }
    }
}
