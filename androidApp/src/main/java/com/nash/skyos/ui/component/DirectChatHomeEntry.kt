package com.nash.skyos.ui.component

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material.icons.filled.ChatBubbleOutline
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag

/** Gleicher Zeilenstil wie „Dein Bereich“ und „Welt & Projekte“ (iOS: HomeChatEntry). */
@Composable
fun DirectChatHomeEntry(onOpen: () -> Unit) {
    SkydownSlateRow(Icons.Default.ChatBubbleOutline, "Chats", "Gespräche & Kontaktanfragen",
        Icons.AutoMirrored.Filled.KeyboardArrowRight, onOpen, Modifier.testTag("home.chats.entry"))
}
