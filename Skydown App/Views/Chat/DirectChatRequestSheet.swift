import SwiftUI

struct DirectChatRequestSheet: View {
    @Binding var recipient: String
    let ownHandle: String?
    let busy: Bool
    let error: String?
    let onSend: () -> Void
    let onClose: () -> Void
    @Environment(\.colorScheme) private var scheme
    private var issue: String? { DirectChatRecipient.issue(recipient, ownHandle: ownHandle) }
    private var cue: SkydownLottieKind {
        busy ? .pending : error != nil || (!recipient.isEmpty && issue != nil) ? .attention : .guidance
    }
    var body: some View {
        let accent = AppColors.accent(for: scheme)
        let material = SkydownBrandActionMaterial(accent: accent, base: AppColors.secondaryBackground(for: scheme), colorScheme: scheme)
        let phase = SkydownActionPhase(isEnabled: issue == nil, isLoading: busy)
        let ink = phase.preservesIntentAppearance ? material.foreground : AppColors.secondaryText(for: scheme)
        NavigationStack {
            // Ein Titel, ein Feld, ein Hinweis (Owner 04.12.): keine zweite Überschrift über dem Feld.
            Form {
                Section {
                    SkydownTextInput(title: "Chatname", text: $recipient, colorScheme: scheme,
                        placeholder: "@skydown_22", capitalization: .never, showsKeyboardDone: false)
                        .disabled(busy)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .submitLabel(.done)
                    if !recipient.isEmpty, let issue {
                        Text(issue).font(.footnote).foregroundStyle(AppColors.error(for: scheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } footer: {
                    Text(AppLocalized.text("chat.direct_chat_request_sheet.enter_the_exact_chat", fallback: "Gib den genauen Chatnamen ein. Es gibt kein öffentliches Verzeichnis – dein Kontakt nimmt die Anfrage an, bevor ihr schreibt."))
                }
                Section {
                    if let error { DirectChatNotice(message: error) }
                    Button {
                        guard !busy, DirectChatRecipient.issue(recipient, ownHandle: ownHandle) == nil else { return }
                        onSend()
                    } label: {
                        HStack(spacing: 10) {
                            SkydownLottieAccent(kind: cue, tint: ink)
                                .frame(width: 22, height: 22).transition(.identity).transaction { $0.animation = nil }
                            Text(busy ? "Anfrage wird gesendet …" : "Anfrage senden")
                                .font(.headline).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, minHeight: 48).padding(.horizontal, 16).padding(.vertical, 4)
                        .foregroundStyle(ink).contentShape(RoundedRectangle(cornerRadius: SkydownLayout.buttonCornerRadius))
                    }
                    .buttonStyle(SkydownBrandActionChrome(phase: phase, isPrimary: true,
                        surface: phase.preservesIntentAppearance ? material.surface : AppColors.secondaryBackground(for: scheme),
                        accent: accent, colorScheme: scheme, cornerRadius: SkydownLayout.buttonCornerRadius))
                    .disabled(busy || issue != nil)
                    .accessibilityElement(children: .combine)
                }
            }
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .skydownNavigationChrome(colorScheme: scheme)
            .navigationTitle(AppLocalized.text("ai.sessions.new", fallback: "Neuer Chat"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) {
                Button(AppLocalized.text("common.cancel", fallback: "Abbrechen")) { guard !busy else { return }; onClose() }.disabled(busy)
            } }
        }.skydownSheet(.browse)
        .interactiveDismissDisabled(busy)
    }
}
