import SwiftUI

struct AIConversationSessionsSheet: View {
    @ObservedObject var history: AIConversationHistoryWindow
    let contextKey: String
    let title: String
    let accent: Color
    let colorScheme: ColorScheme
    let sessions: [AIScriptHistorySessionSummary]
    let activeSessionID: UUID?
    let isBusy: Bool
    let renameState: AIConversationTitleState
    let renameEditorSnapshot: AIConversationRenameDraft
    @Binding var renameDraft: String
    let onSelectSession: (UUID) -> Void
    let onRenameActiveSession: (AIConversationRenameDraft) async -> Bool
    let onDeleteActiveSession: () -> Void
    /// Wenn gesetzt, löscht das Blatt Chats selbst (mit Rückfrage): einzeln per Gedrückthalten, alle unten.
    var onDeleteSession: ((UUID) -> Bool)? = nil
    var onDeleteAllSessions: (() -> Bool)? = nil
    @State private var pendingDeletion: AIConversationSheetDeletion?
    @State private var renameResult: Bool?
    @State private var reportedDraft = ""
    @State private var reportedContext = ""
    @State private var renameAttempt: UUID?
    @State private var renameTask: Task<Void, Never>?

    @Environment(\.dismiss) private var dismiss

    private var activeSession: AIScriptHistorySessionSummary? {
        sessions.first { $0.id == activeSessionID }
    }
    private var editContext: String { contextKey + "|" + (activeSessionID?.uuidString ?? "none") }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
                    if let activeSession {
                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                            SkydownTextInput(
                                title: AppLocalized.text("ai.sessions.active_chat", fallback: "Active chat"),
                                text: $renameDraft,
                                colorScheme: colorScheme,
                                placeholder: activeSession.title
                            )
                            .disabled(isBusy && !renameState.isPending)

                            HStack(spacing: SkydownLayout.stackSpacingPill) {
                                SkydownPremiumIconAction(
                                    systemImage: "trash",
                                    tint: AppColors.error(for: colorScheme).opacity(0.82),
                                    colorScheme: colorScheme,
                                    isEnabled: !isBusy && renameAttempt == nil,
                                    size: SkydownLayout.iconActionCompactSurfaceSize,
                                    iconSize: 14,
                                    accessibilityLabel: AppLocalized.text("ai.sessions.delete", fallback: "Delete"),
                                    action: {
                                        if onDeleteSession != nil { pendingDeletion = .session(activeSession.id, activeSession.title) }
                                        else { onDeleteActiveSession() }
                                    }
                                )

                                Spacer(minLength: 0)

                                SkydownBrandActionButton(
                                    title: AppLocalized.text("ai.sessions.rename", fallback: "Rename"),
                                    accent: accent,
                                    colorScheme: colorScheme,
                                    role: .muted,
                                    isEnabled: !isBusy && renameAttempt == nil && !renameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                                    font: .inter(.caption).weight(.semibold),
                                    cornerRadius: SkydownLayout.denseRadius,
                                    verticalPadding: 8,
                                    expandToFullWidth: false,
                                    action: {
                                        guard renameAttempt == nil, !isBusy else { return }
                                        let attempt = UUID(), context = editContext, submitted = renameDraft
                                        let snapshot = renameEditorSnapshot
                                        renameAttempt = attempt; renameResult = nil
                                        renameTask = Task { @MainActor in
                                            let applied = await onRenameActiveSession(snapshot)
                                            guard !Task.isCancelled, renameAttempt == attempt, editContext == context else { return }
                                            renameAttempt = nil; renameTask = nil
                                            reportedDraft = applied ? renameDraft : submitted; reportedContext = context
                                            renameResult = applied ? true : (renameDraft == submitted ? false : nil)
                                        }
                                    }
                                )
                            }
                            if renameState.isPending || (renameResult != nil && reportedContext == editContext) {
                                AIConversationRenameFeedback(applied: renameResult == true,
                                    state: renameState, colorScheme: colorScheme)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                        AIConversationSessionBrowser(contextKey: contextKey, sessions: sessions,
                            activeSessionID: activeSessionID, isBusy: isBusy || renameAttempt != nil, accent: accent,
                            colorScheme: colorScheme, onSelectSession: onSelectSession,
                            onDeleteSession: onDeleteSession == nil ? nil : { pendingDeletion = .session($0.id, $0.title) })
                        AIHistoryLoadingControls(history: history, colorScheme: colorScheme, isBusy: isBusy || renameAttempt != nil)
                        if onDeleteAllSessions != nil, !sessions.isEmpty {
                            Button(role: .destructive) { pendingDeletion = .all } label: {
                                Label(AppLocalized.text("ai.sessions.delete_all", fallback: "Delete all chats"), systemImage: "trash")
                                    .font(.inter(.subheadline).weight(.semibold))
                                    .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget)
                            }
                            .foregroundStyle(AppColors.error(for: colorScheme))
                            .disabled(isBusy || renameAttempt != nil)
                            .padding(.top, SkydownLayout.stackSpacingPill)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            // Neu laden per Herunterziehen statt eigener Zeile (Owner 04.12.).
            .refreshable { if !isBusy { history.reload() } }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence))
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownToolbarActionButton(
                        title: AppLocalized.text("common.done", fallback: "Done"),
                        accent: accent,
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.subheadline).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: { dismiss() }
                    )
                }
            }
        }
        .id(contextKey)
        .confirmationDialog(pendingDeletion?.title ?? "", isPresented: Binding(
            get: { pendingDeletion != nil }, set: { if !$0 { pendingDeletion = nil } }),
            titleVisibility: .visible, presenting: pendingDeletion
        ) { target in
            Button(AppLocalized.text("agent.delete_chat.confirm", fallback: "Delete"), role: .destructive) {
                switch target {
                case .session(let id, _): _ = onDeleteSession?(id)
                case .all: if onDeleteAllSessions?() == true { dismiss() }
                }
                pendingDeletion = nil
            }
            .disabled(isBusy)
            Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) { }
        } message: { target in
            if case .all = target {
                Text(AppLocalized.text("ai.sessions.delete_all.message",
                    fallback: "All chats will be deleted on all your devices. This cannot be undone."))
            }
        }
        .onChange(of: renameDraft) { _, draft in
            if draft != reportedDraft { renameResult = nil }
        }
        .onChange(of: activeSessionID) { _, _ in
            renameTask?.cancel(); renameTask = nil; renameAttempt = nil; renameResult = nil
        }
        .onChange(of: contextKey) { _, _ in renameResult = nil }
        .onDisappear { renameTask?.cancel(); renameTask = nil; renameAttempt = nil }
    }
}

/// Was das Verlaufsblatt nach Rückfrage löscht.
enum AIConversationSheetDeletion: Equatable {
    case session(UUID, String)
    case all

    var title: String {
        switch self {
        case .session: AppLocalized.text("ai.sessions.delete_one.title", fallback: "Delete this chat?")
        case .all: AppLocalized.text("ai.sessions.delete_all.title", fallback: "Delete all chats?")
        }
    }
}
