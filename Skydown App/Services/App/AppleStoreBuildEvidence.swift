import CryptoKit
import DeviceCheck
import Foundation
import StoreKit

struct AppleStoreBuildEvidence {
    let transaction: String
    let keyID: String
    let assertion: String
    let attestation: String?

    enum Failure: Error { case unavailable, unverified }

    /// The caller supplies the key already enrolled and verified by the server.
    static func collect(requestHash: String, enrolledKeyID: String?) async throws -> Self {
        guard DCAppAttestService.shared.isSupported,
              requestHash.count == 43,
              requestHash.utf8.allSatisfy({
                  (65...90).contains($0) || (97...122).contains($0) ||
                      (48...57).contains($0) || $0 == 45 || $0 == 95
              }) else { throw Failure.unavailable }
        let result = try await AppTransaction.shared
        guard case let .verified(transaction) = result,
              transaction.environment == .production else { throw Failure.unverified }
        let jws = result.jwsRepresentation
        let service = DCAppAttestService.shared
        let keyID: String
        let attestation: String?
        if let enrolledKeyID, !enrolledKeyID.isEmpty {
            keyID = enrolledKeyID
            attestation = nil
        } else {
            keyID = try await service.generateKey()
            let hash = Data(SHA256.hash(data: Data(requestHash.utf8)))
            attestation = try await service.attestKey(keyID, clientDataHash: hash).base64EncodedString()
        }
        let input = Data("skydown-store-build-v1\n\(requestHash)\n\(jws)".utf8)
        let assertion = try await service.generateAssertion(keyID, clientDataHash: Data(SHA256.hash(data: input)))
        return Self(transaction: jws, keyID: keyID, assertion: assertion.base64EncodedString(),
                    attestation: attestation)
    }
}
