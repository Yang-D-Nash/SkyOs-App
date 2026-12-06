package com.nash.skyos.ui.model

/**
 * KI-Seite, ein Chat (Phase 9): erkennt aus dem Entwurf, welcher Weg passt.
 * Deterministisch und offline – nur ein Vorschlag; der Chip am Composer lässt ihn vor dem Senden umschalten.
 * iOS-Gegenstück: `AIIntentRouter` (gleiche Schlüsselwörter, gleiche Reihenfolge).
 */
sealed interface AiChatIntent {
    data object Text : AiChatIntent
    data object Image : AiChatIntent
    data class Agent(val kind: AiAgentIntentKind) : AiChatIntent
}

enum class AiAgentIntentKind { Task, Note, Reminder, Briefing }

object AiIntentRouter {
    val imageCues = listOf("mach ein bild", "erstelle ein bild", "generiere ein bild", "zeichne", "bild von",
        "foto von", "cover für", "cover fuer", "poster", "thumbnail", "visual", "generate an image",
        "create an image", "draw", "picture of", "image of")
    /** Freiere Formulierungen („erstell mir ein Bild“, „kannst du ein Foto machen“): Bildwort plus Erstell-Verb. */
    val imageNouns = listOf("bild", "foto", "grafik", "illustration", "logo", "wallpaper", "artwork",
        "image", "picture", "photo")
    val imageVerbs = listOf("mach", "erstell", "generier", "zeichn", "mal ", "male", "gestalt", "design",
        "create", "make", "generate", "paint")
    val reminderCues = listOf("erinnere mich", "erinnerung", "remind me", "reminder")
    val taskCues = listOf("neue aufgabe", "aufgabe:", "to-do", "todo", "add a task", "new task")
    val noteCues = listOf("notiz", "notiere", "schreib dir auf", "take a note", "note:")
    val briefingCues = listOf("briefing", "tagesüberblick", "was steht heute an", "daily brief")

    /** Agent-Wege nur mit Agent-Zugang (wie heute die Agent-Ansicht); sonst bleibt es Text. */
    fun intent(draft: String, allowsAgent: Boolean): AiChatIntent {
        val text = draft.lowercase().trim()
        if (text.isEmpty()) return AiChatIntent.Text
        if (allowsAgent) {
            if (reminderCues.any(text::contains)) return AiChatIntent.Agent(AiAgentIntentKind.Reminder)
            if (taskCues.any(text::contains)) return AiChatIntent.Agent(AiAgentIntentKind.Task)
            if (noteCues.any(text::contains)) return AiChatIntent.Agent(AiAgentIntentKind.Note)
            if (briefingCues.any(text::contains)) return AiChatIntent.Agent(AiAgentIntentKind.Briefing)
        }
        if (imageCues.any(text::contains)) return AiChatIntent.Image
        if (imageNouns.any(text::contains) && imageVerbs.any(text::contains)) return AiChatIntent.Image
        return AiChatIntent.Text
    }
}
