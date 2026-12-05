import SwiftUI

struct ProfileGalleryEmptyState: View {
    let canEdit: Bool
    let colorScheme: ColorScheme

    // Ohne Box und Icon-Kachel: Satz statt verschachtelter Karte (Premium-Audit 04.12.).
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Text(AppLocalized.text("state.gallery.empty.title", fallback: "No images yet"))
                .font(.inter(.body).weight(.semibold))
                .foregroundStyle(AppColors.text(for: colorScheme))
            Text(canEdit
                ? AppLocalized.text("state.gallery.empty.owner", fallback: "Use the upload action above to add your first images.")
                : AppLocalized.text("state.gallery.empty.visitor", fallback: "Images will appear here once added to this profile."))
                .font(.inter(.subheadline))
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct ProfileMediaGridTile: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let item: ProfileGalleryItem
    let colorScheme: ColorScheme
    var canDelete: Bool = false
    let onOpen: () -> Void
    var onDelete: (() -> Void)?

    private var thumbnailURL: URL? {
        let candidate = item.thumbnailURL?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let raw = candidate.isEmpty ? item.mediaURL : candidate
        return raw.isEmpty ? nil : URL(string: raw)
    }

    private var thumbnail: some View {
        GeometryReader { proxy in
            ZStack {
                AppColors.secondaryBackground(for: colorScheme)
                Image(systemName: item.mediaType.systemImage)
                    .font(.title2.weight(.medium))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                if item.mediaType == .image,
                   let url = thumbnailURL {
                    AsyncImage(url: url) { phase in
                        if let image = phase.image { image.resizable().scaledToFill() }
                        else if phase.error != nil {
                            VStack(spacing: 8) {
                                Image(systemName: "photo")
                                Text(AppLocalized.text("profile.profile_gallery_grid.preview_not_loaded", fallback: "Vorschau nicht geladen")).font(.inter(.caption))
                                Text(AppLocalized.text("landing.home.tap", fallback: "Tippen zum Öffnen")).font(.inter(.caption2))
                            }.multilineTextAlignment(.center).padding(12)
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(AppColors.secondaryBackground(for: colorScheme))
                        }
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder private var heroThumbnail: some View {
        if let id = item.id {
            thumbnail.skydownHeroSource(SkydownHeroSourceID.profileGallery(id))
        } else {
            thumbnail
        }
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNone) {
                    if dynamicTypeSize.isAccessibilitySize {
                        heroThumbnail.frame(height: 200)
                    } else {
                        heroThumbnail.aspectRatio(1, contentMode: .fit)
                    }
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                        Text(item.title)
                            .font(AppTypography.cardTitle)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                            .fixedSize(horizontal: false, vertical: true)
                        if let caption = item.caption, !caption.isEmpty {
                            Text(caption)
                                .font(AppTypography.bodyCaption)
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(SkydownLayout.inlineSurfacePadding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(AppColors.cardBackground(for: colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                        .stroke(AppColors.secondaryText(for: colorScheme).opacity(0.14), lineWidth: 1)
                }
            }
            .buttonStyle(SkydownTactileButtonStyle())
            .accessibilityLabel(item.title)
            .accessibilityHint(AppLocalized.text("profile.profile_gallery_grid.opens_the_image_preview", fallback: "Öffnet die Bildvorschau. Ein Ladefehler verändert die Galerie nicht."))
            .accessibilityIdentifier("profile.gallery.item.\(item.id ?? "unknown")")

            if canDelete, let onDelete {
                SkydownPremiumIconAction(
                    systemImage: "trash.fill", tint: AppColors.error(for: colorScheme),
                    colorScheme: colorScheme, size: SkydownLayout.minimumTouchTarget,
                    accessibilityLabel: AppLocalized.text("profile.gallery.delete", fallback: "Delete media"),
                    action: onDelete
                )
                .padding(SkydownLayout.stackSpacingMicro)
                .accessibilityIdentifier("profile.gallery.delete.\(item.id ?? "unknown")")
            }
        }
    }
}
