import SwiftUI

/// Disposable practice drafts, intentionally not connected to production stores.
struct GuidedToolsPractice: View {
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var tour = GuidedToolsTour.shared
    @State private var goals: [Int: String] = [:]
    @State private var details: [Int: String] = [:]
    private let titles = ["KI-Frage", "Agent-Auftrag", "Workflow-Entwurf"]
    private let goalLabels = ["1 · Deine Frage", "1 · Dein Ziel", "1 · Name des Workflows"]
    private let detailLabels = ["2 · Antwortformat", "2 · Grenzen und Rückfragen", "2 · Schritte, eine Zeile pro Schritt"]
    private let examples = [
        ("Hilf mir, meinen neuen Song anzukündigen.", "Drei kurze Captions. Kein Datum oder Namen erfinden."),
        ("Plane die Vorbereitung meines Musikvideos.", "Frage nach Budget und Zeitrahmen. Keine externen Aktionen ausführen."),
        ("Release vorbereiten", "Ideen als Notiz sammeln\nDrehplan prüfen\nVeröffentlichung manuell freigeben")
    ]
    var body: some View {
        let step = tour.step
        if (3...5).contains(step) {
            let index = step - 3
            let goal = goals[step, default: ""]
            let detail = details[step, default: ""]
            let valid = !goal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && !detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && (step != 5 || detail.split(separator: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count >= 2)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Übungsmodus · \(titles[index])").font(.title2.bold())
                    Text("Keine echten Entwürfe. Diese Angaben werden beim Beenden verworfen. Bitte keine vertraulichen Daten eingeben.").font(.footnote)
                    SkydownTextEditor(title: goalLabels[index], text: Binding(get: { goals[step, default: ""] }, set: { goals[step] = String($0.prefix(1500)) }), colorScheme: colorScheme, placeholder: "Hier nur für die Übung eingeben", minHeight: 80)
                        .guidedToolsTarget(step).accessibilityIdentifier("tour.practice.goal")
                    SkydownTextEditor(title: detailLabels[index], text: Binding(get: { details[step, default: ""] }, set: { details[step] = String($0.prefix(1500)) }), colorScheme: colorScheme, placeholder: "Format, Grenzen oder Schritte ergänzen", minHeight: 100)
                        .guidedToolsTarget(step).accessibilityIdentifier("tour.practice.details")
                    Button("Leere Felder mit Beispiel füllen") {
                        if goal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { goals[step] = examples[index].0 }
                        if detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { details[step] = examples[index].1 }
                    }.frame(minHeight: 44)
                    Text(goal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                         ? "Fülle zuerst das erste Feld aus oder nutze das Beispiel."
                         : detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                         ? "Ergänze jetzt das zweite Feld."
                         : !valid ? "Schreibe mindestens zwei Schritte in getrennte Zeilen."
                         : "Alles ausgefüllt. Du kannst jetzt weitergehen – es wird nichts gesendet.")
                        .font(.footnote)
                    Button(step == 3 ? "Weiter zur Agent-Übung" : step == 4 ? "Weiter zur Workflow-Übung" : "Übung abschließen") { tour.tapped(step) }
                        .buttonStyle(.borderedProminent).disabled(!valid)
                }.padding().frame(maxWidth: .infinity, alignment: .leading)
            }.id(step).scrollDismissesKeyboard(.interactively)
        } else if step == 6 {
            Text("Übung abgeschlossen. Erst nach „Fertig“ kehrst du zu den normalen Funktionen zurück. Dort gelten die tatsächlichen Freigaben und Kontingente.").padding()
        } else {
            Text("Tippe zunächst auf den markierten Einstieg. Danach übst du die Eingaben ohne Senden oder Ausführen.").padding()
        }
    }
}
