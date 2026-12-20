package com.skydown.godai.timingprobe

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.Gravity
import android.widget.LinearLayout
import android.widget.TextView
import com.nash.skyos.data.AiTextDelivery
import com.nash.skyos.ui.viewmodel.AiTextTiming
import com.nash.skyos.ui.viewmodel.AiTextTiming.Outcome
import com.nash.skyos.ui.viewmodel.AiTextTiming.Source

/** Separate and permissionless UI harness; its timings are not app or frame benchmarks. */
class ProbeActivity : Activity() {
    private val handler = Handler(Looper.getMainLooper())
    private lateinit var rows: List<TextView>
    private var running = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val column = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(48, 48, 48, 48)
            setBackgroundColor(Color.rgb(17, 26, 34))
        }
        column.addView(textView("Godai · Lokale UI-Probe", 24f))
        rows = listOf("Streaming", "Komplett", "Abbruch").map {
            textView("$it · bereit", 18f).also(column::addView)
        }
        setContentView(column)
        column.post { runBatch("first") }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.getBooleanExtra("run_again", false)) runBatch("reused")
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }

    private fun textView(value: String, size: Float) = TextView(this).apply {
        text = value
        textSize = size
        setTextColor(Color.rgb(226, 236, 241))
        setPadding(0, 0, 0, 28)
    }

    private fun runBatch(batch: String) {
        if (running) return
        running = true
        Log.i(TAG, "batch=$batch event=started")
        val streaming = checkNotNull(AiTextTiming.start { AiTextDelivery.Streaming })
        state(rows[0], streaming, "Streaming · gesendet")
        later(80) { answer(rows[0], streaming, "Streaming · erste Antwort", Source.Delta) }
        later(110) { answer(rows[0], streaming, "Streaming · Antwort wächst", Source.Delta) }
        later(140) { answer(rows[0], streaming, "Streaming · letzter Text", Source.Final) }
        later(150) {
            rows[0].text = "Streaming · fertig"
            streaming.finish(Outcome.Completed)
            runComplete(batch)
        }
    }

    private fun runComplete(batch: String) {
        val timing = checkNotNull(AiTextTiming.start { AiTextDelivery.CompleteResponse })
        state(rows[1], timing, "Komplett · gesendet")
        later(110) { answer(rows[1], timing, "Komplett · Antwort da", Source.Final) }
        later(125) {
            rows[1].text = "Komplett · fertig"
            timing.finish(Outcome.Completed)
            runCancellation(batch)
        }
    }

    private fun runCancellation(batch: String) {
        val timing = checkNotNull(AiTextTiming.start { AiTextDelivery.Streaming })
        state(rows[2], timing, "Abbruch · gesendet")
        later(45) {
            rows[2].text = "Abbruch · gestoppt"
            timing.finish(Outcome.Cancelled)
        }
        later(75) {
            timing.firstText(Source.Delta) // Deliberately late fixture; not published in the UI.
            timing.finish(Outcome.Completed)
            running = false
            Log.i(TAG, "batch=$batch event=finished")
        }
    }

    private fun state(row: TextView, timing: AiTextTiming, text: String) = later(5) {
        row.text = text
        timing.feedback()
    }

    private fun answer(row: TextView, timing: AiTextTiming, text: String, source: Source) {
        row.text = text
        timing.firstText(source)
    }

    private fun later(milliseconds: Long, action: () -> Unit) {
        handler.postDelayed({ action() }, milliseconds)
    }

    companion object {
        private const val TAG = "GodaiNativeProbe"
    }
}
