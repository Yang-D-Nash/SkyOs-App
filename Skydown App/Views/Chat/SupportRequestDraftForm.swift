import SwiftUI
import UIKit

/// This form only edits the parent's draft; the parent owns idempotency and confirmed completion.
struct SupportRequestDraftForm: View {
    @Binding var title: String
    @Binding var details: String
    @Binding var wantsLive: Bool
    let busy: Bool
    let error: String?
    let onSend: () -> Void
    let onClose: () -> Void
    @Environment(\.colorScheme) private var scheme
    private var valid: Bool {
        ChatDraftEligibility.support(title: title, details: details, busy: busy)
    }
    var body: some View {
        NavigationStack {
            Form {
                SkydownWorldSectionHeader(colorScheme: scheme, section: "Support", title: "Support anfragen",
                    message: "Beschreibe kurz, wobei du Hilfe brauchst. Bitte keine Passwörter oder Zahlungsdaten senden.",
                    world: .connection) { EmptyView() }
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                Section("Dein Anliegen") {
                    SkydownTextInput(title: "Worum geht es?", text: $title, colorScheme: scheme, placeholder: "Kurzer Betreff", showsKeyboardDone: false)
                    Text("\(title.utf16.count) / 120").font(.caption).foregroundStyle(title.utf16.count > 120 ? AppColors.error(for: scheme) : AppColors.secondaryText(for: scheme))
                    SkydownTextInput(title: "Dein Anliegen", text: $details, colorScheme: scheme, placeholder: "Was ist passiert?", axis: .vertical, visibleLines: 4...10, showsKeyboardDone: false)
                    Text("\(details.utf16.count) / 2000").font(.caption).foregroundStyle(details.utf16.count > 2000 ? AppColors.error(for: scheme) : AppColors.secondaryText(for: scheme))
                    Toggle("Live-Unterstützung anfragen", isOn: $wantsLive)
                    Text("Die Anfrage wartet auf Übernahme. Eine sofortige Antwort ist nicht garantiert.").font(.caption).foregroundStyle(.secondary)
                }
                if busy { SkydownStatePanel(title: "Anfrage wird verarbeitet", message: "Bitte nicht mehrfach senden. Noch ist kein Eingang bestätigt.", colorScheme: scheme, isLoading: true) }
                if let error { SkydownStatePanel(title: "Anfrage nicht bestätigt", message: error + "\n\nDeine Eingaben bleiben erhalten. Prüfe zuerst die Übersicht, bevor du erneut sendest.", colorScheme: scheme, tone: .error) }
                SkydownBrandActionButton(title: "Anfrage senden", systemImage: "arrow.up", accent: AppColors.accent(for: scheme),
                    colorScheme: scheme, isEnabled: valid, isLoading: busy) {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    onSend()
                }
            }
            .disabled(busy).scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .scrollDismissesKeyboard(.interactively).skydownKeyboardDismissToolbar()
            .navigationTitle("Support anfragen").navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: scheme)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen", action: onClose).disabled(busy) } }
        }
        .interactiveDismissDisabled(busy)
    }
}
