import SwiftUI

struct ProfileUploadStatusCard: View {
    let title: String
    let detail: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownStatePanel(
            title: title,
            message: detail,
            colorScheme: colorScheme,
            isLoading: true
        )
    }
}

struct ProfileFeedbackSignal: Equatable {
    let message: String
    let visible: Bool
    let failed: Bool
}

struct ProfileFeedbackObservation: ViewModifier {
    @ObservedObject var model: UserProfileViewModel
    @Binding var feedback: ProfileFeedbackSignal?
    private var working: Bool { model.isSavingProfile || model.isUploadingAvatar || model.isUploadingMedia }
    func body(content: Content) -> some View {
        content
            .onChange(of: ProfileFeedbackSignal(message: model.toastMessage, visible: model.showToast, failed: model.toastStyle == .error)) { _, signal in
                if signal.visible { feedback = signal }
            }
            .onChange(of: model.isEditing) { _, editing in if editing { feedback = nil } }
            .onChange(of: working) { _, active in if active { feedback = nil } }
    }
}

struct ProfileFeedbackCard: View {
    let message: String
    let failed: Bool
    let colorScheme: ColorScheme
    let onDismiss: () -> Void
    var body: some View {
        SkydownStatePanel(title: failed ? AppLocalized.text("profile.feedback.failed", fallback: "Change not confirmed") : AppLocalized.text("profile.feedback.confirmed", fallback: "Change confirmed"),
            message: message, colorScheme: colorScheme,
            actionTitle: AppLocalized.text("profile.feedback.dismiss", fallback: "Dismiss"), action: onDismiss, tone: failed ? .error : .success)
    }
}

struct ProfileHistoryRow: View {
    let title: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownActionGroup {
            Text(title)
                .font(.inter(.footnote).weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
            Spacer()
            Text(value)
                .font(.inter(.footnote).weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
        }
        .padding(.vertical, 4)
    }
}
