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
        SkydownStatePanel(title: failed ? "Änderung nicht bestätigt" : "Änderung bestätigt",
            message: message, colorScheme: colorScheme,
            actionTitle: "Ausblenden", action: onDismiss, tone: failed ? .error : .success)
    }
}

struct ProfileMetricCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
                .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(AppColors.cardBackground(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
    }
}

struct ProfileHistoryRow: View {
    let title: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownActionGroup {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
            Spacer()
            Text(value)
                .font(.footnote.weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
        }
        .padding(.vertical, 4)
    }
}
