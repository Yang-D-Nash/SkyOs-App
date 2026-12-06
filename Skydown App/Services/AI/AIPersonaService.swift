import Foundation
import FirebaseFunctions

// Personen-Auswahl für die Bild-KI (Owner 05.12.2026). Alles liegt nur auf dem Server
// (aiPersonaReferences, private Storage-Bilder; keine Firestore- oder Storage-Regel für Clients):
//   listAiPersonas    freigegebene Personen für die Auswahl (Name, Namensvarianten, Vorschaubild)
//   manageAiPersonas  Owner-Verwaltung
// Das Referenzbild selbst kommt nie in die App; der Server schickt es mit der Szene an die Bildbearbeitung.

/// Freigegebene, für dieses Konto sichtbare Person.
struct AIPersona: Identifiable, Equatable {
    let id: String
    let displayName: String
    let aliases: [String]
    let previewData: Data?
}

enum AIPersonaStatus: String, CaseIterable, Identifiable {
    case draft, approved, blocked
    var id: String { rawValue }
    var title: String {
        switch self {
        case .draft: AppLocalized.text("settings.ai_persona.status.draft", fallback: "Entwurf")
        case .approved: AppLocalized.text("settings.ai_persona.status.approved", fallback: "Freigegeben")
        case .blocked: AppLocalized.text("settings.ai_persona.status.blocked", fallback: "Gesperrt")
        }
    }
}

enum AIPersonaAudience: String, CaseIterable, Identifiable {
    case owner, team, everyone
    var id: String { rawValue }
    var title: String {
        switch self {
        case .owner: AppLocalized.text("settings.ai_persona.audience.owner", fallback: "Nur Owner")
        case .team: AppLocalized.text("settings.ai_persona.audience.team", fallback: "Owner und Crew")
        case .everyone: AppLocalized.text("settings.ai_persona.audience.everyone", fallback: "Alle Nutzer")
        }
    }
}

enum AIPersonaRole: String, CaseIterable, Identifiable {
    case artist, producer, crew, other
    var id: String { rawValue }
    var title: String {
        switch self {
        case .artist: AppLocalized.text("settings.ai_persona.role.artist", fallback: "Artist")
        case .producer: AppLocalized.text("settings.ai_persona.role.producer", fallback: "Produzent")
        case .crew: AppLocalized.text("settings.ai_persona.role.crew", fallback: "Crew")
        case .other: AppLocalized.text("settings.ai_persona.role.other", fallback: "Sonstige")
        }
    }
}

enum AIPersonaReferenceKind: String, CaseIterable, Identifiable {
    case face, wardrobe
    var id: String { rawValue }
    var title: String {
        switch self {
        case .face: AppLocalized.text("settings.ai_persona.kind.face", fallback: "Gesichtsfoto")
        case .wardrobe: AppLocalized.text("settings.ai_persona.kind.wardrobe", fallback: "Nur Outfit")
        }
    }
}

/// Winkel der Referenzfotos. Frontal ist Pflicht (liefert das Vorschaubild); die übrigen verbessern die
/// Gesichtstreue und kommen auf dem Server zusammen mit frontal auf ein Referenzblatt.
enum AIPersonaReferenceSlot: String, CaseIterable, Identifiable {
    case front, left, right, profile, body
    var id: String { rawValue }
    var title: String {
        switch self {
        case .front: AppLocalized.text("settings.ai_persona.slot.front", fallback: "Frontal (Pflicht)")
        case .left: AppLocalized.text("settings.ai_persona.slot.left", fallback: "Schräg links")
        case .right: AppLocalized.text("settings.ai_persona.slot.right", fallback: "Schräg rechts")
        case .profile: AppLocalized.text("settings.ai_persona.slot.profile", fallback: "Profil (seitlich)")
        case .body: AppLocalized.text("settings.ai_persona.slot.body", fallback: "Halbkörper")
        }
    }
}

/// Owner-Sicht auf einen Eintrag: App-Profil, Projektcredit und Bildfreigabe getrennt.
struct AIPersonaRecord: Identifiable, Equatable {
    let id: String
    let revision: Int
    var displayName: String
    var aliases: [String]
    var artistID: String?
    var role: AIPersonaRole
    var creditNote: String
    var referenceKind: AIPersonaReferenceKind
    var audience: AIPersonaAudience
    var status: AIPersonaStatus
    var archived: Bool
    var ownerNote: String
    var traits: String
    var hasReference: Bool
    var referenceSlots: Set<AIPersonaReferenceSlot>
    var approvalBlocker: String?
    var previewData: Data?
}

struct AIPersonaDraft: Equatable {
    var personaID: String?
    var expectedRevision: Int?
    var displayName = ""
    var aliases: [String] = []
    var artistID: String?
    var role: AIPersonaRole = .artist
    var creditNote = ""
    var referenceKind: AIPersonaReferenceKind = .face
    var audience: AIPersonaAudience = .owner
    var ownerNote = ""
    var traits = ""

    init() {}

    init(record: AIPersonaRecord) {
        personaID = record.id
        expectedRevision = record.revision
        displayName = record.displayName
        aliases = record.aliases
        artistID = record.artistID
        role = record.role
        creditNote = record.creditNote
        referenceKind = record.referenceKind
        audience = record.audience
        ownerNote = record.ownerNote
        traits = record.traits
    }
}

enum AIPersonaManageAction {
    case list
    case seedDrafts
    case upsert(AIPersonaDraft)
    case uploadReference(personaID: String, revision: Int, slot: AIPersonaReferenceSlot, reference: Data, preview: Data)
    case clearReference(personaID: String, revision: Int, slot: AIPersonaReferenceSlot?)
    case setStatus(personaID: String, revision: Int, status: AIPersonaStatus)
    case archive(personaID: String, revision: Int)
}

/// Fehler mit klarer Meldung in der App-Sprache; der Grund kommt vom Server (`details.reason`).
struct AIPersonaError: LocalizedError, Equatable {
    let reason: String
    var errorDescription: String? { Self.message(for: reason) }

    static func message(for reason: String) -> String {
        switch reason {
        case "persona_not_found":
            AppLocalized.text("ai.persona.error.not_found", fallback: "Diese Person ist für Bilder nicht verfügbar. Bitte eine andere wählen.")
        case "persona_blocked":
            AppLocalized.text("ai.persona.error.blocked", fallback: "Diese Person ist für Bilder gerade gesperrt.")
        case "persona_reference_missing":
            AppLocalized.text("ai.persona.error.reference_missing", fallback: "Für diese Person fehlt das freigegebene Referenzbild.")
        case "persona_edit_unavailable":
            AppLocalized.text("ai.persona.error.edit_unavailable", fallback: "Die Bildbearbeitung mit Personen ist gerade nicht erreichbar. Bilder ohne Person gehen weiterhin.")
        case "offline":
            AppLocalized.text("ai.persona.error.offline", fallback: "Du bist offline. Die Personen sind wieder da, sobald Internet da ist.")
        case "persona_conflict":
            AppLocalized.text("settings.ai_persona.error.conflict", fallback: "Der Eintrag wurde inzwischen geändert. Die Liste ist neu geladen.")
        case "persona_reference_not_face":
            AppLocalized.text("settings.ai_persona.error.not_face", fallback: "Nur ein Gesichtsfoto kann freigegeben werden.")
        case "persona_artist_taken":
            AppLocalized.text("settings.ai_persona.error.artist_taken", fallback: "Dieses Artist-Profil gehört schon zu einer anderen Person.")
        case "persona_exists":
            AppLocalized.text("settings.ai_persona.error.exists", fallback: "Diese Person gibt es schon.")
        case "persona_image_invalid", "persona_image_too_large":
            AppLocalized.text("settings.ai_persona.error.image", fallback: "Das Bild konnte nicht verwendet werden. Bitte ein anderes JPEG oder PNG wählen.")
        default:
            AppLocalized.text("settings.ai_persona.error.generic", fallback: "Das hat gerade nicht geklappt. Bitte noch einmal versuchen.")
        }
    }

    /// Nur Fehler der Personen-Auswahl; alles andere behandelt der bestehende Bild-Chat wie bisher.
    static func from(_ error: Error) -> AIPersonaError? {
        let nsError = error as NSError
        guard nsError.domain == FunctionsErrorDomain,
              let details = nsError.userInfo[FunctionsErrorDetailsKey] as? [String: Any],
              let reason = details["reason"] as? String, reason.hasPrefix("persona_") else { return nil }
        return AIPersonaError(reason: reason)
    }
}

protocol AIPersonaServicing {
    func listSelectable() async throws -> [AIPersona]
    func manage(_ action: AIPersonaManageAction) async throws -> [AIPersonaRecord]
}

struct FirebaseAIPersonaService: AIPersonaServicing {
    private let functions: Functions

    init(functions: Functions = Functions.functions(region: "us-central1")) {
        self.functions = functions
    }

    func listSelectable() async throws -> [AIPersona] {
        let data = try await call("listAiPersonas", [:], timeout: 30)
        return (data["personas"] as? [[String: Any]] ?? []).compactMap { item in
            guard let id = item["personaId"] as? String, let name = item["displayName"] as? String else { return nil }
            return AIPersona(id: id, displayName: name, aliases: item["aliases"] as? [String] ?? [],
                             previewData: (item["previewBase64"] as? String).flatMap { Data(base64Encoded: $0) })
        }
    }

    func manage(_ action: AIPersonaManageAction) async throws -> [AIPersonaRecord] {
        let data = try await call("manageAiPersonas", Self.payload(for: action), timeout: 90)
        return (data["personas"] as? [[String: Any]] ?? []).compactMap(Self.record)
    }

    private static func payload(for action: AIPersonaManageAction) -> [String: Any] {
        switch action {
        case .list: return ["action": "list"]
        case .seedDrafts: return ["action": "seedDrafts"]
        case .upsert(let draft):
            var payload: [String: Any] = [
                "action": "upsert", "displayName": draft.displayName, "aliases": draft.aliases,
                "role": draft.role.rawValue, "creditNote": draft.creditNote,
                "referenceKind": draft.referenceKind.rawValue, "audience": draft.audience.rawValue,
                "ownerNote": draft.ownerNote, "traits": draft.traits, "artistId": draft.artistID ?? NSNull()
            ]
            if let id = draft.personaID { payload["personaId"] = id }
            if let revision = draft.expectedRevision { payload["expectedRevision"] = revision }
            return payload
        case .uploadReference(let id, let revision, let slot, let reference, let preview):
            var payload: [String: Any] = ["action": "uploadReference", "personaId": id, "expectedRevision": revision,
                                          "slot": slot.rawValue, "referenceBase64": reference.base64EncodedString()]
            if slot == .front { payload["previewBase64"] = preview.base64EncodedString() }
            return payload
        case .clearReference(let id, let revision, let slot):
            var payload: [String: Any] = ["action": "clearReference", "personaId": id, "expectedRevision": revision]
            if let slot { payload["slot"] = slot.rawValue }
            return payload
        case .setStatus(let id, let revision, let status):
            return ["action": "setStatus", "personaId": id, "expectedRevision": revision, "status": status.rawValue]
        case .archive(let id, let revision):
            return ["action": "archive", "personaId": id, "expectedRevision": revision]
        }
    }

    private static func record(_ item: [String: Any]) -> AIPersonaRecord? {
        guard let id = item["personaId"] as? String, let name = item["displayName"] as? String else { return nil }
        return AIPersonaRecord(
            id: id,
            revision: (item["revision"] as? NSNumber)?.intValue ?? 0,
            displayName: name,
            aliases: item["aliases"] as? [String] ?? [],
            artistID: item["artistId"] as? String,
            role: AIPersonaRole(rawValue: item["role"] as? String ?? "") ?? .other,
            creditNote: item["creditNote"] as? String ?? "",
            referenceKind: AIPersonaReferenceKind(rawValue: item["referenceKind"] as? String ?? "") ?? .face,
            audience: AIPersonaAudience(rawValue: item["audience"] as? String ?? "") ?? .owner,
            status: AIPersonaStatus(rawValue: item["status"] as? String ?? "") ?? .draft,
            archived: item["archived"] as? Bool ?? false,
            ownerNote: item["ownerNote"] as? String ?? "",
            traits: item["traits"] as? String ?? "",
            hasReference: item["hasReference"] as? Bool ?? false,
            referenceSlots: Set((item["referenceSlots"] as? [String] ?? []).compactMap(AIPersonaReferenceSlot.init(rawValue:))),
            approvalBlocker: item["approvalBlocker"] as? String,
            previewData: (item["previewBase64"] as? String).flatMap { Data(base64Encoded: $0) }
        )
    }

    private func call(_ name: String, _ payload: [String: Any], timeout: TimeInterval) async throws -> [String: Any] {
        let isOnline = await MainActor.run { NetworkStatusMonitor.shared.isOnline }
        guard isOnline else { throw AIPersonaError(reason: "offline") }
        let callable = functions.httpsCallable(name)
        callable.timeoutInterval = timeout
        do {
            let result = try await callable.call(payload)
            guard let data = result.data as? [String: Any] else { throw AIPersonaError(reason: "invalid_response") }
            return data
        } catch let error as AIPersonaError {
            throw error
        } catch {
            throw AIPersonaError.from(error) ?? error
        }
    }
}

/// Erkennt Namen aus der Personen-Auswahl in der Szene („Nash“ → Yang D. Nash). Nur ein Vorschlag:
/// ausgewählt wird nie automatisch. Mehrere Treffer heißen: nachfragen.
enum AIPersonaMatcher {
    static func matches(in text: String, personas: [AIPersona]) -> [AIPersona] {
        let haystack = " \(normalized(text)) "
        guard haystack.count > 2 else { return [] }
        return personas.filter { persona in
            ([persona.displayName] + persona.aliases).contains { name in
                let needle = normalized(name)
                return needle.count >= 3 && haystack.contains(" \(needle) ")
            }
        }
    }

    static func normalized(_ value: String) -> String {
        let folded = value.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "de"))
        let mapped = folded.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
        return String(mapped).split(separator: " ").joined(separator: " ")
    }
}
