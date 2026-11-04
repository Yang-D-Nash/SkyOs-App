import Foundation

private final class MemoryArtistPort: ArtistPageMutationPort {
    var documents: [String: ArtistPageMutationDocument]
    var events: [String] = []
    var staged: [String] = []
    let lease = ArtistPageMutationLease()
    var invalidateAfterRead = false

    init(_ documents: [String: ArtistPageMutationDocument]) { self.documents = documents }
    func read(_ id: String) throws -> ArtistPageMutationDocument {
        try lease.check()
        precondition(staged.isEmpty, "The production driver must finish every read before staging writes")
        events.append("read:\(id)")
        let current = documents[id] ?? .init(exists: false, fingerprint: nil, matchesDesired: false)
        if invalidateAfterRead { lease.invalidate() }
        return current
    }
    func writeDestination(_ id: String) throws { try stage("save:\(id)") }
    func writeMirror(_ id: String) throws { try stage("mirror:\(id)") }
    func remove(_ id: String) throws { try stage("delete:\(id)") }
    private func stage(_ action: String) throws { try lease.check(); events.append(action); staged.append(action) }
}

@main
struct ArtistPageMutationChecks {
    private static let old = ArtistPageExpectedDocument(id: "artist-a", exists: true, fingerprint: "raw-v1-seconds-and-nanos")
    private static func present(_ token: String, desired: Bool = false) -> ArtistPageMutationDocument {
        .init(exists: true, fingerprint: token, matchesDesired: desired)
    }
    private static func request(target: String = "artist-a", mirror: ArtistPageExpectedDocument? = nil) -> ArtistPageMutationRequest {
        .init(source: old, destinationID: target, mirror: mirror)
    }
    private static func rejects(_ operation: () throws -> Void, port: MemoryArtistPort) {
        do { try operation(); preconditionFailure("Expected conflict or invalidated lease") }
        catch { precondition(port.staged.isEmpty, "A failed precondition must not stage any writes") }
    }
    static func main() throws {
        let firstMap = ArtistPageDocumentValue.map(["a": .string("name"), "b": .boolean(true)])
        let reordered = ArtistPageDocumentValue.map(["b": .boolean(true), "a": .string("name")])
        precondition(firstMap.fingerprint != nil && firstMap.fingerprint == reordered.fingerprint)
        let timestamp = ArtistPageDocumentValue.timestamp(seconds: 42, nanoseconds: 123)
        precondition(timestamp.fingerprint != ArtistPageDocumentValue.timestamp(seconds: 42, nanoseconds: 124).fingerprint)
        precondition(timestamp.fingerprint != ArtistPageDocumentValue.map(["timestamp": .array([.string("42"), .string("123")])]).fingerprint)
        precondition(ArtistPageDocumentValue.boolean(true).fingerprint != ArtistPageDocumentValue.number(type: "q", value: "1").fingerprint)
        precondition(ArtistPageDocumentValue.null.fingerprint != ArtistPageDocumentValue.string("").fingerprint)
        precondition(ArtistPageDocumentValue.array([.string("a"), .string("b")]).fingerprint != ArtistPageDocumentValue.array([.string("b"), .string("a")]).fingerprint)
        let save = MemoryArtistPort(["artist-a": present(old.fingerprint!)])
        try ArtistPageMutationDriver.save(request(), port: save)
        precondition(save.events == ["read:artist-a", "save:artist-a"])

        let stale = MemoryArtistPort(["artist-a": present("raw-v2")])
        rejects({ try ArtistPageMutationDriver.save(request(), port: stale) }, port: stale)
        let unsupported = MemoryArtistPort(["artist-a": present("raw-v1")])
        let missing = ArtistPageExpectedDocument(id: "artist-a", exists: true, fingerprint: nil)
        rejects({ try ArtistPageMutationDriver.save(.init(source: missing, destinationID: "artist-a", mirror: nil), port: unsupported) }, port: unsupported)

        let rename = MemoryArtistPort(["artist-a": present(old.fingerprint!)])
        try ArtistPageMutationDriver.save(request(target: "artist-b"), port: rename)
        precondition(rename.events == ["read:artist-a", "read:artist-b", "save:artist-b", "delete:artist-a"])
        for desired in [false, true] {
            let collision = MemoryArtistPort(["artist-a": present(old.fingerprint!), "artist-b": present("other", desired: desired)])
            rejects({ try ArtistPageMutationDriver.save(request(target: "artist-b"), port: collision) }, port: collision)
        }
        let stableRequest = ArtistPageMutationRequest(source: old, destinationID: old.id, mirror: nil, collisionID: "artist-b")
        let stableRename = MemoryArtistPort([old.id: present(old.fingerprint!)])
        try ArtistPageMutationDriver.save(stableRequest, port: stableRename)
        precondition(stableRename.events == ["read:artist-a", "read:artist-b", "save:artist-a"])
        let blockedStableRename = MemoryArtistPort([old.id: present(old.fingerprint!, desired: true), "artist-b": present("occupied")])
        rejects({ try ArtistPageMutationDriver.save(stableRequest, port: blockedStableRename) }, port: blockedStableRename)
        let staleStableRename = MemoryArtistPort([old.id: present("changed")])
        rejects({ try ArtistPageMutationDriver.save(stableRequest, port: staleStableRename) }, port: staleStableRename)
        let convergent = MemoryArtistPort(["artist-b": present("already-committed", desired: true)])
        try ArtistPageMutationDriver.save(request(target: "artist-b"), port: convergent)
        precondition(convergent.staged.isEmpty)
        let disappeared = MemoryArtistPort([:])
        rejects({ try ArtistPageMutationDriver.save(request(target: "artist-b"), port: disappeared) }, port: disappeared)

        let absent = ArtistPageExpectedDocument(id: "new-page", exists: false, fingerprint: nil)
        let create = ArtistPageMutationRequest(source: absent, destinationID: absent.id, mirror: nil)
        let newPage = MemoryArtistPort([:])
        try ArtistPageMutationDriver.save(create, port: newPage)
        precondition(newPage.staged == ["save:new-page"])
        let occupied = MemoryArtistPort(["new-page": present("existing")])
        rejects({ try ArtistPageMutationDriver.save(create, port: occupied) }, port: occupied)

        let mirror = ArtistPageExpectedDocument(id: "mirror", exists: true, fingerprint: "mirror-v1")
        let mirrored = MemoryArtistPort(["artist-a": present(old.fingerprint!), "mirror": present("mirror-v1")])
        try ArtistPageMutationDriver.save(request(mirror: mirror), port: mirrored)
        precondition(mirrored.events == ["read:artist-a", "read:mirror", "save:artist-a", "mirror:mirror"])
        let mirrorChanged = MemoryArtistPort(["artist-a": present(old.fingerprint!), "mirror": present("mirror-v2")])
        rejects({ try ArtistPageMutationDriver.save(request(mirror: mirror), port: mirrorChanged) }, port: mirrorChanged)
        let noMirrorWrite = MemoryArtistPort(["artist-a": present(old.fingerprint!), "mirror": present("mirror-v1", desired: true)])
        try ArtistPageMutationDriver.save(request(mirror: mirror), port: noMirrorWrite)
        precondition(noMirrorWrite.staged == ["save:artist-a"])
        let absentMirror = ArtistPageExpectedDocument(id: "mirror", exists: false, fingerprint: nil)
        let unexpectedMirror = MemoryArtistPort(["artist-a": present(old.fingerprint!), "mirror": present("unexpected")])
        rejects({ try ArtistPageMutationDriver.save(request(mirror: absentMirror), port: unexpectedMirror) }, port: unexpectedMirror)

        let delete = MemoryArtistPort(["artist-a": present(old.fingerprint!)])
        try ArtistPageMutationDriver.delete(old, port: delete)
        precondition(delete.staged == ["delete:artist-a"])
        let gone = MemoryArtistPort([:])
        try ArtistPageMutationDriver.delete(old, port: gone)
        precondition(gone.staged.isEmpty)
        rejects({ try ArtistPageMutationDriver.delete(old, port: stale) }, port: stale)

        let cancelled = MemoryArtistPort(["artist-a": present(old.fingerprint!)])
        cancelled.invalidateAfterRead = true
        rejects({ try ArtistPageMutationDriver.save(request(), port: cancelled) }, port: cancelled)
        print("Artist mutation production driver: source/target/mirror CAS, create, collision, convergent no-write, exact-ID delete, read-before-write and cancellation checks passed. No SDK transaction/Rules acceptance.")
    }
}
