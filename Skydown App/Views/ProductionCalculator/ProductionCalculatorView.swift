import SwiftUI

@MainActor
struct ProductionCalculatorView: View {
    @StateObject private var viewModel: ProductionCalculatorViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var contactDraft = ProductionLeadContactDraft()
    @State private var showingLeadCapture = false
    @State private var showingLeadConfirmation = false
    @State private var leadConfirmationMessage = ""
    @State private var isSubmittingLead = false
    @State private var leadSubmissionError: String?

    private let requestService: AppRequestSubmissionServicing

    init(requestService: AppRequestSubmissionServicing = FirebaseAppRequestSubmissionService()) {
        _viewModel = StateObject(wrappedValue: ProductionCalculatorViewModel())
        self.requestService = requestService
    }

    init(
        viewModel: ProductionCalculatorViewModel,
        requestService: AppRequestSubmissionServicing = FirebaseAppRequestSubmissionService()
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.requestService = requestService
    }

    var body: some View {
        ZStack {
            AppColors.screenGradient(
                for: colorScheme,
                secondaryAccent: AppColors.accentHighlight(for: colorScheme)
            )
            .ignoresSafeArea()

            VStack(spacing: SkydownLayout.stackSpacingNone) {
                ProductionCalculatorProgressHeader(
                    step: viewModel.currentStep,
                    progress: viewModel.progress,
                    stepLabel: viewModel.stepLabel,
                    colorScheme: colorScheme
                )

                stepContent
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ProductionCalculatorStickyCTA(
                step: viewModel.currentStep,
                price: viewModel.totalPrice,
                canAdvance: viewModel.canAdvance,
                colorScheme: colorScheme,
                onBack: {
                    withAnimation(stepAnimation) {
                        viewModel.retreat()
                    }
                },
                onPrimary: handlePrimaryAction
            )
        }
        .navigationTitle("Produktionskalkulator")
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: colorScheme)
        .toolbar {
            if viewModel.currentStep == .result {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownBrandActionButton(
                        title: "Neu starten",
                        systemImage: "arrow.counterclockwise",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .caption.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: {
                            withAnimation(stepAnimation) {
                                viewModel.reset()
                            }
                        }
                    )
                }
            }
        }
        .animation(stepAnimation, value: viewModel.currentStep)
        .animation(stepAnimation, value: viewModel.totalPrice)
        .sheet(isPresented: $showingLeadCapture) {
            if let quote = viewModel.leadDraft {
                ProductionLeadCaptureSheet(
                    quote: quote,
                    contactDraft: $contactDraft,
                    colorScheme: colorScheme,
                    isSubmitting: isSubmittingLead,
                    submissionError: leadSubmissionError,
                    onSubmit: submitConsultationRequest
                )
            }
        }
        .alert("Anfrage gesendet", isPresented: $showingLeadConfirmation) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(leadConfirmationMessage)
        }
    }

    private var stepAnimation: Animation {
        SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion)
    }

    private var stepContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                ProductionCalculatorQuestionHeader(
                    step: viewModel.currentStep,
                    selectedClientSegment: viewModel.selectedClientSegment,
                    totalPrice: viewModel.totalPrice,
                    colorScheme: colorScheme
                )
                .padding(.top, SkydownLayout.stackSpacingRelaxed)

                Group {
                    switch viewModel.currentStep {
                    case .clientSegment:
                        ProductionClientSegmentStep(
                            clientSegments: viewModel.clientSegments,
                            selectedClientSegment: viewModel.selectedClientSegment,
                            colorScheme: colorScheme,
                            onSelect: { segment in
                                SkydownHaptics.selection()
                                withAnimation(stepAnimation) {
                                    viewModel.selectClientSegment(segment)
                                }
                            }
                        )
                    case .projectType:
                        ProductionProjectTypeStep(
                            projectTypes: viewModel.projectTypes,
                            selectedClientSegment: viewModel.selectedClientSegment,
                            selectedProjectType: viewModel.selectedProjectType,
                            colorScheme: colorScheme,
                            onSelect: { projectType in
                                SkydownHaptics.selection()
                                withAnimation(stepAnimation) {
                                    viewModel.selectProjectType(projectType)
                                }
                            }
                        )
                    case .shootDays:
                        ProductionShootDaysStep(
                            days: viewModel.shootDays,
                            range: viewModel.shootDayRange,
                            dayRate: viewModel.dayRate,
                            shootDaysPrice: viewModel.shootDaysPrice,
                            colorScheme: colorScheme,
                            onChange: { days in
                                withAnimation(stepAnimation) {
                                    viewModel.setShootDays(days)
                                }
                            }
                        )
                    case .extras:
                        ProductionExtrasStep(
                            extras: viewModel.extras,
                            selectedExtraIDs: viewModel.selectedExtraIDs,
                            colorScheme: colorScheme,
                            onToggle: { extra in
                                SkydownHaptics.selection()
                                withAnimation(stepAnimation) {
                                    viewModel.toggleExtra(extra)
                                }
                            }
                        )
                    case .result:
                        ProductionResultStep(
                            totalPrice: viewModel.totalPrice,
                            breakdown: viewModel.quoteBreakdown,
                            selectedClientSegment: viewModel.selectedClientSegment,
                            selectedProjectType: viewModel.selectedProjectType,
                            colorScheme: colorScheme
                        )
                    }
                }
                .id(viewModel.currentStep)
                .transition(
                    reduceMotion
                        ? .opacity
                        : .asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        )
                )
                .skydownSceneMotion(
                    trigger: viewModel.currentStep,
                    axis: .horizontal,
                    travel: reduceMotion ? 0 : 18,
                    blurRadius: reduceMotion ? 0 : 2.5
                )
            }
            .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
            .padding(.bottom, 150)
        }
        .scrollIndicators(.hidden)
    }

    private func handlePrimaryAction() {
        switch viewModel.currentStep {
        case .clientSegment, .projectType, .shootDays, .extras:
            withAnimation(stepAnimation) {
                viewModel.advance()
            }
        case .result:
            guard viewModel.leadDraft != nil else { return }
            leadSubmissionError = nil
            showingLeadCapture = true
        }
    }

    private func submitConsultationRequest(_ request: ProductionConsultationRequest) {
        guard !isSubmittingLead else { return }

        leadSubmissionError = nil
        isSubmittingLead = true

        Task {
            do {
                let receipt = try await requestService.submitProductionConsultation(request)
                contactDraft = ProductionLeadContactDraft()
                isSubmittingLead = false
                SkydownHaptics.notification(.success)
                completeLeadCapture(
                    message: "Danke, \(request.contact.trimmedName). Deine Anfrage ist eingegangen. Referenz: \(receipt.requestID)."
                )
            } catch {
                isSubmittingLead = false
                leadSubmissionError = error.localizedDescription
                SkydownHaptics.notification(.error)
            }
        }
    }

    private func completeLeadCapture(message: String) {
        showingLeadCapture = false
        leadConfirmationMessage = message
        showingLeadConfirmation = true
    }
}

private struct ProductionCalculatorProgressHeader: View {
    let step: ProductionCalculatorStep
    let progress: Double
    let stepLabel: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                    Text("Brutto-Budget")
                        .font(AppTypography.sectionEyebrow)
                        .textCase(.uppercase)
                        .foregroundColor(AppColors.accent(for: colorScheme))

                    Text(step.eyebrow)
                        .font(AppTypography.listMeta)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }

                Spacer(minLength: 12)

                Text(stepLabel)
                    .font(AppTypography.bodyCaption)
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .skydownCapsuleSurface(
                        colorScheme: colorScheme,
                        accent: AppColors.accentHighlight(for: colorScheme)
                    )
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.62 : 0.86))

                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    AppColors.accent(for: colorScheme),
                                    AppColors.accentHighlight(for: colorScheme)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(10, proxy.size.width * progress))
                        .shadow(
                            color: AppColors.accentHighlight(for: colorScheme).opacity(colorScheme == .dark ? 0.24 : 0.18),
                            radius: 8,
                            y: 2
                        )
                }
            }
            .frame(height: 7)

            HStack(spacing: SkydownLayout.stackSpacingDense) {
                ForEach(ProductionCalculatorStep.allCases) { currentStep in
                    ProductionProgressStepPill(
                        step: currentStep,
                        isActive: currentStep == step,
                        isComplete: currentStep.rawValue < step.rawValue,
                        colorScheme: colorScheme
                    )
                }
            }
        }
        .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
        .padding(.top, SkydownLayout.stackSpacingRelaxed)
        .padding(.bottom, SkydownLayout.stackSpacingCompact)
        .background(
            AppColors.cardBackground(for: colorScheme)
                .opacity(colorScheme == .dark ? 0.68 : 0.82)
                .ignoresSafeArea(edges: .top)
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(AppColors.accent(for: colorScheme).opacity(0.08))
                .frame(height: 1)
        }
    }
}

private struct ProductionProgressStepPill: View {
    let step: ProductionCalculatorStep
    let isActive: Bool
    let isComplete: Bool
    let colorScheme: ColorScheme

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingNano) {
            ZStack {
                if isComplete {
                    Image(systemName: "checkmark")
                } else {
                    Text("\(step.rawValue + 1)")
                }
            }
            .font(.system(size: 9.5, weight: .bold, design: .rounded))
            .foregroundColor(isActive || isComplete ? .white : AppColors.secondaryText(for: colorScheme))
            .frame(width: 18, height: 18)
            .background(
                Group {
                    if isActive || isComplete {
                        LinearGradient(
                            colors: [
                                AppColors.accent(for: colorScheme),
                                AppColors.accentHighlight(for: colorScheme)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        AppColors.secondaryBackground(for: colorScheme)
                    }
                }
            )
            .clipShape(Circle())

            Text(step.eyebrow)
                .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                .foregroundColor(isActive ? AppColors.text(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 6)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.pillSoftRadius, style: .continuous)
                .fill(
                    isActive
                        ? AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.10 : 0.34)
                        : AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.28 : 0.42)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.pillSoftRadius, style: .continuous)
                .stroke(
                    (isActive ? AppColors.accentHighlight(for: colorScheme) : AppColors.accent(for: colorScheme))
                        .opacity(isActive ? 0.22 : 0.08),
                    lineWidth: 1
                )
        )
        .accessibilityHidden(true)
    }
}

private struct ProductionCalculatorQuestionHeader: View {
    let step: ProductionCalculatorStep
    let selectedClientSegment: ProductionClientSegment?
    let totalPrice: Int
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                ProductionMiniBadge(
                    text: "Budget Suite",
                    systemImage: "sparkles",
                    accent: AppColors.accentHighlight(for: colorScheme),
                    colorScheme: colorScheme
                )

                ProductionMiniBadge(
                    text: selectedClientSegment?.badge ?? step.eyebrow,
                    systemImage: selectedClientSegment?.systemImage ?? "scope",
                    accent: AppColors.accentMystic(for: colorScheme),
                    colorScheme: colorScheme
                )
            }

            Text(step.question)
                .font(AppTypography.sectionTitle)
                .foregroundColor(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)

            if step != .result {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.subheadline.weight(.bold))
                    Text(step == .clientSegment ? "Startet mit deinem Kontext" : "Live-Bruttowert")
                    Spacer(minLength: 8)
                    Text(step == .clientSegment ? "Business oder privat" : ProductionPriceFormatter.euro(totalPrice))
                        .fontWeight(.semibold)
                }
                .font(AppTypography.bodyCaption)
                .foregroundColor(AppColors.text(for: colorScheme))
                .padding(.horizontal, 13)
                .padding(.vertical, 11)
                .skydownCapsuleSurface(
                    colorScheme: colorScheme,
                    accent: AppColors.accentMystic(for: colorScheme)
                )
            } else {
                Text("Bereit fuer ein praezises Beratungsgespraech mit klarem Brutto-Richtwert, sauberem Kontext und ohne Kaufdruck.")
                    .font(AppTypography.editorialCaption)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.elevatedPanelRadius,
            shadowRadius: 11,
            shadowYOffset: 5
        )
        .skydownLuminousSweep(
            cornerRadius: SkydownLayout.elevatedPanelRadius,
            accent: AppColors.accentHighlight(for: colorScheme),
            alpha: 0.10
        )
    }
}

private struct ProductionMiniBadge: View {
    let text: String
    let systemImage: String
    let accent: Color
    let colorScheme: ColorScheme

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingNano) {
            Image(systemName: systemImage)
                .font(.caption2.weight(.bold))
            Text(text)
                .font(AppTypography.listMeta)
                .lineLimit(1)
        }
        .foregroundColor(AppColors.text(for: colorScheme))
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .skydownCapsuleSurface(colorScheme: colorScheme, accent: accent)
    }
}

private struct ProductionClientSegmentStep: View {
    let clientSegments: [ProductionClientSegment]
    let selectedClientSegment: ProductionClientSegment?
    let colorScheme: ColorScheme
    let onSelect: (ProductionClientSegment) -> Void

    var body: some View {
        LazyVStack(spacing: SkydownLayout.stackSpacingPill) {
            ForEach(clientSegments) { segment in
                ProductionClientSegmentCard(
                    segment: segment,
                    isSelected: selectedClientSegment == segment,
                    colorScheme: colorScheme,
                    onSelect: { onSelect(segment) }
                )
            }
        }
    }
}

private struct ProductionClientSegmentCard: View {
    let segment: ProductionClientSegment
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                HStack(alignment: .top, spacing: SkydownLayout.stackSpacingRelaxed) {
                    ProductionOptionIcon(
                        systemImage: segment.systemImage,
                        isSelected: isSelected,
                        colorScheme: colorScheme
                    )

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(segment.title)
                                .font(AppTypography.cardTitle)
                                .foregroundColor(AppColors.text(for: colorScheme))
                                .lineLimit(2)

                            Spacer(minLength: 10)

                            ProductionPriceBadge(
                                label: "Tag",
                                amount: segment.dayRate,
                                isSelected: isSelected,
                                colorScheme: colorScheme
                            )
                        }

                        Text(segment.subtitle)
                            .font(AppTypography.editorialCaption)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Text(segment.detail)
                    .font(AppTypography.listMeta)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)

                if isSelected {
                    ProductionSelectedSignal(
                        text: "Flow wird auf \(segment.badge) zugeschnitten",
                        colorScheme: colorScheme
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .padding(SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .skydownPanelSurface(
                colorScheme: colorScheme,
                accent: isSelected ? AppColors.accentHighlight(for: colorScheme) : AppColors.accentMystic(for: colorScheme),
                cornerRadius: SkydownLayout.cardCornerRadius,
                shadowRadius: isSelected ? 13 : 8,
                shadowYOffset: isSelected ? 6 : 3
            )
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                        .padding(12)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

private struct ProductionProjectTypeStep: View {
    let projectTypes: [ProductionProjectKind]
    let selectedClientSegment: ProductionClientSegment?
    let selectedProjectType: ProductionProjectKind?
    let colorScheme: ColorScheme
    let onSelect: (ProductionProjectKind) -> Void

    var body: some View {
        LazyVStack(spacing: SkydownLayout.stackSpacingPill) {
            if let selectedClientSegment {
                ProductionSegmentInsightCard(
                    segment: selectedClientSegment,
                    colorScheme: colorScheme
                )
            }

            ForEach(projectTypes) { projectType in
                ProductionProjectTypeCard(
                    projectType: projectType,
                    isSelected: selectedProjectType == projectType,
                    colorScheme: colorScheme,
                    onSelect: { onSelect(projectType) }
                )
            }
        }
    }
}

private struct ProductionSegmentInsightCard: View {
    let segment: ProductionClientSegment
    let colorScheme: ColorScheme

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingPill) {
            Image(systemName: "sparkles")
                .font(.headline.weight(.bold))
                .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                .frame(width: 34, height: 34)
                .skydownCapsuleSurface(
                    colorScheme: colorScheme,
                    accent: AppColors.accentHighlight(for: colorScheme)
                )

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                Text("\(segment.badge)-Scope aktiv")
                    .font(AppTypography.bodyCaption)
                    .foregroundColor(AppColors.text(for: colorScheme))

                Text("Die naechsten Optionen, Brutto-Tagessaetze und Kontaktfelder sind auf diesen Kontext abgestimmt.")
                    .font(AppTypography.listMeta)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 8,
            shadowYOffset: 3
        )
    }
}

private struct ProductionProjectTypeCard: View {
    let projectType: ProductionProjectKind
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingRelaxed) {
                ProductionOptionIcon(
                    systemImage: projectType.systemImage,
                    isSelected: isSelected,
                    colorScheme: colorScheme
                )

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(projectType.title)
                            .font(AppTypography.cardTitle)
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .lineLimit(2)

                        Spacer(minLength: 10)

                        ProductionPriceBadge(
                            label: "Basis",
                            amount: projectType.basePrice,
                            isSelected: isSelected,
                            colorScheme: colorScheme
                        )
                    }

                    Text(projectType.subtitle)
                        .font(AppTypography.editorialCaption)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)

                    if isSelected {
                        ProductionSelectedSignal(
                            text: "Ausgewaehlter Produktionsrahmen",
                            colorScheme: colorScheme
                        )
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
            }
            .padding(SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .skydownPanelSurface(
                colorScheme: colorScheme,
                accent: isSelected ? AppColors.accentHighlight(for: colorScheme) : AppColors.accentMystic(for: colorScheme),
                cornerRadius: SkydownLayout.cardCornerRadius,
                shadowRadius: isSelected ? 13 : 8,
                shadowYOffset: isSelected ? 6 : 3
            )
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                        .padding(12)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

private struct ProductionShootDaysStep: View {
    let days: Int
    let range: ClosedRange<Int>
    let dayRate: Int
    let shootDaysPrice: Int
    let colorScheme: ColorScheme
    let onChange: (Int) -> Void

    private var sliderValue: Binding<Double> {
        Binding(
            get: { Double(days) },
            set: { value in
                let nextValue = Int(value.rounded())
                if nextValue != days {
                    SkydownHaptics.selection()
                }
                onChange(nextValue)
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHero) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(days)")
                        .font(.system(size: 72, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .contentTransition(.numericText())

                    Text(days == 1 ? "Drehtag" : "Drehtage")
                        .font(AppTypography.sectionHeadline)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))

                    Spacer(minLength: 0)
                }

                Slider(
                    value: sliderValue,
                    in: Double(range.lowerBound)...Double(range.upperBound),
                    step: 1
                )
                .tint(AppColors.accentHighlight(for: colorScheme))

                HStack {
                    Text("\(range.lowerBound)")
                    Spacer()
                    Text("\(range.upperBound)")
                }
                .font(AppTypography.listMeta)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

                ProductionDayRail(
                    days: days,
                    range: range,
                    colorScheme: colorScheme
                )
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

            HStack(spacing: SkydownLayout.stackSpacingPill) {
                SkydownPremiumIconAction(
                    systemImage: "minus",
                    tint: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    isEnabled: days > range.lowerBound,
                    accessibilityLabel: "Drehtage reduzieren",
                    action: { onChange(days - 1) }
                )

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                    Text(ProductionPriceFormatter.euro(dayRate))
                        .font(AppTypography.metricLabel)
                        .foregroundColor(AppColors.text(for: colorScheme))
                    Text("pro Drehtag · \(ProductionPricingDisclosure.vatIncludedShort)")
                        .font(AppTypography.listMeta)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingHairline) {
                    Text(ProductionPriceFormatter.euro(shootDaysPrice))
                        .font(AppTypography.metricLabel)
                        .foregroundColor(AppColors.accent(for: colorScheme))
                    Text("Drehkosten")
                        .font(AppTypography.listMeta)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }

                SkydownPremiumIconAction(
                    systemImage: "plus",
                    tint: AppColors.accentHighlight(for: colorScheme),
                    colorScheme: colorScheme,
                    isEnabled: days < range.upperBound,
                    accessibilityLabel: "Drehtage erhoehen",
                    action: { onChange(days + 1) }
                )
            }
            .padding(SkydownLayout.cardPadding)
            .skydownPanelSurface(
                colorScheme: colorScheme,
                accent: AppColors.accentMystic(for: colorScheme),
                cornerRadius: SkydownLayout.cardCornerRadius,
                shadowRadius: 8,
                shadowYOffset: 3
            )
        }
    }
}

private struct ProductionExtrasStep: View {
    let extras: [ProductionExtraOption]
    let selectedExtraIDs: Set<ProductionExtraOption.ID>
    let colorScheme: ColorScheme
    let onToggle: (ProductionExtraOption) -> Void

    var body: some View {
        LazyVStack(spacing: SkydownLayout.stackSpacingPill) {
            ForEach(extras) { extra in
                ProductionExtraCard(
                    extra: extra,
                    isSelected: selectedExtraIDs.contains(extra.id),
                    colorScheme: colorScheme,
                    onToggle: { onToggle(extra) }
                )
            }
        }
    }
}

private struct ProductionExtraCard: View {
    let extra: ProductionExtraOption
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingRelaxed) {
                ProductionOptionIcon(
                    systemImage: extra.systemImage,
                    isSelected: isSelected,
                    colorScheme: colorScheme
                )

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(extra.title)
                            .font(AppTypography.listTitle)
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .lineLimit(2)

                        Spacer(minLength: 10)

                        ProductionPriceBadge(
                            label: "Add-on",
                            amount: extra.price,
                            prefix: "+",
                            isSelected: isSelected,
                            colorScheme: colorScheme
                        )
                    }

                    Text(extra.detail)
                        .font(AppTypography.editorialCaption)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)

                    if isSelected {
                        ProductionSelectedSignal(
                            text: "Im Scope enthalten",
                            colorScheme: colorScheme
                        )
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(isSelected ? AppColors.accentHighlight(for: colorScheme) : AppColors.secondaryText(for: colorScheme).opacity(0.55))
                    .padding(.top, 2)
            }
            .padding(SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .skydownPanelSurface(
                colorScheme: colorScheme,
                accent: isSelected ? AppColors.accentHighlight(for: colorScheme) : AppColors.accentMystic(for: colorScheme),
                cornerRadius: SkydownLayout.cardCornerRadius,
                shadowRadius: isSelected ? 12 : 8,
                shadowYOffset: isSelected ? 5 : 3
            )
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

private struct ProductionPriceBadge: View {
    let label: String
    let amount: Int
    var prefix: String = ""
    let isSelected: Bool
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingHairline) {
            Text(label)
                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                .textCase(.uppercase)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            Text("\(prefix)\(ProductionPriceFormatter.euro(amount))")
                .font(AppTypography.bodyCaption)
                .foregroundColor(isSelected ? AppColors.accentHighlight(for: colorScheme) : AppColors.accent(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            Text(ProductionPricingDisclosure.vatIncludedShort)
                .font(.system(size: 8.2, weight: .semibold, design: .rounded))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.68)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                .fill(
                    AppColors.secondaryBackground(for: colorScheme)
                        .opacity(isSelected ? (colorScheme == .dark ? 0.52 : 0.74) : (colorScheme == .dark ? 0.34 : 0.56))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                .stroke(
                    (isSelected ? AppColors.accentHighlight(for: colorScheme) : AppColors.accent(for: colorScheme))
                        .opacity(isSelected ? 0.22 : 0.08),
                    lineWidth: 1
                )
        )
    }
}

private struct ProductionSelectedSignal: View {
    let text: String
    let colorScheme: ColorScheme

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingNano) {
            Image(systemName: "checkmark.seal.fill")
                .font(.caption.weight(.bold))
            Text(text)
                .font(AppTypography.listMeta)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        }
        .foregroundColor(AppColors.accentHighlight(for: colorScheme))
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.pillSoftRadius, style: .continuous)
                .fill(AppColors.accentHighlight(for: colorScheme).opacity(colorScheme == .dark ? 0.10 : 0.08))
        )
    }
}

private struct ProductionDayRail: View {
    let days: Int
    let range: ClosedRange<Int>
    let colorScheme: ColorScheme

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingNano) {
            ForEach(Array(range), id: \.self) { day in
                Capsule(style: .continuous)
                    .fill(
                        day <= days
                            ? AppColors.accentHighlight(for: colorScheme)
                            : AppColors.secondaryText(for: colorScheme).opacity(colorScheme == .dark ? 0.18 : 0.16)
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: day <= days ? 8 : 5)
                    .animation(SkydownMotion.emphasizedTransition, value: days)
            }
        }
        .frame(height: 12)
        .accessibilityHidden(true)
    }
}

private struct ProductionResultStep: View {
    let totalPrice: Int
    let breakdown: [ProductionQuoteLine]
    let selectedClientSegment: ProductionClientSegment?
    let selectedProjectType: ProductionProjectKind?
    let colorScheme: ColorScheme
    @State private var animatedTotal: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var priceAnimation: Animation {
        reduceMotion ? .linear(duration: 0.01) : SkydownMotion.priceCount
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    Image(systemName: selectedProjectType?.systemImage ?? "play.rectangle.fill")
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                        .frame(width: 36, height: 36)
                        .skydownCapsuleSurface(
                            colorScheme: colorScheme,
                            accent: AppColors.accentHighlight(for: colorScheme)
                        )

                    Text(selectedProjectType?.title ?? "Videoproduktion")
                        .font(AppTypography.listTitle)
                        .foregroundColor(AppColors.text(for: colorScheme))

                    Spacer(minLength: 8)

                    Text(selectedClientSegment?.badge ?? "Scope")
                        .font(AppTypography.listMeta)
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .skydownCapsuleSurface(
                            colorScheme: colorScheme,
                            accent: AppColors.accentMystic(for: colorScheme)
                        )
                }

                ProductionAnimatedPriceText(
                    value: animatedTotal,
                    colorScheme: colorScheme
                )
                .animation(priceAnimation, value: animatedTotal)

                ProductionMiniBadge(
                    text: ProductionPricingDisclosure.vatIncludedShort,
                    systemImage: "checkmark.seal.fill",
                    accent: AppColors.accentHighlight(for: colorScheme),
                    colorScheme: colorScheme
                )

                ProductionResultMetricStrip(
                    breakdown: breakdown,
                    colorScheme: colorScheme
                )

                Text("\(ProductionPricingDisclosure.grossEstimateDetail) Im kostenlosen Briefing kann der Scope bewusst schlanker oder hochwertiger geplant werden.")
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
                shadowRadius: 16,
                shadowYOffset: 7
            )
            .skydownLuminousSweep(
                cornerRadius: SkydownLayout.elevatedPanelRadius,
                accent: AppColors.accentHighlight(for: colorScheme),
                alpha: 0.14
            )

            ProductionBudgetComfortCard(colorScheme: colorScheme)

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                Text("Brutto-Preisaufschluesselung")
                    .font(AppTypography.cardTitle)
                    .foregroundColor(AppColors.text(for: colorScheme))

                VStack(spacing: SkydownLayout.stackSpacingPill) {
                    ForEach(breakdown) { line in
                        ProductionQuoteLineRow(
                            line: line,
                            colorScheme: colorScheme
                        )
                    }
                }
            }
            .padding(SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .skydownPanelSurface(
                colorScheme: colorScheme,
                accent: AppColors.accentMystic(for: colorScheme),
                cornerRadius: SkydownLayout.cardCornerRadius,
                shadowRadius: 9,
                shadowYOffset: 4
            )

            ProductionNextStepsCard(colorScheme: colorScheme)
        }
        .onAppear {
            animatedTotal = 0
            withAnimation(priceAnimation) {
                animatedTotal = Double(totalPrice)
            }
        }
        .onChange(of: totalPrice) { _, newValue in
            withAnimation(priceAnimation) {
                animatedTotal = Double(newValue)
            }
        }
    }
}

private struct ProductionBudgetComfortCard: View {
    let colorScheme: ColorScheme

    private let items: [(String, String)] = [
        ("Brutto", "Inkl. 19 % MwSt."),
        ("Richtwert", "Kein Fixangebot"),
        ("Briefing", "Kostenlos abstimmen"),
        ("Scope", "Budget feinjustieren")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            HStack(spacing: SkydownLayout.stackSpacingPill) {
                Image(systemName: "slider.horizontal.3")
                    .font(.headline.weight(.bold))
                    .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                    .frame(width: 34, height: 34)
                    .skydownCapsuleSurface(
                        colorScheme: colorScheme,
                        accent: AppColors.accentHighlight(for: colorScheme)
                    )

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                    Text("Budget bleibt formbar")
                        .font(AppTypography.cardTitle)
                        .foregroundColor(AppColors.text(for: colorScheme))
                    Text("Der Kalkulator startet das Gespraech. Final wird nach Aufwand, Location, Nutzungsrechten und Prioritaeten angepasst.")
                        .font(AppTypography.listMeta)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: SkydownLayout.stackSpacingMicro),
                    GridItem(.flexible(), spacing: SkydownLayout.stackSpacingMicro)
                ],
                alignment: .leading,
                spacing: SkydownLayout.stackSpacingMicro
            ) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(item.0)
                            .font(AppTypography.listMeta)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        Text(item.1)
                            .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .lineLimit(2)
                            .minimumScaleFactor(0.82)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                            .fill(AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.34 : 0.52))
                    )
                }
            }
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 8,
            shadowYOffset: 3
        )
    }
}

private struct ProductionNextStepsCard: View {
    let colorScheme: ColorScheme

    private let steps: [(String, String, String)] = [
        ("Briefing Check", "Wir pruefen Ziel, Timing und wichtigste Szenen.", "doc.text"),
        ("Finaler Scope", "Du bekommst eine klare Empfehlung fuer Dreh, Schnitt und Add-ons.", "slider.horizontal.3"),
        ("Terminplan", "Danach klaeren wir Verfuegbarkeit und naechste Schritte.", "calendar")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            Text("Was danach passiert")
                .font(AppTypography.cardTitle)
                .foregroundColor(AppColors.text(for: colorScheme))

            VStack(spacing: SkydownLayout.stackSpacingDense) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, item in
                    HStack(alignment: .top, spacing: SkydownLayout.stackSpacingPill) {
                        Image(systemName: item.2)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppColors.accentHighlight(for: colorScheme))
                            .frame(width: 30, height: 30)
                            .background(AppColors.secondaryBackground(for: colorScheme))
                            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous))

                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                            Text("\(index + 1). \(item.0)")
                                .font(AppTypography.bodyCaption)
                                .foregroundColor(AppColors.text(for: colorScheme))
                            Text(item.1)
                                .font(AppTypography.listMeta)
                                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 9,
            shadowYOffset: 4
        )
    }
}

private struct ProductionResultMetricStrip: View {
    let breakdown: [ProductionQuoteLine]
    let colorScheme: ColorScheme

    private var baseAmount: Int {
        breakdown.first { $0.kind == .base }?.amount ?? 0
    }

    private var shootAmount: Int {
        breakdown.first { $0.kind == .shootDays }?.amount ?? 0
    }

    private var extrasAmount: Int {
        breakdown.filter { $0.kind == .extra }.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingMicro) {
            ProductionResultMetric(
                title: "Basis",
                amount: baseAmount,
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme
            )
            ProductionResultMetric(
                title: "Dreh",
                amount: shootAmount,
                accent: AppColors.accentMystic(for: colorScheme),
                colorScheme: colorScheme
            )
            ProductionResultMetric(
                title: "Extras",
                amount: extrasAmount,
                accent: AppColors.accentHighlight(for: colorScheme),
                colorScheme: colorScheme
            )
        }
    }
}

private struct ProductionResultMetric: View {
    let title: String
    let amount: Int
    let accent: Color
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
            Text(title)
                .font(AppTypography.listMeta)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .lineLimit(1)

            Text(ProductionPriceFormatter.euro(amount))
                .font(.system(size: 13.2, weight: .semibold, design: .rounded))
                .foregroundColor(AppColors.text(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                .fill(AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.36 : 0.54))
        )
        .overlay(alignment: .topLeading) {
            Capsule(style: .continuous)
                .fill(accent.opacity(0.82))
                .frame(width: 22, height: 3)
                .padding(.leading, 10)
                .padding(.top, 7)
        }
    }
}

private struct ProductionLeadCaptureSheet: View {
    let quote: ProductionCalculatorLeadDraft
    @Binding var contactDraft: ProductionLeadContactDraft
    let colorScheme: ColorScheme
    let isSubmitting: Bool
    let submissionError: String?
    let onSubmit: (ProductionConsultationRequest) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var showsValidationMessage = false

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

                        HStack(spacing: SkydownLayout.stackSpacingMicro) {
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
                            .transition(.opacity.combined(with: .move(edge: .top)))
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
            .background(
                AppColors.screenGradient(
                    for: colorScheme,
                    secondaryAccent: AppColors.accentHighlight(for: colorScheme)
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Anfrage")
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

    private func submit() {
        guard !isSubmitting else { return }

        guard contactDraft.canSubmit else {
            withAnimation(SkydownMotion.statusTransition) {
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

private struct ProductionInlineStatusMessage: View {
    let message: String
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingMicro) {
            Image(systemName: systemImage)
                .font(.footnote.weight(.bold))
                .foregroundColor(tint)
                .padding(.top, 1)

            Text(message)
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

private struct ProductionLeadSummaryMetric: View {
    let title: String
    let value: String
    let accent: Color
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
            Text(title)
                .font(AppTypography.listMeta)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            Text(value)
                .font(.system(size: 13.2, weight: .semibold, design: .rounded))
                .foregroundColor(AppColors.text(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                .fill(AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.36 : 0.54))
        )
        .overlay(alignment: .topLeading) {
            Capsule(style: .continuous)
                .fill(accent.opacity(0.82))
                .frame(width: 22, height: 3)
                .padding(.leading, 10)
                .padding(.top, 7)
        }
    }
}

private struct ProductionLeadField: View {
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

private struct ProductionLeadMessageField: View {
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
                .frame(minHeight: 118)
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

private struct ProductionConsentToggle: View {
    @Binding var isOn: Bool
    let colorScheme: ColorScheme

    var body: some View {
        Button {
            SkydownHaptics.selection()
            withAnimation(SkydownMotion.emphasizedTransition) {
                isOn.toggle()
            }
        } label: {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingPill) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(isOn ? AppColors.accentHighlight(for: colorScheme) : AppColors.secondaryText(for: colorScheme))

                Text("Ich bin einverstanden, dass Skydown meine Angaben zur Bearbeitung dieser Anfrage nutzt und mich dazu kontaktiert.")
                    .font(AppTypography.editorialCaption)
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.42 : 0.62))
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                    .stroke(
                        (isOn ? AppColors.accentHighlight(for: colorScheme) : AppColors.accent(for: colorScheme))
                            .opacity(isOn ? 0.24 : 0.10),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}

private struct ProductionQuoteLineRow: View {
    let line: ProductionQuoteLine
    let colorScheme: ColorScheme

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingPill) {
            Image(systemName: iconName)
                .font(.subheadline.weight(.bold))
                .foregroundColor(iconColor)
                .frame(width: 30, height: 30)
                .background(AppColors.secondaryBackground(for: colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous))

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                Text(line.title)
                    .font(AppTypography.bodyCaption)
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .lineLimit(2)

                Text(line.detail)
                    .font(AppTypography.listMeta)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .lineLimit(2)
            }

            Spacer(minLength: 10)

            Text(ProductionPriceFormatter.euro(line.amount))
                .font(AppTypography.bodyCaption)
                .foregroundColor(AppColors.text(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        }
    }

    private var iconName: String {
        switch line.kind {
        case .base:
            return "play.square.stack"
        case .shootDays:
            return "calendar"
        case .extra:
            return "plus"
        }
    }

    private var iconColor: Color {
        switch line.kind {
        case .base:
            return AppColors.accent(for: colorScheme)
        case .shootDays:
            return AppColors.accentMystic(for: colorScheme)
        case .extra:
            return AppColors.accentHighlight(for: colorScheme)
        }
    }
}

private struct ProductionOptionIcon: View {
    let systemImage: String
    let isSelected: Bool
    let colorScheme: ColorScheme

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 18, weight: .bold))
            .foregroundColor(isSelected ? .white : AppColors.accent(for: colorScheme))
            .frame(width: 44, height: 44)
            .background(
                Group {
                    if isSelected {
                        LinearGradient(
                            colors: [
                                AppColors.accent(for: colorScheme),
                                AppColors.accentHighlight(for: colorScheme)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        AppColors.secondaryBackground(for: colorScheme)
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
    }
}

private struct ProductionAnimatedPriceText: View, Animatable {
    var value: Double
    let colorScheme: ColorScheme

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text(ProductionPriceFormatter.euro(Int(value.rounded())))
            .font(.system(size: 44, weight: .bold, design: .rounded))
            .foregroundColor(AppColors.text(for: colorScheme))
            .lineLimit(1)
            .minimumScaleFactor(0.68)
            .contentTransition(.numericText())
    }
}

private struct ProductionCalculatorStickyCTA: View {
    let step: ProductionCalculatorStep
    let price: Int
    let canAdvance: Bool
    let colorScheme: ColorScheme
    let onBack: () -> Void
    let onPrimary: () -> Void

    var body: some View {
        VStack(spacing: SkydownLayout.stackSpacingPill) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                    Text(step == .clientSegment ? "Start" : (step == .result ? "Brutto-Richtwert" : "Live-Bruttowert"))
                        .font(AppTypography.listMeta)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    Text(step == .clientSegment ? "Business oder privat" : ProductionPriceFormatter.euro(price))
                        .font(AppTypography.metricLabel)
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .contentTransition(.numericText())
                    if step != .clientSegment {
                        Text(ProductionPricingDisclosure.vatIncludedShort)
                            .font(AppTypography.listMeta)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                }

                Spacer(minLength: 12)

                if step != .clientSegment {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.headline.weight(.bold))
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .frame(width: 48, height: 48)
                            .background(AppColors.secondaryBackground(for: colorScheme))
                            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .skydownTactileAction()
                    .accessibilityLabel("Zurueck")
                }
            }

            SkydownBrandActionButton(
                title: step.primaryActionTitle,
                systemImage: step == .result ? "calendar.badge.plus" : "arrow.right",
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                isEnabled: canAdvance,
                font: .headline.weight(.semibold),
                cornerRadius: SkydownLayout.messageBubbleRadius,
                verticalPadding: 16,
                action: onPrimary
            )
        }
        .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
        .padding(.top, SkydownLayout.stackSpacingRelaxed)
        .padding(.bottom, SkydownLayout.stackSpacingRelaxed)
        .background(
            AppColors.cardBackground(for: colorScheme)
                .opacity(colorScheme == .dark ? 0.92 : 0.96)
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(AppColors.accent(for: colorScheme).opacity(0.10))
                .frame(height: 1)
        }
    }
}

struct ProductionCalculatorEntryCard: View {
    let colorScheme: ColorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var entryLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed))
            : AnyLayout(HStackLayout(alignment: .center, spacing: SkydownLayout.stackSpacingRelaxed))
    }

    private var metricsLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro))
            : AnyLayout(HStackLayout(spacing: SkydownLayout.stackSpacingMicro))
    }

    var body: some View {
        entryLayout {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                HStack(spacing: SkydownLayout.stackSpacingMicro) {
                    Image(systemName: "wand.and.stars")
                        .font(.caption.weight(.bold))
                    Text(AppLocalized.text("production.entry.eyebrow", fallback: "Produktionsbudget"))
                        .font(AppTypography.sectionEyebrow)
                        .textCase(.uppercase)
                }
                .foregroundColor(AppColors.accentHighlight(for: colorScheme))

                Text(AppLocalized.text("production.entry.title", fallback: "Videoproduktion kalkulieren"))
                    .font(AppTypography.cardTitle)
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)

                Text(AppLocalized.text("production.entry.body", fallback: "Budget für Business-Videos und private Momente. Kostenloses Briefing inklusive."))
                    .font(AppTypography.editorialCaption)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)

                metricsLayout {
                    ProductionCalculatorEntryPill(
                        text: String(format: AppLocalized.text("production.entry.from", fallback: "ab %@"), ProductionPriceFormatter.euro(ProductionCalculatorCatalog.minimumEstimatedTotal)),
                        colorScheme: colorScheme
                    )
                    ProductionCalculatorEntryPill(
                        text: String(format: AppLocalized.text("production.entry.vat", fallback: "inkl. %d %% MwSt."), ProductionPricingDisclosure.vatRatePercent),
                        colorScheme: colorScheme
                    )
                    ProductionCalculatorEntryPill(
                        text: AppLocalized.text("production.entry.steps", fallback: "5 Schritte"),
                        colorScheme: colorScheme
                    )
                }
            }

            if !dynamicTypeSize.isAccessibilitySize {
                Spacer(minLength: 10)
            }

            Image(systemName: "arrow.up.right")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
                .frame(width: 46, height: 46)
                .background(
                    LinearGradient(
                        colors: [
                            AppColors.accent(for: colorScheme),
                            AppColors.accentHighlight(for: colorScheme)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
                .shadow(
                    color: AppColors.accentHighlight(for: colorScheme).opacity(colorScheme == .dark ? 0.26 : 0.18),
                    radius: 10,
                    y: 4
                )
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 11,
            shadowYOffset: 5
        )
        .skydownLuminousSweep(
            cornerRadius: SkydownLayout.cardCornerRadius,
            accent: AppColors.accentHighlight(for: colorScheme),
            alpha: 0.10
        )
    }
}

private struct ProductionCalculatorEntryPill: View {
    let text: String
    let colorScheme: ColorScheme

    var body: some View {
        Text(text)
            .font(AppTypography.listMeta)
            .foregroundColor(AppColors.text(for: colorScheme))
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .skydownCapsuleSurface(
                colorScheme: colorScheme,
                accent: AppColors.accentMystic(for: colorScheme)
            )
    }
}

@MainActor
private enum ProductionCalculatorPreviewFactory {
    static func resultViewModel() -> ProductionCalculatorViewModel {
        let viewModel = ProductionCalculatorViewModel(
            initialProjectType: .imageFilm,
            initialShootDays: 2,
            initialSelectedExtraIDs: ["drone", "social_cuts"]
        )
        viewModel.currentStep = .result
        return viewModel
    }
}

#Preview("Produktionskalkulator") {
    NavigationStack {
        ProductionCalculatorView()
    }
}

#Preview("Produktionskalkulator Ergebnis") {
    NavigationStack {
        ProductionCalculatorView(
            viewModel: ProductionCalculatorPreviewFactory.resultViewModel()
        )
    }
}
