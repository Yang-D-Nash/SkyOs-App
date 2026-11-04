import Foundation

/// Ephemeral read baselines. None of these values is a Firestore payload field.
struct ArtistPageExpectedDocument: Equatable {
    let id: String
    let exists: Bool
    let fingerprint: String?
}

struct ArtistPageMutationVersion: Equatable {
    let source: ArtistPageExpectedDocument
    let baselineName: String
    var related: [ArtistPageExpectedDocument]
    let storedName: String?
    let storedSlug: String?
    let createdAtSeconds: Int64?
    let createdAtNanoseconds: Int32?
    var storedCatalogArtistNames: [String]? = nil
    var catalogIdentityMalformed = false
}

enum ArtistPageMutationFailure: LocalizedError {
    case conflict, missingBaseline, invalidIdentity, invalidCatalogIdentity, catalogHistoryFull
    var errorDescription: String? {
        switch self {
        case .conflict: return "Die Artist-Seite wurde geändert oder der neue Name ist bereits belegt. Bitte neu laden; dein Entwurf bleibt erhalten."
        case .missingBaseline: return "Der geladene Seitenstand fehlt. Bitte die Artist-Seite neu öffnen, bevor du sie änderst."
        case .invalidIdentity: return "Diese Artist-Seite kann unter dieser Adresse nicht geändert werden. Bitte neu laden."
        case .invalidCatalogIdentity: return "Die Katalogidentität ist unvollständig. Bitte neu laden; bestehende Medienverknüpfungen werden nicht überschrieben."
        case .catalogHistoryFull: return "Die Namenshistorie ist voll. Der Name wurde nicht geändert; bestehende Medienverknüpfungen bleiben erhalten."
        }
    }
}

struct ArtistPageMutationDocument: Equatable {
    let exists: Bool
    let fingerprint: String?
    let matchesDesired: Bool
}

struct ArtistPageMutationRequest {
    let source: ArtistPageExpectedDocument
    let destinationID: String
    let mirror: ArtistPageExpectedDocument?
    var collisionID: String? = nil
}

/// All reads precede any staging. The concrete transaction owns atomicity/authorization.
protocol ArtistPageMutationPort {
    func read(_ id: String) throws -> ArtistPageMutationDocument
    func writeDestination(_ id: String) throws
    func writeMirror(_ id: String) throws
    func remove(_ id: String) throws
}

enum ArtistPageMutationDriver {
    static func save(_ request: ArtistPageMutationRequest, port: ArtistPageMutationPort) throws {
        let source = try port.read(request.source.id)
        let destination = request.source.id == request.destinationID ? source : try port.read(request.destinationID)
        let mirror = try request.mirror.map { expected -> ArtistPageMutationDocument in
            guard expected.id != request.source.id, expected.id != request.destinationID else {
                throw ArtistPageMutationFailure.invalidIdentity
            }
            return try port.read(expected.id)
        }
        if let id = request.collisionID, id != request.source.id, id != request.destinationID {
            guard try !port.read(id).exists else { throw ArtistPageMutationFailure.conflict }
        }
        // A verified convergent state is a no-write outcome, never proof of who wrote it.
        let mirrorSatisfied = request.mirror == nil || mirror?.exists == false || mirror?.matchesDesired == true
        if destination.exists && destination.matchesDesired && mirrorSatisfied,
           request.source.id == request.destinationID || !source.exists { return }
        try requireUnchanged(source, expected: request.source)
        if request.source.id != request.destinationID, destination.exists { throw ArtistPageMutationFailure.conflict }
        if let expected = request.mirror, let mirror { try requireUnchanged(mirror, expected: expected) }
        try port.writeDestination(request.destinationID)
        if let expected = request.mirror, mirror?.exists == true, mirror?.matchesDesired != true { try port.writeMirror(expected.id) }
        if request.source.id != request.destinationID, source.exists { try port.remove(request.source.id) }
    }

    static func delete(_ expected: ArtistPageExpectedDocument, port: ArtistPageMutationPort) throws {
        let source = try port.read(expected.id)
        guard source.exists else { return }
        try requireUnchanged(source, expected: expected)
        try port.remove(expected.id)
    }

    private static func requireUnchanged(_ current: ArtistPageMutationDocument, expected: ArtistPageExpectedDocument) throws {
        guard current.exists == expected.exists else { throw ArtistPageMutationFailure.conflict }
        if expected.exists {
            guard let fingerprint = expected.fingerprint else { throw ArtistPageMutationFailure.missingBaseline }
            guard current.fingerprint == fingerprint else { throw ArtistPageMutationFailure.conflict }
        }
    }
}
