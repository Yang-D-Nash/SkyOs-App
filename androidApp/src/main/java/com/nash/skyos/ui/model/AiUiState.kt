package com.nash.skyos.ui.model

import androidx.annotation.StringRes
import com.nash.skyos.R
import com.nash.skyos.data.AiBotDecision
import com.nash.skyos.data.AiConversationHistorySessionSnapshot
import com.nash.skyos.data.AiUsageSnapshot

enum class AiComposerMode {
    Text,
    Visual,
}

enum class AiTextMode(val rawValue: String, @StringRes val titleRes: Int, @StringRes val placeholderRes: Int) {
    General("general", R.string.ai_composer_mode_general, R.string.ai_composer_hint_general),
    Faq("faq", R.string.ai_composer_mode_faq, R.string.ai_composer_hint_faq),
    Caption("caption", R.string.ai_composer_mode_caption, R.string.ai_composer_hint_caption),
    ReleasePlan("release_plan", R.string.ai_composer_mode_release_plan, R.string.ai_composer_hint_release_plan),
    Briefing("briefing", R.string.ai_composer_mode_briefing, R.string.ai_composer_hint_briefing),
    MerchCopy("merch_copy", R.string.ai_composer_mode_merch_copy, R.string.ai_composer_hint_merch_copy),
    VideoConcept("video_concept", R.string.ai_composer_mode_video_concept, R.string.ai_composer_hint_video_concept),
}

enum class AiExperienceLevel(val rawValue: String, val title: String) {
    Standard("standard", "Standard"),
    Advanced("advanced", "Advanced"),
    Pro("pro", "Pro");

    companion object {
        fun resolve(rawValue: String?): AiExperienceLevel =
            entries.firstOrNull { it.rawValue == rawValue?.trim()?.lowercase() } ?: Standard
    }
}

data class AiVisualPrompt(
    val label: String,
    val prompt: String,
)

data class AiUiState(
    val accountRevision: Long = 0,
    val messages: List<AiMessage> = emptyList(),
    val draft: String = "",
    val botPhase: BotInteractionPhase = BotInteractionPhase.Idle,
    val isAiEnabled: Boolean = true,
    val errorMessage: String? = null,
    val composerMode: AiComposerMode = AiComposerMode.Text,
    val textMode: AiTextMode = AiTextMode.General,
    val selectedLevel: AiExperienceLevel = AiExperienceLevel.Standard,
    val visualPrompts: List<AiVisualPrompt> = listOf(
        AiVisualPrompt(
            label = "Artist Foto",
            prompt = "Generiere ein cineastisches Artist-Foto für Skydown wie ein hochwertiger ARRI-Frame: 35mm Prime, offene Blende um f/1.4, organisches Bokeh, natürliche Tiefenstaffelung, moody Licht, realistisches Editorial-Foto, keine Illustration, kein CGI und kein generischer AI-Look.",
        ),
        AiVisualPrompt(
            label = "Cover Art",
            prompt = "Generiere ein quadratisches Cover-Art für einen dunklen Hip-Hop-Release von Skydown mit cineastischer Nachtstimmung und starkem Fokus auf Mood statt Schrift.",
        ),
        AiVisualPrompt(
            label = "Release Poster",
            prompt = "Generiere ein vertikales Release-Poster für Skydown, urban, premium, moody, mit Platz für einen künftigen Tracktitel.",
        ),
        AiVisualPrompt(
            label = "Story Visual",
            prompt = "Generiere ein starkes 9:16 Story-Visual für einen neuen Skydown Drop, street, cinematic, klarer Fokus und wenig Text im Bild.",
        ),
    ),
    val usageSnapshot: AiUsageSnapshot? = null,
    val planLabel: String = "Free",
    val godaiTier: AiGodaiTier = AiGodaiTier.Chi,
    val lastDecision: AiBotDecision? = null,
    val sessions: List<AiConversationHistorySessionSnapshot> = emptyList(),
    val activeSessionId: String? = null,
    val activeSessionTitle: String = "Neuer Chat",
)

fun AiUiState.forAccountChange(advanceRevision: Boolean): AiUiState = copy(
    accountRevision = accountRevision + if (advanceRevision) 1 else 0,
    draft = "", messages = emptyList(), usageSnapshot = null, lastDecision = null,
    errorMessage = null, botPhase = BotInteractionPhase.Idle,
)

internal fun aiStarterResources(mode: AiTextMode): List<Int> = when (mode) {
    AiTextMode.General -> listOf(
        R.string.ai_starter_general_1,
        R.string.ai_starter_general_2,
        R.string.ai_starter_general_3,
        R.string.ai_starter_general_4,
    )
    AiTextMode.Faq -> listOf(
        R.string.ai_starter_faq_1,
        R.string.ai_starter_faq_2,
        R.string.ai_starter_faq_3,
        R.string.ai_starter_faq_4,
    )
    AiTextMode.Caption -> listOf(
        R.string.ai_starter_caption_1,
        R.string.ai_starter_caption_2,
        R.string.ai_starter_caption_3,
        R.string.ai_starter_caption_4,
    )
    AiTextMode.ReleasePlan -> listOf(
        R.string.ai_starter_release_plan_1,
        R.string.ai_starter_release_plan_2,
        R.string.ai_starter_release_plan_3,
        R.string.ai_starter_release_plan_4,
    )
    AiTextMode.Briefing -> listOf(
        R.string.ai_starter_briefing_1,
        R.string.ai_starter_briefing_2,
        R.string.ai_starter_briefing_3,
        R.string.ai_starter_briefing_4,
    )
    AiTextMode.MerchCopy -> listOf(
        R.string.ai_starter_merch_copy_1,
        R.string.ai_starter_merch_copy_2,
        R.string.ai_starter_merch_copy_3,
        R.string.ai_starter_merch_copy_4,
    )
    AiTextMode.VideoConcept -> listOf(
        R.string.ai_starter_video_concept_2,
        R.string.ai_starter_video_concept_1,
        R.string.ai_starter_video_concept_3,
        R.string.ai_starter_video_concept_4,
    )
}
