package com.nash.skyos.ui.model

import java.text.Normalizer
import java.util.Locale

/** Local presentation of already-loaded sessions; never sorts, loads or mutates sessions. */
internal class AiConversationSessionWindow(items: List<Item>, query: String = "", requestedPage: Int = 0) {
    data class Item(val id: String, val title: String)

    val visibleIDs: List<String>
    val pageCount: Int
    val currentPage: Int
    val resultCount: Int

    init {
        val needle = normalized(query)
        val matches = items.filter { needle.isEmpty() || normalized(it.title).contains(needle) }
        resultCount = matches.size
        pageCount = if (matches.isEmpty()) 0 else (matches.size - 1) / pageSize + 1
        currentPage = requestedPage.coerceIn(0, (pageCount - 1).coerceAtLeast(0))
        visibleIDs = matches.drop(currentPage * pageSize).take(pageSize).map { it.id }
    }

    companion object {
        /** Ein durchgehender Verlauf statt Blättern (Owner 04.12.), so groß wie der gespeicherte Höchststand. */
        const val pageSize = 40
        private val combiningMarks = Regex("\\p{M}+")

        private fun normalized(value: String): String =
            Normalizer.normalize(value.trim(), Normalizer.Form.NFD)
                .replace(combiningMarks, "")
                .lowercase(Locale.ROOT)
                .replace("ß", "ss")
    }
}

/** contextKey includes a session epoch, so returning to the same account cannot reuse old UI state. */
internal data class AiConversationSessionWindowState(
    val contextKey: String,
    val query: String = "",
    val page: Int = 0,
) {
    fun scopedTo(contextKey: String): AiConversationSessionWindowState =
        if (contextKey == this.contextKey) this else AiConversationSessionWindowState(contextKey)

    fun searching(query: String): AiConversationSessionWindowState = copy(query = query, page = 0)

    fun movingTo(page: Int): AiConversationSessionWindowState = copy(page = page.coerceAtLeast(0))

    fun clampedTo(window: AiConversationSessionWindow): AiConversationSessionWindowState = movingTo(window.currentPage)
}
