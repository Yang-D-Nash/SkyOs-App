import Foundation
import GodaiSDK

// Separate local executable. Accepts only a model directory, never a user prompt.
@main
struct SwiftModels {
    static func main() async {
        guard CommandLine.arguments.count == 2 else { exit(2) }
        let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let passed = await Task.detached {
            var ok = true
            for model in Godai.Model.allCases.reversed() {
                let budget = model.budget
                let ready = model.available(in: folder)
                let answer = Godai.ask("Reply with only the word Meadow.", model: model, directory: folder)
                let valid = ready && answer.status == .ok && answer.evidence == .unverifiedEngine &&
                    answer.source == "gguf/" + model.filename && answer.revision == Godai.version &&
                    !answer.text.isEmpty
                print(model, "budget", budget.rawValue, "available", ready, "status", answer.status, "valid", valid,
                      "exact", answer.text.trimmingCharacters(in: .whitespacesAndNewlines) == "Meadow")
                ok = ok && valid
            }
            let token = Godai.Cancellation()
            let pending = Task.detached {
                Godai.ask("Reply with only the word Meadow.", model: .chi, directory: folder, cancellation: token)
            }
            try? await Task.sleep(nanoseconds: 20_000_000)
            token.cancel()
            let stopped = await pending.value
            print("cancel", stopped.status, "empty", stopped.text.isEmpty)
            return ok && stopped.status == .cancelled && stopped.text.isEmpty
        }.value
        exit(passed ? 0 : 1)
    }
}
