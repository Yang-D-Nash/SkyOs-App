package com.nash.skyos.ui.component

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.GraphicEq
import androidx.compose.material.icons.filled.Image
import androidx.compose.material.icons.filled.Movie
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material.icons.automirrored.filled.Notes
import androidx.compose.material.icons.automirrored.filled.HelpOutline
import androidx.compose.material.icons.filled.PhotoLibrary
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Psychology
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.data.CoWriterMediaKind
import com.nash.skyos.data.CoWriterMode
import com.nash.skyos.ui.viewmodel.CoWriterPhase
import com.nash.skyos.ui.viewmodel.SongwritingCoWriterViewModel
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import com.nash.skyos.R

/** Rap-Co-Writer (Owner 04.12.2026) als Panel über dem KI-Chat. iOS: SongwritingCoWriterView. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SongwritingCoWriterSheet(onClose: () -> Unit, model: SongwritingCoWriterViewModel = viewModel()) {
    val state by model.state.collectAsStateWithLifecycle()
    val haptics = LocalHapticFeedback.current
    val accent = MaterialTheme.colorScheme.primary
    var showsNotes by rememberSaveable { mutableStateOf(false) }
    var showsProfileMenu by remember { mutableStateOf(false) }
    var showsMemory by rememberSaveable { mutableStateOf(false) }
    val pickVisuals = rememberLauncherForActivityResult(
        ActivityResultContracts.PickMultipleVisualMedia(SongwritingCoWriterViewModel.MAX_IMAGES)) { uris ->
        if (uris.isNotEmpty()) model.addVisuals(uris)
    }
    val pickAudio = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri ->
        if (uri != null) model.addAudio(uri)
    }
    LaunchedEffect(Unit) { model.bindAccount() }
    val context = androidx.compose.ui.platform.LocalContext.current
    var guideSeen by remember { mutableStateOf(com.nash.skyos.data.CoWriterGuidePreferences.isSeen(context)) }
    fun markGuideSeen(seen: Boolean) {
        guideSeen = seen
        com.nash.skyos.data.CoWriterGuidePreferences.setSeen(context, seen)
    }

    ModalBottomSheet(onDismissRequest = { model.cancel(); onClose() },
        sheetState = rememberSkydownSheetState(skipPartiallyExpanded = true),
        shape = skydownPremiumSheetShape(), containerColor = skydownPremiumSheetContainerColor(),
        dragHandle = { SkydownPremiumSheetDragHandle() }) {
        Column(Modifier.fillMaxWidth().fillMaxHeight(0.96f).imePadding().verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp).padding(bottom = 32.dp).animateContentSize().testTag("ai.cowriter"),
            verticalArrangement = Arrangement.spacedBy(18.dp)) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                IconButton(onClick = { showsMemory = true }, modifier = Modifier.testTag("ai.cowriter.memory.open")) {
                    Icon(Icons.Default.Psychology, stringResource(R.string.songwriting_memory_sheet_your_memory))
                }
                IconButton(onClick = { markGuideSeen(!guideSeen) }, modifier = Modifier.testTag("ai.cowriter.guide.toggle")) {
                    Icon(Icons.AutoMirrored.Filled.HelpOutline, stringResource(SongwritingCoWriterGuideContent.titleRes))
                }
                IconButton(onClick = { model.cancel(); onClose() }) { Icon(Icons.Default.Close, stringResource(R.string.common_close)) }
            }
            SkydownWorldSectionHeader(section = "RAP · SONGWRITING", title = "Co-Writer",
                message = "Du schreibst. Ich liefere Reime, Zeilen und ehrliches Feedback.",
                world = SkydownAtmosphereWorld.Intelligence, role = SkydownWorldHeaderRole.Workspace)
            AnimatedVisibility(!guideSeen) {
                SongwritingCoWriterGuide(onTryExample = {
                    model.setMode(CoWriterMode.Rhymes)
                    model.setInput(SongwritingCoWriterGuideContent.exampleInput)
                    markGuideSeen(true)
                }, onDismiss = { markGuideSeen(true) })
            }
            Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                CoWriterMode.entries.forEach { mode ->
                    val selected = mode == state.mode
                    val interaction = remember { MutableInteractionSource() }
                    Text(mode.title, maxLines = 1,
                        style = MaterialTheme.typography.labelLarge.copy(fontWeight = if (selected) FontWeight.SemiBold else FontWeight.Normal),
                        color = if (selected) MaterialTheme.colorScheme.onSurface else MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.heightIn(min = 44.dp)
                            .skydownPressable(interactionSource = interaction, pressedScale = 0.96f)
                            .background(if (selected) accent.copy(alpha = 0.22f) else androidx.compose.ui.graphics.Color.Transparent, CircleShape)
                            .clickable(interactionSource = interaction, indication = null) {
                                haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove); model.setMode(mode)
                            }
                            .padding(horizontal = 14.dp, vertical = 12.dp))
                }
            }
            Text(state.mode.hint, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            SkydownPremiumTextField(value = state.input, onValueChange = model::setInput, label = state.mode.placeholder,
                singleLine = false, minLines = if (state.mode == CoWriterMode.Check || state.mode == CoWriterMode.Style) 4 else 1,
                maxLines = 12, enabled = !state.isBusy, modifier = Modifier.fillMaxWidth())
            AnimatedVisibility(state.mode.usesBeat) {
                Row(horizontalArrangement = Arrangement.spacedBy(24.dp)) {
                    CoWriterCounter("BPM", state.bpm, step = 2, onChange = model::setBpm)
                    CoWriterCounter("Bars", state.bars, step = 2, onChange = model::setBars)
                }
            }
            Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                BrandActionButton("Foto oder Video", onClick = {
                    pickVisuals.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageAndVideo))
                }, accent = accent, filled = false, compact = true, icon = Icons.Default.PhotoLibrary, enabled = !state.isBusy, maxLines = 1)
                BrandActionButton("Sprachmemo", onClick = { pickAudio.launch("audio/*") }, accent = accent, filled = false,
                    compact = true, icon = Icons.Default.GraphicEq, enabled = !state.isBusy, maxLines = 1)
                BrandActionButton("Notizen", onClick = { showsNotes = !showsNotes }, accent = accent, filled = false,
                    compact = true, icon = Icons.AutoMirrored.Filled.Notes, maxLines = 1)
            }
            if (showsNotes || state.notes.isNotEmpty()) SkydownPremiumTextField(value = state.notes, onValueChange = model::setNotes,
                label = stringResource(R.string.ai_songwriting_co_writer_controls_notes_thoughts_keywords), singleLine = false, minLines = 3, maxLines = 8, modifier = Modifier.fillMaxWidth())
            state.media.forEach { item ->
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    Icon(when { item.kind == CoWriterMediaKind.Audio -> Icons.Default.GraphicEq; item.fromVideo -> Icons.Default.Movie
                        else -> Icons.Default.Image }, null, tint = accent, modifier = Modifier.size(20.dp))
                    Text(item.label, maxLines = 1, modifier = Modifier.weight(1f))
                    IconButton(onClick = { model.remove(item) }) { Icon(Icons.Default.Close, "${item.label} entfernen") }
                }
            }
            if (state.phase == CoWriterPhase.Preparing) Text(stringResource(R.string.songwriting_co_writer_sheet_preparing_material), style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
            state.attachmentNotice?.let { Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant) }
            val profile = state.profile
            if (profile != null) Row(verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text(stringResource(R.string.songwriting_co_writer_sheet_write_in_my_style), style = MaterialTheme.typography.titleSmall, maxLines = 1)
                    Text(stringResource(R.string.songwriting_co_writer_sheet_style_learned), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                Switch(checked = state.useProfile, onCheckedChange = {
                    haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove); model.setUseProfile(it)
                })
                Spacer(Modifier.width(4.dp))
                IconButton(onClick = { showsProfileMenu = true }) { Icon(Icons.Default.MoreVert, stringResource(R.string.ai_songwriting_co_writer_manage_style)) }
                DropdownMenu(expanded = showsProfileMenu, onDismissRequest = { showsProfileMenu = false }) {
                    DropdownMenuItem(text = { Text(stringResource(R.string.songwriting_co_writer_sheet_view_and_edit)) }, onClick = { showsProfileMenu = false; showsMemory = true })
                    DropdownMenuItem(text = { Text(stringResource(R.string.songwriting_co_writer_sheet_add_to_style)) }, onClick = { showsProfileMenu = false; model.setMode(CoWriterMode.Style) })
                    DropdownMenuItem(text = { Text(stringResource(R.string.songwriting_co_writer_sheet_delete_style)) }, onClick = { showsProfileMenu = false; model.clearProfile() })
                }
            } else if (state.mode != CoWriterMode.Style) TextButton(onClick = { model.setMode(CoWriterMode.Style) }) {
                Text(stringResource(R.string.songwriting_co_writer_sheet_no_style_learned_yet), style = MaterialTheme.typography.bodySmall)
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(stringResource(R.string.songwriting_co_writer_sheet_use_matching_items_from), style = MaterialTheme.typography.titleSmall, maxLines = 1,
                    overflow = androidx.compose.ui.text.style.TextOverflow.Ellipsis, modifier = Modifier.weight(1f))
                Switch(checked = state.useLibrary, enabled = state.mode != CoWriterMode.Style, onCheckedChange = {
                    haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove); model.setUseLibrary(it)
                })
            }
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                BrandActionButton(when {
                    state.phase == CoWriterPhase.Working -> "Schreibt …"
                    state.mode == CoWriterMode.Style -> "Stil lernen"
                    else -> "Schreiben"
                }, onClick = model::send, accent = accent, icon = Icons.Default.AutoAwesome, enabled = state.canSend,
                    isLoading = state.phase == CoWriterPhase.Working, maxLines = 1, modifier = Modifier.weight(1f))
                if (state.phase == CoWriterPhase.Working) TextButton(onClick = model::cancel) { Text(stringResource(R.string.songwriting_co_writer_sheet_stop)) }
            }
            Text(coWriterCreditLine(state.creditCost, state.lastUsage), style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant, textAlign = TextAlign.Center, modifier = Modifier.fillMaxWidth())
            if (state.phase == CoWriterPhase.Failed) state.error?.let { Text(it, style = MaterialTheme.typography.bodyMedium) }
            state.result?.let { CoWriterResultBlock(it, librarySave = state.librarySave, librarySaveError = state.librarySaveError,
                onSaveToLibrary = model::saveResultToLibrary) }
        }
    }
    if (showsMemory) SongwritingMemorySheet(onClose = { showsMemory = false }, onProfileChange = model::applyProfile)
}

@Composable
private fun CoWriterCounter(title: String, value: Int, step: Int, onChange: (Int) -> Unit) {
    val haptics = LocalHapticFeedback.current
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(title, style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
        TextButton(onClick = { haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove); onChange(value - step) }) { Text("−") }
        Text("$value", style = MaterialTheme.typography.titleMedium)
        TextButton(onClick = { haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove); onChange(value + step) }) { Text("+") }
    }
}

/** Kosten und Rest in einer Zeile, z. B. „Kostet 5 Credits · 120 von 150 Credits heute“ (iOS: `creditLine`). */
@Composable
private fun coWriterCreditLine(cost: Int, usage: com.nash.skyos.data.AiUsageSnapshot?): String {
    val costText = stringResource(R.string.ai_credits_cost_format, cost)
    usage ?: return costText
    val rest = when (usage.usageUnit) {
        "unlimited" -> stringResource(R.string.ai_credits_unlimited)
        "credits" -> stringResource(
            if (usage.creditPeriod == "month") R.string.ai_credits_remaining_month_format else R.string.ai_credits_remaining_format,
            usage.remainingForKind, usage.limitForKind,
        )
        else -> stringResource(R.string.ai_usage_remaining_of_limit, usage.remainingForKind, usage.limitForKind,
            stringResource(R.string.ai_available))
    }
    return "$costText · $rest"
}
