package com.nash.skyos.data

import android.content.Context

/** Merkt lokal, ob die Co-Writer-Kurzanleitung schon gesehen wurde. Kein Konto, kein Netz. iOS: `@AppStorage`. */
object CoWriterGuidePreferences {
    private const val preferencesName = "cowriter_guide"
    private const val seenKey = "cowriter.guide.seen"

    fun isSeen(context: Context): Boolean =
        context.getSharedPreferences(preferencesName, Context.MODE_PRIVATE).getBoolean(seenKey, false)

    fun setSeen(context: Context, seen: Boolean) {
        context.getSharedPreferences(preferencesName, Context.MODE_PRIVATE).edit().putBoolean(seenKey, seen).apply()
    }
}
