import Foundation
import Combine

@MainActor
final class ChatModerationStore: ObservableObject {
    @Published private(set) var reports: [ChatReport] = []
    @Published private(set) var detail: ChatReport?
    @Published private(set) var cursor: String?
    @Published private(set) var busy = false
    @Published private(set) var loaded = false
    @Published private(set) var error: String?
    private let service: any ChatModerationServing

    init(service: any ChatModerationServing) { self.service = service }

    private func perform(_ operation: () async throws -> Void) async -> Bool {
        guard !busy else { return false }
        busy = true
        error = nil
        defer { busy = false }
        do { try await operation(); return true }
        catch is CancellationError { return false }
        catch { self.error = error.localizedDescription; return false }
    }

    func load(more: Bool = false) async {
        _ = await perform {
            let page = try await service.reports(cursor: more ? cursor : nil)
            if more {
                let existing = Set(reports.map(\.id))
                reports += page.items.filter { !existing.contains($0.id) }
            } else { reports = page.items }
            cursor = page.cursor
            loaded = true
        }
    }

    func open(id: String) async {
        _ = await perform {
            detail = nil
            detail = try await service.detail(id: id)
        }
    }

    func resolve(report: ChatReport, decision: String, note: String) async -> Bool {
        let committed = await perform {
            try await service.resolve(id: report.id, revision: report.revision, decision: decision, note: note)
            detail = nil
        }
        if committed { await load() }
        return committed
    }
}
