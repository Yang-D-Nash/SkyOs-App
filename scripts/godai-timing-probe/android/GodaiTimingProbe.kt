package com.nash.skyos.ui.viewmodel

import android.os.SystemClock
import com.nash.skyos.data.AiTextDelivery
import com.nash.skyos.ui.viewmodel.AiTextTiming.Outcome
import com.nash.skyos.ui.viewmodel.AiTextTiming.Source

private fun start(delivery: AiTextDelivery): AiTextTiming {
    SystemClock.reset()
    return checkNotNull(AiTextTiming.start { delivery })
}

fun main() {
    val stream = start(AiTextDelivery.Streaming)
    SystemClock.moveTo(5)
    stream.feedback()
    SystemClock.moveTo(80)
    stream.firstText(Source.Delta)
    SystemClock.moveTo(110)
    stream.firstText(Source.Delta)
    SystemClock.moveTo(140)
    stream.firstText(Source.Final)
    SystemClock.moveTo(150)
    stream.finish(Outcome.Completed)

    val complete = start(AiTextDelivery.CompleteResponse)
    SystemClock.moveTo(5)
    complete.feedback()
    SystemClock.moveTo(110)
    complete.firstText(Source.Final)
    SystemClock.moveTo(125)
    complete.finish(Outcome.Completed)

    val cancelled = start(AiTextDelivery.Streaming)
    SystemClock.moveTo(5)
    cancelled.feedback()
    SystemClock.moveTo(45)
    cancelled.finish(Outcome.Cancelled)
    SystemClock.moveTo(75)
    cancelled.feedback()
    cancelled.firstText(Source.Delta)
    cancelled.finish(Outcome.Completed)
}
