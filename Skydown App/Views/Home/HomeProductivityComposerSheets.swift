import SwiftUI
import UIKit

struct HomeReminderComposerSheet: View {
    let colorScheme: ColorScheme
    let onCreate: (_ title: String, _ dueAt: Date) async throws -> Void
    @State private var titleText = ""
    @State private var dueAt = Date().addingTimeInterval(60 * 60)
    @StateObject private var mutation = HomeProductivityMutationStore()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(AppLocalized.text("home.sheet.reminder.hint", fallback: "Pick a clear title, then set date and time. 22kydwn uses the exact timestamp for push scheduling."))
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                SkydownTextInput(
                    title: AppLocalized.text("home.sheet.reminder.title_hint", fallback: "Reminder title"),
                    text: $titleText,
                    colorScheme: colorScheme,
                    placeholder: AppLocalized.text("home.sheet.reminder.title_hint", fallback: "Reminder title")
                )
                DatePicker(
                    AppLocalized.text("home.sheet.reminder.date_label", fallback: "Due at"),
                    selection: $dueAt,
                    displayedComponents: [.date, .hourAndMinute]
                )
                SkydownBrandActionButton(
                    title: AppLocalized.text("home.sheet.add", fallback: "Add"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    isEnabled: !titleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 12,
                    action: {
                        let normalized = titleText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !normalized.isEmpty else { return }
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        Task {
                            if await mutation.perform({ try await onCreate(normalized, dueAt) }) {
                                dismiss()
                            }
                        }
                    }
                )
            }
            .padding()
        }
        .modifier(HomeProductivityMutationFeedback(store: mutation))
        .scrollDismissesKeyboard(.interactively)
        .skydownPremiumInputSurface()
        .navigationTitle(AppLocalized.text("home.quick.create_reminder", fallback: "Create Reminder"))
        .background(SkydownScreenBackground(colorScheme: colorScheme))
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: colorScheme)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SkydownBrandActionButton(
                    title: AppLocalized.text("common.done", fallback: "Done"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 8,
                    expandToFullWidth: false,
                    action: { dismiss() }
                )
                .disabled(mutation.isSaving)
                .skydownInteractiveFeedback()
            }
        }
    }
}

struct HomeTaskComposerSheet: View {
    let colorScheme: ColorScheme
    let onCreate: (_ title: String, _ details: String, _ dueAt: Date?) async throws -> Void
    @State private var titleText = ""
    @State private var detailText = ""
    @State private var useDueAt = false
    @State private var dueAt = Date().addingTimeInterval(2 * 60 * 60)
    @StateObject private var mutation = HomeProductivityMutationStore()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(AppLocalized.text("home.sheet.task.hint", fallback: "Start with a verb and keep it actionable. Example: Send invoice to Alex."))
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                SkydownTextInput(
                    title: AppLocalized.text("tasks.input.title_hint", fallback: "Task title"),
                    text: $titleText,
                    colorScheme: colorScheme,
                    placeholder: AppLocalized.text("tasks.input.title_hint", fallback: "Task title")
                )
                SkydownTextInput(
                    title: AppLocalized.text("tasks.input.details_hint", fallback: "Optional details"),
                    text: $detailText,
                    colorScheme: colorScheme,
                    placeholder: AppLocalized.text("tasks.input.details_hint", fallback: "Optional details")
                )
                SkydownToggleRow(
                    title: AppLocalized.text("home.task.due_sublabel", fallback: "Due (optional)"),
                    isOn: $useDueAt,
                    colorScheme: colorScheme
                )
                if useDueAt {
                    DatePicker(
                        AppLocalized.text("home.task.due_sublabel", fallback: "Due (optional)"),
                        selection: $dueAt,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .tint(AppColors.accentMystic(for: colorScheme))
                }
                SkydownBrandActionButton(
                    title: AppLocalized.text("tasks.input.add", fallback: "Create task"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    isEnabled: !titleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 12,
                    action: {
                        let title = titleText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !title.isEmpty else { return }
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        Task {
                            let due: Date? = useDueAt ? dueAt : nil
                            if await mutation.perform({ try await onCreate(title, detailText, due) }) {
                                dismiss()
                            }
                        }
                    }
                )
            }
            .padding()
        }
        .modifier(HomeProductivityMutationFeedback(store: mutation))
        .scrollDismissesKeyboard(.interactively)
        .skydownPremiumInputSurface()
        .navigationTitle(AppLocalized.text("home.quick.create_task", fallback: "Create Task"))
        .background(SkydownScreenBackground(colorScheme: colorScheme))
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: colorScheme)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SkydownBrandActionButton(
                    title: AppLocalized.text("common.done", fallback: "Done"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 8,
                    expandToFullWidth: false,
                    action: { dismiss() }
                )
                .disabled(mutation.isSaving)
                .skydownInteractiveFeedback()
            }
        }
    }
}

struct HomeNoteComposerSheet: View {
    let colorScheme: ColorScheme
    let onCreate: (_ title: String, _ content: String) async throws -> Void
    @State private var titleText = ""
    @State private var contentText = ""
    @StateObject private var mutation = HomeProductivityMutationStore()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(AppLocalized.text("home.sheet.note.hint", fallback: "Use a short title and keep the first line specific."))
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                SkydownTextInput(
                    title: AppLocalized.text("notes.input.title_hint", fallback: "Note title"),
                    text: $titleText,
                    colorScheme: colorScheme,
                    placeholder: AppLocalized.text("notes.input.title_hint", fallback: "Note title")
                )
                SkydownTextInput(
                    title: AppLocalized.text("notes.input.content_hint", fallback: "Write a quick note..."),
                    text: $contentText,
                    colorScheme: colorScheme,
                    placeholder: AppLocalized.text("notes.input.content_hint", fallback: "Write a quick note..."),
                    axis: .vertical,
                    visibleLines: 3...5
                )
                SkydownBrandActionButton(
                    title: AppLocalized.text("notes.input.add", fallback: "Create note"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    isEnabled: !titleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        || !contentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 12,
                    action: {
                        let title = titleText.trimmingCharacters(in: .whitespacesAndNewlines)
                        let content = contentText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !title.isEmpty || !content.isEmpty else { return }
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        Task {
                            if await mutation.perform({ try await onCreate(title, content) }) {
                                dismiss()
                            }
                        }
                    }
                )
            }
            .padding()
        }
        .modifier(HomeProductivityMutationFeedback(store: mutation))
        .scrollDismissesKeyboard(.interactively)
        .skydownPremiumInputSurface()
        .navigationTitle(AppLocalized.text("home.quick.create_note", fallback: "Create Note"))
        .background(SkydownScreenBackground(colorScheme: colorScheme))
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: colorScheme)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                SkydownBrandActionButton(
                    title: AppLocalized.text("common.done", fallback: "Done"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 8,
                    expandToFullWidth: false,
                    action: { dismiss() }
                )
                .disabled(mutation.isSaving)
                .skydownInteractiveFeedback()
            }
        }
    }
}
