import SwiftUI

struct AIConversationSessionStrip: View {
    let title: String
    let subtitle: String
    let accent: Color
    let colorScheme: ColorScheme
    let isBusy: Bool
    let canDelete: Bool
    let showsManagementActions: Bool
    let compact: Bool
    let onOpenSessions: () -> Void
    let onRefreshChat: () -> Void
    let onDeleteChat: () -> Void

    init(
        title: String,
        subtitle: String,
        accent: Color,
        colorScheme: ColorScheme,
        isBusy: Bool,
        canDelete: Bool = false,
        showsManagementActions: Bool = false,
        compact: Bool = false,
        onOpenSessions: @escaping () -> Void,
        onRefreshChat: @escaping () -> Void = { },
        onDeleteChat: @escaping () -> Void = { }
    ) {
        self.title = title
        self.subtitle = subtitle
        self.accent = accent
        self.colorScheme = colorScheme
        self.isBusy = isBusy
        self.canDelete = canDelete
        self.showsManagementActions = showsManagementActions
        self.compact = compact
        self.onOpenSessions = onOpenSessions
        self.onRefreshChat = onRefreshChat
        self.onDeleteChat = onDeleteChat
    }

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingSnug) {
            SkydownPremiumInlineSurface(
                colorScheme: colorScheme,
                accent: accent,
                cornerRadius: SkydownLayout.sheetHeroRadius,
                action: onOpenSessions
            ) {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(title)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .lineLimit(1)
                        if !compact { Text(subtitle)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .lineLimit(1)
                        }
                    }

                    Spacer(minLength: 0)

                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundColor(accent)
                }
            }
            .disabled(isBusy)

            if showsManagementActions && compact {
                Menu {
                    Button(AppLocalized.text("ai.sessions.a11y.refresh", fallback: "Refresh chat"), systemImage: "arrow.clockwise", action: onRefreshChat)
                    Button(AppLocalized.text("ai.sessions.a11y.delete", fallback: "Delete chat"), systemImage: "trash", role: .destructive, action: onDeleteChat)
                        .disabled(!canDelete)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.body.weight(.semibold))
                        .frame(minWidth: 44, minHeight: 44)
                }
                .foregroundStyle(accent)
                .disabled(isBusy)
                .accessibilityLabel(AppLocalized.text("ai.workspace.actions", fallback: "Chat options"))
            }
            if showsManagementActions && !compact {
                SkydownPremiumIconAction(
                    systemImage: "arrow.clockwise",
                    tint: accent,
                    colorScheme: colorScheme,
                    isEnabled: !isBusy,
                    accessibilityLabel: AppLocalized.text("ai.sessions.a11y.refresh", fallback: "Refresh chat"),
                    action: onRefreshChat
                )
            }

            if showsManagementActions && !compact {
                SkydownPremiumIconAction(
                    systemImage: "trash",
                    tint: AppColors.error(for: colorScheme).opacity(0.82),
                    colorScheme: colorScheme,
                    isEnabled: !isBusy && canDelete,
                    accessibilityLabel: AppLocalized.text("ai.sessions.a11y.delete", fallback: "Delete chat"),
                    action: onDeleteChat
                )
            }
        }
    }
}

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
                            Text(AppLocalized.text("ai.sessions.active_chat", fallback: "Active chat"))
                                .font(AppTypography.sectionEyebrow)
                                .foregroundColor(accent)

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
                                    action: onDeleteActiveSession
                                )

                                Spacer(minLength: 0)

                                SkydownBrandActionButton(
                                    title: AppLocalized.text("ai.sessions.rename", fallback: "Rename"),
                                    accent: accent,
                                    colorScheme: colorScheme,
                                    role: .muted,
                                    isEnabled: !isBusy && renameAttempt == nil && !renameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                                    font: .caption.weight(.semibold),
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
                            colorScheme: colorScheme, onSelectSession: onSelectSession)
                        AIHistoryLoadingControls(history: history, colorScheme: colorScheme, isBusy: isBusy || renameAttempt != nil)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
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
                        font: .subheadline.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: { dismiss() }
                    )
                }
            }
        }
        .id(contextKey)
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
