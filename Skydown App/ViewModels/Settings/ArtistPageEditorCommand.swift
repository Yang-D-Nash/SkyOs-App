/// Context-fenced artist command orchestration. Transport and authorization remain injected.
@MainActor enum ArtistPageEditorCommand {
    static func run(isCurrent: () -> Bool, operation: () async throws -> Void,
                    onSuccess: () -> Void, onFailure: (Error) -> Void) async -> Bool {
        guard !Task.isCancelled, isCurrent() else { return false }
        do {
            try await operation()
            guard !Task.isCancelled, isCurrent() else { return false }
            onSuccess()
            return true
        } catch {
            guard !Task.isCancelled, isCurrent() else { return false }
            onFailure(error)
            return false
        }
    }
}
