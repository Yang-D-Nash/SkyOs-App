#if GODAI_GGUF
import CryptoKit
import Darwin
import Foundation
import GodaiNative

/// Blocking bridge for a dedicated worker only.
enum GodaiGGUF {
    private final class Turn {
        let cancelled: () -> Bool
        let publish: (String) -> Bool
        var latest = ""
        var incomplete = false
        var lastUpdate = ContinuousClock.now
        init(cancelled: @escaping () -> Bool, publish: @escaping (String) -> Bool) {
            self.cancelled = cancelled
            self.publish = publish
        }

        static func get(_ ptr: UnsafeMutableRawPointer?) -> Turn {
            Unmanaged<Turn>.fromOpaque(ptr!).takeUnretainedValue()
        }
    }

    static func identity(_ profile: GodaiProfile) -> (Int32, String) {
        switch profile {
        case .lite: (0, "Godai Chi 地")
        case .standard: (1, "Godai Ka 火")
        case .advanced: (2, "Godai Kū 空")
        }
    }

    static func generate(
        directory: URL, prompt: String, profile: GodaiProfile, preparing: Bool = false,
        previous: [(String, String)] = [],
        cancelled: @escaping () -> Bool, previewOnWorker: @escaping (String, String) -> Bool
    ) -> String? {
        guard directory.isFileURL, !Thread.isMainThread, !cancelled(),
              preparing ? (profile == .lite && prompt.isEmpty) : (1...2048).contains(prompt.utf8.count),
              preparing || !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !prompt.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("#") else { return nil }
        let (tier, name) = identity(profile)
        guard let filename = godai_filename(tier) else { return nil }
        let path = directory.appendingPathComponent(String(cString: filename))
        let fd = open(path.path, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)
        guard fd >= 0 else { return nil }
        defer { close(fd) }
        let turn = Turn(cancelled: cancelled) { previewOnWorker($0, name) }
        defer { withExtendedLifetime(turn) {} }
        let verify: godai_verify = {
                state, descriptor, expected in
                guard let expected else { return false }
                var hash = SHA256()
                var block = [UInt8](repeating: 0, count: 256 * 1024)
                while !Turn.get(state).cancelled() {
                    let n = block.withUnsafeMutableBytes { read(descriptor, $0.baseAddress, $0.count) }
                    if n < 0 { return false }
                    if n == 0 {
                        let hex = hash.finalize().map { String(format: "%02x", $0) }.joined()
                        return hex == String(cString: expected)
                    }
                    block.withUnsafeBytes {
                        hash.update(bufferPointer: UnsafeRawBufferPointer(rebasing: $0[..<n]))
                    }
                }
                return false
            }
        let state = Unmanaged.passUnretained(turn).toOpaque()
        if preparing {
            let code = godai_prepare_chi(fd, state, verify, { Turn.get($0).cancelled() })
            return code == GODAI_OK ? "" : nil
        }
        let result = prompt.withCString { input -> godai_result in
            let sink: godai_sink = { state, text, count in
                let turn = Turn.get(state)
                guard !turn.cancelled(), let text else { return false }
                guard let decoded = String(bytes: UnsafeRawBufferPointer(start: text, count: count), encoding: .utf8) else {
                    turn.incomplete = true
                    return true
                }
                turn.incomplete = false
                let first = turn.latest.isEmpty
                turn.latest = decoded
                if !first && ContinuousClock.now < turn.lastUpdate.advanced(by: .milliseconds(50)) { return true }
                turn.lastUpdate = .now
                return turn.publish(decoded)
            }
            let stop: godai_stop = { Turn.get($0).cancelled() }
            let recent = Array(previous.suffix(Int(GODAI_MAX_EXCHANGES)))
            // Nested borrows keep every string alive until synchronous native inference returns.
            func call(_ pairs: [godai_previous]) -> godai_result {
                if pairs.count == recent.count {
                    return pairs.withUnsafeBufferPointer { buffer in
                        godai_dialogue(tier, fd, input, prompt.utf8.count, buffer.baseAddress,
                                       buffer.count, state, verify, stop, sink)
                    }
                }
                let (question, reply) = recent[pairs.count]
                return question.withCString { q in
                    reply.withCString { a in
                        call(pairs + [godai_previous(question: q, question_size: question.utf8.count,
                                                      reply: a, reply_size: reply.utf8.count)])
                    }
                }
            }
            return call([])
        }
        return result == GODAI_OK && !turn.incomplete && !cancelled() ? turn.latest : nil
    }

    @MainActor private static var preparation: Task<Void, Never>?

    @MainActor
    static func prepareChi() async {
        try? await Task.sleep(for: .milliseconds(350))
        let device = ProcessInfo.processInfo
        guard !Task.isCancelled, preparation == nil, GodaiProfile.current == .lite,
              !device.isLowPowerModeEnabled, device.thermalState == .nominal,
              let folder = Bundle.main.resourceURL?.appendingPathComponent("GodaiModels") else { return }
        let worker = Task.detached(priority: .utility) {
            _ = generate(directory: folder, prompt: "", profile: .lite, preparing: true,
                         cancelled: { Task.isCancelled }, previewOnWorker: { _, _ in false })
        }
        preparation = worker
        defer { preparation = nil }
        await withTaskCancellationHandler { await worker.value } onCancel: { worker.cancel() }
    }

    @MainActor
    static func stream(_ prompt: String, profile: GodaiProfile, previous: [(String, String)], preview: (String) -> Bool) async -> String? {
        guard let folder = Bundle.main.resourceURL?.appendingPathComponent("GodaiModels"),
              !Task.isCancelled else { return nil }
        if let preparation { await preparation.value }
        guard !Task.isCancelled else { return nil }
        let (updates, output) = AsyncStream<String>.makeStream(bufferingPolicy: .bufferingNewest(1))
        let worker = Task.detached(priority: .userInitiated) {
            defer { output.finish() }
            return generate(directory: folder, prompt: prompt, profile: profile, previous: previous, cancelled: { Task.isCancelled }) { text, _ in
                if case .terminated = output.yield(text) { return false }
                return !Task.isCancelled
            }
        }
        return await withTaskCancellationHandler {
            for await text in updates {
                guard !Task.isCancelled, preview(text) else {
                    worker.cancel()
                    _ = await worker.value
                    return nil
                }
            }
            let value = await worker.value
            return Task.isCancelled ? nil : value
        } onCancel: {
            worker.cancel()
            output.finish()
        }
    }
}
#endif
