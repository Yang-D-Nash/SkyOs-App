import SwiftUI

/// Supplied saved facts and an explicitly separate draft. No writable progress steps.
struct FulfillmentJourneyCard: View {
    let presentation: FulfillmentJourneyPresentation
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(AppLocalized.text("fulfillment.journey.title", fallback: "Fulfillment at a glance"))
                .font(AppTypography.sectionHeadline).accessibilityAddTraits(.isHeader)
            ForEach(FulfillmentJourneyPresentation.stages, id: \.self) { stage in
                let cue = presentation.cue(for: stage)
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: cue == .saved ? "checkmark.circle.fill" : cue == .draft ? "pencil.circle" : "circle")
                        .foregroundStyle(cue == .neutral ? AppColors.secondaryText(for: scheme) : AppColors.accent(for: scheme))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppLocalized.text("fulfillment.journey.stage.\(stage)", fallback: stage)).font(AppTypography.listTitle)
                        if cue != .neutral {
                            Text(AppLocalized.text("fulfillment.journey.cue.\(cue.rawValue)", fallback: cue.rawValue))
                                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
                        }
                    }
                }
                .accessibilityElement(children: .combine)
            }
            Text(AppLocalized.text("fulfillment.journey.hint.\(presentation.guidance)", fallback: "Check the saved status before proceeding."))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .skydownPanelSurface(colorScheme: scheme, appearance: .quiet)
    }
}
