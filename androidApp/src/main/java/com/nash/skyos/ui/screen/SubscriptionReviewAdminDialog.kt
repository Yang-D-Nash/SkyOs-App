package com.nash.skyos.ui.screen
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SkydownWorkspaceHeader
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownEditorChoiceField
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.BrandActionButton

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Query
import com.google.firebase.firestore.Source
import com.google.firebase.Timestamp
import com.nash.skyos.R
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppSessionStore
import com.skydown.shared.model.isPlatformOwner
import java.text.DateFormat
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.tasks.await

private data class SubscriptionReviewRow(val id: String, val data: Map<String, Any>) {
    fun text(key: String): String = data[key] as? String ?: "—"
}

/** Server-only reads; no mutations, provider links or retained saveable financial data. */
@Composable
fun SubscriptionReviewAdminDialog(onDismiss: () -> Unit, projectOutbox: Boolean = false) {
    val epoch by AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()
    key(projectOutbox, epoch) { OwnerRecordDialog(onDismiss, projectOutbox) }
}

@Composable
private fun OwnerRecordDialog(onDismiss: () -> Unit, projectOutbox: Boolean) {
    val user by AppContainer.currentUser.collectAsStateWithLifecycle()
    val uid = user?.takeIf { it.isPlatformOwner }?.id
    var rows by remember(uid) { mutableStateOf<List<SubscriptionReviewRow>>(emptyList()) }
    var loading by remember(uid) { mutableStateOf(true) }
    var failed by remember(uid) { mutableStateOf(false) }
    var search by remember(uid) { mutableStateOf("") }
    var modeFilter by remember(uid) { mutableStateOf("all") }
    var reload by remember(uid) { mutableIntStateOf(0) }
    var cursor by remember(uid) { mutableStateOf<com.google.firebase.firestore.DocumentSnapshot?>(null) }
    var hasMore by remember(uid) { mutableStateOf(false) }
    var loadMore by remember(uid) { mutableStateOf(false) }
    val fields = if (projectOutbox) listOf("status", "requestId") else
        listOf("status", "providerEventId", "customerId", "subscriptionId", "objectId", "expectedUid", "resolvedUid")
    val collection = if (projectOutbox) "projectInquiryOutbox" else "aiSubscriptionReview"
    val dateField = if (projectOutbox) "createdAt" else "receivedAt"

    LaunchedEffect(uid, reload) {
        val lease = uid?.let(AppSessionStore::captureSession)
        val append = loadMore
        if (!append) { rows = emptyList(); cursor = null; hasMore = false }
        if (uid == null) { onDismiss(); return@LaunchedEffect }
        loading = true
        failed = false
        try {
            var page: Query = FirebaseFirestore.getInstance().collection(collection)
                .orderBy(dateField, Query.Direction.DESCENDING)
                .orderBy(com.google.firebase.firestore.FieldPath.documentId()).limit(100)
            if (append) cursor?.let { page = page.startAfter(it) }
            val result = page.get(Source.SERVER).await()
            val active = AppContainer.currentUser.value
            if (lease != null && AppSessionStore.isCurrent(lease) && active != null && active.id == uid && active.isPlatformOwner) {
                rows = (rows + result.documents.map { SubscriptionReviewRow(it.id, it.data.orEmpty()) }).distinctBy { it.id }
                cursor = result.documents.lastOrNull() ?: cursor
                hasMore = result.size() == 100
            }
        } catch (error: CancellationException) { throw error }
        catch (_: Exception) { failed = true }
        finally { loading = false }
    }
    if (uid == null) return
    val query = search.trim()
    val filtered = rows.filter { row ->
        val mode = row.data["livemode"] as? Boolean
        (query.isEmpty() || (listOf(row.id) + fields.map(row::text)).any { it.contains(query, ignoreCase = true) }) &&
            (projectOutbox || modeFilter == "all" || modeFilter == "live" && mode == true ||
                modeFilter == "test" && mode == false || modeFilter == "unknown" && mode == null)
    }
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
            Column(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Administration).safeDrawingPadding().imePadding().padding(horizontal = 20.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    TextButton(onClick = onDismiss) { Text(stringResource(R.string.billing_review_close)) }
                }
                LazyColumn(modifier = Modifier.weight(1f).fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(16.dp)) {
                    item {
                        SkydownWorkspaceHeader(section = "Owner · Nur lesen",
                            title = stringResource(if (projectOutbox) R.string.project_outbox_title else R.string.billing_review_title),
                            message = stringResource(if (projectOutbox) R.string.project_outbox_notice else R.string.billing_review_notice))
                        val filters = listOf("all" to R.string.billing_review_filter_all,
                            "live" to R.string.billing_review_filter_live, "test" to R.string.billing_review_filter_test,
                            "unknown" to R.string.billing_review_filter_unknown)
                        if (!projectOutbox) SkydownEditorChoiceField(
                            label = stringResource(R.string.billing_review_filter_title), value = modeFilter,
                            choices = filters.map { it.first to stringResource(it.second) }, onChange = { modeFilter = it })
                        Text(stringResource(R.string.billing_review_count, filtered.size, rows.size), style = MaterialTheme.typography.bodySmall)
                        SkydownPremiumTextField(search, onValueChange = { search = it },
                            label = stringResource(R.string.billing_review_search), modifier = Modifier.fillMaxWidth())
                        BrandActionButton(stringResource(R.string.billing_review_refresh),
                            onClick = { loadMore = false; reload++ }, accent = MaterialTheme.colorScheme.primary,
                            enabled = !loading, isLoading = loading, filled = false, modifier = Modifier.fillMaxWidth())
                    }
                    if (loading) {
                        item { SkydownPremiumStatePanel(title = stringResource(R.string.feedback_state_loading),
                            body = stringResource(R.string.billing_review_loading), loading = true) }
                    }
                    if (failed) {
                        item { SkydownPremiumStatePanel(title = stringResource(R.string.feedback_state_error),
                            body = stringResource(R.string.billing_review_error), tone = SkydownFeedbackTone.Error) }
                    }
                    if (filtered.isEmpty() && !loading && !failed) item {
                            Text(stringResource(if (projectOutbox) R.string.project_outbox_empty else if (query.isEmpty() && modeFilter == "all") R.string.billing_review_empty else R.string.billing_review_no_match))
                        }
                        items(filtered, key = { it.id }) { row ->
                            Column(Modifier.fillMaxWidth().testTag("${if (projectOutbox) "project.outbox" else "billing.review"}.entry.${row.id}"), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                if (projectOutbox) {
                                    Text(stringResource(outboxStatusTitle(row.text("status"))), style = MaterialTheme.typography.titleMedium)
                                    (row.data["attempts"] as? Number)?.let { count ->
                                        Text(stringResource(R.string.project_outbox_attempts, count.toInt()), style = MaterialTheme.typography.bodySmall)
                                    }
                                    (row.data["dueAt"] as? Timestamp)?.toDate()?.let { due ->
                                        Text(stringResource(R.string.project_outbox_due), style = MaterialTheme.typography.labelSmall)
                                        Text(DateFormat.getDateTimeInstance().format(due), style = MaterialTheme.typography.bodySmall)
                                    }
                                } else {
                                Text(row.text("eventType"), style = MaterialTheme.typography.titleMedium)
                                Text(stringResource(when (row.text("reason")) {
                                    "account_missing" -> R.string.billing_review_reason_missing
                                    "account_lifecycle_blocked" -> R.string.billing_review_reason_blocked
                                    "account_mapping_conflict" -> R.string.billing_review_reason_conflict
                                    else -> R.string.billing_review_reason_unknown
                                }))
                                Text(when (row.data["livemode"] as? Boolean) { true -> "LIVE"; false -> "TEST"; null -> "—" })
                                }
                                (row.data[dateField] as? Timestamp)?.toDate()?.let { date ->
                                    Text(DateFormat.getDateTimeInstance().format(date), style = MaterialTheme.typography.bodySmall)
                                }
                                fields.forEach { field ->
                                    Text(stringResource(when (field) {
                                        "status" -> R.string.billing_review_field_status
                                        "requestId" -> R.string.project_outbox_reference
                                        "providerEventId" -> R.string.billing_review_field_event
                                        "customerId" -> R.string.billing_review_field_customer
                                        "subscriptionId" -> R.string.billing_review_field_subscription
                                        "objectId" -> R.string.billing_review_field_object
                                        "expectedUid" -> R.string.billing_review_field_expected
                                        else -> R.string.billing_review_field_resolved
                                    }), style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    SelectionContainer { Text(row.text(field), style = MaterialTheme.typography.bodySmall) }
                                }
                                HorizontalDivider()
                            }
                        }
                    if (hasMore && !loading) item {
                        TextButton(onClick = { loadMore = true; reload++ }, modifier = Modifier.heightIn(min = 48.dp)) {
                            Text(stringResource(R.string.billing_review_more))
                        }
                    }
                    item { Spacer(Modifier.height(16.dp)) }
                }
            }
        }
    }
}

private fun outboxStatusTitle(status: String): Int = when (status) {
    "queued", "retry_wait" -> R.string.project_outbox_queued
    "smtp_missing" -> R.string.project_outbox_smtp_missing
    "sending" -> R.string.project_outbox_sending
    "sent" -> R.string.project_outbox_sent
    "delivery_unknown" -> R.string.project_outbox_unknown
    "request_missing" -> R.string.project_outbox_missing
    else -> R.string.project_outbox_other
}
