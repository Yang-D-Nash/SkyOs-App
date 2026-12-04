import SwiftUI
import UIKit

/// A named reminder and its timestamp are submitted together; no success before acknowledgement.
struct HomeReminderComposerSheet: View {
    let colorScheme: ColorScheme
    let onCreate: (HomeReminderSubmission) async throws -> Void
    @State private var titleText = ""
    @State private var dueAt = Date(timeIntervalSince1970: (floor(Date().timeIntervalSince1970 / 60) + 60) * 60)
    @StateObject private var mutation = HomeProductivityMutationStore()
    @State private var lastSubmission: HomeReminderSubmission?
    @Environment(\.dismiss) private var dismiss

    private var valid: Bool {
        let title = titleText.trimmingCharacters(in: .whitespacesAndNewlines)
        return !title.isEmpty && title.utf16.count <= 180 && dueAt > Date()
    }
    private func endEditing() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                Text(AppLocalized.text("home.reminder.form.help", fallback: "Enter a name and choose a date and time. Notifications depend on your system settings."))
                    .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                SkydownTextInput(title: AppLocalized.text("home.sheet.reminder.title_hint", fallback: "Reminder title"),
                    text: $titleText, colorScheme: colorScheme,
                    placeholder: AppLocalized.text("home.sheet.reminder.title_hint", fallback: "Reminder title"))
                    .accessibilityIdentifier("home.reminder.title")
                if titleText.trimmingCharacters(in: .whitespacesAndNewlines).utf16.count > 180 {
                    Text(AppLocalized.text("home.reminder.form.title_limit", fallback: "Use no more than 180 characters for the title."))
                        .font(.inter(.footnote)).foregroundStyle(AppColors.error(for: colorScheme))
                }
                DatePicker(AppLocalized.text("home.sheet.reminder.date_label", fallback: "Due at"),
                    selection: $dueAt, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.compact).frame(minHeight: SkydownLayout.minimumTouchTarget)
                    .accessibilityIdentifier("home.reminder.date")
                if dueAt <= Date() {
                    Text(AppLocalized.text("home.reminder.form.future", fallback: "Choose a future date and time."))
                        .font(.inter(.footnote)).foregroundStyle(AppColors.error(for: colorScheme))
                }
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            SkydownBrandActionButton(title: AppLocalized.text("home.sheet.add", fallback: "Add"),
                accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                isEnabled: valid, isLoading: mutation.isSaving, action: save)
                .accessibilityIdentifier("home.reminder.save")
                .padding().background(AppColors.primaryBackground(for: colorScheme))
        }
        .modifier(HomeProductivityMutationFeedback(store: mutation, showsSavingInset: false))
        .onChange(of: dueAt) { _, _ in endEditing() }
        .scrollDismissesKeyboard(.interactively)
        .skydownPremiumInputSurface()
        .navigationTitle(AppLocalized.text("home.quick.create_reminder", fallback: "Create Reminder"))
        .background(SkydownScreenBackground(colorScheme: colorScheme))
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: colorScheme)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(AppLocalized.text("common.cancel", fallback: "Cancel")) { endEditing(); dismiss() }
                    .disabled(mutation.isSaving)
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
            }
        }
    }

    private func save() {
        let requestedTitle = titleText.trimmingCharacters(in: .whitespacesAndNewlines)
        let requestedDate = dueAt
        guard !mutation.isSaving, !requestedTitle.isEmpty, requestedTitle.utf16.count <= 180 else { return }
        guard requestedDate > Date() else {
            mutation.errorMessage = AppLocalized.text("home.reminder.form.future", fallback: "Choose a future date and time.")
            return
        }
        endEditing()
        let request = HomeReminderSubmission.next(title: requestedTitle, dueAt: requestedDate, previous: lastSubmission)
        lastSubmission = request
        Task {
            if await mutation.perform({ try await onCreate(request) }) { dismiss() }
        }
    }
}
