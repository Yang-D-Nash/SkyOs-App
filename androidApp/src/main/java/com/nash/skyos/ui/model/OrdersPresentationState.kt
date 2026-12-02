package com.nash.skyos.ui.model

/** Loaded-list viewport only. No order, payment, IO or persisted private state. */
data class OrdersPresentationState(
    val page: Int = 0,
    val expanded: Set<String> = emptySet(),
    private val requestedID: String? = null,
    private val focusConsumed: Boolean = false,
) {
    companion object {
        const val pageSize = 6
        fun key(id: String?, index: Int): String = if (id.isNullOrEmpty()) "missing:$index" else "order:$id"
        fun entryKeys(ids: List<String?>): List<String> {
            val counts = ids.filterNotNull().filter(String::isNotEmpty).groupingBy { it }.eachCount()
            return ids.mapIndexed { index, id ->
                if (id.isNullOrEmpty()) "missing:$index" else if (counts[id] == 1) key(id, index) else "ambiguous:$index"
            }
        }
    }
    fun pageCount(total: Int): Int = if (total > 0) (total - 1) / pageSize + 1 else 1
    fun currentPage(total: Int): Int = page.coerceIn(0, pageCount(total) - 1)
    fun visibleRange(total: Int): IntRange {
        val count = total.coerceAtLeast(0)
        val start = currentPage(total) * pageSize
        return start until (start + minOf(pageSize, count - start))
    }
    fun move(value: Int, total: Int): OrdersPresentationState = copy(page = value.coerceIn(0, pageCount(total) - 1))
    fun toggle(key: String): OrdersPresentationState = if (key.isEmpty()) this else copy(expanded = if (key in expanded) expanded - key else expanded + key)
    fun reconcile(ids: List<String?>): OrdersPresentationState = copy(
        expanded = expanded.intersect(entryKeys(ids).filter { it.startsWith("order:") }.toSet()),
    ).move(page, ids.size)
    fun focus(id: String?, ids: List<String?>): Pair<OrdersPresentationState, Int?> {
        val current = if (requestedID != id) copy(requestedID = id, focusConsumed = false) else this
        if (id.isNullOrEmpty() || current.focusConsumed) return current to null
        val matches = ids.indices.filter { ids[it] == id }
        val index = matches.singleOrNull() ?: return current to null
        return current.move(index / pageSize, ids.size).copy(
            expanded = current.expanded + key(id, index), focusConsumed = true,
        ) to index
    }
}
