import SwiftUI

/// KI-Seitenleiste wie bei ChatGPT/Claude/Gemini (Owner 04.12.2026): Neuer Chat, Suche, Co-Writer, Projekte,
/// eigene Assistenten und die Chatliste. Reine Darstellung; Zustand in `AIWorkspaceStore` und `AIChatViewModel`.
struct AIWorkspaceSidebar: View {
    @ObservedObject var store: AIWorkspaceStore
    let sessions: [AIScriptHistorySessionSummary]
    let activeSessionID: UUID?
    let isBusy: Bool
    let colorScheme: ColorScheme
    let onNewChat: (_ projectID: String?, _ assistantID: String?) -> Void
    let onOpenSession: (UUID) -> Void
    let onDeleteSession: (UUID) -> Void
    let onOpenCoWriter: (() -> Void)?
    let onEditProject: (AIWorkspaceProject?) -> Void
    let onEditAssistant: (AIWorkspaceAssistant?) -> Void
    var onOpenKnowledge: (() -> Void)? = nil
    let onClose: () -> Void

    @State private var query = ""
    @State private var pendingProjectDeletion: AIWorkspaceProject?
    @State private var pendingAssistantDeletion: AIWorkspaceAssistant?
    @State private var limitNotice: String?

    private var accent: Color { AppColors.accent(for: colorScheme) }
    private var secondary: Color { AppColors.secondaryText(for: colorScheme) }

    private var visibleSessions: [AIScriptHistorySessionSummary] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return sessions.filter { session in
            // Leere „Neuer Chat“-Einträge nur zeigen, wenn sie offen sind.
            guard session.promptCount > 0 || session.id == activeSessionID else { return false }
            if let projectID = store.selectedProjectID, store.assignment(for: session.id)?.projectID != projectID { return false }
            guard !needle.isEmpty else { return true }
            return session.title.lowercased().contains(needle) || session.preview.lowercased().contains(needle)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    if let onOpenCoWriter {
                        row(title: AppLocalized.text("ai.sidebar.cowriter", fallback: "Co-Writer"), systemImage: "music.mic") {
                            onClose(); onOpenCoWriter()
                        }
                    }
                    if let onOpenKnowledge {
                        row(title: AppLocalized.text("ai.knowledge.title", fallback: "What the AI knows about you"),
                            systemImage: "person.text.rectangle") { onClose(); onOpenKnowledge() }
                    }
                    projectsSection
                    assistantsSection
                    chatsSection
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .refreshable { await store.reload() }
            if let message = store.errorMessage ?? limitNotice {
                Text(message)
                    .font(.inter(.footnote))
                    .foregroundStyle(secondary)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .onTapGesture { store.errorMessage = nil; limitNotice = nil }
            }
        }
        .background(AppColors.secondaryBackground(for: colorScheme).ignoresSafeArea())
        .confirmationDialog(AppLocalized.text("ai.sidebar.delete_project.title", fallback: "Projekt löschen?"),
            isPresented: Binding(get: { pendingProjectDeletion != nil }, set: { if !$0 { pendingProjectDeletion = nil } }),
            titleVisibility: .visible, presenting: pendingProjectDeletion) { project in
            Button(AppLocalized.text("agent.delete_chat.confirm", fallback: "Löschen"), role: .destructive) {
                Task { await store.deleteProject(project) }
            }
        } message: { _ in
            Text(AppLocalized.text("ai.sidebar.delete_project.message", fallback: "Die Chats bleiben erhalten, nur das Projekt und seine Anweisungen werden gelöscht."))
        }
        .confirmationDialog(AppLocalized.text("ai.sidebar.delete_assistant.title", fallback: "Assistenten löschen?"),
            isPresented: Binding(get: { pendingAssistantDeletion != nil }, set: { if !$0 { pendingAssistantDeletion = nil } }),
            titleVisibility: .visible, presenting: pendingAssistantDeletion) { assistant in
            Button(AppLocalized.text("agent.delete_chat.confirm", fallback: "Löschen"), role: .destructive) {
                Task { await store.deleteAssistant(assistant) }
            }
        } message: { _ in
            Text(AppLocalized.text("ai.sidebar.delete_assistant.message", fallback: "Die Chats mit ihm bleiben erhalten."))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Button { onClose(); onNewChat(store.selectedProjectID, nil) } label: {
                    Label(AppLocalized.text("ai.sessions.new", fallback: "Neuer Chat"), systemImage: "square.and.pencil")
                        .font(.inter(.subheadline).weight(.semibold))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .disabled(isBusy)
                .accessibilityIdentifier("ai.sidebar.new_chat")
                Button(action: onClose) {
                    Image(systemName: "sidebar.left").frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(AppLocalized.text("ai.sidebar.close", fallback: "Seitenleiste schließen"))
            }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(secondary)
                TextField(AppLocalized.text("ai.sidebar.search", fallback: "Chats durchsuchen"), text: $query)
                    .font(.inter(.subheadline))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 40)
            .background(AppColors.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var projectsSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            sectionHeader(AppLocalized.text("ai.sidebar.projects", fallback: "Projekte"),
                          addLabel: AppLocalized.text("ai.sidebar.new_project", fallback: "Neues Projekt")) {
                if store.canCreateProject { onEditProject(nil) }
                else { limitNotice = limitText(store.snapshot.limits.projects, single: "ai.sidebar.limit.projects") }
            }
            if store.projects.isEmpty {
                hint(AppLocalized.text("ai.sidebar.projects.empty", fallback: "Ordner für Chats mit gemeinsamen Anweisungen, z. B. „Album 2027“."))
            }
            ForEach(store.projects) { project in
                let selected = store.selectedProjectID == project.id
                row(title: project.name, systemImage: AIWorkspaceLimitsCatalog.systemImage(for: project.icon), selected: selected) {
                    store.selectedProjectID = selected ? nil : project.id
                }
                .contextMenu {
                    Button(AppLocalized.text("ai.sidebar.new_chat_in_project", fallback: "Neuer Chat im Projekt"), systemImage: "square.and.pencil") {
                        onClose(); onNewChat(project.id, nil)
                    }
                    Button(AppLocalized.text("ai.sidebar.edit", fallback: "Bearbeiten"), systemImage: "pencil") { onEditProject(project) }
                    Button(AppLocalized.text("ai.sessions.delete", fallback: "Löschen"), systemImage: "trash", role: .destructive) {
                        pendingProjectDeletion = project
                    }
                }
            }
        }
        .padding(.top, 12)
    }

    private var assistantsSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            sectionHeader(AppLocalized.text("ai.sidebar.assistants", fallback: "Eigene Assistenten"),
                          addLabel: AppLocalized.text("ai.sidebar.new_assistant", fallback: "Neuer Assistent")) {
                if store.canCreateAssistant { onEditAssistant(nil) }
                else { limitNotice = limitText(store.snapshot.limits.assistants, single: "ai.sidebar.limit.assistants") }
            }
            if store.assistants.isEmpty {
                hint(AppLocalized.text("ai.sidebar.assistants.empty", fallback: "Eine KI mit festen Anweisungen, z. B. „Hook-Coach“ oder „Caption-Profi“."))
            }
            ForEach(store.assistants) { assistant in
                row(title: assistant.name, systemImage: AIWorkspaceLimitsCatalog.systemImage(for: assistant.icon)) {
                    onClose(); onNewChat(store.selectedProjectID, assistant.id)
                }
                .contextMenu {
                    Button(AppLocalized.text("ai.sidebar.edit", fallback: "Bearbeiten"), systemImage: "pencil") { onEditAssistant(assistant) }
                    Button(AppLocalized.text("ai.sessions.delete", fallback: "Löschen"), systemImage: "trash", role: .destructive) {
                        pendingAssistantDeletion = assistant
                    }
                }
            }
        }
        .padding(.top, 12)
    }

    private var chatsSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(store.selectedProjectID.flatMap { id in store.projects.first { $0.id == id }?.name }
                     ?? AppLocalized.text("ai.sessions.list_title", fallback: "Chats"))
                    .font(.inter(.footnote).weight(.semibold))
                    .foregroundStyle(secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if store.selectedProjectID != nil {
                    Button { store.selectedProjectID = nil } label: {
                        Image(systemName: "xmark.circle.fill").frame(minWidth: 44, minHeight: 32)
                    }
                    .foregroundStyle(secondary)
                    .accessibilityLabel(AppLocalized.text("ai.sidebar.show_all", fallback: "Alle Chats zeigen"))
                }
            }
            .padding(.horizontal, 8)
            if visibleSessions.isEmpty {
                hint(AppLocalized.text("ai.sidebar.chats.empty", fallback: "Noch keine Chats."))
            }
            ForEach(visibleSessions) { session in
                let assistant = store.assistant(for: session.id)
                row(title: session.title,
                    systemImage: assistant.map { AIWorkspaceLimitsCatalog.systemImage(for: $0.icon) } ?? "bubble.left",
                    selected: session.id == activeSessionID) {
                    onClose(); onOpenSession(session.id)
                }
                .contextMenu {
                    if !store.projects.isEmpty {
                        Menu(AppLocalized.text("ai.sidebar.move_to_project", fallback: "In Projekt verschieben")) {
                            ForEach(store.projects) { project in
                                Button(project.name) { Task { await store.move(sessionID: session.id, toProject: project.id) } }
                            }
                            if store.assignment(for: session.id)?.projectID != nil {
                                Button(AppLocalized.text("ai.sidebar.remove_from_project", fallback: "Aus Projekt nehmen"), role: .destructive) {
                                    Task { await store.move(sessionID: session.id, toProject: nil) }
                                }
                            }
                        }
                    }
                    Button(AppLocalized.text("ai.sessions.delete", fallback: "Löschen"), systemImage: "trash", role: .destructive) {
                        onDeleteSession(session.id)
                    }
                }
            }
        }
        .padding(.top, 12)
    }

    private func sectionHeader(_ title: String, addLabel: String, onAdd: @escaping () -> Void) -> some View {
        HStack {
            Text(title)
                .font(.inter(.footnote).weight(.semibold))
                .foregroundStyle(secondary)
                .lineLimit(1)
            Spacer(minLength: 0)
            Button(action: onAdd) {
                Image(systemName: "plus").font(.footnote.weight(.semibold)).frame(minWidth: 44, minHeight: 32)
            }
            .disabled(store.isSaving)
            .accessibilityLabel(addLabel)
        }
        .padding(.horizontal, 8)
    }

    private func row(title: String, systemImage: String, selected: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.subheadline)
                    .foregroundStyle(selected ? accent : secondary)
                    .frame(width: 22)
                Text(title)
                    .font(.inter(.subheadline).weight(selected ? .semibold : .regular))
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 8)
            .frame(minHeight: 44)
            .background(selected ? accent.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isBusy)
    }

    private func hint(_ text: String) -> some View {
        Text(text)
            .font(.inter(.footnote))
            .foregroundStyle(secondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
    }

    private func limitText(_ limit: Int?, single key: String) -> String {
        let format = AppLocalized.text(key, fallback: "Dein Tarif erlaubt %d. Lösche einen Eintrag oder wechsle den Tarif.")
        return String(format: format, limit ?? 0)
    }
}

/// Zeigt oberhalb eines leeren Chats, mit welchem Assistenten bzw. in welchem Projekt er läuft, und die
/// Startfragen des Assistenten.
struct AIWorkspaceChatBanner: View {
    let project: AIWorkspaceProject?
    let assistant: AIWorkspaceAssistant?
    let colorScheme: ColorScheme
    let onStarter: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let assistant {
                Label(assistant.name, systemImage: AIWorkspaceLimitsCatalog.systemImage(for: assistant.icon))
                    .font(.inter(.headline))
                    .lineLimit(1)
                ForEach(assistant.starters, id: \.self) { starter in
                    Button { onStarter(starter) } label: {
                        Text(starter)
                            .font(.inter(.subheadline))
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(AppColors.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            if let project {
                Label(project.name, systemImage: AIWorkspaceLimitsCatalog.systemImage(for: project.icon))
                    .font(.inter(.footnote).weight(.semibold))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Welcher Editor offen ist (Projekt oder Assistent; ohne Eintrag = neu anlegen).
struct AIWorkspaceEditorItem: Identifiable {
    enum Kind { case project, assistant }
    let id = UUID()
    let kind: Kind
    var project: AIWorkspaceProject? = nil
    var assistant: AIWorkspaceAssistant? = nil
}

/// Schublade von links mit abgedunkeltem Hintergrund; Antippen daneben oder nach links wischen schließt sie.
struct AIWorkspaceDrawer<Content: View>: View {
    @Binding var isPresented: Bool
    @ViewBuilder let content: () -> Content
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        GeometryReader { proxy in
            let width = min(340, proxy.size.width * 0.86)
            ZStack(alignment: .leading) {
                Color.black.opacity(0.32)
                    .ignoresSafeArea()
                    .onTapGesture { close() }
                    .accessibilityHidden(true)
                content()
                    .frame(width: width)
                    .frame(maxHeight: .infinity)
                    .offset(x: min(0, dragOffset))
                    .gesture(DragGesture(minimumDistance: 12)
                        .onChanged { dragOffset = $0.translation.width }
                        .onEnded { value in
                            if value.translation.width < -width * 0.3 { close() }
                            withAnimation(.snappy) { dragOffset = 0 }
                        })
                    .transition(reduceMotion ? .opacity : .move(edge: .leading))
                    .accessibilityAddTraits(.isModal)
            }
        }
        .transition(.opacity)
        .zIndex(10)
    }

    private func close() {
        withAnimation(reduceMotion ? nil : .snappy) { isPresented = false }
    }
}
