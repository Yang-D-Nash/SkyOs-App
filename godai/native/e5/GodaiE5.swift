import Foundation
import CryptoKit
#if canImport(GodaiE5Native)
import GodaiE5Native
#endif

/// The application reads only pinned, signed bundle resources.
/// The actor serializes requests. Cancellation invalidates this session.
actor GodaiE5 {
    private final class Owner: @unchecked Sendable {
        let handle: OpaquePointer

        init?(_ file: URL) {
            guard file.isFileURL, let model = file.withUnsafeFileSystemRepresentation({
                godai_e5_open($0)
            }) else { return nil }
            handle = model
        }

        // Only the atomic cancellation flag can be accessed outside the actor.
        func cancel() { godai_e5_cancel(handle) }
        deinit { godai_e5_close(handle) }
    }

    private var owner: Owner?
    private let verifiedFile: URL

    init(verifiedFile: URL) { self.verifiedFile = verifiedFile }

    func encode(_ ids: [Int32]) async -> [Float]? {
        guard !Task.isCancelled, (3...128).contains(ids.count) else { return nil }
        if owner == nil { owner = Owner(verifiedFile) }
        guard let owner else { return nil }
        let result: [Float]? = await withTaskCancellationHandler {
            guard !Task.isCancelled, self.owner === owner else { return nil }
            var vector = [Float](repeating: 0, count: 384)
            guard godai_e5_encode(owner.handle, ids, Int32(ids.count), &vector) == 0 else { return nil }
            return vector
        } onCancel: { owner.cancel() }
        guard self.owner === owner else { return nil }
        if Task.isCancelled || result == nil { self.owner = nil; return nil }
        return result
    }

    func unload() {
        owner?.cancel()
        owner = nil
    }

    static func preferred(_ query: String, _ candidates: [String]) async -> String? {
        guard (2...4).contains(candidates.count), query.utf8.count <= 192,
              let root = Bundle.main.resourceURL else { return nil }
        return await resources.rank(root.appendingPathComponent("GodaiE5"), query, candidates)
    }

    private static let resources = Resources()
    actor Resources {
        private var validated: URL?
        private var busy = false

        private func matches(_ url: URL, _ bytes: Int, _ pin: String) -> Bool {
            guard let file = try? FileHandle(forReadingFrom: url) else { return false }
            defer { try? file.close() }
            var hash = SHA256()
            var total = 0
            do {
                while let data = try file.read(upToCount: 262144), !data.isEmpty {
                    total += data.count
                    guard total <= bytes, !Task.isCancelled else { return false }
                    hash.update(data: data)
                }
            } catch { return false }
            return total == bytes && hash.finalize().map { String(format: "%02x", $0) }.joined() == pin
        }

        func rank(_ root: URL, _ query: String, _ candidates: [String]) async -> String? {
            guard !busy, !Task.isCancelled, (2...4).contains(candidates.count) else { return nil }
            busy = true
            defer { busy = false }
            let file = root.appendingPathComponent("e5.bin")
            let vocab = root.appendingPathComponent("e5.vocab")
            if validated != root {
                guard matches(vocab, 5581286, "f91322dc694b29c9662fffbda20f3a16d0452904de8c6cba5d80ad21608ed577"),
                      matches(file, 102992320, "dfb12f0c7e1533b3cd0bdfc36af779d200fafeb5d5f6af8c65ec6aa82d18c0a9") else { return nil }
                validated = root
            }
            let encoder = GodaiE5(verifiedFile: file)
            var question = [Float]()
            var scores = [Float]()
            for (i, text) in ([query] + candidates).enumerated() {
                let clean = text.precomposedStringWithCompatibilityMapping.split(whereSeparator: \.isWhitespace).joined(separator: " ")
                guard !Task.isCancelled, !clean.isEmpty, !clean.contains("▁"), !clean.contains("<"),
                      !clean.utf8.contains(0) else { return nil }
                let input = (i == 0 ? "query: " : "passage: ") + clean
                var ids = [Int32](repeating: 0, count: 128)
                let count = godai_e5_tokens(vocab.path, input, &ids)
                guard count > 0, let vector = await encoder.encode(Array(ids.prefix(Int(count)))) else { return nil }
                if i == 0 { question = vector }
                else { scores.append(zip(question, vector).reduce(Float.zero) { $0 + $1.0 * $1.1 }) }
            }
            let top = scores.sorted(by: >)
            guard !Task.isCancelled, top[0] >= 0.85, top[0] - top[1] >= 0.015,
                  let index = scores.firstIndex(of: top[0]) else { return nil }
            return candidates[index]
        }
    }
}
