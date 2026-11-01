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
    var body: some View {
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
                        Text(issue).font(.footnote).foregroundStyle(.secondary)
                    }
                }
                Section {
                    Text("Der Kontakt muss deine Anfrage annehmen, bevor Nachrichten möglich sind.")
                        .font(.subheadline)
                    if let error { DirectChatNotice(message: error) }
                    Button(action: onSend) {
                        HStack {
                            if busy { ProgressView() }
                            Text(busy ? "Anfrage wird gesendet …" : "Anfrage senden")
                        }
                    }.disabled(busy || issue != nil)
                }
            }
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .skydownNavigationChrome(colorScheme: scheme)
            .navigationTitle("Neuer Chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen", action: onClose).disabled(busy) } }
        }.presentationDetents([.medium, .large])
        .interactiveDismissDisabled(busy)
    }
}
