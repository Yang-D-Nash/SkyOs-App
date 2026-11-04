import SwiftUI

/// Navigation only: content ownership and mutations remain in the artist feature.
struct NicmaProfileSwitcher: View {
    let selectedProfile: String
    let isEditing: Bool
    let colorScheme: ColorScheme
    let onSelect: (String) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var availableWidth: CGFloat = 320

    private let profiles = ["NICMA MUSIC", "NICMA STUDIO"]

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            if typeSize >= .xxLarge || availableWidth < 320 {
                ForEach(profiles, id: \.self) { profile in
                    let selected = selectedProfile.caseInsensitiveCompare(profile) == .orderedSame
                    Button {
                        guard !selected, !isEditing else { return }
                        SkydownHaptics.selection()
                        onSelect(profile)
                    } label: {
                        HStack(spacing: 12) {
                            Label(profileTitle(profile),
                                  systemImage: profile == "NICMA MUSIC" ? "music.note" : "slider.horizontal.3")
                                .font(AppTypography.buttonLabel)
                            Spacer(minLength: 0)
                            if selected {
                                Image(systemName: "checkmark.circle.fill").accessibilityHidden(true)
                            }
                        }
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                        .padding(12)
                        .background(AppColors.secondaryBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 16))
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(AppColors.accentMystic(for: colorScheme).opacity(selected ? 0.65 : 0.12), lineWidth: selected ? 2 : 1)
                        }
                    }
                    .buttonStyle(.plain)
                    .skydownTactileAction()
                    .disabled(isEditing)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityIdentifier("nicma.profile.\(profile.replacingOccurrences(of: " ", with: "_").lowercased())")
                }
            } else {
                Picker("NICMA", selection: Binding(get: { selectedProfile }, set: { profile in
                    guard !isEditing, selectedProfile.caseInsensitiveCompare(profile) != .orderedSame else { return }
                    SkydownHaptics.selection()
                    onSelect(profile)
                })) {
                    ForEach(profiles, id: \.self) { profile in
                        Text(profileTitle(profile)).tag(profile)
                    }
                }
                .pickerStyle(.segmented).disabled(isEditing)
                .accessibilityIdentifier("nicma.profile.selection")
            }
            if isEditing {
                Text(AppLocalized.text("studio.profile.editing", fallback: "Save or discard your changes before switching."))
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
        .animation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion), value: selectedProfile)
    }

    private func profileTitle(_ profile: String) -> String {
        profile == "NICMA MUSIC" ? AppLocalized.text("home.utility.music", fallback: "Music")
            : AppLocalized.text("music.hub.status.studio_title", fallback: "Studio")
    }
}
