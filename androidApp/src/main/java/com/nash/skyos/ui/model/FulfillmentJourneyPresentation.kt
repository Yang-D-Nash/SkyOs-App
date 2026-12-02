package com.nash.skyos.ui.model

/** Read-only orientation, never permission to advance or proof of external production. */
data class FulfillmentJourneyPresentation(val saved: String?, val draft: String, val loaded: Boolean) {
    enum class Cue { Saved, Draft, Neutral }
    companion object { val stages = listOf("preparing", "ordered", "shipped", "completed") }
    fun cue(stage: String): Cue = when {
        stage !in stages -> Cue.Neutral
        stage == saved -> Cue.Saved
        loaded && stage == draft -> Cue.Draft
        else -> Cue.Neutral
    }
    val guidance: String get() = when {
        !loaded -> "unavailable"
        draft !in stages || saved !in stages -> "unknown"
        else -> draft
    }
}
