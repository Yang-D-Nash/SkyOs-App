package com.nash.skyos.ui.help

import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import com.nash.skyos.ui.component.BrandActionButton

/** Local optional guide, never a permission prompt or an AI request. */
@Composable
fun AppQuickStartEntry(title: String = "App kennenlernen") {
    var show by rememberSaveable { mutableStateOf(false) }
    BrandActionButton(title, onClick = { show = true }, accent = MaterialTheme.colorScheme.primary, filled = false, compact = true, maxLines = 1)
    if (show) AppQuickStart { show = false }
}
