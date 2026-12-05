import SwiftUI

/// Rundes Vorschaubild einer freigegebenen Person, sonst Initialen.
struct AIPersonaAvatar: View {
    let previewData: Data?
    let name: String
    var size: CGFloat = 28
    let accent: Color

    var body: some View {
        Group {
            if let previewData, let image = UIImage(data: previewData) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Text(initials).font(.inter(.caption2).weight(.bold)).foregroundStyle(accent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(accent.opacity(0.16))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(accent.opacity(0.35), lineWidth: 1))
        .accessibilityHidden(true)
    }

    private var initials: String {
        name.split(separator: " ").prefix(2).compactMap { $0.first.map(String.init) }.joined().uppercased()
    }
}

/// Eine Person als Chip: Vorschaubild und Name in einer Zeile.
struct AIPersonaChip: View {
    let persona: AIPersona
    let isSelected: Bool
    let accent: Color
    let colorScheme: ColorScheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                AIPersonaAvatar(previewData: persona.previewData, name: persona.displayName, size: 26, accent: accent)
                Text(persona.displayName).font(.inter(.caption).weight(.semibold)).lineLimit(1).fixedSize()
                if isSelected {
                    Image(systemName: "checkmark").font(.caption2.weight(.bold)).accessibilityHidden(true)
                }
            }
            .foregroundStyle(isSelected ? accent : AppColors.text(for: colorScheme))
            .padding(.leading, 4).padding(.trailing, 12).padding(.vertical, 4)
            .background(Capsule().fill(accent.opacity(isSelected ? 0.18 : 0.07)))
            .overlay(Capsule().stroke(accent.opacity(isSelected ? 0.6 : 0.2), lineWidth: 1))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .frame(minHeight: 44)
        .accessibilityLabel(persona.displayName)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Bild-Composer: optionale Person aus der freigegebenen Auswahl. Ohne freigegebene Person unsichtbar.
struct AIPersonaPickerSection: View {
    @ObservedObject var store: AIPersonaSelectionStore
    let draft: String
    let accent: Color
    let colorScheme: ColorScheme
    let isDisabled: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            // Frisch laden, damit eine gerade erteilte Freigabe ohne Neustart erscheint.
            .task { await store.reload() }
    }

    @ViewBuilder
    private var content: some View {
        if store.hasPersonas || store.errorMessage != nil {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                PremiumPromptSectionHeader(
                    title: AppLocalized.text("ai.persona.section.title", fallback: "Person"),
                    footnote: AppLocalized.text("ai.persona.section.footnote", fallback: "Optional. Beschreibe nur die Szene, das Gesicht kommt aus der freigegebenen Referenz."),
                    accent: accent, colorScheme: colorScheme
                )
                AIPersonaSuggestionRow(store: store, draft: draft, accent: accent, colorScheme: colorScheme)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: SkydownLayout.stackSpacingMicro) {
                        noPersonaChip
                        ForEach(store.personas) { persona in
                            AIPersonaChip(persona: persona, isSelected: store.selectedID == persona.id,
                                          accent: accent, colorScheme: colorScheme) {
                                store.select(store.selectedID == persona.id ? nil : persona)
                            }
                        }
                    }
                }
                if let error = store.errorMessage {
                    Text(error).font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .disabled(isDisabled)
            .accessibilityIdentifier("ai.persona.picker")
        }
    }

    private var noPersonaChip: some View {
        Button { store.select(nil) } label: {
            Image(systemName: "person.crop.circle.badge.xmark")
                .font(.body.weight(.semibold))
                .foregroundStyle(store.selectedID == nil ? accent : AppColors.secondaryText(for: colorScheme))
                .frame(width: 44, height: 44)
                .background(Circle().fill(accent.opacity(store.selectedID == nil ? 0.18 : 0.06)))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .help(AppLocalized.text("ai.persona.none", fallback: "Ohne Person"))
        .accessibilityLabel(AppLocalized.text("ai.persona.none", fallback: "Ohne Person"))
        .accessibilityAddTraits(store.selectedID == nil ? .isSelected : [])
    }
}

/// Erkennt einen Namen im Entwurf und fragt nach. Ein Treffer: diese Person vorschlagen. Mehrere: wählen lassen.
struct AIPersonaSuggestionRow: View {
    @ObservedObject var store: AIPersonaSelectionStore
    let draft: String
    let accent: Color
    let colorScheme: ColorScheme

    var body: some View {
        let candidates = store.suggestions(for: draft)
        if !candidates.isEmpty {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: candidates.count == 1 ? "person.crop.circle.badge.questionmark" : "person.2.circle")
                    .font(.body.weight(.semibold)).foregroundStyle(accent)
                    .help(candidates.count == 1
                          ? AppLocalized.text("ai.persona.suggest.one", fallback: "Meinst du diese Person?")
                          : AppLocalized.text("ai.persona.suggest.many", fallback: "Wen meinst du?"))
                    .accessibilityLabel(candidates.count == 1
                          ? AppLocalized.text("ai.persona.suggest.one", fallback: "Meinst du diese Person?")
                          : AppLocalized.text("ai.persona.suggest.many", fallback: "Wen meinst du?"))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: SkydownLayout.stackSpacingMicro) {
                        ForEach(candidates) { persona in
                            AIPersonaChip(persona: persona, isSelected: false, accent: accent, colorScheme: colorScheme) {
                                store.select(persona)
                            }
                        }
                    }
                }
                Button { store.dismissSuggestions(for: draft) } label: {
                    Image(systemName: "xmark").font(.caption.weight(.bold))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme)).frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .help(AppLocalized.text("ai.persona.suggest.dismiss", fallback: "Ohne Person weiter"))
                .accessibilityLabel(AppLocalized.text("ai.persona.suggest.dismiss", fallback: "Ohne Person weiter"))
            }
            .accessibilityIdentifier("ai.persona.suggestion")
        }
    }
}

/// Hauptchat: zeigt bei Bildwunsch die gewählte Person (mit Entfernen) oder einen Namensvorschlag.
struct AIPersonaInlineBar: View {
    @ObservedObject var store: AIPersonaSelectionStore
    let draft: String
    let colorScheme: ColorScheme

    var body: some View {
        let accent = AppColors.accentMystic(for: colorScheme)
        if let selected = store.selected {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                AIPersonaChip(persona: selected, isSelected: true, accent: accent, colorScheme: colorScheme) {
                    store.select(nil)
                }
                .accessibilityHint(AppLocalized.text("ai.persona.remove_hint", fallback: "Tippen, um ohne Person zu erstellen"))
                Spacer(minLength: 0)
            }
        } else {
            AIPersonaSuggestionRow(store: store, draft: draft, accent: accent, colorScheme: colorScheme)
        }
    }
}
