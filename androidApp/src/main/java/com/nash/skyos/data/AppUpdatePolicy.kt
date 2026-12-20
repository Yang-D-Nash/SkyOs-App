package com.nash.skyos.data

internal object AppUpdatePolicy {
    fun requiresUpdate(installed: Long?, minimum: String, storeAvailable: String): Boolean {
        val floor = build(minimum) ?: return false
        val available = build(storeAvailable) ?: return false
        return installed != null && installed > 0 && available >= floor && installed < floor
    }

    private fun build(raw: String): Int? =
        raw.takeIf { it.length in 1..10 && it.all { digit -> digit in '0'..'9' } }
            ?.toIntOrNull()?.takeIf { it > 0 }
}
