import SwiftUI

struct ProfileGalleryPreviewTarget: Identifiable {
    let id = UUID()
    let item: ProfileGalleryItem
}

struct ProfileGalleryMediaViewerSheet: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let item: ProfileGalleryItem
    @Environment(\.dismiss) private var dismiss
    @State private var loadAttempt = 0

    private var imageURL: URL? {
        guard !item.mediaURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return URL(string: item.mediaURL)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let imageURL {
                AsyncImage(url: imageURL) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding(SkydownLayout.cardPadding)
                    } else if phase.error != nil {
                        imageLoadError
                    } else {
                        SkydownStatePanel(
                            title: AppLocalized.text("common.loading", fallback: "Loading"),
                            message: AppLocalized.text("profile.gallery.loading", fallback: "Loading the image preview."),
                            colorScheme: .dark, isLoading: true
                        )
                        .padding()
                    }
                }
                .id(loadAttempt)
            } else {
                imageLoadError
            }
        }
        .safeAreaInset(edge: .top, spacing: SkydownLayout.stackSpacingNone) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                    Text(item.title)
                        .font(AppTypography.sectionHeadline)
                        .foregroundStyle(.white)
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                        .fixedSize(horizontal: false, vertical: true)
                    if let caption = item.caption, !caption.isEmpty {
                        Text(caption)
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(.white.opacity(0.85))
                            .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SkydownPremiumIconAction(
                    systemImage: "xmark", tint: .white, colorScheme: .dark,
                    size: SkydownLayout.minimumTouchTarget,
                    accessibilityLabel: AppLocalized.text("common.close", fallback: "Close"),
                    action: { dismiss() }
                )
                .accessibilityIdentifier("profile.gallery.viewer.close")
            }
            .padding(SkydownLayout.cardPadding)
            .background(Color.black)
        }
    }

    private var imageLoadError: some View {
        ScrollView {
        VStack(spacing: SkydownLayout.stackSpacingPill) {
            SkydownStatePanel(
                title: AppLocalized.text("profile.gallery.load_failed", fallback: "Image could not be loaded."),
                message: AppLocalized.text("profile.gallery.retry_hint", fallback: "Check your connection and try again. Your gallery is unchanged."),
                colorScheme: .dark, systemImage: "photo", tone: .error
            )
            .accessibilityIdentifier("profile.gallery.viewer.error")
            if imageURL != nil {
                Button(AppLocalized.text("videohub.library.retry", fallback: "Try again")) {
                    loadAttempt += 1
                }
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .accessibilityIdentifier("profile.gallery.viewer.retry")
            }
        }
        .foregroundColor(.white)
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity)
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
