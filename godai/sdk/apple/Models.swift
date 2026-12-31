import CGodai
import CryptoKit
import Darwin
import Foundation
import os

extension Godai {
    public enum Model: Int32, CaseIterable, Sendable {
        case chi, ka, ku
        public var filename: String { String(cString: godai_mobile_filename(rawValue)) }

        public enum Budget: String, Sendable {
            case ready, memory, thermal, power, hardware, unavailable
        }
        fileprivate var fits: Bool { budget == .ready }

        /// Snapshot only. No machine identifiers or measurements are stored.
        public var budget: Budget {
            let process = ProcessInfo.processInfo
            let thermal = process.thermalState
            guard thermal != .critical else { return .thermal }
            let available: UInt64
            #if os(iOS)
            available = UInt64(os_proc_available_memory())
            #else
            var info = vm_statistics64()
            var count = mach_msg_type_number_t(MemoryLayout.size(ofValue: info) / MemoryLayout<integer_t>.size)
            let host = mach_host_self()
            defer { mach_port_deallocate(mach_task_self_, host) }
            let code = withUnsafeMutablePointer(to: &info) {
                $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                    host_statistics64(host, HOST_VM_INFO64, $0, &count)
                }
            }
            guard code == KERN_SUCCESS else { return .unavailable }
            available = (UInt64(info.free_count) + UInt64(info.inactive_count)) * UInt64(getpagesize())
            #endif
            guard available >= 1_200_000_000 else { return .memory }
            if self == .chi { return .ready }
            guard !process.isLowPowerModeEnabled else { return .power }
            guard thermal != .serious else { return .thermal }
            guard process.physicalMemory >= 5_000_000_000, process.activeProcessorCount >= 4
                else { return .hardware }
            guard available >= 1_900_000_000 else { return .memory }
            if self == .ka { return .ready }
            guard thermal == .nominal else { return .thermal }
            guard available >= 3_600_000_000 else { return .memory }
            guard process.physicalMemory >= 7_000_000_000, process.activeProcessorCount >= 6
                else { return .hardware }
            return .ready
        }

        fileprivate func openWeights(_ directory: URL) -> Int32 {
            guard directory.isFileURL, directory.host?.isEmpty != false,
                  !directory.path.utf8.contains(0), fits else { return -1 }
            let dir = open(directory.path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
            guard dir >= 0 else { return -1 }
            defer { close(dir) }
            return openat(dir, filename, O_RDONLY | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK)
        }

        // Fast preflight only. SHA-256 is mandatory during each generation.
        public func available(in directory: URL) -> Bool {
            let fd = openWeights(directory)
            guard fd >= 0 else { return false }
            defer { close(fd) }
            return godai_mobile_probe(rawValue, fd) == 0
        }
    }

    public final class Cancellation: @unchecked Sendable {
        private let lock = NSLock()
        private var stopped = false
        public init() {}
        public func cancel() { lock.lock(); stopped = true; lock.unlock() }
        public var cancelled: Bool { lock.lock(); defer { lock.unlock() }; return stopped }
    }

    // Synchronous worker-only API. Cancellation is terminal for this token.
    public static func ask(_ prompt: String, model: Model, directory: URL,
                           cancellation: Cancellation = Cancellation()) -> Answer {
        func failure(_ status: Status) -> Answer {
            Answer(status: status, evidence: .none, text: "", source: "", revision: "")
        }
        guard !cancellation.cancelled else { return failure(.cancelled) }
        guard !Thread.isMainThread else { return failure(.unavailable) }
        guard !prompt.isEmpty else { return failure(.invalidInput) }
        guard prompt.utf8.count <= 2048 else { return failure(.inputLimit) }
        let fd = model.openWeights(directory)
        guard fd >= 0 else { return failure(.unavailable) }
        defer { close(fd) }
        let turn = ModelTurn(model, cancellation)
        let code = Array(prompt.utf8).withUnsafeBufferPointer { input in
            godai_mobile_generate(model.rawValue, fd, input.baseAddress, input.count,
                Unmanaged.passUnretained(turn).toOpaque(),
                { ModelTurn.get($0).cancellation.cancelled },
                { ModelTurn.get($0).verify($1, $2) },
                { state, bytes, size in
                    guard let bytes, let text = String(bytes: UnsafeBufferPointer(start: bytes, count: size),
                                                       encoding: .utf8) else { return false }
                    ModelTurn.get(state).output = text
                    return true
                })
        }
        guard !cancellation.cancelled else { return failure(.cancelled) }
        let status = Status(rawValue: UInt8(clamping: code)) ?? .engineError
        guard status == .ok else { return failure(status) }
        return Answer(status: .ok, evidence: .unverifiedEngine, text: turn.output,
                      source: "gguf/" + model.filename, revision: version)
    }
}

private final class ModelTurn {
    let model: Godai.Model
    let cancellation: Godai.Cancellation
    var output = ""
    init(_ model: Godai.Model, _ cancellation: Godai.Cancellation) {
        self.model = model
        self.cancellation = cancellation
    }
    static func get(_ state: UnsafeMutableRawPointer?) -> ModelTurn {
        Unmanaged<ModelTurn>.fromOpaque(state!).takeUnretainedValue()
    }
    func verify(_ fd: Int32, _ expected: UnsafePointer<CChar>?) -> Bool {
        guard let expected else { return false }
        var hash = SHA256()
        var block = [UInt8](repeating: 0, count: 262144)
        var offset: off_t = 0
        while !cancellation.cancelled {
            let n = block.withUnsafeMutableBytes { pread(fd, $0.baseAddress, $0.count, offset) }
            if n < 0 && errno == EINTR { continue }
            if n < 0 { return false }
            if n == 0 {
                let hex = hash.finalize().map { String(format: "%02x", $0) }.joined()
                return hex == String(cString: expected) && model.fits
            }
            block.withUnsafeBytes { hash.update(bufferPointer: UnsafeRawBufferPointer(rebasing: $0[..<n])) }
            offset += off_t(n)
        }
        return false
    }
}
