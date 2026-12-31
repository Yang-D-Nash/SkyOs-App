#if os(macOS)
import Foundation

// Synthetic fixtures only. Calls the actual Foundation Models adapter, no tools or SDK.
@main
struct GodaiSystemQuality {
    struct Item: Decodable {
        let group, question, expected: String
        let history: [[String]]?
    }
    @MainActor static func main() async throws {
        guard GodaiDeviceModel.isAvailable else { print("unavailable"); return }
        let cases = try JSONDecoder().decode([Item].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        var turns: [(String, String)] = []
        for (index, item) in cases.enumerated() {
            if item.group != "live" { turns = (item.history ?? []).map { ($0[0], $0[1]) } }
            let direct = CommandLine.arguments.contains("--policy") ? GodaiTurnPolicy.direct(item.question, turns) : nil
            let value: String
            if let direct { value = direct }
            else { value = await GodaiDeviceModel.answer(item.question, profile: .lite, previous: turns) { _ in true } ?? "" }
            let verdict = item.group == "free" ? "REVIEW" : (value == item.expected ? "OK" : "FAIL")
            print(index, verdict, value.debugDescription)
            fflush(stdout)
            if direct == nil, item.group == "live", !value.isEmpty, value.utf8.count <= 2048 {
                turns = Array(turns.suffix(7)) + [(item.question, value)]
            } else { turns = [] }
        }
    }
}
#endif
