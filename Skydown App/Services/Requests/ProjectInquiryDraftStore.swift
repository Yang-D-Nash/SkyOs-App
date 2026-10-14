import Foundation

enum ProjectInquiryDraftStoreError: Error {
    case differentAccount
    case submissionLocked
    case invalidStoredState
}

struct StoredProjectInquiry: Codable {
    let version: Int
    let ownerUID: String?
    let draft: ProjectInquiryDraft
    let frozen: Bool
    let receipt: ProjectInquiryReceipt?
}

/// Small private journal. No UI or network integration is enabled by constructing this store.
@MainActor
final class ProjectInquiryDraftStore {
    private let fileURL: URL

    init(directory: URL? = nil) throws {
        let root = try directory ?? FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask,
            appropriateFor: nil, create: true
        ).appendingPathComponent("ProjectInquiry", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        var excludedRoot = root
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try excludedRoot.setResourceValues(values)
        fileURL = root.appendingPathComponent("draft-v1.json")
    }

    func load(ownerUID: String?) throws -> StoredProjectInquiry? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let data = try Data(contentsOf: fileURL)
        guard data.count <= 65_536 else { throw ProjectInquiryDraftStoreError.invalidStoredState }
        let stored = try JSONDecoder().decode(StoredProjectInquiry.self, from: data)
        guard stored.version == 1, stored.receipt == nil || stored.frozen else {
            throw ProjectInquiryDraftStoreError.invalidStoredState
        }
        guard stored.ownerUID == ownerUID else { throw ProjectInquiryDraftStoreError.differentAccount }
        return stored
    }

    func saveEditing(_ draft: ProjectInquiryDraft, ownerUID: String?) throws {
        if let stored = try load(ownerUID: ownerUID), stored.frozen {
            throw ProjectInquiryDraftStoreError.submissionLocked
        }
        try write(StoredProjectInquiry(version: 1, ownerUID: ownerUID, draft: draft, frozen: false, receipt: nil))
    }

    /// Must succeed before invoking the transport. An uncertain send remains frozen.
    func prepareSubmission(ownerUID: String?) throws -> ProjectInquiryDraft {
        guard let stored = try load(ownerUID: ownerUID), stored.receipt == nil else {
            throw ProjectInquiryDraftStoreError.invalidStoredState
        }
        _ = try stored.draft.payload()
        try write(StoredProjectInquiry(version: 1, ownerUID: ownerUID, draft: stored.draft, frozen: true, receipt: nil))
        return stored.draft
    }

    func recordReceipt(_ receipt: ProjectInquiryReceipt, for requestID: String, ownerUID: String?) throws {
        guard let stored = try load(ownerUID: ownerUID), stored.frozen,
              stored.draft.clientRequestID == requestID else {
            throw ProjectInquiryDraftStoreError.invalidStoredState
        }
        try write(StoredProjectInquiry(version: 1, ownerUID: ownerUID, draft: stored.draft, frozen: true, receipt: receipt))
    }

    /// Pending submissions cannot silently be discarded or replaced with a fresh ID.
    func clearResolvedOrEditing(ownerUID: String?) throws {
        guard let stored = try load(ownerUID: ownerUID) else { return }
        guard !stored.frozen || stored.receipt != nil else { throw ProjectInquiryDraftStoreError.submissionLocked }
        try FileManager.default.removeItem(at: fileURL)
    }

    private func write(_ stored: StoredProjectInquiry) throws {
        let data = try JSONEncoder().encode(stored)
        guard data.count <= 65_536 else { throw ProjectInquiryDraftStoreError.invalidStoredState }
        try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
    }
}
