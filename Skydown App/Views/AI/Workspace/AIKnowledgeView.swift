import SwiftUI

/// „Das weiß die KI über dich“ (Owner 04.12.2026): alles, was die KI nutzt, an einem Ort – zum Ansehen,
/// Bearbeiten und Löschen. Zeigt nur Vorhandenes; geändert wird über die bestehenden Stores und Editoren.
/// Oben vier Karten für Einsteiger, wie Chat, Projekte, Assistenten und Co-Writer zusammenspielen.
struct AIKnowledgeView: View {
    @ObservedObject var store: AIWorkspaceStore
    let chatCount: Int
    let onDeleteAllChats: () -> Bool
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @StateObject private var memory = SongwritingMemoryViewModel()
    @State private var editor: AIKnowledgeEditor?
    @State private var showingMemory = false
    @State private var showingPrivacy = false
    @State private var confirmDeleteChats = false
    @State private var confirmDisableAI = false
    @State private var isDisablingAI = false
    @State private var notice: String?

    private var user: User? { authManager.userSession }
    private var secondary: Color { AppColors.secondaryText(for: colorScheme) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    AIKnowledgeGuideCards(colorScheme: colorScheme)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                chatSection
                projectsSection
                assistantsSection
                coWriterSection
                accessSection
                if let notice {
                    Section { Label(notice, systemImage: "info.circle").font(.inter(.footnote)).foregroundStyle(secondary) }
                }
            }
            .navigationTitle(AppLocalized.text("ai.knowledge.title", fallback: "What the AI knows about you"))
            .navigationBarTitleDisplayMode(.inline)
            .refreshable { await store.reload(); await memory.reload() }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocalized.text("common.close", fallback: "Close"), systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                }
            }
        }
        .task(id: user?.id) { memory.bind(accountID: user?.id) }
        .sheet(item: $editor) { item in
            Group {
                switch item {
                case .project(let project):
                    AIWorkspaceProjectEditor(store: store, existing: project, colorScheme: colorScheme)
                case .assistant(let assistant):
                    AIWorkspaceAssistantEditor(store: store, existing: assistant, colorScheme: colorScheme)
                }
            }
            .skydownSheet(.form)
        }
        .sheet(isPresented: $showingMemory, onDismiss: { Task { await memory.reload() } }) {
            SongwritingMemoryView(onProfileChange: { _ in }).skydownSheet(.form)
        }
        .sheet(isPresented: $showingPrivacy) {
            AIPrivacyInfoSheet(colorScheme: colorScheme).skydownSheet(.browse)
        }
        .confirmationDialog(AppLocalized.text("ai.knowledge.chats.delete_title", fallback: "Delete all chats?"),
            isPresented: $confirmDeleteChats, titleVisibility: .visible) {
            Button(AppLocalized.text("ai.knowledge.chats.delete_confirm", fallback: "Delete all chats"), role: .destructive) {
                if onDeleteAllChats() {
                    notice = AppLocalized.text("ai.knowledge.chats.deleted", fallback: "All chats were deleted.")
                }
            }
        } message: {
            Text(AppLocalized.text("ai.knowledge.chats.delete_message", fallback: "All chats are deleted on this device and in the cloud. Projects, assistants and your memory stay."))
        }
        .confirmationDialog(AppLocalized.text("ai.knowledge.access.disable_title", fallback: "Turn off AI?"),
            isPresented: $confirmDisableAI, titleVisibility: .visible) {
            Button(AppLocalized.text("ai.knowledge.access.disable_confirm", fallback: "Turn off AI"), role: .destructive) {
                Task { await disableAI() }
            }
        } message: {
            Text(AppLocalized.text("ai.knowledge.access.disable_message", fallback: "Nothing is sent to AI providers anymore. Your saved chats, projects and memory stay until you delete them. You can turn AI on again at any time."))
        }
    }

    // MARK: Abschnitte

    private var chatSection: some View {
        Section {
            AIKnowledgeRow(systemImage: "bubble.left.and.bubble.right",
                title: AppLocalized.text("ai.knowledge.chats.title", fallback: "Chat history"),
                detail: String(format: AppLocalized.text("ai.knowledge.chats.detail", fallback: "%d chats · kept for %d days on your plan, then deleted automatically"),
                               chatCount, user?.resolvedAIHistoryRetentionDays ?? 30),
                colorScheme: colorScheme)
            if chatCount > 0 {
                Button(AppLocalized.text("ai.knowledge.chats.delete_confirm", fallback: "Delete all chats"), systemImage: "trash", role: .destructive) {
                    confirmDeleteChats = true
                }
            }
        } footer: {
            Text(AppLocalized.text("ai.knowledge.chats.footer", fallback: "The AI only sees the recent part of the chat you are in, never your other chats."))
        }
    }

    private var projectsSection: some View {
        Section {
            if store.snapshot.projects.isEmpty {
                emptyLine(AppLocalized.text("ai.knowledge.projects.empty", fallback: "No projects yet. Create one in the sidebar."))
            }
            ForEach(store.snapshot.projects) { project in
                Button { editor = .project(project) } label: {
                    AIKnowledgeRow(systemImage: AIWorkspaceLimitsCatalog.systemImage(for: project.icon), title: project.name,
                        detail: project.instructions, colorScheme: colorScheme)
                }
            }
        } header: {
            sectionHeader(AppLocalized.text("ai.knowledge.projects.title", fallback: "Projects"), count: store.snapshot.projects.count)
        } footer: {
            Text(AppLocalized.text("ai.knowledge.projects.footer", fallback: "Instructions of a project are added to every chat in that project."))
        }
    }

    private var assistantsSection: some View {
        Section {
            if store.snapshot.assistants.isEmpty {
                emptyLine(AppLocalized.text("ai.knowledge.assistants.empty", fallback: "No assistants yet. Create one in the sidebar."))
            }
            ForEach(store.snapshot.assistants) { assistant in
                Button { editor = .assistant(assistant) } label: {
                    AIKnowledgeRow(systemImage: AIWorkspaceLimitsCatalog.systemImage(for: assistant.icon), title: assistant.name,
                        detail: assistant.instructions, colorScheme: colorScheme)
                }
            }
        } header: {
            sectionHeader(AppLocalized.text("ai.knowledge.assistants.title", fallback: "Your assistants"), count: store.snapshot.assistants.count)
        } footer: {
            Text(AppLocalized.text("ai.knowledge.assistants.footer", fallback: "An assistant's instructions are only used in chats with that assistant."))
        }
    }

    private var coWriterSection: some View {
        Section {
            Button { showingMemory = true } label: {
                AIKnowledgeRow(systemImage: "brain.head.profile",
                    title: AppLocalized.text("ai.knowledge.cowriter.title", fallback: "Co-Writer memory"),
                    detail: coWriterDetail, colorScheme: colorScheme, showsChevron: true)
            }
        } footer: {
            Text(AppLocalized.text("ai.knowledge.cowriter.footer", fallback: "Only used in the Co-Writer. Text only, never photos or voice memos."))
        }
    }

    private var coWriterDetail: String {
        let profile = memory.profile == nil
            ? AppLocalized.text("ai.knowledge.cowriter.no_profile", fallback: "No style learned yet")
            : AppLocalized.text("ai.knowledge.cowriter.profile", fallback: "Style profile learned")
        let library = String(format: AppLocalized.text("ai.knowledge.cowriter.library", fallback: "%d library entries"), memory.entries.count)
        return "\(profile) · \(library)"
    }

    private var accessSection: some View {
        Section {
            AIKnowledgeRow(systemImage: "checkmark.shield",
                title: AppLocalized.text("ai.knowledge.access.title", fallback: "AI data sharing is on"),
                detail: AppLocalized.text("ai.knowledge.access.detail", fallback: "Your requests go through the Skydown AI gateway to changing AI providers."),
                colorScheme: colorScheme)
            Button(AppLocalized.text("ai.knowledge.privacy", fallback: "What happens to my data?"), systemImage: "lock") {
                showingPrivacy = true
            }
            if user?.isPlatformOwner != true {
                Button(AppLocalized.text("ai.knowledge.access.disable_confirm", fallback: "Turn off AI"), systemImage: "power", role: .destructive) {
                    confirmDisableAI = true
                }
                .disabled(isDisablingAI)
            }
        }
    }

    // MARK: Hilfen

    private func sectionHeader(_ title: String, count: Int) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text("\(count)").monospacedDigit().lineLimit(1)
        }
    }

    private func emptyLine(_ text: String) -> some View {
        Text(text).font(.inter(.footnote)).foregroundStyle(secondary)
    }

    private func disableAI() async {
        isDisablingAI = true
        defer { isDisablingAI = false }
        do {
            try await authManager.updateCurrentAIAccessEnabled(false)
            dismiss()
        } catch {
            notice = AppLocalized.text("ai.knowledge.access.disable_error", fallback: "AI could not be turned off. Please try again.")
        }
    }
}

private enum AIKnowledgeEditor: Identifiable {
    case project(AIWorkspaceProject)
    case assistant(AIWorkspaceAssistant)

    var id: String {
        switch self {
        case .project(let project): "p-\(project.id)"
        case .assistant(let assistant): "a-\(assistant.id)"
        }
    }
}

private struct AIKnowledgeRow: View {
    let systemImage: String
    let title: String
    let detail: String
    let colorScheme: ColorScheme
    var showsChevron = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .font(.inter(.body))
                .foregroundStyle(AppColors.accent(for: colorScheme))
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .lineLimit(1)
                if !detail.isEmpty {
                    Text(detail)
                        .font(.inter(.footnote))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .lineLimit(3)
                }
            }
            if showsChevron {
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.inter(.footnote).weight(.semibold))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Vier Karten für Einsteiger: was wofür da ist, in einem Satz.
struct AIKnowledgeGuideCards: View {
    let colorScheme: ColorScheme

    private var cards: [(icon: String, title: String, body: String)] {
        [
            ("bubble.left", AppLocalized.text("ai.guide.chat.title", fallback: "Just ask"),
             AppLocalized.text("ai.guide.chat.body", fallback: "Write like you would to a person. The AI remembers the chat you are in.")),
            ("folder", AppLocalized.text("ai.guide.projects.title", fallback: "Projects"),
             AppLocalized.text("ai.guide.projects.body", fallback: "Shared instructions for several chats, for example for an album.")),
            ("sparkles", AppLocalized.text("ai.guide.assistants.title", fallback: "Your assistants"),
             AppLocalized.text("ai.guide.assistants.body", fallback: "An AI with a fixed role, like your social media writer.")),
            ("music.mic", AppLocalized.text("ai.guide.cowriter.title", fallback: "Co-Writer"),
             AppLocalized.text("ai.guide.cowriter.body", fallback: "Learns your style and uses your own lyrics and ideas.")),
        ]
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(cards, id: \.icon) { card in
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: card.icon)
                            .font(.inter(.title3))
                            .foregroundStyle(AppColors.accent(for: colorScheme))
                        Text(card.title)
                            .font(.inter(.subheadline).weight(.semibold))
                            .foregroundStyle(AppColors.text(for: colorScheme))
                        Text(card.body)
                            .font(.inter(.footnote))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .frame(width: 190, height: 150, alignment: .topLeading)
                    .background(AppColors.cardBackground(for: colorScheme),
                                in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1))
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
        }
    }
}
