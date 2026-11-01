package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.NotificationsNone
import androidx.compose.material.icons.filled.CheckCircleOutline
import androidx.compose.material.icons.filled.EditNote
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownPremiumInlineSurface

@OptIn(ExperimentalLayoutApi::class)
@Composable
internal fun HomeCaptureShortcuts(onCreateReminder: () -> Unit, onCreateTask: () -> Unit, onCreateNote: () -> Unit) {
    val largeText = LocalDensity.current.fontScale >= 1.5f
    FlowRow(Modifier.fillMaxWidth(), maxItemsInEachRow = if (largeText) 1 else 3,
        horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        listOf(
            Triple(R.string.home_capture_reminder, Icons.Default.NotificationsNone, onCreateReminder),
            Triple(R.string.home_capture_task, Icons.Default.CheckCircleOutline, onCreateTask),
            Triple(R.string.home_capture_note, Icons.Default.EditNote, onCreateNote),
        ).forEach { (label, icon, action) ->
            SkydownPremiumInlineSurface(modifier = Modifier.weight(1f).heightIn(min = 80.dp).testTag(when (label) {
                R.string.home_capture_reminder -> "home.capture.reminder"
                R.string.home_capture_task -> "home.capture.task"
                else -> "home.capture.note"
            }), shape = RoundedCornerShape(14.dp), accent = MaterialTheme.colorScheme.primary, onClick = action) {
                Column(Modifier.fillMaxWidth().padding(8.dp), horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Icon(icon, null, Modifier.size(20.dp), tint = MaterialTheme.colorScheme.primary)
                    Text(stringResource(label), style = MaterialTheme.typography.labelSmall,
                        maxLines = if (largeText) Int.MAX_VALUE else 1)
                }
            }
        }
    }
}
