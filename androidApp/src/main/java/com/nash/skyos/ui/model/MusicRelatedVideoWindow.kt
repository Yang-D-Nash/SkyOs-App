package com.nash.skyos.ui.model

/** Bounded disclosure/navigation only. Never catalog, selection or playback authority. */
@ConsistentCopyVisibility
data class MusicRelatedVideoWindow private constructor(val expanded: Boolean = false, val page: Int = 0) {
    fun pageCount(total: Int): Int = if (total > 0) (total - 1) / pageSize + 1 else 1
    fun currentPage(total: Int): Int = page.coerceIn(0, pageCount(total) - 1)
    fun visibleRange(total: Int): IntRange {
        val count = total.coerceAtLeast(0)
        val start = currentPage(count) * pageSize
        return start until (start + minOf(pageSize, count - start))
    }
    fun move(requested: Int, total: Int): MusicRelatedVideoWindow = copy(page = requested.coerceIn(0, pageCount(total) - 1))
    fun toggle(total: Int, selectedIndex: Int?): MusicRelatedVideoWindow = copy(expanded = !expanded).enter(total, selectedIndex)
    fun enter(total: Int, selectedIndex: Int?): MusicRelatedVideoWindow =
        copy(page = if (expanded && selectedIndex != null && selectedIndex in 0 until total)
            selectedIndex / pageSize else currentPage(total))
    fun reconcile(previous: List<String>, current: List<String>): MusicRelatedVideoWindow {
        val currentIDs = current.toHashSet()
        if (previous.none { it in currentIDs }) return MusicRelatedVideoWindow()
        val anchor = visibleRange(previous.size).firstOrNull()?.let(previous::get)
        val index = current.indexOf(anchor)
        return move(if (index >= 0) index / pageSize else page, current.size)
    }
    companion object {
        const val pageSize = 3
        fun restore(expanded: Boolean, page: Int): MusicRelatedVideoWindow =
            if (page < 0) MusicRelatedVideoWindow() else MusicRelatedVideoWindow(expanded, page)
        fun initial(): MusicRelatedVideoWindow = MusicRelatedVideoWindow()
    }
}
