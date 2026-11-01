import Foundation
import Combine

/// Sheet-local mutation state; persistence and account validation stay with the caller.
@MainActor
final class HomeProductivityMutationStore: ObservableObject {
    @Published private(set) var isSaving = false
    @Published var errorMessage: String?

    func perform(_ operation: () async throws -> Void) async -> Bool {
        guard !isSaving else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            try await operation()
            return true
        } catch is CancellationError {
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
