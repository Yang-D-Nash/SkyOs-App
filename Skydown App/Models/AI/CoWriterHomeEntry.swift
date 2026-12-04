import Foundation

/// Was die Co-Writer-Karte auf Home für das aktuelle Konto tut. Reine Entscheidung ohne IO; sie gewährt keinen
/// Zugang, sie spiegelt nur `FeatureFlagsService.allowsAIAccess`. Android: `CoWriterHomeEntry.kt`.
enum CoWriterHomeEntry: Equatable {
    /// KI-Zugang vorhanden: direkt in den Co-Writer.
    case open
    /// Gast: Anmeldung führt zur KI.
    case signIn
    /// Angemeldet, aber KI-Einwilligung fehlt: die KI-Seite bietet die Freischaltung an.
    case unlock
    /// KI pausiert, aus oder nur fürs Team: keine Karte.
    case hidden

    static func resolve(aiEnabled: Bool, accessOff: Bool, adminOnly: Bool,
                        signedIn: Bool, hasConsent: Bool, isStaff: Bool) -> CoWriterHomeEntry {
        if !aiEnabled || accessOff { return .hidden }
        if !signedIn { return adminOnly ? .hidden : .signIn }
        if adminOnly && !isStaff { return .hidden }
        if !hasConsent { return .unlock }
        return .open
    }
}
