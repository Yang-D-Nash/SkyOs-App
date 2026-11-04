package com.nash.skyos.ui.model

/** Message-local presentation only. A saved progress record is not evidence of a live run. */
internal enum class AiReplyActivityPresentation {
    Hidden, Waiting, Partial, Recorded;

    val isPlaceholder: Boolean get() = this == Waiting || this == Recorded
    val animates: Boolean get() = this == Waiting

    companion object {
        fun resolve(assistant: Boolean, streaming: Boolean, hasText: Boolean,
            progressRecord: Boolean): AiReplyActivityPresentation = when {
            !assistant -> Hidden
            progressRecord -> if (streaming) Waiting else Recorded
            !streaming -> Hidden
            hasText -> Partial
            else -> Waiting
        }
    }
}
