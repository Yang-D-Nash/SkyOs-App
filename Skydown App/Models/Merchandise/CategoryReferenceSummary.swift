import Foundation

/// Loaded-only orientation, never a reference lock or permission to delete a category.
struct CategoryReferenceSummary: Equatable {
    let names: [String]
    let complete: Bool
    var message: String {
        guard complete else { return "Zuordnungen noch nicht vollständig geladen. Speichern bleibt gesperrt." }
        let preview = names.prefix(3).joined(separator: ", ")
        return "\(names.count) zugeordnete Pieces im geladenen Serverstand, einschließlich archivierter und alter Einträge."
            + (preview.isEmpty ? "" : " \(preview)\(names.count > 3 ? " …" : "")")
            + " Momentaufnahme, keine Live-Sperre. Ausblenden erhält alle Zuordnungen; erneutes Einblenden ist kein automatischer Verkaufsstart."
    }
    static func needsHideConfirmation(wasVisible: Bool, willBeVisible: Bool) -> Bool { wasVisible && !willBeVisible }
    static let deletionBlocked = "Kategorien werden nicht endgültig gelöscht. Bitte ausblenden; Produkt- und Bestellzuordnungen bleiben erhalten."
}
