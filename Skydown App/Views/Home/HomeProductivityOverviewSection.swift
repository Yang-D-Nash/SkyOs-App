import SwiftUI

struct HomeProductivityOverviewSection: View {
    let colorScheme: ColorScheme
    let remindersToday: [HomeViewModel.ProductivityReminder]
    let remindersUpcoming: [HomeViewModel.ProductivityReminder]
    let openTasks: [HomeViewModel.ProductivityTask]
    let recentNotes: [HomeViewModel.ProductivityNote]
    let syncPaused: Bool
    let recoverableError: String?
    let onRequestFounderBriefing: ((FounderBriefingMode) -> Void)?
    let founderBriefingModeInFlight: FounderBriefingMode?
    let founderBriefingFeedbackMessage: String?
    let founderBriefingFeedbackStyle: FounderBriefingFeedbackStyle
    let onOpenToday: () -> Void
    let onOpenUpcoming: () -> Void
    let onOpenTasks: () -> Void
    let onOpenNotes: () -> Void
    let onCreateReminder: () -> Void
    let onCreateTask: () -> Void
    let onCreateNote: () -> Void
    let onRetryRecovery: () -> Void
    @State private var showsExtendedSignals = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var productivityStatusAnimation: Animation {
        SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion)
    }

    private var extendedProductivityTransition: AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top))
    }

    private var collapsedProductivityTransition: AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .bottom))
    }

    private var showLessProductivityTransition: AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top))
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()

    var body: some View {
        let reminderCount = remindersToday.count + remindersUpcoming.count
        let taskCount = openTasks.count
        let noteCount = recentNotes.count
        let hiddenSectionCount = 3
        let hasNoProductivitySignals = reminderCount == 0 && taskCount == 0 && noteCount == 0
        let hasRecoveryNotice = syncPaused || !(recoverableError?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            HomeSectionEyebrow(
                AppLocalized.text("home.productivity.ask_anything", fallback: "Ask 22kydwn anything"),
                colorScheme: colorScheme,
                emphasizesWeight: true
            )

            if hasRecoveryNotice {
                HomeRecoveryInlineBanner(
                    colorScheme: colorScheme,
                    message: recoverableError ?? AppLocalized.text("home.recovery.sync_paused", fallback: "Sync is paused. Tap Refresh to continue."),
                    onRetry: onRetryRecovery
                )
            }

            if hasNoProductivitySignals && !hasRecoveryNotice {
                HStack(spacing: SkydownLayout.stackSpacingTick) {
                    Image(systemName: "sparkles")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppColors.accentMystic(for: colorScheme))
                    Text(
                        AppLocalized.text(
                            "home.productivity.empty_prompt",
                            fallback: "Nothing active yet. Start with a quick reminder, task, or note."
                        )
                    )
                    .font(.caption2)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(AppColors.cardBackground(for: colorScheme).opacity(0.72))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.pillSoftRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: SkydownLayout.pillSoftRadius, style: .continuous)
                        .stroke(AppColors.accentMystic(for: colorScheme).opacity(0.14), lineWidth: 1)
                )
                .transition(.opacity)
            }

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                HomeProductivityRow(
                    title: AppLocalized.text("home.productivity.today", fallback: "Today"),
                    emptyText: AppLocalized.text("home.productivity.empty_today", fallback: "No reminders due today"),
                    onOpen: onOpenToday,
                    count: remindersToday.count,
                    items: remindersToday.map { item in
                        if let dueAt = item.dueAt {
                            return "\(item.title) • \(Self.dateFormatter.string(from: dueAt))"
                        }
                        return item.title
                    }
                )
                if showsExtendedSignals {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                        HomeProductivityRow(
                            title: AppLocalized.text("home.productivity.upcoming", fallback: "Upcoming"),
                            emptyText: AppLocalized.text("home.productivity.empty_upcoming", fallback: "No upcoming reminders"),
                            onOpen: onOpenUpcoming,
                            count: remindersUpcoming.count,
                            items: remindersUpcoming.map { $0.title }
                        )
                        HomeTaskProductivityRow(
                            title: AppLocalized.text("home.productivity.open_tasks", fallback: "Open Tasks"),
                            emptyText: AppLocalized.text("home.productivity.empty_tasks", fallback: "No open tasks"),
                            onOpen: onOpenTasks,
                            count: openTasks.count,
                            tasks: openTasks,
                            colorScheme: colorScheme
                        )
                        HomeProductivityRow(
                            title: AppLocalized.text("home.productivity.recent_notes", fallback: "Recent Notes"),
                            emptyText: AppLocalized.text("home.productivity.empty_notes", fallback: "No recent notes"),
                            onOpen: onOpenNotes,
                            count: recentNotes.count,
                            items: recentNotes.map { $0.title }
                        )
                    }
                    .transition(extendedProductivityTransition)
                } else {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Button {
                            withAnimation(productivityStatusAnimation) {
                                SkydownHaptics.selection()
                                showsExtendedSignals = true
                            }
                        } label: {
                            Label(
                                String(
                                    format: AppLocalized.text(
                                        "home.productivity.more_sections_count",
                                        fallback: "%d weitere Bereiche anzeigen"
                                    ),
                                    hiddenSectionCount
                                ), systemImage: "chevron.down"
                            )
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.secondary)
                            .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        }
                        .buttonStyle(.plain)

                        SkydownActionGroup(spacing: SkydownLayout.stackSpacingHairline) {
                            HomeCollapsedMetricChip(
                                title: AppLocalized.text("home.capture.upcoming", fallback: "Demnächst"),
                                systemImage: "clock",
                                count: remindersUpcoming.count,
                                colorScheme: colorScheme,
                                onTap: onOpenUpcoming
                            )
                            HomeCollapsedMetricChip(
                                title: AppLocalized.text("home.capture.tasks", fallback: "Aufgaben"),
                                systemImage: "checkmark.circle",
                                count: openTasks.count,
                                colorScheme: colorScheme,
                                onTap: onOpenTasks
                            )
                            HomeCollapsedMetricChip(
                                title: AppLocalized.text("home.capture.notes", fallback: "Notizen"),
                                systemImage: "note.text",
                                count: recentNotes.count,
                                colorScheme: colorScheme,
                                onTap: onOpenNotes
                            )
                        }
                    }
                    .transition(collapsedProductivityTransition)
                }
            }
            .animation(productivityStatusAnimation, value: showsExtendedSignals)

            if showsExtendedSignals {
                Button {
                    withAnimation(productivityStatusAnimation) {
                        SkydownHaptics.selection()
                        showsExtendedSignals = false
                    }
                } label: {
                    Text(AppLocalized.text("home.productivity.show_less_sections", fallback: "Show fewer sections"))
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .transition(showLessProductivityTransition)
            }

            HomeSectionEyebrow(
                AppLocalized.text("home.productivity.quick_hint", fallback: "Tap a shortcut to open a calm capture sheet on Home — no tab switch."),
                colorScheme: colorScheme
            )

            HomeCaptureShortcuts(colorScheme: colorScheme, onCreateReminder: onCreateReminder,
                onCreateTask: onCreateTask, onCreateNote: onCreateNote)

            if let onRequestFounderBriefing {
                HomeOwnerWorkflowSection(
                    colorScheme: colorScheme,
                    onRequestFounderBriefing: onRequestFounderBriefing,
                    founderBriefingModeInFlight: founderBriefingModeInFlight,
                    founderBriefingFeedbackMessage: founderBriefingFeedbackMessage,
                    founderBriefingFeedbackStyle: founderBriefingFeedbackStyle
                )
                .padding(.top, 2)
            }
        }
        .padding(12)
        .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.88))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                .stroke(AppColors.accentMystic(for: colorScheme).opacity(0.14), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
    }
}
