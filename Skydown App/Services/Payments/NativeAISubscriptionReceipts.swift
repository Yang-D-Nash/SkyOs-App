import Foundation
import CryptoKit
import StoreKit

struct NativeSubscriptionReceiptBatch {
    let receipts: [MembershipRecoveryReceipt]
    let transactions: [String: Transaction]
}

enum NativeAISubscriptionReceipts {
    static func accountToken(_ uid: String) throws -> UUID {
        guard let namespace = UUID(uuidString: "8fadb2be-b2a4-4cd4-b17d-7aa3c3ddf4e5") else { throw AISubscriptionSyncError.invalidResponse }
        var data = Data(); var namespaceBytes = namespace.uuid
        withUnsafeBytes(of: &namespaceBytes) { data.append(contentsOf: $0) }; data.append(contentsOf: uid.utf8)
        var bytes = Array(Insecure.SHA1.hash(data: data).prefix(16)); bytes[6] = (bytes[6] & 0x0F) | 0x50; bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(uuid: (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7], bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
    }
    @MainActor static func collect(config: NativeAISubscriptionConfig, uid: String, isCurrent: () -> Bool) async throws -> NativeSubscriptionReceiptBatch {
        let token = try accountToken(uid)
        var receipts: [MembershipRecoveryReceipt] = []; var transactions: [String: Transaction] = [:]
        func append(_ result: VerificationResult<Transaction>) throws {
            guard !Task.isCancelled, isCurrent() else { throw CancellationError() }
            let transaction: Transaction; let verified: Bool
            switch result { case .verified(let value): transaction = value; verified = true
            case .unverified(let value, _): transaction = value; verified = false }
            if transaction.productType == .autoRenewable, config.plan(for: transaction.productID) == nil { throw AISubscriptionSyncError.accountReview }
            let proof = result.jwsRepresentation.trimmingCharacters(in: .whitespacesAndNewlines)
            switch MembershipFlowPolicy.entitlementDecision(configured: config.plan(for: transaction.productID) != nil,
                verified: verified, accountMatches: transaction.appAccountToken == token, signed: !proof.isEmpty) {
            case .ignore: return
            case .review: throw AISubscriptionSyncError.accountReview
            case .include:
                transactions[proof] = transaction
                if !receipts.contains(where: { $0.proof == proof }) { receipts.append(.init(productID: transaction.productID, proof: proof, binding: token.uuidString, pending: false)) }
            }
        }
        for await result in Transaction.unfinished { try append(result) }
        for await result in Transaction.currentEntitlements { try append(result) }
        guard !Task.isCancelled, isCurrent() else { throw CancellationError() }
        return .init(receipts: receipts, transactions: transactions)
    }
}

@MainActor final class NativeMembershipRecoveryService: MembershipRecoveryServing {
    let admission: MembershipPurchaseAdmissionServing
    let current: () -> MembershipRecoveryContext?
    let read: () async throws -> NativeSubscriptionReceiptBatch
    let send: ([String], String) async throws -> AISubscriptionSyncResult
    private var transactions: [String: Transaction] = [:]
    private var ownedContext: MembershipRecoveryContext?
    init(admission: MembershipPurchaseAdmissionServing, current: @escaping () -> MembershipRecoveryContext?, read: @escaping () async throws -> NativeSubscriptionReceiptBatch,
         send: @escaping ([String], String) async throws -> AISubscriptionSyncResult) { self.admission = admission; self.current = current; self.read = read; self.send = send }
    func invalidate() { transactions = [:]; ownedContext = nil }
    func inspect(accountID: String) async throws -> MembershipRecoveryAdmission? { try await admission.inspect(accountID: accountID) }
    func owned() async throws -> [MembershipRecoveryReceipt] {
        let context = current()
        do {
            let batch = try await read()
            guard context != nil, current() == context, !Task.isCancelled else { throw CancellationError() }
            transactions = batch.transactions; ownedContext = context; return batch.receipts
        }
        catch AISubscriptionSyncError.accountReview { throw MembershipRecoveryIssue.review }
    }
    func sync(_ receipts: [MembershipRecoveryReceipt], accountID: String) async throws -> MembershipRecoveryConfirmation {
        guard let context = ownedContext, current() == context, context.accountID.utf16.elementsEqual(accountID.utf16) else { throw CancellationError() }
        let toFinish = receipts.compactMap { transactions[$0.proof] }
        let result = try await send(receipts.map(\.proof), accountID)
        guard !Task.isCancelled, current() == context else { throw CancellationError() }
        if MembershipFlowPolicy.mayFinishReceipt(status: result.status) {
            for transaction in toFinish {
                guard !Task.isCancelled, current() == context else { throw CancellationError() }
                await transaction.finish()
            }
        }
        return .init(status: result.status, provider: result.provider, plan: result.plan?.rawValue)
    }
    func refresh(context: MembershipRecoveryContext) async throws { /* The existing send path refreshes the profile after verified sync. */ }
}
