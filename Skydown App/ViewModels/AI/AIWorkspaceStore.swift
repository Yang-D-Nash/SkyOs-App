import Foundation

/// Zustand der KI-Seitenleiste (Projekte, eigene Assistenten, Zuordnung der Chats) – an das Konto gebunden;
/// Antworten eines vorherigen Kontos werden verworfen.
@MainActor
final class AIWorkspaceStore: ObservableObject {
    @Published private(set) var snapshot = AIWorkspaceSnapshot()
    @Published private(set) var isLoading = false
    @Published private(set) var isSaving = false
    @Published var errorMessage: String?
    /// Filter der Chatliste in der Seitenleiste (nil = alle Chats).
    @Published var selectedProjectID: String?

    private let service: AIWorkspaceServicing
    private var accountID: String?
    private var accountToken = UUID()

    init(service: AIWorkspaceServicing = FirebaseAIWorkspaceService()) {
        self.service = service
    }

    var projects: [AIWorkspaceProject] { snapshot.projects }
    var assistants: [AIWorkspaceAssistant] { snapshot.assistants }
    var canCreateProject: Bool { snapshot.limits.projects.map { snapshot.projects.count < $0 } ?? true }
    var canCreateAssistant: Bool { snapshot.limits.assistants.map { snapshot.assistants.count < $0 } ?? true }

    func configure(userID: String?) {
        guard userID != accountID else { return }
        accountID = userID
        accountToken = UUID()
        snapshot = AIWorkspaceSnapshot()
        selectedProjectID = nil
        errorMessage = nil
        guard userID != nil else { return }
        Task { await reload() }
    }

    func reload() async {
        guard accountID != nil else { return }
        let token = accountToken
        isLoading = true
        defer { if token == accountToken { isLoading = false } }
        do {
            let loaded = try await service.load()
            guard token == accountToken else { return }
            // Lokal frisch angelegte Zuordnungen (noch ohne Nachricht) bleiben erhalten.
            var merged = loaded
            for (key, value) in snapshot.assignments where merged.assignments[key] == nil { merged.assignments[key] = value }
            snapshot = merged
            if let selectedProjectID, !merged.projects.contains(where: { $0.id == selectedProjectID }) { self.selectedProjectID = nil }
        } catch {
            guard token == accountToken else { return }
            errorMessage = error.localizedDescription
        }
    }

    func assignment(for sessionID: UUID?) -> AIWorkspaceAssignment? {
        guard let sessionID else { return nil }
        return snapshot.assignments[sessionID.uuidString.uppercased()]
    }

    func project(for sessionID: UUID?) -> AIWorkspaceProject? {
        guard let id = assignment(for: sessionID)?.projectID else { return nil }
        return snapshot.projects.first { $0.id == id }
    }

    func assistant(for sessionID: UUID?) -> AIWorkspaceAssistant? {
        guard let id = assignment(for: sessionID)?.assistantID else { return nil }
        return snapshot.assistants.first { $0.id == id }
    }

    /// Für die Chatfrage: nur Einträge, die es noch gibt.
    func selection(for sessionID: UUID) -> AIWorkspaceSelection? {
        let project = project(for: sessionID), assistant = assistant(for: sessionID)
        guard project != nil || assistant != nil else { return nil }
        return AIWorkspaceSelection(sessionID: sessionID, projectID: project?.id, assistantID: assistant?.id)
    }

    /// Neuer Chat in einem Projekt oder mit einem Assistenten: lokal sofort; der Server merkt es sich mit der
    /// ersten Nachricht (generateAiText).
    func attachNewSession(_ sessionID: UUID, projectID: String?, assistantID: String?) {
        let key = sessionID.uuidString.uppercased()
        let assignment = AIWorkspaceAssignment(projectID: projectID, assistantID: assistantID)
        if assignment.isEmpty { snapshot.assignments.removeValue(forKey: key) } else { snapshot.assignments[key] = assignment }
    }

    /// Chat in ein Projekt verschieben (nil = aus dem Projekt nehmen).
    func move(sessionID: UUID, toProject projectID: String?) async {
        let key = sessionID.uuidString.uppercased()
        let previous = snapshot.assignments[key]
        var next = previous ?? AIWorkspaceAssignment()
        next.projectID = projectID
        snapshot.assignments[key] = next.isEmpty ? nil : next
        let token = accountToken
        do {
            try await service.assign(sessionID: sessionID, projectID: .some(projectID), assistantID: nil)
        } catch {
            guard token == accountToken else { return }
            snapshot.assignments[key] = previous
            errorMessage = error.localizedDescription
        }
    }

    @discardableResult
    func saveProject(_ existing: AIWorkspaceProject?, name: String, instructions: String, icon: String) async -> AIWorkspaceProject? {
        await perform { [service] in
            try await service.saveProject(existing, name: name, instructions: instructions, icon: icon)
        } apply: { saved in
            if let index = self.snapshot.projects.firstIndex(where: { $0.id == saved.id }) { self.snapshot.projects[index] = saved }
            else { self.snapshot.projects.insert(saved, at: 0) }
        }
    }

    @discardableResult
    func saveAssistant(_ existing: AIWorkspaceAssistant?, name: String, instructions: String, icon: String,
                       starters: [String]) async -> AIWorkspaceAssistant? {
        await perform { [service] in
            try await service.saveAssistant(existing, name: name, instructions: instructions, icon: icon, starters: starters)
        } apply: { saved in
            if let index = self.snapshot.assistants.firstIndex(where: { $0.id == saved.id }) { self.snapshot.assistants[index] = saved }
            else { self.snapshot.assistants.insert(saved, at: 0) }
        }
    }

    func deleteProject(_ project: AIWorkspaceProject) async {
        _ = await perform { [service] in try await service.deleteProject(id: project.id) } apply: { _ in
            self.snapshot.projects.removeAll { $0.id == project.id }
            for (key, value) in self.snapshot.assignments where value.projectID == project.id {
                var next = value
                next.projectID = nil
                self.snapshot.assignments[key] = next.isEmpty ? nil : next
            }
            if self.selectedProjectID == project.id { self.selectedProjectID = nil }
        }
    }

    func deleteAssistant(_ assistant: AIWorkspaceAssistant) async {
        _ = await perform { [service] in try await service.deleteAssistant(id: assistant.id) } apply: { _ in
            self.snapshot.assistants.removeAll { $0.id == assistant.id }
            for (key, value) in self.snapshot.assignments where value.assistantID == assistant.id {
                var next = value
                next.assistantID = nil
                self.snapshot.assignments[key] = next.isEmpty ? nil : next
            }
        }
    }

    private func perform<T>(_ work: @escaping () async throws -> T, apply: @escaping (T) -> Void) async -> T? {
        guard !isSaving else { return nil }
        let token = accountToken
        isSaving = true
        errorMessage = nil
        defer { if token == accountToken { isSaving = false } }
        do {
            let value = try await work()
            guard token == accountToken else { return nil }
            apply(value)
            return value
        } catch {
            guard token == accountToken else { return nil }
            errorMessage = error.localizedDescription
            return nil
        }
    }
}
