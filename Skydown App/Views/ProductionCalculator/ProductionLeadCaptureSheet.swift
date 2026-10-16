import SwiftUI

struct ProductionLeadCaptureSheet: View {
    let quote: ProductionCalculatorLeadDraft
    @Binding var contactDraft: ProductionLeadContactDraft
    let colorScheme: ColorScheme
    let isSubmitting: Bool
    let submissionError: String?
    let onSubmit: (ProductionConsultationRequest) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var showsValidationMessage = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
                        ProductionMiniBadge(
                            text: "Beratung",
                            systemImage: "calendar.badge.plus",
                            accent: AppColors.accentHighlight(for: colorScheme),
                            colorScheme: colorScheme
                        )

                        Text("Projektanfrage abschliessen")
                            .font(AppTypography.sectionTitle)
                            .foregroundColor(AppColors.text(for: colorScheme))

                        Text("Wir nutzen deine Kalkulation als Briefing-Basis. Der Betrag ist ein unverbindlicher Brutto-Richtwert inkl. 19 % MwSt.")
                            .font(AppTypography.editorialCaption)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)

                        SkydownActionGroup {
                            ProductionLeadSummaryMetric(
                                title: "Scope",
                                value: quote.clientSegment.badge,
                                accent: AppColors.accent(for: colorScheme),
                                colorScheme: colorScheme
                            )
                            ProductionLeadSummaryMetric(
                                title: "Brutto-Richtwert",
                                value: ProductionPriceFormatter.euro(quote.totalPrice),
                                accent: AppColors.accentHighlight(for: colorScheme),
                                colorScheme: colorScheme
                            )
                            ProductionLeadSummaryMetric(
                                title: "Drehtage",
                                value: "\(quote.shootDays)",
                                accent: AppColors.accentMystic(for: colorScheme),
                                colorScheme: colorScheme
                            )
                        }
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

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                        ProductionLeadField(
                            title: "Name",
                            text: $contactDraft.name,
                            colorScheme: colorScheme,
                            textContentType: .name
                        )

                        ProductionLeadField(
                            title: "E-Mail",
                            text: $contactDraft.email,
                            colorScheme: colorScheme,
                            keyboard: .emailAddress,
                            textContentType: .emailAddress,
                            autocapitalization: .never,
                            autocorrectionDisabled: true
                        )

                        ProductionLeadField(
                            title: quote.clientSegment.contactContextLabel,
                            text: $contactDraft.company,
                            colorScheme: colorScheme,
                            textContentType: quote.clientSegment == .business ? .organizationName : nil
                        )

                        ProductionLeadField(
                            title: "Telefon oder WhatsApp",
                            text: $contactDraft.phone,
                            colorScheme: colorScheme,
                            keyboard: .phonePad,
                            textContentType: .telephoneNumber
                        )

                        ProductionLeadMessageField(
                            title: quote.clientSegment == .business ? "Projektkontext" : "Anlass, Location, Timing",
                            text: $contactDraft.message,
                            colorScheme: colorScheme
                        )

                        ProductionConsentToggle(
                            isOn: $contactDraft.acceptsContact,
                            colorScheme: colorScheme
                        )

                        if showsValidationMessage && !contactDraft.canSubmit {
                            Text("Bitte Name, gueltige E-Mail und Kontaktfreigabe ausfuellen.")
                                .font(AppTypography.listMeta)
                                .foregroundColor(AppColors.error(for: colorScheme))
                                .transition(.opacity)
                        }

                        if let submissionError {
                            ProductionInlineStatusMessage(
                                message: submissionError,
                                systemImage: "exclamationmark.triangle.fill",
                                tint: AppColors.error(for: colorScheme),
                                colorScheme: colorScheme
                            )
                            .transition(reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top)))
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

                    SkydownBrandActionButton(
                        title: isSubmitting ? "Anfrage wird gesendet..." : "Beratung anfragen",
                        systemImage: "paperplane.fill",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        isEnabled: contactDraft.canSubmit && !isSubmitting,
                        isLoading: isSubmitting,
                        font: .headline.weight(.semibold),
                        cornerRadius: SkydownLayout.messageBubbleRadius,
                        verticalPadding: 16,
                        action: submit
                    )
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.top, SkydownLayout.screenTopPadding)
                .padding(.bottom, SkydownLayout.screenBottomPadding)
            }
            .scrollIndicators(.hidden)
            .disabled(isSubmitting)
            .background(
                AppColors.screenGradient(
                    for: colorScheme,
                    secondaryAccent: AppColors.accentHighlight(for: colorScheme)
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Anfrage")
            .background(SkydownScreenBackground(colorScheme: colorScheme))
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
                        isEnabled: !isSubmitting,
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
        .interactiveDismissDisabled(isSubmitting)
        .presentationDragIndicator(.visible)
    }

    private func submit() {
        guard !isSubmitting else { return }

        guard contactDraft.canSubmit else {
            withAnimation(reduceMotion ? nil : SkydownMotion.statusTransition) {
                showsValidationMessage = true
            }
            SkydownHaptics.notification(.error)
            return
        }

        onSubmit(
            ProductionConsultationRequest(
                quote: quote,
                contact: contactDraft
            )
        )
    }
}
