import Foundation
import Combine

/// An awaited, injected title operation. Listener/cache events never establish confirmation.
@MainActor
final class AIConversationTitleStore: ObservableObject {
    @Published private(set) var state: AIConversationTitleState = .idle
    private(set) var target: AIConversationTitleTarget?
    private let writer: any AIConversationTitleWriting
    private var attempt: UUID?
    private var lease: AIConversationTitleLease?
    private var pendingTitle: String?
    private var receipts: [UUID: AIConversationTitleReceipt] = [:]

    init(writer: any AIConversationTitleWriting) { self.writer = writer }

    func activate(_ target: AIConversationTitleTarget?) {
        guard self.target != target else { return }
        if self.target?.epoch != target?.epoch || self.target?.userID != target?.userID || self.target?.source != target?.source {
            receipts.removeAll()
        }
        self.target = target
        lease?.invalidate(); lease = nil
        attempt = nil; pendingTitle = nil; state = .idle
    }

    /// A stale result must not clear a replacement request's busy state or restore private data.
    func rename(target: AIConversationTitleTarget, expectedTitle: String, title: String,
                online: Bool) async -> AIConversationTitleWriteResult? {
        guard self.target == target, !state.isPending else { return nil }
        guard let title = AIConversationTitleInput.normalized(title) else {
            state = .failed("Bitte verwende 1–120 Zeichen für den Chattitel."); return nil
        }
        guard online else {
            state = .failed("Keine Serverbestätigung: Verbinde dich mit dem Internet und speichere bewusst erneut. Dein Entwurf bleibt erhalten.")
            return nil
        }
        let identity = UUID()
        let lease = AIConversationTitleLease()
        self.lease = lease
        attempt = identity; pendingTitle = expectedTitle; state = .pending
        do {
            let result = try await writer.rename(target: target, expectedTitle: expectedTitle, title: title, lease: lease)
            guard self.target == target, attempt == identity else { return nil }
            if Task.isCancelled { throw CancellationError() }
            lease.invalidate(); self.lease = nil
            pendingTitle = nil; attempt = nil
            switch result {
            case .confirmed(let receipt): receipts[target.sessionID] = receipt; state = .confirmed(receipt)
            case .conflict(let current):
                if let current { receipts[target.sessionID] = current }
                state = .conflict(current)
            }
            return result
        } catch {
            guard self.target == target, attempt == identity else { return nil }
            lease.invalidate(); self.lease = nil
            pendingTitle = nil; attempt = nil
            if error is AIConversationTitleWriteError { state = .failed(error.localizedDescription) }
            else { state = .failed("Nicht vollständig bestätigt. Der Server kann die Änderung bereits erhalten haben. Prüfe den Cloudstand, bevor du erneut speicherst. " + error.localizedDescription) }
            return nil
        }
    }

    /// Field-only display overlay. Old/cache echoes cannot undo a transaction receipt.
    /// Only a newer trusted header may advance this overlay; it is never a new write acknowledgement.
    func remoteTitle(sessionID: UUID, source: String, title: String, updatedAt: Date,
                     trusted: Bool) -> AIConversationTitleReceipt? {
        guard target?.source == source else { return nil }
        if target?.sessionID == sessionID, state.isPending, let pendingTitle {
            return .init(title: pendingTitle, updatedAt: updatedAt)
        }
        guard let receipt = receipts[sessionID] else { return nil }
        if trusted, updatedAt > receipt.updatedAt {
            let newer = AIConversationTitleReceipt(title: title, updatedAt: updatedAt)
            receipts[sessionID] = newer
            return newer
        }
        return receipt
    }
}
