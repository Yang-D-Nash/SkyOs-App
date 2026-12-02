import Foundation

@MainActor func persistenceCases(_ cases: LocalCases, root: URL) async {
    await cases.run("journal survives adapter reconstruction", group: "storage") {
        let backend = MemoryAttempts(), context = fixtureContext()
        let first = AttemptJournal(storage: backend)
        try expect(try !first.isReserved(context)); try first.reserve(context)
        let next = AttemptJournal(storage: backend)
        try expect(try next.isReserved(context)); try expectFailure { try next.reserve(context) }
    }
    await cases.run("64 concurrent journal reservations admit exactly one", group: "storage") {
        let journal = AttemptJournal(storage: MemoryAttempts()), context = fixtureContext()
        let accepted = await withTaskGroup(of: Bool.self, returning: Int.self) { group in
            for _ in 0..<64 { group.addTask { do { try journal.reserve(context); return true } catch { return false } } }
            var count = 0; for await ok in group { if ok { count += 1 } }; return count
        }
        try expect(accepted == 1 && (try journal.isReserved(context)))
    }
    await cases.run("unknown journal errors never look like an absent marker", group: "storage") {
        let backend = MemoryAttempts(), journal = AttemptJournal(storage: backend)
        backend.setUnavailable(true)
        try expectFailure { _ = try journal.isReserved(fixtureContext()) }
        try expectFailure { try journal.reserve(fixtureContext()) }
    }
    await cases.run("same receipt after reconstruction does not overwrite", group: "storage") {
        let files = FaultFiles(); let value = syntheticReceipt(), context = fixtureContext()
        try ProtectedReceiptStore(files: files).save(value, context: context)
        let before = files.bytes(); var later = value; later.capturedAt = fixtureNow.addingTimeInterval(10)
        try ProtectedReceiptStore(files: files).save(later, context: context)
        try expect(files.writeCount == 1 && files.bytes() == before)
    }
    await cases.run("conflicting receipt never overwrites old evidence", group: "storage") {
        let files = FaultFiles(), context = fixtureContext(); let store = ProtectedReceiptStore(files: files)
        try store.save(syntheticReceipt(), context: context); let before = files.bytes()
        var other = syntheticReceipt(); other.transactionID = "2000"
        try expectFailure { try store.save(other, context: context) }
        try expect(files.writeCount == 1 && files.bytes() == before)
    }
    for fault in ["prepare", "read", "write", "partial", "readback"] {
        await cases.run("injected \(fault) failure cannot report capture", group: "storage") {
            let files = FaultFiles(); files.setFault(fault)
            try expectFailure { try ProtectedReceiptStore(files: files).save(syntheticReceipt(), context: fixtureContext()) }
            if fault == "partial" {
                let partial = files.bytes(); files.setFault(nil)
                try expectFailure { try ProtectedReceiptStore(files: files).save(syntheticReceipt(), context: fixtureContext()) }
                try expect(files.bytes() == partial)
            }
        }
    }
    for count in [0, 5, 32_769] {
        await cases.run("existing invalid evidence size \(count) remains untouched", group: "storage") {
            let files = FaultFiles(), data = Data(repeating: 65, count: count); files.put(data)
            try expectFailure { try ProtectedReceiptStore(files: files).save(syntheticReceipt(), context: fixtureContext()) }
            try expect(files.bytes() == data && files.writeCount == 0)
        }
    }
    await cases.run("JSON expansion limit rejects before any write", group: "storage") {
        let files = FaultFiles(); var receipt = syntheticReceipt()
        receipt.signedTransaction = String(repeating: "\\", count: SandboxPolicy.maximumJWSBytes)
        try expectFailure { try ProtectedReceiptStore(files: files).save(receipt, context: fixtureContext()) }
        try expect(files.writeCount == 0)
    }

    func ownRoot(_ name: String) throws -> URL {
        let value = root.appendingPathComponent(name, isDirectory: true)
        try FileManager.default.createDirectory(at: value, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        return value
    }
    await cases.run("actual SSD file survives store reconstruction with 0700 and 0600", group: "filesystem") {
        let folder = try ownRoot("roundtrip"), context = fixtureContext()
        try ProtectedReceiptStore(files: temporaryFiles(root: folder)).save(syntheticReceipt(), context: context)
        let url = receiptPath(root: folder); let first = try Data(contentsOf: url)
        try ProtectedReceiptStore(files: temporaryFiles(root: folder)).save(syntheticReceipt(), context: context)
        let mode = (try FileManager.default.attributesOfItem(atPath: url.path)[.posixPermissions] as? NSNumber)?.intValue
        let directoryMode = (try FileManager.default.attributesOfItem(atPath: url.deletingLastPathComponent().path)[.posixPermissions] as? NSNumber)?.intValue
        try expect(mode == 0o600 && directoryMode == 0o700 && first == Data(contentsOf: url))
    }
    await cases.run("16 conflicting writers cannot replace the winning file", group: "filesystem") {
        let folder = try ownRoot("parallel"), context = fixtureContext(), files = temporaryFiles(root: folder)
        try files.prepare(runID: context.runID)
        let accepted = await withTaskGroup(of: Bool.self, returning: Int.self) { group in
            for index in 0..<16 {
                group.addTask {
                    var receipt = syntheticReceipt(context); receipt.transactionID = String(3000 + index)
                    do { try ProtectedReceiptStore(files: files).save(receipt, context: context); return true } catch { return false }
                }
            }
            var total = 0; for await ok in group { if ok { total += 1 } }; return total
        }
        try expect(accepted == 1)
        try expect((try files.readExisting(runID: context.runID, maxBytes: 32768)) != nil)
    }
    await cases.run("actual partial file is quarantined without overwrite", group: "filesystem") {
        let folder = try ownRoot("partial"), context = fixtureContext(), files = temporaryFiles(root: folder)
        try files.prepare(runID: context.runID)
        let url = receiptPath(root: folder), partial = Data("SYNTHETIC_PARTIAL".utf8)
        try partial.write(to: url); try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
        try expectFailure { try ProtectedReceiptStore(files: files).save(syntheticReceipt(), context: context) }
        try expect(try Data(contentsOf: url) == partial)
    }
    await cases.run("weak existing file permissions are rejected not repaired", group: "filesystem") {
        let folder = try ownRoot("mode"), context = fixtureContext(), files = temporaryFiles(root: folder)
        try ProtectedReceiptStore(files: files).save(syntheticReceipt(), context: context)
        let url = receiptPath(root: folder); try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: url.path)
        try expectFailure { try ProtectedReceiptStore(files: files).save(syntheticReceipt(), context: context) }
        let mode = (try FileManager.default.attributesOfItem(atPath: url.path)[.posixPermissions] as? NSNumber)?.intValue
        try expect(mode == 0o644)
    }
    await cases.run("existing receipt symlink is not followed", group: "filesystem") {
        let folder = try ownRoot("symlink-file"), context = fixtureContext(), files = temporaryFiles(root: folder)
        try files.prepare(runID: context.runID)
        let sentinel = folder.appendingPathComponent("SYNTHETIC_SENTINEL"), data = Data("UNCHANGED_TEST_DATA".utf8)
        try data.write(to: sentinel)
        try FileManager.default.createSymbolicLink(at: receiptPath(root: folder), withDestinationURL: sentinel)
        try expectFailure { try ProtectedReceiptStore(files: files).save(syntheticReceipt(), context: context) }
        try expect(try Data(contentsOf: sentinel) == data)
    }
    await cases.run("existing directory symlink cannot be repaired or traversed", group: "filesystem") {
        let folder = try ownRoot("symlink-folder"), target = try ownRoot("safe-test-target")
        try FileManager.default.createSymbolicLink(at: folder.appendingPathComponent("AppleSandboxCapture"), withDestinationURL: target)
        try expectFailure { try ProtectedReceiptStore(files: temporaryFiles(root: folder)).prepare(fixtureContext()) }
        try expect(try FileManager.default.contentsOfDirectory(atPath: target.path).isEmpty)
    }
}
