import Foundation

/// Classification of explicit role words only; not a guess from photos, names or genres.
enum CollaborationDiscipline: String, CaseIterable, Hashable, Identifiable {
    case artists, djs, dance, crew, other
    var id: String { rawValue }
    var titleKey: String { "collaboration.group.\(rawValue)" }
    var fallbackTitle: String {
        switch self {
        case .artists: return "Artists"
        case .djs: return "DJs"
        case .dance: return "Dance & Performance"
        case .crew: return "Crew & Partners"
        case .other: return "More people"
        }
    }
    static func groups(for role: String) -> Set<Self> {
        let words = Set(role.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE"))
            .lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty })
        var result = Set<Self>()
        if !words.isDisjoint(with: ["artist", "kunstler", "kunstlerin", "rapper", "musiker", "musikerin", "sanger", "sangerin", "singer"]) { result.insert(.artists) }
        if !words.isDisjoint(with: ["dj", "djs", "deejay"]) { result.insert(.djs) }
        if !words.isDisjoint(with: ["dance", "dancer", "tanz", "tanzer", "tanzerin", "choreograf", "choreografin", "choreographer"]) { result.insert(.dance) }
        if !words.isDisjoint(with: ["producer", "produzent", "produzentin", "regie", "director", "kamera", "camera", "schnitt", "editor", "crew", "partner"]) { result.insert(.crew) }
        return result.isEmpty ? [.other] : result
    }
}
