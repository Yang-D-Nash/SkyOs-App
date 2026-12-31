import Foundation

@main
struct E5Lifecycle {
    static func main() async {
        let file = URL(fileURLWithPath: CommandLine.arguments[1])
        let instance = GodaiE5(verifiedFile: file)
        let short: [Int32] = [0, 41, 1294, 12, 2673, 2]
        let invalid = await instance.encode([0, -1, 2])
        precondition(invalid == nil)
        let original = await instance.encode(short)
        precondition(original?.count == 384)
        let long: [Int32] = [0] + Array(repeating: 42, count: 126) + [2]
        let task = Task.detached { await instance.encode(long) }
        try? await Task.sleep(nanoseconds: 2_000_000)
        task.cancel()
        let cancelled = await task.value
        precondition(cancelled == nil)
        let recovered = await instance.encode(short)
        precondition(original == recovered)
        await instance.unload()
        let reopened = await instance.encode(short)
        precondition(original == reopened)
        await instance.unload()
        print("Swift: invalid IDs, cancellation, retry and unload/reopen OK")
    }
}
