package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.Chat
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowRight
import androidx.compose.material.icons.outlined.AutoAwesome
import androidx.compose.material.icons.outlined.DeleteOutline
import androidx.compose.material.icons.outlined.Folder
import androidx.compose.material.icons.outlined.Lock
import androidx.compose.material.icons.outlined.MusicNote
import androidx.compose.material.icons.outlined.PowerSettingsNew
import androidx.compose.material.icons.outlined.Psychology
import androidx.compose.material.icons.outlined.VerifiedUser
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.R
import com.nash.skyos.data.AiWorkspaceAssistant
import com.nash.skyos.data.AiWorkspaceProject
import com.nash.skyos.ui.viewmodel.AiKnowledgeViewModel
import com.nash.skyos.ui.viewmodel.AiWorkspaceUiState
import com.nash.skyos.ui.viewmodel.SongwritingMemoryViewModel

/**
 * „Das weiß die KI über dich“ (Owner 04.12.2026): alles, was die KI nutzt, an einem Ort zum Ansehen, Bearbeiten
 * und Löschen; oben vier Einsteiger-Karten. iOS: AIKnowledgeView. Geändert wird über die bestehenden Editoren.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AiKnowledgeSheet(
    workspace: AiWorkspaceUiState,
    chatCount: Int,
    onEditProject: (AiWorkspaceProject) -> Unit,
    onEditAssistant: (AiWorkspaceAssistant) -> Unit,
    onDeleteAllChats: () -> Boolean,
    onClose: () -> Unit,
    model: AiKnowledgeViewModel = viewModel(),
    memory: SongwritingMemoryViewModel = viewModel(),
) {
    val state by model.uiState.collectAsStateWithLifecycle()
    val memoryState by memory.state.collectAsStateWithLifecycle()
    var showMemory by remember { mutableStateOf(false) }
    var showPrivacy by remember { mutableStateOf(false) }
    var confirmDeleteChats by remember { mutableStateOf(false) }
    var confirmDisable by remember { mutableStateOf(false) }
    var notice by remember { mutableStateOf<String?>(null) }
    val deletedText = stringResource(R.string.ai_knowledge_chats_deleted)
    LaunchedEffect(Unit) { memory.bindAccount() }

    ModalBottomSheet(onDismissRequest = onClose, sheetState = rememberSkydownSheetState(skipPartiallyExpanded = true),
        shape = skydownPremiumSheetShape(), containerColor = skydownPremiumSheetContainerColor(),
        dragHandle = { SkydownPremiumSheetDragHandle() }) {
        Column(Modifier.fillMaxWidth().fillMaxHeight(0.94f).verticalScroll(rememberScrollState())
            .padding(bottom = 32.dp).testTag("ai.knowledge"), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(stringResource(R.string.ai_knowledge_title), style = MaterialTheme.typography.titleLarge,
                color = MaterialTheme.colorScheme.onSurface, modifier = Modifier.padding(horizontal = 20.dp))
            AiKnowledgeGuideCards()

            KnowledgeSection(stringResource(R.string.ai_knowledge_chats_title), null,
                stringResource(R.string.ai_knowledge_chats_footer)) {
                KnowledgeRow(Icons.AutoMirrored.Outlined.Chat, stringResource(R.string.ai_knowledge_chats_title),
                    stringResource(R.string.ai_knowledge_chats_detail, chatCount, state.retentionDays))
                if (chatCount > 0) KnowledgeAction(Icons.Outlined.DeleteOutline,
                    stringResource(R.string.ai_knowledge_chats_delete_confirm), destructive = true) { confirmDeleteChats = true }
            }

            KnowledgeSection(stringResource(R.string.ai_knowledge_projects_title), workspace.snapshot.projects.size,
                stringResource(R.string.ai_knowledge_projects_footer)) {
                if (workspace.snapshot.projects.isEmpty()) EmptyLine(stringResource(R.string.ai_knowledge_projects_empty))
                workspace.snapshot.projects.forEach { project ->
                    KnowledgeRow(aiWorkspaceIcon(project.icon), project.name, project.instructions,
                        onClick = { onEditProject(project) })
                }
            }

            KnowledgeSection(stringResource(R.string.ai_knowledge_assistants_title), workspace.snapshot.assistants.size,
                stringResource(R.string.ai_knowledge_assistants_footer)) {
                if (workspace.snapshot.assistants.isEmpty()) EmptyLine(stringResource(R.string.ai_knowledge_assistants_empty))
                workspace.snapshot.assistants.forEach { assistant ->
                    KnowledgeRow(aiWorkspaceIcon(assistant.icon), assistant.name, assistant.instructions,
                        onClick = { onEditAssistant(assistant) })
                }
            }

            val profileText = stringResource(if (memoryState.profile == null) R.string.ai_knowledge_cowriter_no_profile
                else R.string.ai_knowledge_cowriter_profile)
            KnowledgeSection(stringResource(R.string.ai_knowledge_cowriter_title), null,
                stringResource(R.string.ai_knowledge_cowriter_footer)) {
                KnowledgeRow(Icons.Outlined.Psychology, stringResource(R.string.ai_knowledge_cowriter_title),
                    profileText + " · " + stringResource(R.string.ai_knowledge_cowriter_library, memoryState.entries.size),
                    onClick = { showMemory = true }, chevron = true)
            }

            KnowledgeSection(null, null, null) {
                KnowledgeRow(Icons.Outlined.VerifiedUser, stringResource(R.string.ai_knowledge_access_title),
                    stringResource(R.string.ai_knowledge_access_detail))
                KnowledgeAction(Icons.Outlined.Lock, stringResource(R.string.ai_knowledge_privacy)) { showPrivacy = true }
                if (!state.isOwner) KnowledgeAction(Icons.Outlined.PowerSettingsNew,
                    stringResource(R.string.ai_knowledge_access_disable_confirm), destructive = true,
                    enabled = !state.isDisabling) { confirmDisable = true }
            }
            val message = notice ?: if (state.disableFailed) stringResource(R.string.ai_knowledge_access_disable_error) else null
            if (message != null) Text(message, style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(horizontal = 20.dp).clickable { notice = null; model.dismissError() })
        }
    }

    if (showMemory) SongwritingMemorySheet(onClose = { showMemory = false; memory.reload() }, onProfileChange = {}, model = memory)
    if (showPrivacy) AiPrivacyInfoSheet(onClose = { showPrivacy = false })
    if (confirmDeleteChats) AlertDialog(onDismissRequest = { confirmDeleteChats = false },
        title = { Text(stringResource(R.string.ai_knowledge_chats_delete_title)) },
        text = { Text(stringResource(R.string.ai_knowledge_chats_delete_message)) },
        confirmButton = { TextButton(onClick = {
            confirmDeleteChats = false
            if (onDeleteAllChats()) notice = deletedText
        }) { Text(stringResource(R.string.ai_knowledge_chats_delete_confirm), color = MaterialTheme.colorScheme.error) } },
        dismissButton = { TextButton(onClick = { confirmDeleteChats = false }) { Text(stringResource(android.R.string.cancel)) } })
    if (confirmDisable) AlertDialog(onDismissRequest = { confirmDisable = false },
        title = { Text(stringResource(R.string.ai_knowledge_access_disable_title)) },
        text = { Text(stringResource(R.string.ai_knowledge_access_disable_message)) },
        confirmButton = { TextButton(onClick = { confirmDisable = false; model.disableAi(onClose) }) {
            Text(stringResource(R.string.ai_knowledge_access_disable_confirm), color = MaterialTheme.colorScheme.error) } },
        dismissButton = { TextButton(onClick = { confirmDisable = false }) { Text(stringResource(android.R.string.cancel)) } })
}

@Composable
private fun KnowledgeSection(title: String?, count: Int?, footer: String?, content: @Composable () -> Unit) {
    Column(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 6.dp)) {
        if (title != null) Row(Modifier.fillMaxWidth().padding(horizontal = 4.dp, vertical = 4.dp)) {
            Text(title.uppercase(), style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.weight(1f), maxLines = 1,
                overflow = TextOverflow.Ellipsis)
            if (count != null) Text("$count", style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        val shape = RoundedCornerShape(16.dp)
        Column(Modifier.fillMaxWidth().background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.45f), shape)
            .border(1.dp, MaterialTheme.colorScheme.outlineVariant, shape).padding(vertical = 4.dp)) { content() }
        if (footer != null) Text(footer, style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.padding(horizontal = 4.dp, vertical = 6.dp))
    }
}

@Composable
private fun KnowledgeRow(icon: ImageVector, title: String, detail: String, onClick: (() -> Unit)? = null,
    chevron: Boolean = false) {
    Row(Modifier.fillMaxWidth().then(if (onClick != null) Modifier.clickable(role = Role.Button, onClick = onClick) else Modifier)
        .padding(horizontal = 14.dp, vertical = 10.dp), verticalAlignment = Alignment.Top) {
        Icon(icon, null, tint = MaterialTheme.colorScheme.primary, modifier = Modifier.padding(top = 2.dp).size(22.dp))
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
            Text(title, style = MaterialTheme.typography.bodyLarge, fontWeight = FontWeight.SemiBold,
                color = MaterialTheme.colorScheme.onSurface, maxLines = 1, overflow = TextOverflow.Ellipsis)
            if (detail.isNotBlank()) Text(detail, style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant, maxLines = 3, overflow = TextOverflow.Ellipsis)
        }
        if (chevron) Icon(Icons.AutoMirrored.Outlined.KeyboardArrowRight, null,
            tint = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.align(Alignment.CenterVertically))
    }
}

@Composable
private fun KnowledgeAction(icon: ImageVector, label: String, destructive: Boolean = false, enabled: Boolean = true,
    onClick: () -> Unit) {
    val color = if (destructive) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.primary
    Row(Modifier.fillMaxWidth().clickable(enabled = enabled, role = Role.Button, onClick = onClick)
        .padding(horizontal = 14.dp, vertical = 12.dp), verticalAlignment = Alignment.CenterVertically) {
        Icon(icon, null, tint = color.copy(alpha = if (enabled) 1f else 0.4f), modifier = Modifier.size(22.dp))
        Spacer(Modifier.width(12.dp))
        Text(label, style = MaterialTheme.typography.bodyLarge, color = color.copy(alpha = if (enabled) 1f else 0.4f),
            maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}

@Composable
private fun EmptyLine(text: String) {
    Text(text, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
        modifier = Modifier.padding(horizontal = 14.dp, vertical = 10.dp))
}

/** Vier Karten für Einsteiger: was wofür da ist, in einem Satz. */
@Composable
fun AiKnowledgeGuideCards(modifier: Modifier = Modifier) {
    val cards = listOf(
        Triple(Icons.AutoMirrored.Outlined.Chat, R.string.ai_guide_chat_title, R.string.ai_guide_chat_body),
        Triple(Icons.Outlined.Folder, R.string.ai_guide_projects_title, R.string.ai_guide_projects_body),
        Triple(Icons.Outlined.AutoAwesome, R.string.ai_guide_assistants_title, R.string.ai_guide_assistants_body),
        Triple(Icons.Outlined.MusicNote, R.string.ai_guide_cowriter_title, R.string.ai_guide_cowriter_body),
    )
    Row(modifier.fillMaxWidth().horizontalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 4.dp),
        horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        cards.forEach { (icon, title, body) ->
            val shape = RoundedCornerShape(16.dp)
            Column(Modifier.width(190.dp).height(150.dp).background(MaterialTheme.colorScheme.surface, shape)
                .border(1.dp, MaterialTheme.colorScheme.outlineVariant, shape).padding(14.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Icon(icon, null, tint = MaterialTheme.colorScheme.primary, modifier = Modifier.size(24.dp))
                Text(stringResource(title), style = MaterialTheme.typography.titleSmall,
                    color = MaterialTheme.colorScheme.onSurface)
                Text(stringResource(body), style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}
