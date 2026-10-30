package com.nash.skyos.model.chat

data class AppNotificationItem(val id: String, val title: String, val body: String, val category: String,
    val reference: String, val createdAt: Long, val read: Boolean)
data class AppNotificationPage(val items: List<AppNotificationItem>, val preferences: Map<String, Boolean>,
    val revision: Int, val enabled: Boolean, val before: String?)
data class AppNotificationTarget(val type: String, val reference: String, val chat: ChatSummary?, val support: SupportTicket? = null)
interface AppNotificationRepository {
    suspend fun load(before: String? = null): AppNotificationPage
    suspend fun save(preferences: Map<String, Boolean>, revision: Int): Int
    suspend fun resolve(id: String): AppNotificationTarget
    suspend fun markRead(id: String)
}
