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
            Form {
                SkydownWorldSectionHeader(colorScheme: scheme, section: "Chats", title: "Neuer Chat",
                    message: "Du sendest zunächst eine Anfrage. Der Kontakt entscheidet, ob ihr miteinander schreibt.", world: .connection) { EmptyView() }
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                Section("Wem möchtest du schreiben?") {
                    SkydownTextInput(title: "Exakter Chatname", text: $recipient, colorScheme: scheme,
                        placeholder: "@skydown_22", capitalization: .never, showsKeyboardDone: false)
                        .disabled(busy)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .submitLabel(.done)
                    Text("Ein führendes @ kannst du mitkopieren. Es gibt kein öffentliches Nutzerverzeichnis.")
                        .font(.footnote).foregroundStyle(.secondary)
                    if !recipient.isEmpty, let issue {
                        Text(issue).font(.footnote).foregroundStyle(AppColors.error(for: scheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Section {
                    Text("Der Kontakt muss deine Anfrage annehmen, bevor Nachrichten möglich sind.")
                        .font(.subheadline)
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
            .navigationTitle("Neuer Chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) {
                Button("Abbrechen") { guard !busy else { return }; onClose() }.disabled(busy)
            } }
        }.presentationDetents([.medium, .large])
        .interactiveDismissDisabled(busy)
    }
}
