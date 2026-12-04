package com.nash.skyos.ui.model

import com.nash.skyos.data.AiRuntimeAgentProvider
import com.nash.skyos.data.AiConversationHistorySessionSnapshot
import com.nash.skyos.data.AiUsageSnapshot
import com.nash.skyos.data.TaskItem
import com.nash.skyos.data.NoteItem

enum class AgentExecutionMode(val rawValue: String, val title: String, val placeholder: String) {
    Release("release", "Release", "Zum Beispiel: Release-Plan für Freitag."),
    Briefing("briefing", "Briefing", "Zum Beispiel: Briefing für ein Video-Team."),
    Content("content", "Content", "Zum Beispiel: Content-Plan für Reels und Story."),
    Merch("merch", "Merch", "Zum Beispiel: Struktur für einen Merch-Drop."),
    Automation("automation", "Analyse", "Zum Beispiel: Instagram, TikTok, YouTube, Meta oder Spotify analysieren."),
}

enum class AgentAutomationScope(val rawValue: String, val title: String) {
    Owner("owner", "App-Flow"),
    Personal("personal", "Eigener Flow"),
}

data class AgentUiState(
    val accountRevision: Long = 0,
    val messages: List<AgentMessage> = emptyList(),
    val draft: String = "",
    val agentPhase: AgentInteractionPhase = AgentInteractionPhase.Idle,
    val isAgentEnabled: Boolean = true,
    val errorMessage: String? = null,
    val selectedMode: AgentExecutionMode = AgentExecutionMode.Release,
    val selectedLevel: AiExperienceLevel = AiExperienceLevel.Standard,
    val selectedAutomationScope: AgentAutomationScope = AgentAutomationScope.Personal,
    val canUseGlobalOwnerAutomationFlow: Boolean = false,
    val canTriggerAutomation: Boolean = false,
    val shouldTriggerAutomation: Boolean = false,
    val socialInstagramEnabled: Boolean = false,
    val socialInstagramHandle: String = "",
    val socialTiktokEnabled: Boolean = false,
    val socialTiktokHandle: String = "",
    val socialYoutubeEnabled: Boolean = false,
    val socialYoutubeHandle: String = "",
    val socialFacebookEnabled: Boolean = false,
    val socialFacebookHandle: String = "",
    val socialSpotifyEnabled: Boolean = false,
    val socialSpotifyHandle: String = "",
    val quickPrompts: List<String> = agentQuickPromptsFor(AgentExecutionMode.Release),
    /** Last successful Agent response provider (from callable). */
    val lastAgentProvider: AiRuntimeAgentProvider = AiRuntimeAgentProvider.Grok,
    val lastProviderNotice: String = "",
    val usageSnapshot: AiUsageSnapshot? = null,
    val planLabel: String = "Free",
    val sessions: List<AiConversationHistorySessionSnapshot> = emptyList(),
    val activeSessionId: String? = null,
    val activeSessionTitle: String = "Neuer Chat",
    val tasks: List<TaskItem> = emptyList(),
    val tasksErrorMessage: String? = null,
    val successMessage: String? = null,
    val notes: List<NoteItem> = emptyList(),
    val notesErrorMessage: String? = null,
)

fun AgentUiState.forAccountChange(advanceRevision: Boolean): AgentUiState = copy(
    accountRevision = accountRevision + if (advanceRevision) 1 else 0,
    draft = "", messages = emptyList(), usageSnapshot = null, tasks = emptyList(), notes = emptyList(),
    tasksErrorMessage = null, notesErrorMessage = null, errorMessage = null, successMessage = null,
    shouldTriggerAutomation = false, agentPhase = AgentInteractionPhase.Idle, lastProviderNotice = "",
)

fun agentQuickPromptsFor(mode: AgentExecutionMode): List<String> = when (mode) {
    AgentExecutionMode.Release -> listOf(
        "Baue mir einen 7-Tage-Release-Plan mit Assets, Deadlines und Ownern.",
        "Plane den Launch für Freitag inklusive Story, Reel und CTA.",
        "Mach mir einen Mini-Release-Fahrplan für Song, Cover und Snippets.",
        "Welche Deliverables brauche ich für einen sauberen Release?",
    )
    AgentExecutionMode.Briefing -> listOf(
        "Mach ein Video-Briefing mit Ziel, Shotlist, Deliverables und Risiken.",
        "Schreib ein Briefing für einen Fotografen mit Mood und Must-have-Shots.",
        "Erstelle ein Copy-Briefing für einen externen Creator.",
        "Formuliere ein kreatives Briefing für Cover, Poster und Story-Assets.",
    )
    AgentExecutionMode.Content -> listOf(
        "Erstelle einen Content-Plan für TikTok, Reels und Story mit Timing.",
        "Plane 5 Tage Promo-Content für einen neuen Track.",
        "Mach eine Hook- und CTA-Strategie für Shortform-Content.",
        "Strukturiere eine Woche Content aus einem Dreh heraus.",
    )
    AgentExecutionMode.Merch -> listOf(
        "Strukturiere einen Merch-Drop in To-dos, Reihenfolge und Checkliste.",
        "Mach mir einen Launch-Plan für Hoodie und Shirt.",
        "Welche Assets und Texte braucht ein kleiner Shop-Drop?",
        "Plane eine Merch-Aktion mit Story, Shop und Follow-up.",
    )
    AgentExecutionMode.Automation -> listOf(
        "Analysiere Instagram und TikTok: welche Hooks, Formate und nächsten Tests sind sinnvoll?",
        "Vergleiche YouTube, Meta und Spotify und gib mir eine klare Content-Priorität.",
        "Prüfe dieses Profil für Release-Potenzial: Signale, Risiken, nächste drei Schritte.",
        "Baue aus der Social-Analyse eine speicherbare Note mit Tasks für den nächsten Workflow.",
    )
}
