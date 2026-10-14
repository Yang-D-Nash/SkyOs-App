package com.nash.skyos.data

/** Temporary bounded adapter until native conversation roles replace text history. */
object AiTextContextBuilder {
    const val MaximumUserCharacters = 10_000
    const val MaximumRequestCharacters = 12_000

    fun build(userPrompt: String, historyMessages: List<String>): String {
        require(userPrompt.length <= MaximumUserCharacters) { "Prompt exceeds the request budget" }
        val heading = "Bisheriger Verlauf (Auszug):\n"
        val current = "\n\nNutzeranfrage:\n$userPrompt"
        var remaining = (MaximumRequestCharacters - heading.length - current.length).coerceAtLeast(0)
        val selected = mutableListOf<String>()
        for (message in historyMessages.takeLast(12).asReversed()) {
            val required = message.length + if (selected.isEmpty()) 0 else 1
            if (required > remaining) break
            selected.add(0, message)
            remaining -= required
        }
        return heading + selected.joinToString("\n") + current
    }
}
