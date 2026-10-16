import SwiftUI

struct VideoEquipmentDetailSheet: View {
    let item: SkydownVideoEquipmentItem
    let colorScheme: ColorScheme
    @Environment(\.dismiss) private var dismiss

    private var imageURL: URL? {
        guard let value = item.imageURLString, !value.isEmpty else { return nil }
        return URL(string: value)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                    if let imageURL {
                        AsyncImage(url: imageURL) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFit()
                            default:
                                Rectangle()
                                    .fill(AppColors.secondaryBackground(for: colorScheme))
                                    .overlay {
                                        Image(systemName: "camera.metering.spot")
                                            .font(.title2.weight(.bold))
                                            .foregroundColor(AppColors.accent(for: colorScheme))
                                    }
                            }
                        }
                        .frame(height: 220)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
                        .accessibilityHidden(true)
                    }
                    SkydownScreenHeading(title: item.title, colorScheme: colorScheme)
                    Text(item.detail)
                        .font(AppTypography.body)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.top, SkydownLayout.cardPadding)
                .padding(.bottom, 28)
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .video))
            .navigationTitle(AppLocalized.text("videohub.equipment.nav_title", fallback: "Equipment"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.done", fallback: "Fertig"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .subheadline.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: { dismiss() }
                    )
                    .skydownInteractiveFeedback()
                }
            }
        }
    }
}
