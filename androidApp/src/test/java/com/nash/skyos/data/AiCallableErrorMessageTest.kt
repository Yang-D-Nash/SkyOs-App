package com.nash.skyos.data

import com.nash.skyos.R
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class AiCallableErrorMessageTest {
    @Test fun classifiesCentralErrorsWithoutReplacingQuotaOrSecurityDetails() {
        val cases = mapOf("PERMISSION_DENIED" to R.string.ai_server_access_denied,
            "UNAUTHENTICATED" to R.string.ai_server_sign_in,
            "UNAVAILABLE" to R.string.ai_server_unavailable,
            "DEADLINE_EXCEEDED" to R.string.ai_server_timeout,
            "INTERNAL" to R.string.ai_server_internal)
        cases.forEach { (code, resource) -> assertEquals(resource, AiCallableErrorMessage.resourceFor(code)) }
        assertNull(AiCallableErrorMessage.resourceFor("RESOURCE_EXHAUSTED"))
        assertNull(AiCallableErrorMessage.resourceFor("FAILED_PRECONDITION"))
        assertNull(AiCallableErrorMessage.resourceFor("INVALID_ARGUMENT"))
        assertNull(AiCallableErrorMessage.resourceFor("UNKNOWN_CODE"))
    }
}
