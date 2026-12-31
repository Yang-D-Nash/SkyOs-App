package com.nash.skyos.ui.screen

import android.os.Build
import android.view.View
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.isSensitiveData
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.ui.window.SecureFlagPolicy
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownPanelAppearance
import com.nash.skyos.ui.theme.skydownAccentMystic
import com.nash.skyos.ui.viewmodel.GodaiHostResponder
import godai.local.GodaiDraft
import godai.local.GodaiResponder
import com.nash.skyos.data.GodaiV21Context
import godai.local.GodaiResponseResources

private val responseResources = GodaiResponseResources(
    loading = R.string.godai_local_loading,
    modelStart = R.string.godai_local_model_start,
    cancelled = R.string.godai_local_cancelled,
    modelError = R.string.godai_local_model_error,
    unavailable = R.string.godai_local_unavailable,
    words = R.string.godai_local_words,
    characters = R.string.godai_local_characters,
    lines = R.string.godai_local_lines,
    mathError = R.string.godai_local_math_error,
    countHint = R.string.godai_local_count_hint,
)

/** No saved-state handles, history stores, remote view models, or account data in the guide. */
@Composable
internal fun GodaiLocalScreen(accountId: String?, generation: Long, onClose: () -> Unit) {
    key(accountId, generation) {
        val scope = rememberCoroutineScope()
        val responder = remember { GodaiHostResponder(GodaiResponder(responseResources, GodaiV21Context::select)) }
        var turn by remember { mutableLongStateOf(0L) }
        var draft by remember { mutableStateOf(GodaiDraft()) }
        var typing by remember { mutableStateOf(false) }
        val warmContext = LocalContext.current.applicationContext
        val eligible = draft.text.firstOrNull()?.isLetter() == true
        LaunchedEffect(eligible || responder.busy) {
            if (eligible && !responder.busy) responder.prepareChi(warmContext)
        }
        fun clear() {
            responder.clear()
            draft = GodaiDraft()
            typing = false
            turn = 0L
        }
        fun back() {
            if (typing) typing = false else {
                clear()
                onClose()
            }
        }
        val lifecycle = LocalLifecycleOwner.current.lifecycle
        DisposableEffect(lifecycle) {
            val observer = LifecycleEventObserver { _, event ->
                if (event == Lifecycle.Event.ON_PAUSE || event == Lifecycle.Event.ON_STOP) clear()
            }
            lifecycle.addObserver(observer)
            onDispose {
                lifecycle.removeObserver(observer)
                clear()
            }
        }

        // Separate secure window: no screenshots or app-switcher preview of a private session.
        Dialog(
            onDismissRequest = ::back,
            properties = DialogProperties(
                securePolicy = SecureFlagPolicy.SecureOn,
                usePlatformDefaultWidth = false,
                decorFitsSystemWindows = false,
                dismissOnClickOutside = false,
            ),
        ) {
            val view = LocalView.current
            DisposableEffect(view) {
                // This view lives only as long as this dialog, never the main activity.
                view.importantForAutofill = View.IMPORTANT_FOR_AUTOFILL_NO_EXCLUDE_DESCENDANTS
                if (Build.VERSION.SDK_INT >= 29) {
                    view.importantForContentCapture = View.IMPORTANT_FOR_CONTENT_CAPTURE_NO_EXCLUDE_DESCENDANTS
                }
                onDispose { }
            }
            val context = LocalContext.current
            val supported = remember(context) { GodaiResponder.isSupported(context) }
            fun ask(label: String, lookup: String) {
                if (responder.busy) return
                responder.submit(scope, context, lookup, label)
                turn++
                typing = false
            }

            Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
                Box(Modifier.fillMaxSize().safeDrawingPadding(), contentAlignment = Alignment.TopCenter) {
                    Column(Modifier.widthIn(max = 720.dp).fillMaxSize()) {
                        Row(Modifier.fillMaxWidth().padding(horizontal = 8.dp),
                            verticalAlignment = Alignment.CenterVertically) {
                            IconButton(onClick = ::back) {
                                Icon(Icons.AutoMirrored.Filled.ArrowBack, stringResource(R.string.godai_local_back))
                            }
                            Text("SKYDOWN × GODAI", Modifier.weight(1f).semantics { heading() },
                                color = MaterialTheme.colorScheme.skydownAccentMystic(),
                                style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                            IconButton(onClick = ::clear, enabled = draft.text.isNotEmpty() || responder.prompt != null) {
                                Icon(Icons.Default.DeleteOutline, stringResource(R.string.godai_local_clear))
                            }
                        }
                        GuideConversation(responder, turn, supported, ::ask, Modifier.weight(1f))
                        GodaiLocalComposer(
                            draft = draft,
                            typing = typing,
                            busy = responder.busy,
                            onStop = responder::stop,
                            onType = { typing = it },
                            onAppend = { draft = draft.append(it) },
                            onDelete = { draft = draft.delete() },
                            onSend = {
                                if (draft.canSend && !responder.busy) {
                                    val question = draft.text.trim()
                                    draft = GodaiDraft()
                                    responder.submit(scope, context, question, question) { interrupted ->
                                        if (draft.text.isEmpty()) draft = draft.update(interrupted)
                                    }
                                    turn++
                                    typing = false
                                }
                            },
                        )
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun GuideConversation(
    responder: GodaiHostResponder,
    turn: Long,
    supported: Boolean,
    onAsk: (String, String) -> Unit,
    modifier: Modifier,
) {
    val topics = listOf(
        "SKYDOWN" to "#skydown",
        stringResource(R.string.godai_local_music_video) to "#music_video",
        stringResource(R.string.godai_local_films) to "#films",
        stringResource(R.string.godai_local_prices) to "#prices",
        stringResource(R.string.godai_local_services) to "#services",
    )
    val list = remember { LazyListState() }
    val prompt = responder.prompt
    // Start at each new question. Streamed text must not interrupt manual scrolling.
    LaunchedEffect(turn, prompt) { list.scrollToItem(if (prompt == null) 0 else 1) }
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    LazyColumn(
        modifier = modifier.fillMaxWidth(), state = list,
        contentPadding = PaddingValues(horizontal = 16.dp, vertical = 10.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        item {
            SkydownCard(appearance = SkydownPanelAppearance.Quiet) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Icon(Icons.Default.Lock, null, tint = accent, modifier = Modifier.size(18.dp))
                    Text(stringResource(R.string.godai_local_privacy), color = accent,
                        style = MaterialTheme.typography.labelLarge)
                }
                Text(stringResource(if (supported) R.string.godai_local_ready else R.string.godai_local_limited),
                    Modifier.padding(top = 12.dp),
                    style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                if (supported) ModelNotice()
                Text(stringResource(R.string.godai_local_private_hint), Modifier.padding(top = 6.dp),
                    style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
                if (prompt == null) Text(stringResource(R.string.godai_sdk_hint), Modifier.padding(top = 6.dp),
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
        if (prompt != null) item {
            Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Surface(Modifier.align(Alignment.End).widthIn(max = 460.dp), shape = RoundedCornerShape(18.dp),
                    color = accent.copy(alpha = 0.14f)) {
                    Text(prompt, Modifier.clearAndSetSemantics { isSensitiveData = true }
                        .padding(horizontal = 16.dp, vertical = 10.dp))
                }
                if (responder.generative) ModelNotice(responder.profileName)
                if (responder.busy) LinearProgressIndicator(Modifier.fillMaxWidth())
                Text(responder.answer, Modifier.semantics {
                    isSensitiveData = true
                    if (!responder.busy) liveRegion = LiveRegionMode.Polite
                }, style = MaterialTheme.typography.bodyLarge)
            }
        }
        item {
            FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                topics.forEach { (label, lookup) ->
                    OutlinedButton(onClick = { onAsk(label, lookup) }, enabled = !responder.busy,
                        contentPadding = PaddingValues(14.dp, 8.dp)) {
                        Text(label, color = if (responder.busy) LocalContentColor.current else accent)
                    }
                }
            }
        }
    }
}

@Composable
private fun ModelNotice(profile: String = "") {
    Text((if (profile.isBlank()) "" else "$profile · ") + stringResource(R.string.godai_local_model_notice), Modifier.padding(top = 6.dp),
        style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
}
