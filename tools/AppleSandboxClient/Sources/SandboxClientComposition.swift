import Foundation

@MainActor enum SandboxClientComposition {
    static func makeDefault() -> SandboxCaptureStore {
        let files = LocalReceiptFiles(root: {
            try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                        appropriateFor: nil, create: true)
        }, protection: DeviceReceiptProtection())
        return SandboxCaptureStore(gateway: SandboxStoreKitGateway(),
            journal: AttemptJournal(storage: DeviceKeychainStorage()), evidence: ProtectedReceiptStore(files: files),
            buildSealed: !SandboxPolicy.compiledForPurchase, authorization: { try SandboxPolicy.authorize() }, clock: { .now })
    }
}
