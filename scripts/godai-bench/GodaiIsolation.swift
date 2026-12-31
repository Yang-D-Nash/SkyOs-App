import Darwin
import Foundation
import GodaiNative

/// Separate negative control after a real warm-up. No write to the model or app storage.
@main
struct GodaiIsolation {
    static func main() async {
        let directory = URL(fileURLWithPath: CommandLine.arguments[1])
        let passed = await Task.detached {
            func ask(_ country: String) -> String? {
                GodaiGGUF.generate(directory: directory,
                    prompt: "Nenne nur die Hauptstadt von \(country). Antworte mit einem Wort.",
                    profile: .lite, cancelled: { false }, previewOnWorker: { _, _ in true })
            }
            guard let first = ask("Frankreich"), first.contains("Paris"),
                  let second = ask("Italien"), second.contains("Rom"), !second.contains("Paris"),
                  let name = godai_filename(0) else { return false }
            let fd = open(directory.appendingPathComponent(String(cString: name)).path,
                          O_RDONLY | O_NOFOLLOW | O_CLOEXEC)
            guard fd >= 0 else { return false }
            defer { close(fd) }
            // Deliberately refuse verification of the same model on the next turn.
            var flags: Int32 = 0
            let result = godai_answer(0, fd, "Test", 4, &flags, { state, _, _ in
                state!.assumingMemoryBound(to: Int32.self).pointee |= 1
                return false
            }, { _ in false }, { state, _, _ in
                state!.assumingMemoryBound(to: Int32.self).pointee |= 2
                return false
            })
            print("changed question: ok; rejected verification:", result == GODAI_UNAVAILABLE, "flags:", flags)
            return result == GODAI_UNAVAILABLE && flags == 1
        }.value
        if !passed { exit(2) }
    }
}
