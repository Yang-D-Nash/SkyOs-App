package de.skydown.godai

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.*
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import godai.local.GodaiResponder

@Composable
internal fun GodaiScreen(session: GodaiSession) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val supported = remember(context) { GodaiResponder.isSupported(context) }
    val prompt = session.responder.prompt
    val busy = session.responder.busy
    val ready = prompt != null || session.draft.text.isNotEmpty()
    val eligible = session.draft.text.firstOrNull()?.isLetter() == true
    LaunchedEffect(eligible || busy) {
        if (eligible && !busy) session.responder.prepareChi(context)
    }
    val scroll = remember { ScrollState(0) }
    // Reset on a new question, including a repeated one, never on a streamed token.
    LaunchedEffect(session.turn) { scroll.scrollTo(0) }
    DisposableEffect(session) { onDispose { session.clear() } }
    BackHandler(enabled = session.keyboard != null) { session.showKeyboard(null) }
    Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
        Box(Modifier.fillMaxSize().safeDrawingPadding(), contentAlignment = Alignment.TopCenter) {
            Column(
                Modifier.widthIn(max = 680.dp).fillMaxSize().padding(horizontal = 16.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                PrivacyBar(ready, session::clear)
                Column(
                    Modifier.weight(1f).fillMaxWidth().verticalScroll(scroll).padding(vertical = 12.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = if (prompt == null) Arrangement.Center else Arrangement.Top,
                ) {
                    if (prompt == null) Welcome(supported) else Reply(prompt, session.responder)
                    Spacer(Modifier.height(24.dp))
                    Tools(!busy && session.draft.text.isEmpty(), session::calculate, session::count)
                    Spacer(Modifier.height(14.dp))
                    Topics(!busy) { lookup, label -> session.ask(scope, context, lookup, label) }
                }
                Composer(session, onSubmit = { session.submit(scope, context) })
            }
        }
    }
}

@Composable
private fun PrivacyBar(ready: Boolean, clear: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().padding(vertical = 8.dp),
        horizontalArrangement = if (ready) Arrangement.SpaceBetween else Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        val brass = MaterialTheme.colorScheme.primary
        Surface(Modifier.weight(1f, fill = false), shape = CircleShape, color = brass.copy(alpha = 0.09f)) {
            Row(
                Modifier.padding(horizontal = 14.dp, vertical = 9.dp),
                horizontalArrangement = Arrangement.spacedBy(7.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                LockMark()
                Text(stringResource(R.string.godai_local_privacy), color = brass,
                    style = MaterialTheme.typography.labelMedium)
            }
        }
        if (ready) TextButton(onClick = clear) { Text(stringResource(R.string.godai_local_clear)) }
    }
}

@Composable
private fun Welcome(supported: Boolean) {
    Eclipse(Modifier.size(108.dp))
    Text(
        stringResource(R.string.godai_local_title), modifier = Modifier.semantics { heading() },
        fontFamily = FontFamily.Serif, fontSize = 58.sp, lineHeight = 66.sp, letterSpacing = (-2).sp,
    )
    Text(
        stringResource(if (supported) R.string.godai_local_ready else R.string.godai_local_limited),
        modifier = Modifier.widthIn(max = 360.dp).padding(top = 12.dp),
        textAlign = TextAlign.Center, style = MaterialTheme.typography.bodyLarge,
    )
    if (supported) ModelNotice()
    Text(
        stringResource(R.string.godai_local_private_hint),
        modifier = Modifier.widthIn(max = 360.dp).padding(top = 8.dp),
        textAlign = TextAlign.Center, style = MaterialTheme.typography.bodyMedium,
        color = MaterialTheme.colorScheme.onSurfaceVariant,
    )
}

@Composable
private fun ModelNotice(profile: String = "") {
    Text(
        (if (profile.isBlank()) "" else "$profile · ") + stringResource(R.string.godai_local_model_notice),
        modifier = Modifier.widthIn(max = 440.dp).padding(vertical = 8.dp),
        textAlign = TextAlign.Center, style = MaterialTheme.typography.bodySmall,
        color = MaterialTheme.colorScheme.onSurfaceVariant,
    )
}

@Composable
private fun Reply(prompt: String, responder: GodaiResponder) {
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Eclipse(Modifier.size(40.dp))
        Text(stringResource(R.string.godai_local_title),
            modifier = Modifier.padding(start = 10.dp).semantics { heading() },
            fontFamily = FontFamily.Serif, fontSize = 29.sp, letterSpacing = (-0.8).sp)
    }
    val brass = MaterialTheme.colorScheme.primary
    Surface(Modifier.fillMaxWidth().padding(top = 20.dp), color = brass.copy(alpha = 0.08f),
        shape = RoundedCornerShape(18.dp)) {
        Text(prompt, Modifier.padding(16.dp).clearAndSetSemantics { isSensitiveData = true },
            style = MaterialTheme.typography.bodyLarge, color = brass)
    }
    if (responder.generative) ModelNotice(responder.profileName)
    if (responder.busy) LinearProgressIndicator(Modifier.fillMaxWidth().padding(top = 12.dp))
    Text(
        responder.answer,
        modifier = Modifier.fillMaxWidth().padding(horizontal = 4.dp, vertical = 20.dp).semantics {
            isSensitiveData = true
            if (!responder.busy) liveRegion = LiveRegionMode.Polite
        },
        fontSize = 18.sp, lineHeight = 28.sp,
    )
    HorizontalDivider()
}

@Composable
private fun Tools(enabled: Boolean, calculate: () -> Unit, count: () -> Unit) {
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        Tool("=", stringResource(R.string.godai_local_calculate), enabled, calculate)
        Tool("#", stringResource(R.string.godai_local_count), enabled, count)
    }
}

@Composable
private fun RowScope.Tool(mark: String, title: String, enabled: Boolean, action: () -> Unit) {
    val tint = if (enabled) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant
    Surface(action, Modifier.weight(1f), enabled = enabled, shape = RoundedCornerShape(18.dp),
        color = MaterialTheme.colorScheme.surfaceVariant) {
        Row(
            Modifier.heightIn(min = 60.dp).padding(10.dp),
            horizontalArrangement = Arrangement.spacedBy(10.dp, Alignment.CenterHorizontally),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(mark, Modifier.clearAndSetSemantics { }, color = tint,
                fontFamily = FontFamily.Serif, fontSize = 25.sp)
            Text(title, style = MaterialTheme.typography.labelLarge, fontWeight = FontWeight.Medium,
                color = if (enabled) MaterialTheme.colorScheme.onSurface else tint)
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun Topics(enabled: Boolean, ask: (String, String) -> Unit) {
    val labels = listOf(
        "#skydown" to "SKYDOWN",
        "#music_video" to stringResource(R.string.godai_local_music_video),
        "#films" to stringResource(R.string.godai_local_films),
        "#prices" to stringResource(R.string.godai_local_prices),
        "#services" to stringResource(R.string.godai_local_services),
    )
    FlowRow(
        Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(8.dp, Alignment.CenterHorizontally),
        verticalArrangement = Arrangement.spacedBy(4.dp),
    ) {
        labels.forEach { (key, title) ->
            OutlinedButton(
                onClick = { ask(key, title) },
                enabled = enabled,
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant),
                contentPadding = PaddingValues(horizontal = 15.dp, vertical = 8.dp),
            ) {
                Text(title)
            }
        }
    }
}
