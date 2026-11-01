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
    @State private var search = ""
    @State private var page = 0
    let title: String
    let accent: Color
    let colorScheme: ColorScheme
    let sessions: [AIScriptHistorySessionSummary]
    let activeSessionID: UUID?
    let isBusy: Bool
    @Binding var renameDraft: String
    let onSelectSession: (UUID) -> Void
    let onRenameActiveSession: () -> Void
    let onDeleteActiveSession: () -> Void

    @Environment(\.dismiss) private var dismiss

    private var activeSession: AIScriptHistorySessionSummary? {
        sessions.first { $0.id == activeSessionID }
    }

    private var matchingSessions: [AIScriptHistorySessionSummary] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return sessions.filter { query.isEmpty || $0.title.localizedStandardContains(query) }
    }
    private var pageCount: Int { max(1, (matchingSessions.count + 7) / 8) }
    private var currentPage: Int { min(max(0, page), pageCount - 1) }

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
                            .disabled(isBusy)

                            HStack(spacing: SkydownLayout.stackSpacingPill) {
                                SkydownPremiumIconAction(
                                    systemImage: "trash",
                                    tint: AppColors.error(for: colorScheme).opacity(0.82),
                                    colorScheme: colorScheme,
                                    isEnabled: !isBusy,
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
                                    isEnabled: !isBusy && !renameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                                    font: .caption.weight(.semibold),
                                    cornerRadius: SkydownLayout.denseRadius,
                                    verticalPadding: 8,
                                    expandToFullWidth: false,
                                    action: onRenameActiveSession
                                )
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                        Text(AppLocalized.text("ai.sessions.list_title", fallback: "Chats"))
                            .font(AppTypography.cardTitle)
                            .accessibilityAddTraits(.isHeader)
                            .foregroundColor(accent)

                        if matchingSessions.isEmpty {
                            SkydownStatePanel(
                                title: AppLocalized.text("ai.sessions.list_title", fallback: "Chats"),
                                message: search.isEmpty ? AppLocalized.text("ai.sessions.empty", fallback: "No history yet.") : AppLocalized.text("ai.sessions.no_match", fallback: "No matching chats. Try another title."),
                                colorScheme: colorScheme,
                                systemImage: "bubble.left.and.bubble.right"
                            )
                        } else {
                            ForEach(Array(matchingSessions.dropFirst(currentPage * 8).prefix(8))) { session in
                                Button(action: { onSelectSession(session.id) }) {
                                    AIConversationSessionRow(
                                        session: session,
                                        isSelected: session.id == activeSessionID,
                                        accent: accent,
                                        colorScheme: colorScheme
                                    )
                                }
                                .buttonStyle(.plain)
                                .disabled(isBusy)
                            }
                            if pageCount > 1 {
                                SkydownPageControls(page: $page, pageCount: pageCount).disabled(isBusy)
                            }
                        }
                        AIHistoryLoadingControls(history: history, colorScheme: colorScheme, isBusy: isBusy)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence))
            .navigationTitle(title)
            .searchable(text: $search, prompt: AppLocalized.text("ai.sessions.search", fallback: "Find a chat"))
            .onChange(of: search) { _, _ in page = 0 }
            .onChange(of: sessions.map(\.id)) { _, _ in page = min(page, pageCount - 1) }
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownBrandActionButton(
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
    }
}

private struct AIConversationSessionRow: View {
    let session: AIScriptHistorySessionSummary
    let isSelected: Bool
    let accent: Color
    let colorScheme: ColorScheme

    private var countLabel: String {
        switch session.promptCount {
        case 0:
            return AppLocalized.text("ai.history.not_loaded", fallback: "Messages load when opened")
        case 1:
            return AppLocalized.text("ai.history.one_loaded", fallback: "1 loaded request")
        default:
            return String(
                format: AppLocalized.text("ai.history.n_loaded", fallback: "%d loaded requests"),
                session.promptCount
            )
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            Text(session.title)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
                .lineLimit(1)

            Text(
                session.preview.isEmpty
                    ? AppLocalized.text("ai.history.preview", fallback: "Open chat to load its messages.")
                    : session.preview
            )
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .multilineTextAlignment(.leading)
                .lineLimit(2)

            Text(countLabel)
                .font(.caption2.weight(.bold))
                .foregroundColor(isSelected ? accent : AppColors.secondaryText(for: colorScheme))
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.74 : 0.58),
                    accent.opacity(isSelected ? 0.12 : 0.06)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous))
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .stroke(isSelected ? accent.opacity(0.24) : accent.opacity(0.10), lineWidth: 1)
        )
    }
}
