package com.nash.skyos.ui.model

import java.util.Locale

/** Loaded private records only. No reconciliation, financial decisions or remote search. */
data class OwnerReviewRecord(val id: String, val values: Map<String, String>, val mode: Boolean?) {
    companion object {
        val billingFields = listOf("status", "providerEventId", "customerId", "subscriptionId", "objectId", "expectedUid", "resolvedUid", "requestId")
        val outboxFields = listOf("status", "requestId")
    }
    fun text(key: String): String? = values[key]?.takeIf { it.isNotBlank() }
    fun matches(query: String, environment: String, projectOutbox: Boolean): Boolean {
        val term = query.trim().lowercase(Locale.ROOT)
        val fields = if (projectOutbox) outboxFields else billingFields + listOf("eventType", "reason")
        val searchMatch = term.isEmpty() || (listOf(id) + fields.mapNotNull(::text)).any { it.lowercase(Locale.ROOT).contains(term) }
        val environmentMatch = projectOutbox || environment == "all" || environment == "live" && mode == true ||
            environment == "test" && mode == false || environment == "unknown" && mode == null
        return searchMatch && environmentMatch
    }
    val reasonToken: String get() = when (values["reason"]) {
        "account_missing" -> "missing"
        "account_lifecycle_blocked" -> "blocked"
        "account_mapping_conflict" -> "conflict"
        else -> "unknown"
    }
    val outboxToken: String get() = when (values["status"]) {
        "queued", "retry_wait" -> "queued"
        "smtp_missing" -> "smtp_missing"
        "sending" -> "sending"
        "sent" -> "sent"
        "delivery_unknown" -> "unknown"
        "request_missing" -> "missing"
        else -> "other"
    }
}

/** In-memory viewport/disclosure only. Native account scopes own creation and destruction. */
data class OwnerReviewWindow(val page: Int = 0, val expanded: Set<String> = emptySet()) {
    companion object { const val pageSize = 6 }
    fun pageCount(total: Int): Int = if (total > 0) (total - 1) / pageSize + 1 else 1
    fun currentPage(total: Int): Int = page.coerceIn(0, pageCount(total) - 1)
    fun visibleRange(total: Int): IntRange {
        val count = total.coerceAtLeast(0)
        val start = currentPage(total) * pageSize
        return start until (start + minOf(pageSize, count - start))
    }
    fun move(value: Int, total: Int): OwnerReviewWindow = copy(page = value.coerceIn(0, pageCount(total) - 1))
    fun toggle(id: String): OwnerReviewWindow = if (id.isEmpty()) this else copy(expanded = if (id in expanded) expanded - id else expanded + id)
    fun reconcile(loadedIDs: List<String>, filteredCount: Int): OwnerReviewWindow = copy(expanded = expanded.intersect(loadedIDs.toSet())).move(page, filteredCount)
}
