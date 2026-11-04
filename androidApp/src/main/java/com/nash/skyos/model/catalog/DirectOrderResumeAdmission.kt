package com.nash.skyos.model.catalog

/** Explicit local recovery admission, not authentication or payment authority. */
object DirectOrderResumeAdmission {
    fun allows(expectedRequest: String, currentRequest: String?, expectedEpoch: String, currentEpoch: String,
        owner: String, currentOwner: String?, busy: Boolean, blocked: Boolean): Boolean =
        expectedRequest.isNotEmpty() && expectedEpoch.isNotEmpty() && owner.isNotEmpty() && !busy && !blocked &&
            expectedRequest == currentRequest && expectedEpoch == currentEpoch && owner == currentOwner
}
