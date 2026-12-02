import Foundation

/// Coalesces only the same receipt in the same account/config lifetime. No SDK initialization.
@MainActor final class MembershipSyncWindow<Response> {
    private struct Pending { let id: UUID; let context: String; let signature: String; let task: Task<Response, Error> }
    private var pending: Pending?
    var isRunning: Bool { pending != nil }
    func invalidate() { pending?.task.cancel(); pending = nil }
    func run(context: String, signature: String, current: @escaping () -> String,
             send: @escaping () async throws -> Response) async throws -> Response {
        guard !Task.isCancelled, !context.isEmpty, MembershipFlowPolicy.sameContext(context, current()) else { throw CancellationError() }
        if let pending {
            guard MembershipFlowPolicy.sameContext(pending.context, context), MembershipFlowPolicy.sameContext(pending.signature, signature) else {
                throw NSError(domain: "MembershipSync", code: 409, userInfo: [NSLocalizedDescriptionKey: "Ein anderer Storeabgleich läuft bereits. Bitte danach erneut prüfen."])
            }
            let response = try await pending.task.value
            guard !Task.isCancelled, MembershipFlowPolicy.sameContext(context, current()) else { throw CancellationError() }
            return response
        }
        let id = UUID(); let task = Task { try await send() }
        pending = Pending(id: id, context: context, signature: signature, task: task)
        defer { if pending?.id == id { pending = nil } }
        let response = try await task.value
        guard !Task.isCancelled, MembershipFlowPolicy.sameContext(context, current()) else { throw CancellationError() }
        return response
    }
}
