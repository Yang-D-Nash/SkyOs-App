/// Admission to an explicit local recovery action, not authentication or payment authority.
enum DirectOrderResumeAdmission {
    static func allows(expectedRequest: String, currentRequest: String?, expectedEpoch: String, currentEpoch: String,
                       owner: String, currentOwner: String?, busy: Bool, blocked: Bool) -> Bool {
        !expectedRequest.isEmpty && !expectedEpoch.isEmpty && !owner.isEmpty && !busy && !blocked &&
            expectedRequest == currentRequest && expectedEpoch == currentEpoch && owner == currentOwner
    }
}
