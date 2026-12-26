import SwiftUI

struct ProfileGalleryPreviewTarget: Identifiable {
    let id = UUID()
    let items: [ProfileGalleryItem]
    let initialPage: Int
    let sourceID: String?

    init(item: ProfileGalleryItem, gallery: [ProfileGalleryItem]) {
        sourceID = item.id.map(SkydownHeroSourceID.profileGallery)
        if let index = gallery.firstIndex(where: { entry in
            if let itemID = item.id { return entry.id == itemID }
            return entry.id == nil && entry.mediaURL == item.mediaURL
        }) {
            items = gallery
            initialPage = index
        } else {
            items = [item]
            initialPage = 0
        }
    }
}

struct ProfileGalleryMediaViewerSheet: View {
    let target: ProfileGalleryPreviewTarget
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss
    @State private var page: Int

    init(target: ProfileGalleryPreviewTarget) {
        self.target = target
        _page = State(initialValue: target.initialPage)
    }

    var body: some View {
        let item = target.items[page]
        ZStack {
            Color.black.ignoresSafeArea()
            TabView(selection: $page) {
                ForEach(target.items.indices, id: \.self) { index in
                    ProfileGalleryImagePage(item: target.items[index]).tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .safeAreaInset(edge: .top, spacing: SkydownLayout.stackSpacingNone) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                    Text(item.title).font(AppTypography.sectionHeadline)
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                        .fixedSize(horizontal: false, vertical: true)
                    if let caption = item.caption, !caption.isEmpty {
                        Text(caption).font(AppTypography.bodyCaption).foregroundStyle(.white.opacity(0.85))
                            .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if target.items.count > 1 {
                        Text("\(page + 1) / \(target.items.count)").font(.inter(.caption).monospacedDigit())
                    }
                }
                .foregroundStyle(.white)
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
}

private struct ProfileGalleryImagePage: View {
    let item: ProfileGalleryItem
    @State private var loadAttempt = 0

    private var imageURL: URL? {
        let value = item.mediaURL.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : URL(string: value)
    }

    var body: some View {
        if let imageURL {
            AsyncImage(url: imageURL) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(SkydownLayout.cardPadding)
                        .accessibilityLabel(item.title)
                } else if phase.error != nil {
                    imageLoadError
                } else {
                    SkydownStatePanel(
                        title: AppLocalized.text("profile.a11y.preview_loading", fallback: "Loading preview"),
                        message: AppLocalized.text("profile.gallery.loading", fallback: "Loading the image preview."),
                        colorScheme: .dark, isLoading: true
                    ).padding()
                }
            }.id(loadAttempt)
        } else {
            imageLoadError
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
