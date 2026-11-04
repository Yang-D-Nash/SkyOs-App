import Foundation

private final class Memory: DirectOrderJournalPersisting {
    var bytes: [String: Data] = [:]
    var fails = false
    func load(owner: String) throws -> DirectOrderIntent? {
        try bytes[owner].map { try JSONDecoder().decode(DirectOrderIntent.self, from: $0) }
    }
    func save(_ intent: DirectOrderIntent) throws {
        if fails { throw DirectOrderJournalFailure.conflictingIntent }
        bytes[intent.owner] = try JSONEncoder().encode(intent)
    }
    func remove(owner: String) throws {
        if fails { throw DirectOrderJournalFailure.conflictingIntent }
        bytes.removeValue(forKey: owner)
    }
}
@main struct Checks {
    static func main() throws {
        let disk = Memory()
        let original = try DirectOrderJournal(persistence: disk).reserve(owner: "A", payload: Data("intent".utf8))
        let relaunched = DirectOrderJournal(persistence: disk)
        try relaunched.validateReceipt(intent: original, orderID: "receipt", expectedOrderID: "receipt")
        for (received, expected) in [("wrong", "receipt"), ("", ""), ("receipt", "")] {
            do {
                try relaunched.validateReceipt(intent: original, orderID: received, expectedOrderID: expected)
                fatalError("Invalid receipt accepted")
            } catch DirectOrderJournalFailure.conflictingIntent {}
        }
        try disk.save(DirectOrderIntent(owner: original.owner, requestID: original.requestID, payload: Data("changed".utf8)))
        do {
            try relaunched.validateReceipt(intent: original, orderID: "receipt", expectedOrderID: "receipt")
            fatalError("Replaced intent accepted")
        } catch DirectOrderJournalFailure.conflictingIntent {}
        try disk.remove(owner: original.owner)
        do {
            try relaunched.validateReceipt(intent: original, orderID: "receipt", expectedOrderID: "receipt")
            fatalError("Missing intent accepted")
        } catch DirectOrderJournalFailure.conflictingIntent {}
        try disk.save(original)
        let retried = try relaunched.reserve(owner: "A", payload: original.payload)
        precondition(retried == original)
        do { _ = try relaunched.reserve(owner: "A", payload: Data("changed".utf8)); fatalError("Changed unresolved intent accepted") }
        catch DirectOrderJournalFailure.conflictingIntent {}
        let other = try relaunched.reserve(owner: "B", payload: original.payload)
        precondition(other.requestID != original.requestID)
        disk.fails = true
        do { _ = try relaunched.reserve(owner: "C", payload: original.payload); fatalError("Failed save acknowledged") }
        catch DirectOrderJournalFailure.conflictingIntent {}
        precondition(disk.bytes["C"] == nil)
        disk.fails = false
        do {
            try relaunched.release(owner: "A", requestID: original.requestID) { throw DirectOrderJournalFailure.conflictingIntent }
            fatalError("Failed cart completion released journal")
        } catch DirectOrderJournalFailure.conflictingIntent {}
        let retained = try disk.load(owner: "A")
        precondition(retained != nil)
        var completed = false
        do {
            try relaunched.release(owner: "A", requestID: UUID()) { completed = true }
            fatalError("Foreign request released journal")
        } catch DirectOrderJournalFailure.conflictingIntent {}
        precondition(!completed)
        disk.fails = true
        do {
            try relaunched.release(owner: "A", requestID: original.requestID) { completed = true }
            fatalError("Delete failure acknowledged")
        } catch DirectOrderJournalFailure.conflictingIntent {}
        precondition(completed && disk.bytes["A"] != nil)
        disk.fails = false
        try relaunched.release(owner: "A", requestID: original.requestID) {}
        precondition(disk.bytes["A"] == nil && disk.bytes["B"] != nil)
        let fresh = try relaunched.reserve(owner: "A", payload: original.payload)
        precondition(fresh.requestID != original.requestID)
        try disk.remove(owner: "B")
        precondition(disk.bytes["A"] != nil && disk.bytes["B"] == nil)
        print("PASS: actual Swift journal: serialized restart, retry, conflict, owner isolation and failed save. Memory adapter only, not Keychain or app restart.")
    }
}
