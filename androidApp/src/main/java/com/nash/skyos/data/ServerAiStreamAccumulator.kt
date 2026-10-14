package com.nash.skyos.data

/** Backend delta validation only; no network or UI side effects. */
class ServerAiStreamAccumulator {
    var text: String = ""
        private set
    var completed: Boolean = false
        private set

    fun append(delta: String): String {
        require(!completed && text.length.toLong() + delta.length <= MaximumUtf16Units)
        text += delta
        return text
    }

    fun finish(reply: String): String {
        val final = reply.trim()
        require(!completed && final.isNotEmpty() && final.length <= MaximumUtf16Units)
        require(text.isEmpty() || text.trim() == final)
        completed = true
        text = final
        return final
    }

    companion object { const val MaximumUtf16Units = 64_000 }
}
