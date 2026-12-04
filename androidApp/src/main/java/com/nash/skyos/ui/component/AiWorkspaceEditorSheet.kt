package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiWorkspaceAssistant
import com.nash.skyos.data.AiWorkspaceCatalog
import com.nash.skyos.data.AiWorkspaceProject

/** Welcher Editor offen ist (ohne Eintrag = neu anlegen). */
sealed interface AiWorkspaceEditorTarget {
    data class Project(val project: AiWorkspaceProject?) : AiWorkspaceEditorTarget
    data class Assistant(val assistant: AiWorkspaceAssistant?) : AiWorkspaceEditorTarget
}

/**
 * Projekt (Name, Symbol, gemeinsame Anweisungen) oder eigener Assistent (zusätzlich Startfragen) anlegen/bearbeiten.
 * iOS: AIWorkspaceEditors.swift.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AiWorkspaceEditorSheet(
    target: AiWorkspaceEditorTarget,
    isSaving: Boolean,
    errorMessage: String?,
    onDismiss: () -> Unit,
    onSaveProject: (existing: AiWorkspaceProject?, name: String, instructions: String, icon: String) -> Unit,
    onSaveAssistant: (existing: AiWorkspaceAssistant?, name: String, instructions: String, icon: String, starters: List<String>) -> Unit,
) {
    val project = (target as? AiWorkspaceEditorTarget.Project)?.project
    val assistant = (target as? AiWorkspaceEditorTarget.Assistant)?.assistant
    val isAssistant = target is AiWorkspaceEditorTarget.Assistant
    var name by rememberSaveable { mutableStateOf(project?.name ?: assistant?.name ?: "") }
    var instructions by rememberSaveable { mutableStateOf(project?.instructions ?: assistant?.instructions ?: "") }
    var icon by rememberSaveable { mutableStateOf(project?.icon ?: assistant?.icon ?: if (isAssistant) "sparkles" else "folder") }
    val starters = remember {
        mutableStateListOf<String>().apply {
            val loaded = assistant?.starters.orEmpty()
            repeat(AiWorkspaceCatalog.StartersMax) { add(loaded.getOrElse(it) { "" }) }
        }
    }
    val canSave = name.isNotBlank() && (!isAssistant || instructions.isNotBlank()) && !isSaving
    val existing = project != null || assistant != null

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
        shape = skydownPremiumSheetShape(),
        containerColor = skydownPremiumSheetContainerColor(),
        contentColor = skydownPremiumSheetContentColor(),
        scrimColor = skydownPremiumSheetScrimColor(),
        tonalElevation = 0.dp,
        dragHandle = { SkydownPremiumSheetDragHandle() },
    ) {
        Column(
            Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).imePadding()
                .padding(horizontal = 20.dp).padding(bottom = 24.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                TextButton(onClick = onDismiss) { Text(stringResource(android.R.string.cancel), maxLines = 1) }
                Text(
                    stringResource(when {
                        existing -> R.string.ai_sidebar_edit
                        isAssistant -> R.string.ai_sidebar_new_assistant
                        else -> R.string.ai_sidebar_new_project
                    }),
                    style = MaterialTheme.typography.titleMedium, maxLines = 1, overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f).padding(horizontal = 8.dp),
                )
                if (isSaving) CircularProgressIndicator(Modifier.size(24.dp), strokeWidth = 2.dp)
                else Button(enabled = canSave, onClick = {
                    if (isAssistant) onSaveAssistant(assistant, name, instructions, icon, starters.map { it.trim() }.filter { it.isNotEmpty() })
                    else onSaveProject(project, name, instructions, icon)
                }) { Text(stringResource(R.string.ai_workspace_save), maxLines = 1) }
            }
            OutlinedTextField(value = name, onValueChange = { name = it.take(AiWorkspaceCatalog.NameMax) }, singleLine = true,
                label = { Text(stringResource(R.string.ai_workspace_editor_name)) }, modifier = Modifier.fillMaxWidth())
            Text(stringResource(if (isAssistant) R.string.ai_workspace_assistant_footer else R.string.ai_workspace_project_footer),
                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            IconPicker(selected = icon, onSelect = { icon = it })
            OutlinedTextField(
                value = instructions,
                onValueChange = { instructions = it.take(AiWorkspaceCatalog.InstructionsMax) },
                label = { Text(stringResource(R.string.ai_workspace_editor_instructions)) },
                placeholder = { Text(stringResource(if (isAssistant) R.string.ai_workspace_assistant_placeholder
                    else R.string.ai_workspace_project_placeholder)) },
                supportingText = { Text("${instructions.length}/${AiWorkspaceCatalog.InstructionsMax}") },
                minLines = 5, maxLines = 14, modifier = Modifier.fillMaxWidth(),
            )
            if (isAssistant) {
                Text(stringResource(R.string.ai_workspace_assistant_starters), style = MaterialTheme.typography.labelLarge)
                starters.indices.forEach { index ->
                    OutlinedTextField(value = starters[index], onValueChange = { starters[index] = it.take(AiWorkspaceCatalog.StarterMax) },
                        singleLine = true, placeholder = { Text(stringResource(R.string.ai_workspace_assistant_starter)) },
                        modifier = Modifier.fillMaxWidth())
                }
            }
            errorMessage?.let {
                Text(it, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.error)
            }
            Spacer(Modifier.size(8.dp))
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun IconPicker(selected: String, onSelect: (String) -> Unit) {
    val accent = MaterialTheme.colorScheme.primary
    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Text(stringResource(R.string.ai_workspace_editor_icon), style = MaterialTheme.typography.labelLarge)
        FlowRow(horizontalArrangement = Arrangement.spacedBy(4.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            AiWorkspaceCatalog.icons.forEach { name ->
                val isSelected = name == selected
                Box(Modifier.background(if (isSelected) accent.copy(alpha = 0.14f) else Color.Transparent, RoundedCornerShape(8.dp))) {
                    IconButton(onClick = { onSelect(name) }, modifier = Modifier.semantics {
                        contentDescription = name
                        this.selected = isSelected
                    }) {
                        Icon(aiWorkspaceIcon(name), null,
                            tint = if (isSelected) accent else MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
            }
        }
    }
}
