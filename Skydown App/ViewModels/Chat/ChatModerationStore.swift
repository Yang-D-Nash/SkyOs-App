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
    @Published private(set) var resolutionConfirmed = false
    private let service: any ChatModerationServing
    @Published private(set) var accessRevision = 0
    private var generation = UUID()

    init(service: any ChatModerationServing) {
        self.service = service
        service.setAccessChangeHandler { [weak self] in self?.clearPrivateState() }
    }
    func clearPrivateState() {
        generation = UUID(); reports = []; detail = nil; cursor = nil; busy = false; loaded = false
        resolutionConfirmed = false
        error = "Sitzung oder Berechtigung geändert. Serverstand neu laden."; accessRevision += 1
    }

    private func perform(_ operation: () async throws -> Void) async -> Bool {
        guard !busy else { return false }
        busy = true
        error = nil
        let identity = generation
        defer { if identity == generation { busy = false } }
        do { try await operation(); return identity == generation }
        catch is CancellationError { return false }
        catch { if identity == generation { self.error = ChatFailurePresentation.message(for: error) }; return false }
    }

    func load(more: Bool = false, preservingResolutionReceipt: Bool = false) async {
        guard !busy else { return }
        if !preservingResolutionReceipt { resolutionConfirmed = false }
        let identity = generation
        _ = await perform {
            let page = try await service.reports(cursor: more ? cursor : nil)
            guard identity == generation else { return }
            if more {
                let existing = Set(reports.map(\.id))
                reports += page.items.filter { !existing.contains($0.id) }
            } else { reports = page.items }
            cursor = page.cursor
            loaded = true
        }
    }

    func open(id: String) async {
        guard !busy else { return }
        resolutionConfirmed = false
        let identity = generation
        _ = await perform {
            detail = nil
            let result = try await service.detail(id: id)
            guard identity == generation else { return }
            detail = result
        }
    }

    func resolve(report: ChatReport, decision: String, note: String) async -> Bool {
        guard !busy, detail?.id == report.id, detail?.revision == report.revision,
              detail?.status == "open", ["dismiss", "suspend"].contains(decision),
              !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, note.utf16.count <= 500 else { return false }
        resolutionConfirmed = false
        let identity = generation
        let committed = await perform {
            try await service.resolve(id: report.id, revision: report.revision, decision: decision, note: note)
            guard identity == generation else { return }
            detail = nil
            resolutionConfirmed = true
        }
        if committed { await load(preservingResolutionReceipt: true) }
        return committed
    }
}
