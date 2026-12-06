package com.nash.skyos.ui.component

import com.nash.skyos.R
import androidx.compose.ui.res.stringResource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.Icon
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.unit.dp
import androidx.compose.ui.graphics.Brush
import androidx.compose.foundation.border
import androidx.compose.ui.Alignment
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.compositeOver
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.colorspace.ColorSpaces
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.ui.theme.skydownCardBackground
import com.nash.skyos.ui.theme.skydownText
import java.text.DateFormat
import java.util.Date

/** Presentation-only grouping: consecutive messages of one sender within a short window read as one thought. */
internal object DirectChatBubbleGrouping {
    const val windowMillis = 180_000L
    fun joins(earlier: ChatMessage?, later: ChatMessage?): Boolean {
        if (earlier == null || later == null || earlier.own != later.own) return false
        if (later.sentAt - earlier.sentAt >= windowMillis) return false
        val a = java.util.Calendar.getInstance().apply { timeInMillis = earlier.sentAt }
        val b = java.util.Calendar.getInstance().apply { timeInMillis = later.sentAt }
        return a.get(java.util.Calendar.YEAR) == b.get(java.util.Calendar.YEAR) &&
            a.get(java.util.Calendar.DAY_OF_YEAR) == b.get(java.util.Calendar.DAY_OF_YEAR)
    }
}

@Composable
fun DirectChatMessageBubble(message: ChatMessage, peerName: String, highlighted: Boolean = false,
    joinsPrevious: Boolean = false, joinsNext: Boolean = false) {
    val largeType = LocalDensity.current.fontScale >= 1.5f
    val peerInset = if (largeType) 12.dp else 56.dp
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val rim by animateColorAsState(if (highlighted) scheme.primary else Color.Transparent,
        animationSpec = if (reduceMotion) snap() else tween(SkydownMotionTokens.microInteractionMillis), label = "chatSearchRim")
    val time = android.text.format.DateFormat.getTimeFormat(LocalContext.current).format(Date(message.sentAt))
    val big = 22.dp
    val tight = 7.dp
    val top = if (joinsPrevious) tight else big
    val bottom = if (joinsNext) tight else big
    val shape = if (message.own) RoundedCornerShape(topStart = big, topEnd = top, bottomEnd = bottom, bottomStart = big)
        else RoundedCornerShape(topStart = top, topEnd = big, bottomEnd = big, bottomStart = bottom)
    val ownSurface = scheme.primary.compositeOver(scheme.skydownSecondaryBackground().copy(alpha = 1f)).convert(ColorSpaces.Srgb)
    val ownInk = if (SkydownActionTokens.labelUsesWhite(ownSurface.red, ownSurface.green, ownSurface.blue)) Color.White else Color.Black
    val dark = scheme.background.luminance() < 0.5f
    Row(Modifier.fillMaxWidth().padding(top = if (joinsPrevious) 0.dp else 6.dp,
        start = if (message.own) peerInset else 0.dp, end = if (message.own) 0.dp else peerInset),
        horizontalArrangement = if (message.own) Arrangement.End else Arrangement.Start) {
        DirectChatMessageActions(message.text) { copied ->
            Column(Modifier.widthIn(max = 300.dp),
                horizontalAlignment = if (message.own) Alignment.End else Alignment.Start,
                verticalArrangement = Arrangement.spacedBy(4.dp)) {
                val bubble = Modifier
                    .shadow(if (message.own) 8.dp else 4.dp, shape, clip = false,
                        ambientColor = if (message.own) scheme.primary else Color.Black,
                        spotColor = if (message.own) scheme.primary.copy(alpha = 0.5f) else Color.Black.copy(alpha = if (dark) 0.4f else 0.12f))
                    .clip(shape)
                    .then(if (message.own) Modifier.background(ownSurface)
                        .background(Brush.verticalGradient(0f to Color.White.copy(alpha = if (dark) 0.14f else 0.22f), 0.5f to Color.Transparent))
                    else Modifier.background(scheme.skydownCardBackground().copy(alpha = if (dark) 0.86f else 0.95f))
                        .border(0.5.dp, scheme.outlineVariant.copy(alpha = 0.35f), shape))
                    .border(2.dp, rim, shape)
                    .padding(horizontal = 15.dp, vertical = 10.dp)
                Text(message.text, style = MaterialTheme.typography.bodyLarge,
                    color = if (message.own) ownInk else scheme.skydownText(),
                    modifier = bubble.semantics {
                        contentDescription = "${if (message.own) "Du" else peerName}: ${message.text}. " + DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(message.sentAt))
                        selected = highlighted
                    })
                if (!joinsNext || copied) Row(Modifier.padding(horizontal = 6.dp), verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    if (reduceMotion) {
                        DirectChatMessageTime(time, copied)
                    } else {
                        AnimatedContent(targetState = copied, label = "chatCopyFeedback", transitionSpec = {
                            fadeIn(tween(SkydownMotionTokens.microInteractionMillis)) togetherWith
                                fadeOut(tween(SkydownMotionTokens.microInteractionMillis))
                        }) { isCopied -> DirectChatMessageTime(time, isCopied) }
                    }
                    if (message.own) DirectChatSendConfirmation()
                }
            }
        }
    }
}

@Composable
private fun DirectChatMessageTime(time: String, copied: Boolean) {
    Text(
        text = if (copied) "Text kopiert" else time,
        style = MaterialTheme.typography.labelSmall,
        color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.75f),
        maxLines = 1,
        modifier = Modifier.semantics { if (copied) liveRegion = LiveRegionMode.Polite },
    )
}

@Composable
private fun DirectChatSendConfirmation() {
    Icon(Icons.Default.Check, contentDescription = stringResource(R.string.chat_direct_chat_message_bubble_confirmed_by_server), modifier = Modifier.size(12.dp).semantics {
            stateDescription = "Vom Server bestätigt. Keine Zustell- oder Lesebestätigung."
        }, tint = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.75f))
}
