import Foundation

/// Personen-Auswahl im Bild-Chat – an das Konto gebunden; Antworten eines vorherigen Kontos werden verworfen.
/// Die Auswahl gilt nur für Bilder und bleibt bestehen, bis sie der Nutzer entfernt.
@MainActor
final class AIPersonaSelectionStore: ObservableObject {
    /// Release-Schalter für Personenbilder (Owner-Entscheidung 06.12.2026): Das lokale FLUX.2 Klein 4B trifft die
    /// Gesichter der Crew nicht. Bis es eine Lösung gibt (z. B. LoRA pro Person), lädt die App keine Personas,
    /// zeigt keine Vorschläge/Auswahl und sendet nie eine Referenz. Android: `AiPersonaSelectionController.AVAILABLE`.
    static let isAvailable = false

    @Published private(set) var personas: [AIPersona] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var selectedID: String?
    /// Entwurf, für den der Nutzer den Vorschlag weggeklickt hat (kein erneutes Nachfragen beim selben Text).
    @Published private var dismissedSuggestionKey: String?

    private let service: AIPersonaServicing
    private var accountID: String?
    private var accountToken = UUID()

    init(service: AIPersonaServicing = FirebaseAIPersonaService()) {
        self.service = service
    }

    var selected: AIPersona? { personas.first { $0.id == selectedID } }
    var hasPersonas: Bool { !personas.isEmpty }

    func configure(userID: String?) {
        guard userID != accountID else { return }
        accountID = userID
        accountToken = UUID()
        personas = []
        selectedID = nil
        errorMessage = nil
        dismissedSuggestionKey = nil
        guard userID != nil, Self.isAvailable else { return }
        Task { await reload() }
    }

    func reload() async {
        guard accountID != nil, Self.isAvailable else { return }
        let token = accountToken
        isLoading = true
        defer { if token == accountToken { isLoading = false } }
        do {
            let loaded = try await service.listSelectable()
            guard token == accountToken else { return }
            personas = loaded
            errorMessage = nil
            if let selectedID, !loaded.contains(where: { $0.id == selectedID }) { self.selectedID = nil }
        } catch {
            guard token == accountToken else { return }
            errorMessage = error.localizedDescription
        }
    }

    func select(_ persona: AIPersona?) {
        selectedID = persona.flatMap { candidate in personas.contains(candidate) ? candidate.id : nil }
    }

    /// Vorschläge aus dem Entwurf: genau ein Treffer = „Meinst du …?“, mehrere = „Wen meinst du?“.
    func suggestions(for draft: String) -> [AIPersona] {
        let key = AIPersonaMatcher.normalized(draft)
        guard key != dismissedSuggestionKey else { return [] }
        let found = AIPersonaMatcher.matches(in: draft, personas: personas)
        guard !found.isEmpty, !found.contains(where: { $0.id == selectedID }) else { return [] }
        return found
    }

    func dismissSuggestions(for draft: String) {
        dismissedSuggestionKey = AIPersonaMatcher.normalized(draft)
    }
}
