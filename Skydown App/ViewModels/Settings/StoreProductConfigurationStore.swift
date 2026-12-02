import Foundation
import Combine

@MainActor final class StoreProductConfigurationStore: ObservableObject {
    @Published private(set) var draft = StoreProductConfiguration()
    @Published private(set) var loaded: StoreProductConfigurationSnapshot?
    @Published private(set) var busy = false
    @Published private(set) var message: String?
    @Published private(set) var invalidated = false
    private let service: any StoreProductConfigurationServing
    private let isCurrent: () -> Bool
    private var generation = 0
    init(service: any StoreProductConfigurationServing, isCurrent: @escaping () -> Bool) { self.service = service; self.isCurrent = isCurrent }
    var dirty: Bool { loaded.map { draft != $0.draft } ?? false }
    var canSave: Bool { !invalidated && !busy && dirty && draft.issue == nil && loaded != nil }
    func edit(_ value: StoreProductConfiguration) { guard current(), !busy else { return }; draft = value; message = nil }
    @discardableResult private func current() -> Bool {
        guard !invalidated, isCurrent() else { invalidate(); return false }; return true
    }
    func invalidate() { generation += 1; invalidated = true; busy = false; loaded = nil; draft = .init(); message = "Owner-Sitzung geändert. Verwaltung neu öffnen." }
    func load(discard: Bool = false) async {
        guard !Task.isCancelled, current(), !busy, (!dirty || discard) else { return }
        generation += 1; let attempt = generation; busy = true; message = nil
        defer { if attempt == generation { busy = false } }
        do {
            let value = try await service.load()
            guard current(), attempt == generation else { return }
            guard !Task.isCancelled else { message = "Laden unterbrochen. Serverstand erneut laden."; return }
            loaded = value; draft = value.draft
        } catch { if current(), attempt == generation { message = error.localizedDescription } }
    }
    func save() async {
        guard !Task.isCancelled, current(), canSave, let snapshot = loaded else { return }
        generation += 1; let attempt = generation; let submitted = draft.normalized; busy = true; message = nil
        defer { if attempt == generation { busy = false } }
        do {
            try await service.save(submitted, expectedToken: snapshot.token)
            guard current(), attempt == generation else { return }
            guard !Task.isCancelled else { message = "Speichern unterbrochen. Serverstand vor Wiederholung prüfen; die Änderung kann bereits gespeichert sein."; return }
            loaded = nil; draft = submitted
            message = "Konfiguration gespeichert. Serverstand neu laden, bevor du weiter bearbeitest. Keine Produkte oder Preise im Store angelegt."
        } catch { if current(), attempt == generation { message = "Speichern nicht bestätigt. Entwurf bleibt erhalten. Serverstand vor Wiederholung prüfen. \(error.localizedDescription)" } }
    }
}
