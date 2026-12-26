import Foundation
import Combine

@MainActor
final class ChatOperationsStore: ObservableObject {
    @Published private(set) var snapshot: ChatOperationsSnapshot?
    @Published private(set) var busy = false
    @Published private(set) var error: String?
    private let service: any ChatOperationsServing
    @Published private(set) var accessRevision = 0
    private var generation = UUID()
    init(service: any ChatOperationsServing) {
        self.service = service
        service.setAccessChangeHandler { [weak self] in self?.clearPrivateState() }
    }
    func clearPrivateState() {
        generation = UUID(); snapshot = nil; busy = false
        error = "Sitzung oder Berechtigung geändert. Serverstand neu laden."; accessRevision += 1
    }

    @discardableResult
    func perform(_ action: String, policy: [String: Int]? = nil, note: String? = nil) async -> Bool {
        guard !busy, action == "status" || snapshot != nil else { return false }
        busy = true
        error = nil
        let identity = generation
        defer { if identity == generation { busy = false } }
        do {
            let result = try await service.perform(action: action, revision: snapshot?.revision, policy: policy, note: note)
            guard identity == generation else { return false }
            snapshot = result
            return true
        } catch is CancellationError { return false }
        catch { if identity == generation { self.error = ChatFailurePresentation.message(for: error) }; return false }
    }
}
