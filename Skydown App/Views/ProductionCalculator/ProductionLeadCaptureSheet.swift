import SwiftUI
import UIKit

struct ProductionLeadCaptureSheet: View {
    let quote: ProductionCalculatorLeadDraft
    @Binding var contactDraft: ProductionLeadContactDraft
    let colorScheme: ColorScheme
    let isSubmitting: Bool
    let submissionError: String?
    let onSubmit: (ProductionConsultationRequest) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var readiness: ProductionContactReadiness {
        .evaluate(name: contactDraft.name, email: contactDraft.email, acceptsContact: contactDraft.acceptsContact)
    }

    private func endEditing() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
                        SkydownWorkspaceHeader(section: "STUDIO / PROJEKT", title: "Projektanfrage abschließen",
                            message: "Wir nutzen deine Kalkulation als Briefing-Basis. Der Betrag ist ein unverbindlicher Brutto-Richtwert inkl. 19 % MwSt.",
                            colorScheme: colorScheme, world: .music)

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
                        shadowYOffset: 5, appearance: .quiet
                    )

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                        ProductionLeadField(
                            title: AppLocalized.text("production.contact.name_required", fallback: "Name (required)"),
                            text: $contactDraft.name,
                            colorScheme: colorScheme,
                            textContentType: .name
                        )

                        ProductionLeadField(
                            title: AppLocalized.text("production.contact.email_required", fallback: "Email (required)"),
                            text: $contactDraft.email,
                            colorScheme: colorScheme,
                            keyboard: .emailAddress,
                            textContentType: .emailAddress,
                            autocapitalization: .never,
                            autocorrectionDisabled: true,
                            errorMessage: !contactDraft.trimmedEmail.isEmpty && !contactDraft.isEmailValid
                                ? AppLocalized.text("production.contact.need_email", fallback: "Enter a valid email address.") : nil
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
                        shadowYOffset: 4, appearance: .quiet
                    )

                    if !isSubmitting { ProductionContactHint(readiness: readiness, colorScheme: colorScheme) }
                    SkydownBrandActionButton(
                        title: isSubmitting ? "Anfrage wird gesendet..." : "Beratung anfragen",
                        systemImage: "paperplane.fill",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        isEnabled: contactDraft.canSubmit && !isSubmitting,
                        isLoading: isSubmitting,
                        font: .inter(.headline).weight(.semibold),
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
            .scrollDismissesKeyboard(.interactively)
            .skydownKeyboardDismissToolbar()
            .disabled(isSubmitting)
            .background(
                AppColors.screenGradient(
                    for: colorScheme,
                    secondaryAccent: AppColors.accentHighlight(for: colorScheme)
                )
                .ignoresSafeArea()
            )
            .navigationTitle(AppLocalized.text("production_calculator.production_lead_capture_sheet.request", fallback: "Anfrage"))
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .music))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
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
                            endEditing()
                            dismiss()
                        }
                    )
                }
            }
        }
        .skydownSheet(.form)
        .interactiveDismissDisabled(isSubmitting)
        .skydownSheetChrome()
    }

    private func submit() {
        guard !isSubmitting else { return }

        guard contactDraft.canSubmit else {
            SkydownHaptics.notification(.error)
            return
        }
        endEditing()
        onSubmit(
            ProductionConsultationRequest(
                quote: quote,
                contact: contactDraft
            )
        )
    }
}
