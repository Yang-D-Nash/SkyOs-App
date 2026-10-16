import Foundation
import Combine

@MainActor
final class AgentNoteDraftStore: ObservableObject {
    @Published var title: String
    @Published var content: String
    @Published private(set) var isBusy = false
    @Published var errorMessage: String?
    private let originalTitle: String
    private let originalContent: String
    var hasChanges: Bool { title != originalTitle || content != originalContent }

    init(title: String, content: String) {
        self.title = title; self.content = content
        originalTitle = title; originalContent = content
    }

    func save(using operation: (String, String) async throws -> Void) async -> Bool {
        let submittedTitle = title
        let submittedContent = content
        return await perform { try await operation(submittedTitle, submittedContent) }
    }

    func delete(using operation: () async throws -> Void) async -> Bool {
        await perform(operation)
    }

    private func perform(_ operation: () async throws -> Void) async -> Bool {
        guard !isBusy else { return false }
        isBusy = true; errorMessage = nil
        defer { isBusy = false }
        do { try await operation(); return true }
        catch { errorMessage = error.localizedDescription; return false }
    }
}
