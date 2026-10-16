import SwiftUI

/// Navigation only: content ownership and mutations remain in the artist feature.
struct NicmaProfileSwitcher: View {
    let selectedProfile: String
    let isEditing: Bool
    let colorScheme: ColorScheme
    let onSelect: (String) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let profiles = ["NICMA MUSIC", "NICMA STUDIO"]

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            SkydownActionGroup {
                ForEach(profiles, id: \.self) { profile in
                    let selected = selectedProfile.caseInsensitiveCompare(profile) == .orderedSame
                    Button {
                        guard !selected, !isEditing else { return }
                        SkydownHaptics.selection()
                        onSelect(profile)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Label(profile == "NICMA MUSIC" ? "Musik & Künstler" : "Studio & Leistungen",
                                  systemImage: profile == "NICMA MUSIC" ? "music.note" : "slider.horizontal.3")
                                .font(AppTypography.buttonLabel)
                            Text(profile == "NICMA MUSIC" ? "Releases und Künstlerprofil" : "Recording, Mixing und Mastering")
                                .font(AppTypography.bodyCaption)
                            if selected {
                                Label("Ausgewählt", systemImage: "checkmark.circle.fill")
                                    .font(.caption)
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
            }
            if isEditing {
                Text("Speichere oder verwerfe zuerst deine Änderungen, bevor du den Bereich wechselst.")
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .animation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion), value: selectedProfile)
    }
}
