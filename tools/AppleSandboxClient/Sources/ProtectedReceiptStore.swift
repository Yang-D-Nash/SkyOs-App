import CryptoKit
import Foundation

/// Codec/readback policy shared with device protection and local fault-injection adapters.
struct ProtectedReceiptStore: SandboxReceiptStoring {
    let files: any ReceiptFileAccess

    func prepare(_ context: CaptureContext) throws {
        do { try files.prepare(runID: context.runID) }
        catch { throw CaptureFailure.storageUnavailable }
    }

    func save(_ receipt: CapturedReceipt, context: CaptureContext) throws {
        try receipt.validate(context: context)
        do {
            try files.prepare(runID: context.runID)
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let encoded = try encoder.encode(receipt)
            guard encoded.count <= SandboxPolicy.maximumEnvelopeBytes else { throw CaptureFailure.invalidReceipt }
            if let old = try files.readExisting(runID: context.runID, maxBytes: SandboxPolicy.maximumEnvelopeBytes) {
                guard try decode(old).matches(receipt) else { throw CaptureFailure.evidenceConflict }
                return
            }
            try files.writeExclusive(encoded, runID: context.runID)
            guard let check = try files.readExisting(runID: context.runID, maxBytes: SandboxPolicy.maximumEnvelopeBytes),
                  SHA256.hash(data: check) == SHA256.hash(data: encoded), try decode(check).matches(receipt)
            else { throw CaptureFailure.evidenceConflict }
        } catch let error as CaptureFailure { throw error }
        catch { throw CaptureFailure.storageUnavailable }
    }

    private func decode(_ data: Data) throws -> CapturedReceipt {
        guard !data.isEmpty, data.count <= SandboxPolicy.maximumEnvelopeBytes else { throw CaptureFailure.evidenceConflict }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(CapturedReceipt.self, from: data)
    }
}
