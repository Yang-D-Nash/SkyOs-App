package com.nash.skyos.ui.viewmodel

import com.nash.skyos.data.AiTextDelivery

/** Release variant never creates a timer or logs a sample. */
@Suppress("UNUSED_PARAMETER")
internal class AiTextTiming private constructor() {
    enum class Source { Delta, Final }
    enum class Outcome { Completed, Blocked, Retryable, Failed, Cancelled }

    fun feedback() = Unit
    fun firstText(source: Source) = Unit
    fun finish(outcome: Outcome) = Unit

    companion object {
        fun start(delivery: () -> AiTextDelivery): AiTextTiming? = null
    }
}
