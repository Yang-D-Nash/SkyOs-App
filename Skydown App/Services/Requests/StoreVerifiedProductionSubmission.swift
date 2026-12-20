import FirebaseAuth
import FirebaseFunctions
import FirebaseRemoteConfig
import Foundation

struct StoreVerifiedProductionSubmission {
    let functions: Functions

    static var required: Bool {
        let value = RemoteConfig.remoteConfig().configValue(forKey: "production_store_proof_required")
        return value.source == .remote && value.boolValue
    }

    func submit(_ inquiry: [String: Any]) async throws -> HTTPSCallableResult {
        guard let uid = Auth.auth().currentUser?.uid else { throw AppleStoreBuildEvidence.Failure.unavailable }
        let issued = try await functions.invokeCallable("issueProductionStoreChallenge", payload: ["inquiry": inquiry])
        guard let data = issued.data as? [String: Any], let id = data["challengeId"] as? String,
              let hash = data["requestHash"] as? String,
              Auth.auth().currentUser?.uid == uid else { throw AppleStoreBuildEvidence.Failure.unavailable }
        let keySlot = "skydown.storeProof.appleKey.\(uid)"
        let evidence = try await AppleStoreBuildEvidence.collect(
            requestHash: hash, enrolledKeyID: UserDefaults.standard.string(forKey: keySlot))
        try Task.checkCancellation()
        guard Auth.auth().currentUser?.uid == uid else { throw AppleStoreBuildEvidence.Failure.unavailable }
        var binding = ["keyId": evidence.keyID, "assertion": evidence.assertion]
        if let attestation = evidence.attestation { binding["attestation"] = attestation }
        let result = try await functions.invokeCallable("submitStoreVerifiedProductionInquiry", payload: [
            "inquiry": inquiry, "challengeId": id, "evidence": evidence.transaction, "appleBinding": binding
        ])
        if Auth.auth().currentUser?.uid == uid { UserDefaults.standard.set(evidence.keyID, forKey: keySlot) }
        return result
    }
}
