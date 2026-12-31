import Foundation
import Darwin

#if os(macOS)
// The host runner selects tiers explicitly; it must never impersonate a device profile check.
enum GodaiProfile { case lite, standard, advanced
    static var current: GodaiProfile? { nil }
}
#endif

@main
struct GodaiDialogue {
    struct Fixture: Decodable {
        let group, question, expected: String
        let history: [[String]]?
    }
    static func main() async throws {
        let directory = URL(fileURLWithPath: CommandLine.arguments[1])
        let tier = Int(CommandLine.arguments[2])!
        let profile: GodaiProfile = [.lite, .standard, .advanced][tier]
        let file = URL(fileURLWithPath: CommandLine.arguments[3])
        let cases = try JSONDecoder().decode([Fixture].self, from: Data(contentsOf: file))
        let groups = Set(CommandLine.arguments.dropFirst(4)).subtracting(["--full"])
        let full = CommandLine.arguments.dropFirst(4).contains("--full")
        await Task.detached {
            var history: [(String, String)] = []
            for (index, item) in cases.enumerated() where groups.isEmpty || groups.contains(item.group) || groups.contains(String(index)) {
                if item.group != "live" {
                    history = (item.history ?? []).map { ($0[0], $0[1]) }
                }
                #if GODAI_HOST_POLICY
                let direct = GodaiTurnPolicy.direct(item.question, history)
                let context = GodaiTurnPolicy.context(history, for: item.question)
                let prompt = GodaiTurnPolicy.guided(item.question)
                #else
                let direct: String? = nil
                let context = history
                let prompt = item.question
                #endif
                let response = direct ?? GodaiGGUF.generate(directory: directory, prompt: prompt,
                    profile: profile, previous: context, cancelled: { false },
                    previewOnWorker: { text, _ in full || text.utf8.count <= 120 })
                let value = response?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                if direct == nil, item.group == "live", !value.isEmpty {
                    history = Array(history.suffix(7)) + [(item.question, value)]
                } else { history = [] }
                let verdict = item.group == "free" ? "REVIEW" : (value == item.expected ? "OK" : "FAIL")
                print(index, verdict, value.debugDescription)
                fflush(stdout)
            }
        }.value
    }
}
