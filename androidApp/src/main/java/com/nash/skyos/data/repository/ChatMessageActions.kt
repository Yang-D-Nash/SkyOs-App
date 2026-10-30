package com.nash.skyos.data.repository

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.os.PersistableBundle

/** Only invoked by an explicit message action; no transcript/contact metadata or Firebase IO. */
class ChatMessageActions(private val context: Context) {
    fun copy(text: String): Boolean = runCatching {
        val clip = ClipData.newPlainText("Nachricht", text)
        clip.description.extras = PersistableBundle().apply { putBoolean("android.content.extra.IS_SENSITIVE", true) }
        val clipboard = checkNotNull(context.getSystemService(ClipboardManager::class.java))
        clipboard.setPrimaryClip(clip)
    }.isSuccess

    fun share(text: String): Boolean = runCatching {
        val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
        context.startActivity(Intent.createChooser(send, "Nachricht teilen").addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }.isSuccess
}
