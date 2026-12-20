package android.os

// JVM-only adapter. Android builds use the platform's real monotonic clock.
object SystemClock {
    private const val baseMillis = 40_000L
    private var elapsedMillis = baseMillis

    fun reset() {
        elapsedMillis = baseMillis
    }

    fun moveTo(offsetMillis: Long) {
        val targetMillis = baseMillis + offsetMillis
        require(targetMillis >= elapsedMillis)
        elapsedMillis = targetMillis
    }

    fun elapsedRealtimeNanos(): Long = elapsedMillis * 1_000_000L
}
