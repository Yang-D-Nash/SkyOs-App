package com.nash.skyos.ui.component

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R

/** Platzhalter in Zeilenform statt Spinner, solange die erste bestätigte Inbox unterwegs ist (wie iOS).
 *  Keine Schleifenanimation, nur ein einmaliges gestaffeltes Einblenden. */
@Composable
fun DirectChatInboxSkeleton(rows: Int = 5) {
    val reduceMotion = rememberSkydownReduceMotion()
    val reveal = remember { Animatable(if (reduceMotion) 1f else 0f) }
    LaunchedEffect(Unit) { if (!reduceMotion) reveal.animateTo(1f, tween(SkydownMotionTokens.contentRevealEnterMillis + rows * 40)) }
    val fill = MaterialTheme.colorScheme.primary.copy(alpha = 0.10f)
    val label = stringResource(R.string.chat_connection_connecting)
    Column(Modifier.fillMaxWidth().semantics { contentDescription = label }.testTag("chat.inbox.skeleton"),
        verticalArrangement = Arrangement.spacedBy(4.dp)) {
        repeat(rows) { index ->
            Row(Modifier.fillMaxWidth().padding(vertical = 6.dp).graphicsLayer {
                val start = index * 0.08f
                val t = ((reveal.value - start) / (1f - start)).coerceIn(0f, 1f)
                alpha = t * (1f - index * 0.14f)
            }, horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
                androidx.compose.foundation.layout.Box(Modifier.size(48.dp).background(fill, CircleShape))
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    androidx.compose.foundation.layout.Box(Modifier.width(if (index % 2 == 0) 150.dp else 118.dp).height(12.dp).background(fill, CircleShape))
                    androidx.compose.foundation.layout.Box(Modifier.width(if (index % 3 == 0) 96.dp else 132.dp).height(10.dp)
                        .background(fill.copy(alpha = fill.alpha * 0.7f), CircleShape))
                }
            }
        }
    }
}
