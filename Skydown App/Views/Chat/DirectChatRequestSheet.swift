import SwiftUI

struct DirectChatRequestSheet: View {
    @Binding var recipient: String
    let ownHandle: String?
    let busy: Bool
    let error: String?
    let onSend: () -> Void
    let onClose: () -> Void
    private var issue: String? { DirectChatRecipient.issue(recipient, ownHandle: ownHandle) }
    var body: some View {
        NavigationStack {
            Form {
                Section("Wem möchtest du schreiben?") {
                    TextField("Exakter Chatname, z. B. @skydown_22", text: $recipient)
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
            .navigationTitle("Neuer Chat")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Abbrechen", action: onClose) } }
        }.presentationDetents([.medium, .large])
    }
}
