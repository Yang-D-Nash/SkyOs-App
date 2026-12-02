import Foundation

/// Exclusive filesystem operations shared with tests; Data Protection is injected, never weakened.
struct LocalReceiptFiles: ReceiptFileAccess {
    let root: @Sendable () throws -> URL
    let protection: any ReceiptProtection
    private var manager: FileManager { .default }

    func prepare(runID: UUID) throws {
        let base = try root().appendingPathComponent("AppleSandboxCapture", isDirectory: true)
        try prepareDirectory(base)
        try prepareDirectory(base.appendingPathComponent(runID.uuidString, isDirectory: true))
    }
    func readExisting(runID: UUID, maxBytes: Int) throws -> Data? {
        let url = try target(runID)
        guard manager.fileExists(atPath: url.path) else { return nil }
        try validateType(url, expected: .typeRegular)
        try protection.verify(at: url, mode: 0o600)
        let size = (try manager.attributesOfItem(atPath: url.path)[.size] as? NSNumber)?.intValue ?? -1
        guard size > 0, size <= maxBytes else { throw CaptureFailure.evidenceConflict }
        let data = try Data(contentsOf: url)
        guard !data.isEmpty, data.count <= maxBytes else { throw CaptureFailure.evidenceConflict }
        return data
    }
    func writeExclusive(_ data: Data, runID: UUID) throws {
        var url = try target(runID)
        try data.write(to: url, options: protection.creationOptions.union(.withoutOverwriting))
        try protection.apply(to: url, mode: 0o600)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try url.setResourceValues(values)
        try protection.verify(at: url, mode: 0o600)
    }
    private func target(_ runID: UUID) throws -> URL {
        let base = try root().appendingPathComponent("AppleSandboxCapture", isDirectory: true)
        try validateType(base, expected: .typeDirectory)
        try protection.verify(at: base, mode: 0o700)
        let folder = base.appendingPathComponent(runID.uuidString, isDirectory: true)
        try validateType(folder, expected: .typeDirectory)
        try protection.verify(at: folder, mode: 0o700)
        return folder.appendingPathComponent("receipt.json", isDirectory: false)
    }
    private func prepareDirectory(_ url: URL) throws {
        if manager.fileExists(atPath: url.path) {
            try validateType(url, expected: .typeDirectory)
            try protection.verify(at: url, mode: 0o700)
            return // Unknown existing paths are never repaired or followed through a symlink.
        }
        try manager.createDirectory(at: url, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        try validateType(url, expected: .typeDirectory)
        try protection.apply(to: url, mode: 0o700)
        var local = url, values = URLResourceValues()
        values.isExcludedFromBackup = true
        try local.setResourceValues(values)
        try protection.verify(at: url, mode: 0o700)
    }
    private func validateType(_ url: URL, expected: FileAttributeType) throws {
        guard try manager.attributesOfItem(atPath: url.path)[.type] as? FileAttributeType == expected
        else { throw CaptureFailure.storageUnavailable }
    }
}
