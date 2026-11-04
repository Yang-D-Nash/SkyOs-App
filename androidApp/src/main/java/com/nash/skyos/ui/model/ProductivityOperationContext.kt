package com.nash.skyos.ui.model

/** Account re-entry must not make an earlier task/note response current again. No SDK authority. */
data class ProductivityOperationContext(val uid: String, val generation: Long) {
    fun isCurrent(currentUID: String?, currentGeneration: Long): Boolean =
        uid == currentUID && generation == currentGeneration
}
