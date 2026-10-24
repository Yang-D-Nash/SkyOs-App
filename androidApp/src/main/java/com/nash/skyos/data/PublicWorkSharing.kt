package com.nash.skyos.data

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent

/** User-initiated chooser only. Share a canonical public URL, never internal notes or IDs. */
fun sharePublicVideo(context: Context, title: String, rawUrl: String): Boolean {
    val url = resolveYouTubeExternalUrl(rawUrl) ?: return false
    val intent = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_TEXT, "${title.trim()}\n$url")
    }
    return try {
        context.startActivity(Intent.createChooser(intent, null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (_: ActivityNotFoundException) { false }
      catch (_: SecurityException) { false }
}
