@MainActor private final class MemoryArtistCommand {
    struct Failure: Error {}
    var waiter: CheckedContinuation<Void, Error>?
    func send() async throws { try await withCheckedThrowingContinuation { waiter = $0 } }
}

@main struct ArtistPageEditorCommandChecks {
    @MainActor static func main() async {
        var calls = 0, success = 0, failure = 0
        var epoch = 1
        let skipped = await ArtistPageEditorCommand.run(isCurrent: { false },
            operation: { calls += 1 }, onSuccess: { success += 1 }, onFailure: { _ in failure += 1 })
        precondition(!skipped && calls == 0 && success == 0 && failure == 0)

        let source = MemoryArtistCommand()
        let old = Task { await ArtistPageEditorCommand.run(isCurrent: { epoch == 1 },
            operation: { try await source.send() }, onSuccess: { success += 1 }, onFailure: { _ in failure += 1 }) }
        while source.waiter == nil { await Task.yield() }
        epoch = 2; epoch = 3 // Same account name after B must still have a new epoch.
        source.waiter!.resume()
        let stale = await old.value
        precondition(!stale && success == 0 && failure == 0)

        let errorSource = MemoryArtistCommand()
        let staleFailure = Task { await ArtistPageEditorCommand.run(isCurrent: { epoch == 3 },
            operation: { try await errorSource.send() }, onSuccess: { success += 1 }, onFailure: { _ in failure += 1 }) }
        while errorSource.waiter == nil { await Task.yield() }
        epoch = 4
        errorSource.waiter!.resume(throwing: MemoryArtistCommand.Failure())
        let rejectedError = await staleFailure.value
        precondition(!rejectedError && success == 0 && failure == 0)

        let currentFailure = await ArtistPageEditorCommand.run(isCurrent: { epoch == 4 },
            operation: { throw MemoryArtistCommand.Failure() }, onSuccess: { success += 1 }, onFailure: { _ in failure += 1 })
        precondition(!currentFailure && failure == 1 && success == 0)
        let confirmed = await ArtistPageEditorCommand.run(isCurrent: { epoch == 4 },
            operation: { calls += 1 }, onSuccess: { success += 1 }, onFailure: { _ in failure += 1 })
        precondition(confirmed && calls == 1 && success == 1 && failure == 1)

        let cancelled = Task { await ArtistPageEditorCommand.run(isCurrent: { true },
            operation: { calls += 1 }, onSuccess: { success += 1 }, onFailure: { _ in failure += 1 }) }
        cancelled.cancel()
        let cancelledResult = await cancelled.value
        precondition(!cancelledResult && calls == 1 && success == 1)
        print("Artist command: preflight context, late success/error ABA, current failure/success and pre-dispatch cancellation passed. Memory transport only.")
    }
}
