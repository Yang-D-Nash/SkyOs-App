import Foundation

/// Memory-only transport: never initializes Firebase, sends messages or opens a network connection.
@MainActor
private final class MemorySupportWrite: SupportRequestServing, SupportConversationServing {
    struct SimulatedFailure: Error {}
    var changed: (() -> Void)?
    var listFailure = false
    var messageFailure = false
    var writeFailure = false
    var delayCreate = false
    var createWaiter: CheckedContinuation<Void, Error>?
    var createdIDs: [String] = []
    var sentIDs: [String] = []
    var page = SupportConversationPage(messages: [], cursor: nil, status: "in_progress", canSend: true)
    func setAccountChangeHandler(_ handler: (() -> Void)?) { changed = handler }
    func list(queue: Bool, assigned: Bool) async throws -> [SupportRequestItem] {
        if listFailure { throw SimulatedFailure() }
        return []
    }
    func create(id: String, title: String, body: String, live: Bool) async throws {
        createdIDs.append(id)
        if delayCreate { try await withCheckedThrowingContinuation { createWaiter = $0 } }
        if writeFailure { throw SimulatedFailure() }
    }
    func change(action: String, item: SupportRequestItem, targetUid: String?) async throws {}
    func messages(id: String, cursor: Int?) async throws -> SupportConversationPage {
        if messageFailure { throw SimulatedFailure() }
        return page
    }
    func send(id: String, messageID: String, text: String) async throws {
        sentIDs.append(messageID)
        if writeFailure { throw SimulatedFailure() }
    }
}

@main
struct SupportWriteRecoveryChecks {
    @MainActor static func main() async {
        let acknowledged = MemorySupportWrite()
        acknowledged.listFailure = true
        let requests = SupportRequestStore(service: acknowledged, queue: false)
        let created = await requests.create(title: "Help", body: "Question", live: false)
        precondition(created && !requests.busy && requests.error?.contains("Anfrage gesendet") == true)
        acknowledged.listFailure = false
        await requests.load()
        precondition(requests.loaded && acknowledged.createdIDs.count == 1)

        let ambiguous = MemorySupportWrite()
        ambiguous.writeFailure = true
        let retries = SupportRequestStore(service: ambiguous, queue: false)
        let failed = await retries.create(title: "Help", body: "Question", live: false)
        precondition(!failed && retries.error != nil)
        ambiguous.writeFailure = false
        let retried = await retries.create(title: "Help", body: "Question", live: false)
        precondition(retried && ambiguous.createdIDs.count == 2 && ambiguous.createdIDs[0] == ambiguous.createdIDs[1])

        let delayed = MemorySupportWrite()
        delayed.delayCreate = true
        let doubleTap = SupportRequestStore(service: delayed, queue: false)
        let old = Task { await doubleTap.create(title: "Help", body: "Question", live: false) }
        while delayed.createWaiter == nil { await Task.yield() }
        let duplicate = await doubleTap.create(title: "Help", body: "Question", live: false)
        precondition(!duplicate && delayed.createdIDs.count == 1)
        delayed.changed?()
        delayed.createWaiter?.resume()
        let stale = await old.value
        precondition(!stale && !doubleTap.loaded && doubleTap.items.isEmpty && !doubleTap.busy)

        let sendReadFailure = MemorySupportWrite()
        let conversation = SupportConversationStore(id: "ticket", service: sendReadFailure)
        await conversation.load()
        sendReadFailure.messageFailure = true
        let sent = await conversation.send(text: "Hello")
        precondition(sent && !conversation.busy && !conversation.canSend && conversation.messages.isEmpty)
        precondition(conversation.error?.contains("Nachricht gesendet") == true && sendReadFailure.sentIDs.count == 1)
        sendReadFailure.messageFailure = false
        await conversation.load()
        precondition(conversation.canSend && sendReadFailure.sentIDs.count == 1)

        let sendWriteFailure = MemorySupportWrite()
        let sendRetries = SupportConversationStore(id: "ticket", service: sendWriteFailure)
        await sendRetries.load()
        sendWriteFailure.writeFailure = true
        let failedSend = await sendRetries.send(text: "Hello")
        precondition(!failedSend && !sendRetries.canSend)
        sendWriteFailure.writeFailure = false
        await sendRetries.load()
        let retrySent = await sendRetries.send(text: "Hello")
        precondition(retrySent && sendWriteFailure.sentIDs.count == 2 && sendWriteFailure.sentIDs[0] == sendWriteFailure.sentIDs[1])
        let deniedRead = MemorySupportWrite()
        deniedRead.page = .init(messages: [.init(id: "old", text: "Private", own: false, sentAt: Date(timeIntervalSince1970: 1))],
            cursor: 42, status: "in_progress", canSend: true)
        let readAccess = SupportConversationStore(id: "ticket", service: deniedRead)
        await readAccess.load()
        precondition(readAccess.canSend && !readAccess.messages.isEmpty && readAccess.cursor == 42)
        deniedRead.messageFailure = true
        await readAccess.load()
        precondition(!readAccess.canSend && readAccess.messages.isEmpty && readAccess.cursor == nil)
        let blockedSend = await readAccess.send(text: "Do not send")
        precondition(!blockedSend && deniedRead.sentIDs.isEmpty)
        deniedRead.messageFailure = false
        await readAccess.load()
        precondition(readAccess.canSend)
        print("Support write recovery: 6 memory-only scenarios passed — acknowledgement/read separation, idempotent retries, duplicate gate, account switch, transcript/cursor revocation and explicit recovery.")
    }
}
