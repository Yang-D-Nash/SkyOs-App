package com.nash.skyos.data

import android.app.Application
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.util.Log
import androidx.core.app.NotificationChannelCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.messaging.FirebaseMessaging
import com.nash.skyos.MainActivity
import com.nash.skyos.R
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import java.util.UUID

data class NotificationRequest(val show: Boolean = false, val uid: String? = null, val eventId: String? = null, val incoming: Boolean = false)
object AppNotificationCoordinator {
    private val mutable = MutableStateFlow(NotificationRequest())
    val state = mutable.asStateFlow()
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private var initialized = false
    private var context: Application? = null
    private var oldUid: String? = null
    private val syncLock = Mutex()
    private var lastSyncKey = ""
    private var lastSyncAt = 0L
    @Volatile var foreground = false
    private fun prefs() = checkNotNull(context).getSharedPreferences("notification_device_v1", Context.MODE_PRIVATE)
    @Synchronized private fun installation(): String = prefs().getString("installation", null) ?: UUID.randomUUID().toString().also { prefs().edit().putString("installation", it).apply() }
    @Synchronized private fun nextGeneration(): Long = (prefs().getLong("generation", 0L) + 1L).also { prefs().edit().putLong("generation", it).apply() }
    @Synchronized fun start(appContext: Application) {
        if (initialized) { return }
        initialized = true
        context = appContext
        val manager = NotificationManagerCompat.from(checkNotNull(context))
        mapOf("chats" to "Chats & Kontaktanfragen", "orders" to "Bestellungen & Zahlungen", "support" to "Support-Antworten").forEach { (key, title) ->
            manager.createNotificationChannel(NotificationChannelCompat.Builder("skyos_$key", NotificationManagerCompat.IMPORTANCE_DEFAULT).setName(title).setShowBadge(false).build())
        }
        FirebaseAuth.getInstance().addAuthStateListener { auth ->
            val next = auth.currentUser?.takeUnless { it.isAnonymous }?.uid
            val old = oldUid; oldUid = next
            if (old != next) {
                lastSyncKey = ""
                manager.cancelAll()
                val pending = mutable.value
                mutable.value = if (pending.uid == next && next != null) pending.copy(show = true) else NotificationRequest()
                if (old != null) { val generation = nextGeneration(); scope.launch { revoke(old, generation) } }
            }
            syncDevice()
        }
    }
    private suspend fun revoke(uid: String, generation: Long = nextGeneration()) {
        val token = prefs().getString("token", null) ?: return
        synchronized(this) {
            if (prefs().getLong("pendingGeneration", 0) <= generation) prefs().edit()
                .putString("pendingUid", uid).putString("pendingToken", token).putLong("pendingGeneration", generation).apply()
        }
        flushRevocation()
    }
    private suspend fun flushRevocation() {
        val pending = synchronized(this) {
            Triple(prefs().getString("pendingUid", null), prefs().getString("pendingToken", null), prefs().getLong("pendingGeneration", 0))
        }
        if (pending.first == null || pending.second == null) return
        runCatching {
            FirebaseFunctions.getInstance("us-central1").callWithAppCheckRetry("notificationsV1",
                mapOf("action" to "revoke", "uid" to pending.first!!, "token" to pending.second!!,
                    "installation" to installation(), "generation" to pending.third))
            synchronized(this) {
                if (prefs().getLong("pendingGeneration", 0) == pending.third) prefs().edit().remove("pendingUid").remove("pendingToken").remove("pendingGeneration").apply()
            }
        }
    }
    fun syncDevice() {
        if (!initialized) return
        scope.launch { syncLock.withLock {
            flushRevocation()
            val user = FirebaseAuth.getInstance().currentUser?.takeUnless { it.isAnonymous } ?: return@launch
            if (!NotificationPermissionCoordinator.areNotificationsEnabled(checkNotNull(context))) {
                if (lastSyncKey != "disabled:${user.uid}" || System.currentTimeMillis() - lastSyncAt >= 21600000L) {
                    revoke(user.uid); lastSyncKey = "disabled:${user.uid}"; lastSyncAt = System.currentTimeMillis()
                }
                return@launch
            }
            runCatching {
                val token = FirebaseMessaging.getInstance().token.await()
                if (FirebaseAuth.getInstance().currentUser?.uid != user.uid) return@runCatching
                val key = "${user.uid}|$token"
                if (lastSyncKey == key && System.currentTimeMillis() - lastSyncAt < 21600000L) return@runCatching
                val generation = nextGeneration()
                prefs().edit().putString("token", token).apply()
                FirebaseFunctions.getInstance("us-central1").callWithAppCheckRetry("notificationsV1",
                    mapOf("action" to "register", "uid" to user.uid, "token" to token, "platform" to "android", "installation" to installation(), "generation" to generation))
                if (FirebaseAuth.getInstance().currentUser?.uid == user.uid) { lastSyncKey = key; lastSyncAt = System.currentTimeMillis() }
            }
        } }
    }
    fun open() { mutable.value = NotificationRequest(show = true) }
    fun close() { mutable.value = NotificationRequest() }
    private fun valid(data: Map<String, String>): Boolean = data["v"] == "1" && data["type"] == "skyos_notification" &&
        data["eventId"]?.matches(Regex("[a-f0-9]{64}")) == true && data["uid"]?.matches(Regex("[A-Za-z0-9_-]{1,128}")) == true
    fun handleIntent(intent: Intent?) {
        val data = listOf("v", "type", "eventId", "uid").associateWith { intent?.getStringExtra(it).orEmpty() }
        if (!valid(data)) return
        mutable.value = NotificationRequest(show = FirebaseAuth.getInstance().currentUser?.uid == data["uid"], uid = data["uid"], eventId = data["eventId"])
    }
    fun receive(appContext: Application, data: Map<String, String>) {
        start(appContext)
        if (!valid(data) || FirebaseAuth.getInstance().currentUser?.uid != data["uid"]) return
        if (foreground) { mutable.value = mutable.value.copy(incoming = true); return }
        if (!NotificationPermissionCoordinator.areNotificationsEnabled(appContext)) return
        val category = data["category"]?.takeIf { it in listOf("chats", "orders", "support") } ?: return
        val intent = Intent(appContext, MainActivity::class.java).setData(Uri.parse("skyos-notification://event/${data["eventId"]}"))
        data.forEach { (key, value) -> intent.putExtra(key, value) }
        val pending = PendingIntent.getActivity(appContext, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val notification = NotificationCompat.Builder(appContext, "skyos_$category").setSmallIcon(R.drawable.ic_notification_skyos)
            .setContentTitle(appContext.getString(R.string.app_name))
            .setContentText(appContext.getString(R.string.notification_app_update_generic))
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setContentIntent(pending).setAutoCancel(true).setOnlyAlertOnce(true).build()
        try {
            NotificationManagerCompat.from(appContext).notify(data["group"] ?: data.getValue("eventId"), 0, notification)
        } catch (error: SecurityException) {
            // The OS permission can be revoked after the earlier permission check.
            // Do not log payloads, account identifiers or exception messages.
            Log.w("AppNotifications", "Notification permission unavailable (${error.javaClass.simpleName})")
        }
    }
}
