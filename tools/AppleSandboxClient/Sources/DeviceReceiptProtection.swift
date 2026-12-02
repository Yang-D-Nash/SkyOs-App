import Foundation

struct DeviceReceiptProtection: ReceiptProtection {
    var creationOptions: Data.WritingOptions { .completeFileProtection }
    func apply(to url: URL, mode: Int) throws {
        try FileManager.default.setAttributes([.protectionKey: FileProtectionType.complete, .posixPermissions: mode], ofItemAtPath: url.path)
    }
    func verify(at url: URL, mode: Int) throws {
        let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
        guard (attributes[.posixPermissions] as? NSNumber)?.intValue == mode,
              attributes[.protectionKey] as? FileProtectionType == .complete,
              try url.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true
        else { throw CaptureFailure.storageUnavailable }
    }
}
