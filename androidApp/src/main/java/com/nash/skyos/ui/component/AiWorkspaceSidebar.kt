package com.nash.skyos.ui.component

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.MenuOpen
import androidx.compose.material.icons.automirrored.outlined.Chat
import androidx.compose.material.icons.automirrored.outlined.MenuBook
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.EditNote
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.outlined.AutoAwesome
import androidx.compose.material.icons.outlined.Badge
import androidx.compose.material.icons.outlined.CalendarMonth
import androidx.compose.material.icons.outlined.CameraAlt
import androidx.compose.material.icons.outlined.Campaign
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.Folder
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material.icons.outlined.Language
import androidx.compose.material.icons.outlined.Lightbulb
import androidx.compose.material.icons.outlined.LocalFireDepartment
import androidx.compose.material.icons.outlined.Mic
import androidx.compose.material.icons.outlined.MusicNote
import androidx.compose.material.icons.outlined.RocketLaunch
import androidx.compose.material.icons.outlined.ShowChart
import androidx.compose.material.icons.outlined.StarBorder
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.AiConversationHistorySessionSnapshot
import com.nash.skyos.data.AiWorkspaceAssistant
import com.nash.skyos.data.AiWorkspaceProject
import com.nash.skyos.ui.viewmodel.AiWorkspaceUiState

/** Server-Symbolname → Material-Symbol (iOS: AIWorkspaceLimitsCatalog.systemImage). */
fun aiWorkspaceIcon(name: String): ImageVector = when (name) {
    "folder" -> Icons.Outlined.Folder
    "music" -> Icons.Outlined.MusicNote
    "mic" -> Icons.Outlined.Mic
    "pen" -> Icons.Outlined.Edit
    "lightbulb" -> Icons.Outlined.Lightbulb
    "megaphone" -> Icons.Outlined.Campaign
    "calendar" -> Icons.Outlined.CalendarMonth
    "chart" -> Icons.Outlined.ShowChart
    "heart" -> Icons.Outlined.FavoriteBorder
    "star" -> Icons.Outlined.StarBorder
    "camera" -> Icons.Outlined.CameraAlt
    "book" -> Icons.AutoMirrored.Outlined.MenuBook
    "rocket" -> Icons.Outlined.RocketLaunch
    "flame" -> Icons.Outlined.LocalFireDepartment
    "globe" -> Icons.Outlined.Language
    else -> Icons.Outlined.AutoAwesome
}

/**
 * KI-Seitenleiste wie bei ChatGPT/Claude/Gemini (Owner 04.12.2026): Neuer Chat, Suche, Co-Writer, Projekte,
 * eigene Assistenten und die Chatliste. Schublade von links; Antippen daneben oder nach links wischen schließt.
 * iOS: AIWorkspaceSidebar.swift.
 */
@Composable
fun AiWorkspaceDrawer(
    visible: Boolean,
    onDismiss: () -> Unit,
    content: @Composable () -> Unit,
) {
    AnimatedVisibility(visible = visible, enter = fadeIn(), exit = fadeOut()) {
        Box(
            Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.32f))
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, onClick = onDismiss)
                .testTag("ai.sidebar.scrim"),
        )
    }
    AnimatedVisibility(visible = visible, enter = slideInHorizontally { -it }, exit = slideOutHorizontally { -it }) {
        BoxWithConstraints(Modifier.fillMaxHeight()) {
            val width = minOf(340.dp, maxWidth * 0.86f)
            Surface(
                modifier = Modifier.width(width).fillMaxHeight()
                    .pointerInput(Unit) {
                        var total = 0f
                        detectHorizontalDragGestures(onDragStart = { total = 0f }, onDragEnd = {
                            if (total < -size.width * 0.3f) onDismiss()
                        }) { _, amount -> total += amount }
                    }
                    .testTag("ai.sidebar"),
                color = MaterialTheme.colorScheme.surfaceContainerLow,
            ) { content() }
        }
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
fun AiWorkspaceSidebar(
    state: AiWorkspaceUiState,
    sessions: List<AiConversationHistorySessionSnapshot>,
    activeSessionId: String?,
    isBusy: Boolean,
    onNewChat: (projectId: String?, assistantId: String?) -> Unit,
    onOpenSession: (String) -> Unit,
    onDeleteSession: (String) -> Unit,
    onOpenCoWriter: (() -> Unit)?,
    onSelectProject: (String?) -> Unit,
    onMoveToProject: (sessionId: String, projectId: String?) -> Unit,
    onEditProject: (AiWorkspaceProject?) -> Unit,
    onEditAssistant: (AiWorkspaceAssistant?) -> Unit,
    onDeleteProject: (AiWorkspaceProject) -> Unit,
    onDeleteAssistant: (AiWorkspaceAssistant) -> Unit,
    onDismissError: () -> Unit,
    onClose: () -> Unit,
    onOpenKnowledge: (() -> Unit)? = null,
) {
    var query by remember { mutableStateOf("") }
    var limitNotice by remember { mutableStateOf<String?>(null) }
    var pendingProjectDeletion by remember { mutableStateOf<AiWorkspaceProject?>(null) }
    var pendingAssistantDeletion by remember { mutableStateOf<AiWorkspaceAssistant?>(null) }
    val projectLimitText = stringResource(R.string.ai_sidebar_limit_projects, state.snapshot.limits.projects ?: 0)
    val assistantLimitText = stringResource(R.string.ai_sidebar_limit_assistants, state.snapshot.limits.assistants ?: 0)
    val needle = query.trim().lowercase()
    val visibleSessions = sessions.filter { session ->
        // Leere „Neuer Chat“-Einträge nur zeigen, wenn sie offen sind.
        (session.promptCount > 0 || session.sessionId == activeSessionId) &&
            (state.selectedProjectId == null || state.assignment(session.sessionId)?.projectId == state.selectedProjectId) &&
            (needle.isEmpty() || session.title.lowercase().contains(needle) || session.preview.lowercase().contains(needle))
    }

    Column(Modifier.fillMaxSize().statusBarsPadding().navigationBarsPadding()) {
        Row(Modifier.fillMaxWidth().padding(start = 8.dp, end = 4.dp, top = 8.dp), verticalAlignment = Alignment.CenterVertically) {
            TextButton(onClick = { onClose(); onNewChat(state.selectedProjectId, null) }, enabled = !isBusy,
                modifier = Modifier.weight(1f).testTag("ai.sidebar.new_chat")) {
                Icon(Icons.Default.EditNote, null)
                Spacer(Modifier.width(8.dp))
                Text(stringResource(R.string.ai_sessions_new), maxLines = 1, overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f))
            }
            IconButton(onClick = onClose) {
                Icon(Icons.AutoMirrored.Filled.MenuOpen, stringResource(R.string.ai_sidebar_close))
            }
        }
        OutlinedTextField(value = query, onValueChange = { query = it }, singleLine = true,
            leadingIcon = { Icon(Icons.Default.Search, null) },
            placeholder = { Text(stringResource(R.string.ai_sidebar_search), maxLines = 1) },
            shape = RoundedCornerShape(12.dp),
            modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 4.dp))
        LazyColumn(Modifier.weight(1f).padding(horizontal = 12.dp)) {
            if (onOpenCoWriter != null) item {
                SidebarRow(stringResource(R.string.ai_sidebar_cowriter), Icons.Outlined.MusicNote, enabled = !isBusy,
                    onClick = { onClose(); onOpenCoWriter() })
            }
            if (onOpenKnowledge != null) item {
                SidebarRow(stringResource(R.string.ai_knowledge_title), Icons.Outlined.Badge, enabled = true,
                    onClick = { onClose(); onOpenKnowledge() })
            }
            item {
                SidebarSectionHeader(stringResource(R.string.ai_sidebar_projects), stringResource(R.string.ai_sidebar_new_project),
                    enabled = !state.isSaving) {
                    if (state.canCreateProject) onEditProject(null) else limitNotice = projectLimitText
                }
            }
            if (state.snapshot.projects.isEmpty()) item { SidebarHint(stringResource(R.string.ai_sidebar_projects_empty)) }
            items(state.snapshot.projects, key = { "p-" + it.id }) { project ->
                var menu by remember { mutableStateOf(false) }
                val selected = state.selectedProjectId == project.id
                Box {
                    SidebarRow(project.name, aiWorkspaceIcon(project.icon), selected = selected, enabled = !isBusy,
                        onClick = { onSelectProject(if (selected) null else project.id) }, onLongClick = { menu = true })
                    DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                        DropdownMenuItem(text = { Text(stringResource(R.string.ai_sidebar_new_chat_in_project)) },
                            onClick = { menu = false; onClose(); onNewChat(project.id, null) })
                        DropdownMenuItem(text = { Text(stringResource(R.string.ai_sidebar_edit)) },
                            onClick = { menu = false; onEditProject(project) })
                        DropdownMenuItem(text = { Text(stringResource(R.string.ai_sidebar_delete)) },
                            onClick = { menu = false; pendingProjectDeletion = project })
                    }
                }
            }
            item {
                SidebarSectionHeader(stringResource(R.string.ai_sidebar_assistants), stringResource(R.string.ai_sidebar_new_assistant),
                    enabled = !state.isSaving) {
                    if (state.canCreateAssistant) onEditAssistant(null) else limitNotice = assistantLimitText
                }
            }
            if (state.snapshot.assistants.isEmpty()) item { SidebarHint(stringResource(R.string.ai_sidebar_assistants_empty)) }
            items(state.snapshot.assistants, key = { "a-" + it.id }) { assistant ->
                var menu by remember { mutableStateOf(false) }
                Box {
                    SidebarRow(assistant.name, aiWorkspaceIcon(assistant.icon), enabled = !isBusy,
                        onClick = { onClose(); onNewChat(state.selectedProjectId, assistant.id) }, onLongClick = { menu = true })
                    DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                        DropdownMenuItem(text = { Text(stringResource(R.string.ai_sidebar_edit)) },
                            onClick = { menu = false; onEditAssistant(assistant) })
                        DropdownMenuItem(text = { Text(stringResource(R.string.ai_sidebar_delete)) },
                            onClick = { menu = false; pendingAssistantDeletion = assistant })
                    }
                }
            }
            item {
                val projectName = state.selectedProjectId?.let { id -> state.snapshot.projects.firstOrNull { it.id == id }?.name }
                Row(Modifier.fillMaxWidth().padding(top = 12.dp, start = 8.dp), verticalAlignment = Alignment.CenterVertically) {
                    Text(projectName ?: stringResource(R.string.ai_sidebar_chats), style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant, maxLines = 1, overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.weight(1f))
                    if (projectName != null) IconButton(onClick = { onSelectProject(null) }) {
                        Icon(Icons.Default.Close, stringResource(R.string.ai_sidebar_show_all))
                    }
                }
            }
            if (visibleSessions.isEmpty()) item { SidebarHint(stringResource(R.string.ai_sidebar_chats_empty)) }
            items(visibleSessions, key = { "s-" + it.sessionId }) { session ->
                var menu by remember { mutableStateOf(false) }
                val assistant = state.assistant(session.sessionId)
                Box {
                    SidebarRow(session.title, assistant?.let { aiWorkspaceIcon(it.icon) } ?: Icons.AutoMirrored.Outlined.Chat,
                        selected = session.sessionId == activeSessionId, enabled = !isBusy,
                        onClick = { onClose(); onOpenSession(session.sessionId) }, onLongClick = { menu = true })
                    DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                        state.snapshot.projects.forEach { project ->
                            DropdownMenuItem(text = { Text(stringResource(R.string.ai_sidebar_move_to, project.name), maxLines = 1,
                                overflow = TextOverflow.Ellipsis) },
                                leadingIcon = { Icon(aiWorkspaceIcon(project.icon), null) },
                                onClick = { menu = false; onMoveToProject(session.sessionId, project.id) })
                        }
                        if (state.assignment(session.sessionId)?.projectId != null) {
                            DropdownMenuItem(text = { Text(stringResource(R.string.ai_sidebar_remove_from_project)) },
                                onClick = { menu = false; onMoveToProject(session.sessionId, null) })
                        }
                        DropdownMenuItem(text = { Text(stringResource(R.string.ai_sidebar_delete)) },
                            onClick = { menu = false; onDeleteSession(session.sessionId) })
                    }
                }
            }
            item { Spacer(Modifier.heightIn(min = 24.dp)) }
        }
        (state.errorMessage ?: limitNotice)?.let { message ->
            Text(message, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.fillMaxWidth().clickable { onDismissError(); limitNotice = null }.padding(16.dp))
        }
    }

    pendingProjectDeletion?.let { project ->
        AlertDialog(onDismissRequest = { pendingProjectDeletion = null },
            title = { Text(stringResource(R.string.ai_sidebar_delete_project_title)) },
            text = { Text(stringResource(R.string.ai_sidebar_delete_project_message)) },
            confirmButton = { TextButton(onClick = { pendingProjectDeletion = null; onDeleteProject(project) }) {
                Text(stringResource(R.string.ai_sidebar_delete), color = MaterialTheme.colorScheme.error) } },
            dismissButton = { TextButton(onClick = { pendingProjectDeletion = null }) { Text(stringResource(android.R.string.cancel)) } })
    }
    pendingAssistantDeletion?.let { assistant ->
        AlertDialog(onDismissRequest = { pendingAssistantDeletion = null },
            title = { Text(stringResource(R.string.ai_sidebar_delete_assistant_title)) },
            text = { Text(stringResource(R.string.ai_sidebar_delete_assistant_message)) },
            confirmButton = { TextButton(onClick = { pendingAssistantDeletion = null; onDeleteAssistant(assistant) }) {
                Text(stringResource(R.string.ai_sidebar_delete), color = MaterialTheme.colorScheme.error) } },
            dismissButton = { TextButton(onClick = { pendingAssistantDeletion = null }) { Text(stringResource(android.R.string.cancel)) } })
    }
}

/** Oberhalb eines leeren Chats: Assistent mit Startfragen bzw. Projektname (iOS: AIWorkspaceChatBanner). */
@Composable
fun AiWorkspaceChatBanner(project: AiWorkspaceProject?, assistant: AiWorkspaceAssistant?, onStarter: (String) -> Unit,
                          modifier: Modifier = Modifier) {
    if (project == null && assistant == null) return
    Column(modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        assistant?.let {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(aiWorkspaceIcon(it.icon), null, Modifier.size(20.dp))
                Spacer(Modifier.width(8.dp))
                Text(it.name, style = MaterialTheme.typography.titleMedium, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
            it.starters.forEach { starter ->
                Surface(onClick = { onStarter(starter) }, shape = RoundedCornerShape(12.dp),
                    color = MaterialTheme.colorScheme.surfaceContainerHigh, modifier = Modifier.fillMaxWidth()) {
                    Text(starter, style = MaterialTheme.typography.bodyMedium, modifier = Modifier.padding(12.dp))
                }
            }
        }
        project?.let {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(aiWorkspaceIcon(it.icon), null, Modifier.size(16.dp), tint = MaterialTheme.colorScheme.onSurfaceVariant)
                Spacer(Modifier.width(6.dp))
                Text(it.name, style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
        }
    }
}

@Composable
private fun SidebarSectionHeader(title: String, addLabel: String, enabled: Boolean, onAdd: () -> Unit) {
    Row(Modifier.fillMaxWidth().padding(top = 12.dp, start = 8.dp), verticalAlignment = Alignment.CenterVertically) {
        Text(title, style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.onSurfaceVariant,
            maxLines = 1, overflow = TextOverflow.Ellipsis, modifier = Modifier.weight(1f))
        IconButton(onClick = onAdd, enabled = enabled) { Icon(Icons.Default.Add, addLabel) }
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun SidebarRow(title: String, icon: ImageVector, selected: Boolean = false, enabled: Boolean = true,
                       onClick: () -> Unit, onLongClick: (() -> Unit)? = null) {
    val accent = MaterialTheme.colorScheme.primary
    Row(
        Modifier.fillMaxWidth().heightIn(min = 44.dp)
            .background(if (selected) accent.copy(alpha = 0.12f) else Color.Transparent, RoundedCornerShape(10.dp))
            .combinedClickable(enabled = enabled, onClick = onClick, onLongClick = onLongClick)
            .padding(horizontal = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, null, Modifier.size(20.dp), tint = if (selected) accent else MaterialTheme.colorScheme.onSurfaceVariant)
        Spacer(Modifier.width(12.dp))
        Text(title, style = MaterialTheme.typography.bodyLarge,
            fontWeight = if (selected) FontWeight.SemiBold else FontWeight.Normal,
            maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}

@Composable
private fun SidebarHint(text: String) {
    Text(text, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant,
        modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp))
}
