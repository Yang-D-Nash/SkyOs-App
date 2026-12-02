import Foundation
import StoreKit

@MainActor final class SandboxStoreKitGateway: SandboxStoreServing {
    private var preparedProduct: Product?
    private var retained: (Transaction, CapturedReceipt)?

    func inspect() async throws -> SandboxProduct {
        try await verifyEnvironment()
        let products = try await Product.products(for: [SandboxPolicy.productID])
        guard products.count == 1, let product = products.first, product.id == SandboxPolicy.productID,
              product.type == .autoRenewable, let period = product.subscription?.subscriptionPeriod,
              period.unit == .month, period.value == 1
        else { throw CaptureFailure.product }
        preparedProduct = product
        return SandboxProduct(id: product.id, displayPrice: product.displayPrice)
    }

    func verifyEnvironment() async throws {
        let result = try await AppTransaction.shared
        guard case .verified(let app) = result, app.bundleID == SandboxPolicy.bundleID,
              app.environment == .sandbox,
              app.appID == nil || app.appID == SandboxPolicy.appAppleID,
              let storefront = await Storefront.current, storefront.countryCode == SandboxPolicy.storefront
        else { throw CaptureFailure.environment }
    }

    func assertNoExistingSubscription() async throws {
        var count = 0
        for await result in Transaction.unfinished {
            try Task.checkCancellation()
            count += 1
            guard count <= SandboxPolicy.maximumObservations else { throw CaptureFailure.existingEntitlement }
            guard case .verified(let transaction) = result else { throw CaptureFailure.invalidReceipt }
            if transaction.productType == .autoRenewable { throw CaptureFailure.existingEntitlement }
        }
        for await result in Transaction.currentEntitlements {
            try Task.checkCancellation()
            count += 1
            guard count <= SandboxPolicy.maximumObservations else { throw CaptureFailure.existingEntitlement }
            guard case .verified(let transaction) = result else { throw CaptureFailure.invalidReceipt }
            if transaction.productType == .autoRenewable { throw CaptureFailure.existingEntitlement }
        }
    }

    private func receipt(_ result: VerificationResult<Transaction>, context: CaptureContext) throws -> CapturedReceipt {
        guard case .verified(let transaction) = result,
              transaction.environment == .sandbox, transaction.appBundleID == SandboxPolicy.bundleID,
              transaction.productID == SandboxPolicy.productID, transaction.productType == .autoRenewable,
              transaction.ownershipType == .purchased, transaction.purchasedQuantity == 1,
              transaction.appAccountToken == context.accountToken,
              transaction.id > 0, transaction.originalID > 0,
              transaction.revocationDate == nil, !transaction.isUpgraded,
              let expiry = transaction.expirationDate, expiry > transaction.purchaseDate,
              transaction.purchaseDate <= Date.now.addingTimeInterval(300),
              transaction.storefront.countryCode == SandboxPolicy.storefront
        else { throw CaptureFailure.invalidReceipt }
        let jws = result.jwsRepresentation
        guard !jws.isEmpty, jws.utf8.count <= SandboxPolicy.maximumJWSBytes else { throw CaptureFailure.invalidReceipt }
        let receipt = CapturedReceipt(schemaVersion: 1, purpose: "owned_apple_sandbox_receipt",
            runID: context.runID, localAccountID: context.accountID, appAccountToken: context.accountToken,
            bundleID: SandboxPolicy.bundleID, productID: SandboxPolicy.productID, environment: "Sandbox",
            transactionID: String(transaction.id), originalTransactionID: String(transaction.originalID),
            capturedAt: .now, signedTransaction: jws)
        try receipt.validate(context: context)
        retained = (transaction, receipt)
        return receipt
    }

    func unfinished(context: CaptureContext) async throws -> CapturedReceipt {
        var matches: [VerificationResult<Transaction>] = []
        var count = 0
        for await result in Transaction.unfinished {
            try Task.checkCancellation()
            count += 1
            guard count <= SandboxPolicy.maximumObservations else { throw CaptureFailure.invalidReceipt }
            guard case .verified(let transaction) = result else { throw CaptureFailure.invalidReceipt }
            if transaction.productID == SandboxPolicy.productID, transaction.appAccountToken == context.accountToken {
                matches.append(result)
            }
        }
        guard matches.count == 1, let result = matches.first else { throw CaptureFailure.existingEntitlement }
        return try receipt(result, context: context)
    }

    func purchase(context: CaptureContext) async throws -> SandboxPurchaseOutcome {
        try Task.checkCancellation()
        guard let product = preparedProduct, product.id == SandboxPolicy.productID else { throw CaptureFailure.product }
        preparedProduct = nil
        let result = try await product.purchase(options: [.appAccountToken(context.accountToken),
            .onStorefrontChange(shouldContinuePurchase: { $0.countryCode == SandboxPolicy.storefront })])
        switch result {
        case .success(let verification): return .captured(try receipt(verification, context: context))
        case .pending: return .pending
        case .userCancelled: return .cancelled
        @unknown default: return .unknown
        }
    }

    func finish(_ receipt: CapturedReceipt) async throws {
        guard let (transaction, captured) = retained, captured.matches(receipt) else { throw CaptureFailure.invalidReceipt }
        await transaction.finish()
        retained = nil
    }
}
