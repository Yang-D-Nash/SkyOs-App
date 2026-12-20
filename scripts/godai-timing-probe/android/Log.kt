package android.util

// Replace Android Logcat with exact recorder lines on stdout for validation.
object Log {
    fun d(tag: String, message: String): Int {
        require(tag == "GodaiTextTiming")
        println(message)
        return 0
    }
}
