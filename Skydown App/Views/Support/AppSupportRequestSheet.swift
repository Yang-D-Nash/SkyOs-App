import SwiftUI

struct AppSupportRequestSheet: View {
    @Environment(\.dismiss) private var dismiss
    let colorScheme: ColorScheme
    let requestService: AppRequestSubmissionServicing
    let onComplete: (AppRequestReceipt) -> Void
    @State private var draft: AppSupportRequest
    @State private var isSubmitting = false
    @State private var validationMessage: String?
    @State private var submissionError: String?

    init(
        initialName: String,
        initialEmail: String,
        accountContext: [String: String],
        colorScheme: ColorScheme,
        requestService: AppRequestSubmissionServicing = FirebaseAppRequestSubmissionService(),
        onComplete: @escaping (AppRequestReceipt) -> Void
    ) {
        self.colorScheme = colorScheme
        self.requestService = requestService
        self.onComplete = onComplete
        _draft = State(wrappedValue: AppSupportRequest(
            name: initialName,
            email: initialEmail,
            topic: "Support",
            message: "",
            accountContext: accountContext
        ))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                    header
                    form
                    submitButton
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.top, SkydownLayout.screenTopPadding)
                .padding(.bottom, SkydownLayout.screenBottomPadding)
            }
            .scrollIndicators(.hidden)
            .background(
                AppColors.screenGradient(
                    for: colorScheme,
                    secondaryAccent: AppColors.accentHighlight(for: colorScheme)
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Support")
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownBrandActionButton(
                        title: "Schliessen",
                        systemImage: "xmark",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .caption.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: {
                            guard !isSubmitting else { return }
                            dismiss()
                        }
                    )
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: "message.badge.fill")
                    .font(.caption.weight(.bold))
                Text("Direkte Anfrage")
                    .font(AppTypography.sectionEyebrow)
                    .textCase(.uppercase)
            }
            .foregroundColor(AppColors.accentHighlight(for: colorScheme))

            Text("Wie koennen wir helfen?")
                .font(AppTypography.sectionTitle)
                .foregroundColor(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            Text("Deine Nachricht landet direkt im Anfrage-System mit Konto-Kontext, damit wir schneller antworten koennen.")
                .font(AppTypography.editorialCaption)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.elevatedPanelRadius,
            shadowRadius: 12,
            shadowYOffset: 5
        )
        .skydownLuminousSweep(
            cornerRadius: SkydownLayout.elevatedPanelRadius,
            accent: AppColors.accentHighlight(for: colorScheme),
            alpha: 0.10
        )
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            AppSupportField(
                title: "Name",
                text: $draft.name,
                colorScheme: colorScheme,
                textContentType: .name
            )

            AppSupportField(
                title: "E-Mail",
                text: $draft.email,
                colorScheme: colorScheme,
                keyboard: .emailAddress,
                textContentType: .emailAddress,
                autocapitalization: .never,
                autocorrectionDisabled: true
            )

            AppSupportField(
                title: "Thema",
                text: $draft.topic,
                colorScheme: colorScheme
            )

            AppSupportMessageField(
                title: "Nachricht",
                text: $draft.message,
                colorScheme: colorScheme
            )

            if let validationMessage {
                AppSupportInlineMessage(
                    text: validationMessage,
                    systemImage: "exclamationmark.circle.fill",
                    tint: AppColors.error(for: colorScheme),
                    colorScheme: colorScheme
                )
            }

            if let submissionError {
                AppSupportInlineMessage(
                    text: submissionError,
                    systemImage: "exclamationmark.triangle.fill",
                    tint: AppColors.error(for: colorScheme),
                    colorScheme: colorScheme
                )
            }
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentMystic(for: colorScheme),
            cornerRadius: SkydownLayout.elevatedPanelRadius,
            shadowRadius: 10,
            shadowYOffset: 4
        )
    }

    private var submitButton: some View {
        SkydownBrandActionButton(
            title: isSubmitting ? "Anfrage wird gesendet..." : "Support anfragen",
            systemImage: "paperplane.fill",
            accent: AppColors.accent(for: colorScheme),
            colorScheme: colorScheme,
            isEnabled: draft.canSubmit && !isSubmitting,
            isLoading: isSubmitting,
            font: .headline.weight(.semibold),
            cornerRadius: SkydownLayout.messageBubbleRadius,
            verticalPadding: 16,
            action: submit
        )
    }

    private func submit() {
        guard !isSubmitting else { return }
        guard draft.canSubmit else {
            validationMessage = "Bitte gib eine gueltige E-Mail und eine kurze Nachricht ein."
            SkydownHaptics.notification(.error)
            return
        }

        validationMessage = nil
        submissionError = nil
        isSubmitting = true

        Task {
            do {
                let receipt = try await requestService.submitSupportRequest(draft)
                isSubmitting = false
                SkydownHaptics.notification(.success)
                onComplete(receipt)
            } catch {
                isSubmitting = false
                submissionError = error.localizedDescription
                SkydownHaptics.notification(.error)
            }
        }
    }
}

private struct AppSupportField: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme
    var keyboard: UIKeyboardType = .default
    var textContentType: UITextContentType?
    var autocapitalization: TextInputAutocapitalization = .words
    var autocorrectionDisabled = false

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(title)
                .font(AppTypography.bodyCaption)
                .foregroundColor(AppColors.text(for: colorScheme))

            TextField("", text: $text)
                .font(AppTypography.body)
                .foregroundColor(AppColors.text(for: colorScheme))
                .keyboardType(keyboard)
                .textContentType(textContentType)
                .textInputAutocapitalization(autocapitalization)
                .autocorrectionDisabled(autocorrectionDisabled)
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(AppColors.secondaryBackground(for: colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                        .stroke(AppColors.accent(for: colorScheme).opacity(0.12), lineWidth: 1)
                )
                .accessibilityLabel(title)
        }
    }
}

private struct AppSupportMessageField: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(title)
                .font(AppTypography.bodyCaption)
                .foregroundColor(AppColors.text(for: colorScheme))

            TextEditor(text: $text)
                .font(AppTypography.body)
                .foregroundColor(AppColors.text(for: colorScheme))
                .frame(minHeight: 138)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(AppColors.secondaryBackground(for: colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                        .stroke(AppColors.accent(for: colorScheme).opacity(0.12), lineWidth: 1)
                )
                .accessibilityLabel(title)
        }
    }
}

private struct AppSupportInlineMessage: View {
    let text: String
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingMicro) {
            Image(systemName: systemImage)
                .font(.footnote.weight(.bold))
                .foregroundColor(tint)
                .padding(.top, 1)

            Text(text)
                .font(AppTypography.listMeta)
                .foregroundColor(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.44 : 0.68))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                .stroke(tint.opacity(0.18), lineWidth: 1)
        )
    }
}
