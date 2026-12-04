import Observation
import SwiftUI

/// Genau ein „Fertig“ über der Tastatur: App-Hülle, Tab-Ansicht, Screens und Felder melden sich an,
/// sichtbar ist nur der zuletzt angemeldete (ein fokussiertes Feld oder ein Sheet gewinnt, beim Schließen
/// übernimmt wieder der vorherige). Vorher stapelten sich bis zu drei Knöpfe (Owner 04.12.: „2 mal Fertig“).
@MainActor
@Observable
final class SkydownKeyboardDoneOwner {
    static let shared = SkydownKeyboardDoneOwner()
    private(set) var stack: [UUID] = []

    func claim(_ id: UUID) {
        stack.removeAll { $0 == id }
        stack.append(id)
    }

    func release(_ id: UUID) {
        stack.removeAll { $0 == id }
    }

    func owns(_ id: UUID) -> Bool { stack.last == id }
}

/// Meldet die Ansicht an, solange `isActive` gilt, und zeigt „Fertig“ nur als Besitzer.
/// Ab iOS 26 liegt der Knopf schlicht im System-Glas (keine eigene Kapsel im Glas = keine Doppelkante).
struct SkydownKeyboardDoneClaim: ViewModifier {
    let isActive: Bool
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @State private var id = UUID()
    private var owner: SkydownKeyboardDoneOwner { .shared }

    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    if isActive && owner.owns(id) {
                        Spacer()
                        doneButton
                    }
                }
            }
            .onAppear { if isActive { owner.claim(id) } }
            .onDisappear { owner.release(id) }
            .onChange(of: isActive) { _, active in
                if active { owner.claim(id) } else { owner.release(id) }
            }
    }

    @ViewBuilder
    private var doneButton: some View {
        let title = AppLocalized.text("common.done", fallback: "Fertig")
        if #available(iOS 26.0, *) {
            Button(title, action: action)
                .fontWeight(.semibold)
                .tint(AppColors.accent(for: colorScheme))
        } else {
            SkydownBrandActionButton(
                title: title,
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                role: .muted,
                font: .inter(.subheadline).weight(.semibold),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: SkydownLayout.stackSpacingMicro,
                expandToFullWidth: false,
                action: action
            )
        }
    }
}
