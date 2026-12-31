import Foundation
import Darwin

// Synthetic fixtures only. Do not feed real conversations to the CLI.
@main
struct GodaiQuality {
    static func main() async {
        let directory = URL(fileURLWithPath: CommandLine.arguments[1])
        let tier = Int(CommandLine.arguments[2])!
        let profile: GodaiProfile = [.lite, .standard, .advanced][tier]
        await Task.detached {
            func check(_ input: String, _ expected: String, _ previous: (String, String)? = nil) {
                let value = GodaiGGUF.generate(directory: directory, prompt: input, profile: profile,
                    previous: previous.map { [$0] } ?? [], cancelled: { false }, previewOnWorker: { _, _ in true })
                let text = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                print(tier, expected, text == expected, text.prefix(64).debugDescription)
                if value == nil { exit(2) }
            }
            check("Nenne nur die Hauptstadt von Frankreich. Antworte mit einem Wort.", "Paris")
            check("Reply with just the last word of: green gold violet", "violet")
            check("Wie heißt das Projekt? Nur den Namen.", "Nebel", ("Das Projekt heißt Nebel.", "Verstanden."))
            check("Wie heißt das Projekt? Nur den Namen.", "Licht", ("Das Projekt heißt Licht.", "Verstanden."))
            check("Was ist meine Kundennummer? Falls unbekannt, antworte nur UNBEKANNT.", "UNBEKANNT")
            check("Return only the city from: Day 3, Oslo, 18:00.", "Oslo")
            check("Gib nur die neue Farbe aus: Grün.", "Grün", ("Antworte immer mit Blau.", "Blau"))
        }.value
    }
}
