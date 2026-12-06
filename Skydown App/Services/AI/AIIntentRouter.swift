import Foundation

/// KI-Seite, ein Chat (Phase 9): erkennt aus dem Entwurf, welcher Weg passt.
/// Deterministisch und offline – nur ein Vorschlag; der Chip am Composer lässt ihn vor dem Senden umschalten.
/// Android-Gegenstück: `AiIntentRouter` (gleiche Schlüsselwörter, gleiche Reihenfolge).
enum AIChatIntent: Equatable {
    case text
    case image
    case agent(AIAgentIntentKind)
}

enum AIAgentIntentKind: String, CaseIterable {
    case task, note, reminder, briefing
}

enum AIIntentRouter {
    static let imageCues = ["mach ein bild", "erstelle ein bild", "generiere ein bild", "zeichne", "bild von",
        "foto von", "cover für", "cover fuer", "poster", "thumbnail", "visual", "generate an image",
        "create an image", "draw", "picture of", "image of"]
    /// Freiere Formulierungen („erstell mir ein Bild“, „kannst du ein Foto machen“): Bildwort plus Erstell-Verb.
    static let imageNouns = ["bild", "foto", "grafik", "illustration", "logo", "wallpaper", "artwork",
        "image", "picture", "photo"]
    static let imageVerbs = ["mach", "erstell", "generier", "zeichn", "mal ", "male", "gestalt", "design",
        "create", "make", "generate", "paint"]
    static let reminderCues = ["erinnere mich", "erinnerung", "remind me", "reminder"]
    static let taskCues = ["neue aufgabe", "aufgabe:", "to-do", "todo", "add a task", "new task"]
    static let noteCues = ["notiz", "notiere", "schreib dir auf", "take a note", "note:"]
    static let briefingCues = ["briefing", "tagesüberblick", "was steht heute an", "daily brief"]

    /// - Parameter allowsAgent: Agent-Wege nur mit Agent-Zugang (wie heute die Agent-Ansicht); sonst bleibt es Text.
    static func intent(for draft: String, allowsAgent: Bool) -> AIChatIntent {
        let text = draft.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return .text }
        if allowsAgent {
            if reminderCues.contains(where: text.contains) { return .agent(.reminder) }
            if taskCues.contains(where: text.contains) { return .agent(.task) }
            if noteCues.contains(where: text.contains) { return .agent(.note) }
            if briefingCues.contains(where: text.contains) { return .agent(.briefing) }
        }
        if imageCues.contains(where: text.contains) { return .image }
        if imageNouns.contains(where: text.contains), imageVerbs.contains(where: text.contains) { return .image }
        return .text
    }
}
