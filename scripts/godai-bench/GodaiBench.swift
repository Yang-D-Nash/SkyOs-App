import Foundation
import Darwin

// CLI only: synthetic input, no app account or prompt log.
@main
struct GodaiBench {
    static func main() async {
        let directory = URL(fileURLWithPath: CommandLine.arguments[1])
        let tier = Int(CommandLine.arguments[2])!
        let profile: GodaiProfile = [.lite, .standard, .advanced][tier]
        await Task.detached {
            if CommandLine.arguments.contains("--prepare-chi") {
                let start = DispatchTime.now().uptimeNanoseconds
                guard GodaiGGUF.generate(directory: directory, prompt: "", profile: profile, preparing: true,
                    cancelled: { false }, previewOnWorker: { _, _ in false }) != nil else { exit(3) }
                print("prepare_ms", (DispatchTime.now().uptimeNanoseconds - start) / 1000000)
            }
            for run in 1...3 {
                let start = DispatchTime.now().uptimeNanoseconds
                var first: UInt64 = 0
                let result = GodaiGGUF.generate(directory: directory,
                    prompt: "Nenne nur die Hauptstadt von Frankreich. Antworte mit einem Wort.",
                    profile: profile, cancelled: { false }) { text, _ in
                    if first == 0 && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        first = DispatchTime.now().uptimeNanoseconds
                    }
                    return true
                }
                let end = DispatchTime.now().uptimeNanoseconds
                var usage = rusage()
                getrusage(RUSAGE_SELF, &usage)
                let ok = result?.trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters)) == "Paris"
                if !ok, let result { print("synthetic:", result.prefix(100).debugDescription) }
                print("ios,\(tier),\(run),\(first == 0 ? 0 : (first-start)/1000000),\((end-start)/1000000),\(usage.ru_maxrss/1024),\(ok)")
                if result == nil { exit(2) }
            }
        }.value
    }
}
