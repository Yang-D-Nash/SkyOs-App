package godai.core

/** A single generateAiText call. The host supplies the UUID, locale and transport lifecycle. */
data class TextRequest(
    val prompt: String,
    val mode: String,
    val aiLevel: String,
    val requestId: String,
    val appLanguage: String,
    val workspace: WorkspaceSelection? = null,
) {
    fun payload(): Map<String, Any> {
        val normalized = prompt.trim()
        require(normalized.isNotEmpty() && normalized.length <= MaximumRequestCharacters)
        require(mode in supportedModes)
        require(aiLevel in supportedLevels)
        return buildMap {
            put("prompt", normalized)
            put("mode", mode)
            put("aiLevel", aiLevel)
            put("requestId", requestId)
            put("appLanguage", appLanguage)
            workspace?.let { selection ->
                put("sessionId", selection.sessionId.uppercase())
                selection.projectId?.let { put("projectId", it) }
                selection.assistantId?.let { put("assistantId", it) }
            }
        }
    }

    companion object {
        const val MaximumRequestCharacters = 12_000
        private val supportedModes = setOf("general", "faq", "caption", "release_plan", "briefing", "merch_copy", "video_concept")
        private val supportedLevels = setOf("standard", "advanced", "pro")
    }
}
