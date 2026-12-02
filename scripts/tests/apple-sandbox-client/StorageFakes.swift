import Foundation

final class MemoryAttempts: AttemptStorage, @unchecked Sendable {
    private let lock = NSLock()
    private var entries: [String: Data] = [:]
    private var unavailable = false
    func setUnavailable(_ value: Bool) { lock.withLock { unavailable = value } }
    func lookup(service: String, account: String) -> JournalLookup {
        lock.withLock { unavailable ? .unavailable : entries[service + account] == nil ? .missing : .found }
    }
    func insert(service: String, account: String, data: Data) -> JournalInsert {
        lock.withLock {
            if unavailable { return .unavailable }
            let key = service + account
            if entries[key] != nil { return .duplicate }
            entries[key] = data; return .inserted
        }
    }
}

final class FaultFiles: ReceiptFileAccess, @unchecked Sendable {
    private let lock = NSLock()
    private var values: [UUID: Data] = [:]
    private var fault: String?
    private var writes = 0
    func setFault(_ value: String?) { lock.withLock { fault = value } }
    var writeCount: Int { lock.withLock { writes } }
    func put(_ data: Data, runID: UUID = fixtureContext().runID) { lock.withLock { values[runID] = data } }
    func bytes(_ runID: UUID = fixtureContext().runID) -> Data? { lock.withLock { values[runID] } }
    func prepare(runID: UUID) throws {
        try lock.withLock { if fault == "prepare" { throw CaptureFailure.storageUnavailable } }
    }
    func readExisting(runID: UUID, maxBytes: Int) throws -> Data? {
        try lock.withLock {
            if fault == "read" { throw CaptureFailure.storageUnavailable }
            if fault == "readback", values[runID] != nil { return Data("SYNTHETIC_CORRUPTION".utf8) }
            return values[runID]
        }
    }
    func writeExclusive(_ data: Data, runID: UUID) throws {
        try lock.withLock {
            if fault == "write" { throw CaptureFailure.storageUnavailable }
            guard values[runID] == nil else { throw CaptureFailure.evidenceConflict }
            writes += 1
            if fault == "partial" {
                values[runID] = Data(data.prefix(5)); throw CaptureFailure.storageUnavailable
            }
            values[runID] = data
        }
    }
}

/// Real temporary SSD IO/permissions, but NOT a claim of iOS Data Protection or device backup behavior.
struct TestPosixProtection: ReceiptProtection {
    var creationOptions: Data.WritingOptions { [] }
    func apply(to url: URL, mode: Int) throws {
        try FileManager.default.setAttributes([.posixPermissions: mode], ofItemAtPath: url.path)
    }
    func verify(at url: URL, mode: Int) throws {
        let actual = (try FileManager.default.attributesOfItem(atPath: url.path)[.posixPermissions] as? NSNumber)?.intValue
        guard actual == mode else { throw CaptureFailure.storageUnavailable }
    }
}

func temporaryFiles(root: URL) -> LocalReceiptFiles {
    LocalReceiptFiles(root: { root }, protection: TestPosixProtection())
}
func receiptPath(root: URL, context: CaptureContext = fixtureContext()) -> URL {
    root.appendingPathComponent("AppleSandboxCapture").appendingPathComponent(context.runID.uuidString).appendingPathComponent("receipt.json")
}
