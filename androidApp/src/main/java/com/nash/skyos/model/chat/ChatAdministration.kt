package com.nash.skyos.model.chat

data class ChatReportExcerpt(val text: String, val sentAt: Long, val reported: Boolean)
data class ChatReport(val id: String, val reason: String, val status: String, val revision: Long,
    val createdAt: Long, val decision: String?, val note: String?, val excerpt: List<ChatReportExcerpt>)
data class ChatOperations(val revision: Long, val enabled: Boolean, val moderationReady: Boolean,
    val deletionReady: Boolean, val lockdown: Boolean, val day: String, val observedAt: Long,
    val actions: Long?, val sendAttempts: Long?, val policy: Map<String, Long>)
interface ChatAdministrationRepository {
    fun observeAccessChanges(onChange: () -> Unit): () -> Unit = { }
    suspend fun reports(cursor: String?): ChatPage<ChatReport>
    suspend fun detail(id: String): ChatReport
    suspend fun resolve(report: ChatReport, decision: String, note: String)
    suspend fun operations(action: String, revision: Long? = null, policy: Map<String, Long>? = null, note: String? = null): ChatOperations
}
