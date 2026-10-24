import Foundation
import Combine

@MainActor
final class ChatOperationsStore: ObservableObject {
    @Published private(set) var snapshot: ChatOperationsSnapshot?
    @Published private(set) var busy = false
    @Published private(set) var error: String?
    private let service: any ChatOperationsServing
    init(service: any ChatOperationsServing) { self.service = service }

    @discardableResult
    func perform(_ action: String, policy: [String: Int]? = nil, note: String? = nil) async -> Bool {
        guard !busy, action == "status" || snapshot != nil else { return false }
        busy = true
        error = nil
        defer { busy = false }
        do {
            snapshot = try await service.perform(action: action, revision: snapshot?.revision, policy: policy, note: note)
            return true
        } catch is CancellationError { return false }
        catch { self.error = error.localizedDescription; return false }
    }
}
