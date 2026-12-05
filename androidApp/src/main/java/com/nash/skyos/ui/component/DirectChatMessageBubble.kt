package com.nash.skyos.ui.component

import com.nash.skyos.R
import androidx.compose.ui.res.stringResource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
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
import com.nash.skyos.model.chat.ChatMessage
import com.nash.skyos.ui.theme.skydownCardBackground
import com.nash.skyos.ui.theme.skydownLuminanceLift
import com.nash.skyos.ui.theme.skydownText
import java.text.DateFormat
import java.util.Date

@Composable
fun DirectChatMessageBubble(message: ChatMessage, peerName: String, highlighted: Boolean = false) {
    val largeType = LocalDensity.current.fontScale >= 1.5f
    val peerInset = if (largeType) 12.dp else 40.dp
    val scheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val rim by animateColorAsState(scheme.primary.copy(alpha = if (highlighted) 1f else if (message.own) 0.2f else 0.08f),
        animationSpec = if (reduceMotion) snap() else tween(SkydownMotionTokens.microInteractionMillis), label = "chatSearchRim")
    val rimWidth by animateDpAsState(if (highlighted) 2.dp else 1.dp,
        animationSpec = if (reduceMotion) snap() else tween(SkydownMotionTokens.microInteractionMillis), label = "chatSearchWidth")
    val light = if (message.own) scheme.primary else scheme.skydownLuminanceLift()
    val time = android.text.format.DateFormat.getTimeFormat(LocalContext.current).format(Date(message.sentAt))
    Row(Modifier.fillMaxWidth().padding(start = if (message.own) peerInset else 0.dp,
        end = if (message.own) 0.dp else peerInset), horizontalArrangement = if (message.own) Arrangement.End else Arrangement.Start) {
        DirectChatMessageActions(message.text) { copied ->
            Surface(shape = RoundedCornerShape(18.dp),
                border = BorderStroke(rimWidth, rim), color = scheme.skydownCardBackground(), contentColor = scheme.skydownText(),
                modifier = Modifier.widthIn(max = 320.dp)) {
                Column(Modifier.background(Brush.linearGradient(listOf(light.copy(alpha = if (message.own) 0.14f else 0.04f),
                    light.copy(alpha = if (message.own) 0.06f else 0.01f)))).padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text(message.text, style = MaterialTheme.typography.bodyLarge, modifier = Modifier.semantics {
                        contentDescription = "${if (message.own) "Du" else peerName}: ${message.text}. " + DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(Date(message.sentAt))
                        selected = highlighted
                    })
                    Row(Modifier.align(androidx.compose.ui.Alignment.End), verticalAlignment = androidx.compose.ui.Alignment.CenterVertically,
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
}

@Composable
private fun DirectChatMessageTime(time: String, copied: Boolean) {
    Text(
        text = if (copied) "Text kopiert" else time,
        style = MaterialTheme.typography.labelSmall,
        color = MaterialTheme.colorScheme.onSurfaceVariant,
        modifier = Modifier.semantics { if (copied) liveRegion = LiveRegionMode.Polite },
    )
}

@Composable
private fun DirectChatSendConfirmation() {
    Icon(Icons.Default.Check, contentDescription = stringResource(R.string.chat_direct_chat_message_bubble_confirmed_by_server), modifier = Modifier.size(14.dp).semantics {
            stateDescription = "Vom Server bestätigt. Keine Zustell- oder Lesebestätigung."
        }, tint = MaterialTheme.colorScheme.onSurfaceVariant)
}
