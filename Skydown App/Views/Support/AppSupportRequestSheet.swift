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
    @State private var showingFAQ = false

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
                        .disabled(isSubmitting)
                    if isSubmitting {
                        SkydownStatePanel(title: "Anfrage wird verarbeitet", message: "Bitte nicht mehrfach senden. Eine sofortige Antwort oder Live-Verbindung ist nicht zugesagt.",
                            colorScheme: colorScheme, isLoading: true)
                    }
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
            .navigationTitle(AppLocalized.text("support.app_support_request_sheet.support", fallback: "Support"))
            .background(SkydownScreenBackground(colorScheme: colorScheme))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(AppLocalized.text("ai.workspace.help", fallback: "App-Hilfe"), systemImage: "questionmark.circle") { showingFAQ = true }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownToolbarActionButton(
                        title: AppLocalized.text("common.close", fallback: "Schließen"),
                        systemImage: "xmark",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        isEnabled: !isSubmitting,
                        font: .inter(.caption).weight(.semibold),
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
        .sheet(isPresented: $showingFAQ) { AppFAQView() }
        .skydownSheet(.form)
        .interactiveDismissDisabled(isSubmitting)
        .skydownSheetChrome()
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: "message.badge.fill")
                    .font(.caption.weight(.bold))
                Text(AppLocalized.text("support.app_support_request_sheet.direct_request", fallback: "Direkte Anfrage"))
                    .font(AppTypography.sectionEyebrow)
                    .textCase(.uppercase)
            }
            .foregroundColor(AppColors.accentHighlight(for: colorScheme))

            Text(AppLocalized.text("support.app_support_request_sheet.how_can_we_help", fallback: "Wie können wir helfen?"))
                .font(AppTypography.sectionTitle).skydownLineHeight(.display)
                .foregroundColor(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            Text(AppLocalized.text("support.app_support_request_sheet.after_you_confirm_sending", fallback: "Nach bestätigtem Senden wird dein Anliegen mit Konto-Kontext hinterlegt. Eine sofortige Antwort oder Live-Verbindung ist nicht zugesagt."))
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
                title: AppLocalized.text("chat.composer.message", fallback: "Nachricht"),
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
                SkydownStatePanel(title: "Anfrage nicht bestätigt",
                    message: submissionError + "\n\nDein Entwurf bleibt erhalten. Prüfe den Hinweis, bevor du erneut sendest.",
                    colorScheme: colorScheme, tone: .error)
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
            font: .inter(.headline).weight(.semibold),
            cornerRadius: SkydownLayout.messageBubbleRadius,
            verticalPadding: 16,
            action: submit
        )
    }

    private func submit() {
        guard !isSubmitting else { return }
        guard draft.canSubmit else {
            validationMessage = "Bitte gib eine gültige E-Mail und eine kurze Nachricht ein."
            SkydownHaptics.notification(.error)
            return
        }

        validationMessage = nil
        submissionError = nil
        isSubmitting = true
        let submittedDraft = draft

        Task {
            do {
                let receipt = try await requestService.submitSupportRequest(submittedDraft)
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
        SkydownPremiumTextInput(
            title: title, text: $text, colorScheme: colorScheme,
            keyboardType: keyboard, autocapitalization: autocapitalization,
            autocorrectionDisabled: autocorrectionDisabled, textContentType: textContentType
        )
    }
}

private struct AppSupportMessageField: View {
    let title: String
    @Binding var text: String
    let colorScheme: ColorScheme

    var body: some View {
        SkydownTextEditor(title: title, text: $text, colorScheme: colorScheme, placeholder: title, minHeight: 138)
    }
}

private struct AppSupportInlineMessage: View {
    let text: String
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme

    var body: some View {
        SkydownStatusCard(
            title: AppLocalized.text("support.notice.review", fallback: "Check your request"),
            message: text, systemImage: systemImage, accent: tint, colorScheme: colorScheme
        )
    }
}
