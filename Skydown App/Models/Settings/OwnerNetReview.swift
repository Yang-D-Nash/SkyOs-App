import Foundation

struct OwnerNetReviewContext: Equatable, Hashable { let uid: String; let epoch: UInt64 }
struct OwnerNetReportRow: Codable, Equatable, Identifiable {
    let reportKey: String; let reportMonth: String; let status: String
    var id: String { reportKey }
}
struct OwnerNetReportList: Codable { let schemaVersion: Int; let status: String; let limitedTo: Int?; let reports: [OwnerNetReportRow]? }
struct OwnerNetProduct: Codable, Equatable {
    let productId: String; let netEurMicros: Int64; let limitEurMicros: Int64; let allocatedEurMicros: Int64
}
struct OwnerNetReview: Codable, Equatable {
    let schemaVersion: Int; let currency: String; let reportKey: String; let reportMonth: String
    let reviewedAtMillis: Int64; let status: String; let reason: String
    var reportHash: String?; var policyHash: String?; var aiPolicyHash: String?; var policyRevision: String?
    var reportNetEurMicros: Int64?; var reserveEurMicros: Int64?; var limitEurMicros: Int64?
    var allocatedEurMicros: Int64?; var remainingEurMicros: Int64?; var validUntilMillis: Int64?
    var products: [OwnerNetProduct]
    static func hashValid(_ s: String) -> Bool { s.count == 64 && s.utf8.allSatisfy { (48...57).contains($0) || (97...102).contains($0) } }
    var valid: Bool {
        guard schemaVersion == 1, currency == "EUR", Self.hashValid(reportKey), reviewedAtMillis > 0,
              ["ready", "approved", "blocked"].contains(status), products.count <= 16 else { return false }
        if status == "blocked" { return products.isEmpty }
        guard [reportHash, policyHash, aiPolicyHash].allSatisfy({ $0.map(Self.hashValid) == true }),
              let policyRevision, !policyRevision.isEmpty, let net = reportNetEurMicros, let reserve = reserveEurMicros,
              let limit = limitEurMicros, let allocated = allocatedEurMicros, let remaining = remainingEurMicros,
              [net, reserve, limit, allocated, remaining].allSatisfy({ (0...9_007_199_254_740_991).contains($0) }),
              allocated <= limit, remaining == limit - allocated, reserve <= net, limit <= net - reserve,
              let until = validUntilMillis, until > 0, !products.isEmpty, Set(products.map(\.productId)).count == products.count else { return false }
        return products.allSatisfy { !$0.productId.isEmpty && $0.productId.count <= 200 && $0.netEurMicros.magnitude <= 9_007_199_254_740_991 &&
            $0.limitEurMicros >= 0 && $0.limitEurMicros <= max(0, $0.netEurMicros) && $0.allocatedEurMicros >= 0 && $0.allocatedEurMicros <= $0.limitEurMicros }
    }
    func fresh(at now: Int64) -> Bool { reviewedAtMillis <= now && now - reviewedAtMillis < 300_000 && (status != "ready" || (validUntilMillis ?? 0) > now) }
}
struct OwnerNetApproval: Encodable {
    let action = "approve"
    let reportKey: String; let reportHash: String; let policyHash: String; let aiPolicyHash: String; let policyRevision: String
    let reviewedAtMillis: Int64; let requestId: String; let acknowledgePooledFinancing: Bool; let acknowledgeNotBankPayout: Bool
    init?(_ review: OwnerNetReview, requestID: String) {
        guard review.valid, review.status == "ready", let hash = review.reportHash, let policy = review.policyHash,
              let ai = review.aiPolicyHash, let revision = review.policyRevision else { return nil }
        reportKey = review.reportKey; reportHash = hash; policyHash = policy; aiPolicyHash = ai; policyRevision = revision
        reviewedAtMillis = review.reviewedAtMillis; requestId = requestID; acknowledgePooledFinancing = true; acknowledgeNotBankPayout = true
    }
}
struct OwnerNetApprovalResult: Codable { let schemaVersion: Int; let status: String; let reportKey: String; let requestId: String; let credited: Bool }
enum OwnerNetReviewIssue: Error { case invalidResponse, unavailable }
@MainActor protocol OwnerNetReviewServing {
    func reports() async throws -> OwnerNetReportList
    func inspect(_ reportKey: String) async throws -> OwnerNetReview
    func approve(_ approval: OwnerNetApproval) async throws -> OwnerNetApprovalResult
}
enum OwnerNetReviewPhase { case idle, loading, unavailable, list, review, submitting, confirmed, needsCheck, expired, failed }
struct OwnerNetReviewState {
    var phase: OwnerNetReviewPhase = .idle
    var reports: [OwnerNetReportRow] = []; var review: OwnerNetReview?
    var pooled = false; var notPayout = false
    var busy: Bool { phase == .loading || phase == .submitting }
}
