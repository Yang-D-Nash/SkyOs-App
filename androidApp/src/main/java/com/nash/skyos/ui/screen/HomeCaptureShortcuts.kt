package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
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
import androidx.compose.ui.unit.sp
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownPremiumInlineSurface
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle

@OptIn(ExperimentalLayoutApi::class)
@Composable
internal fun HomeCaptureShortcuts(onCreateReminder: () -> Unit, onCreateTask: () -> Unit, onCreateNote: () -> Unit) {
    BoxWithConstraints(Modifier.fillMaxWidth()) {
        val compact = maxWidth >= 320.dp && LocalDensity.current.fontScale <= 1.15f
        val detailRoom = with(LocalDensity.current) { 36.sp.toDp() }
        FlowRow(Modifier.fillMaxWidth(), maxItemsInEachRow = if (compact) 3 else 1,
            horizontalArrangement = Arrangement.spacedBy(8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            listOf(
                Triple(R.string.home_capture_reminder, Icons.Default.NotificationsNone, onCreateReminder),
                Triple(R.string.home_capture_task, Icons.Default.CheckCircleOutline, onCreateTask),
                Triple(R.string.home_capture_note, Icons.Default.EditNote, onCreateNote),
            ).forEach { (label, icon, action) ->
                val detail = when (label) {
                    R.string.home_capture_reminder -> R.string.home_capture_reminder_detail
                    R.string.home_capture_task -> R.string.home_capture_task_detail
                    else -> R.string.home_capture_note_detail
                }
                val symbol: @Composable () -> Unit = {
                    Icon(icon, null, Modifier.size(20.dp), tint = MaterialTheme.colorScheme.primary)
                }
                val labels: @Composable (Modifier) -> Unit = { labelModifier ->
                    Column(labelModifier, verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(stringResource(label), style = MaterialTheme.typography.labelLarge,
                            color = MaterialTheme.colorScheme.onSurface)
                        Text(stringResource(detail), style = SkydownBodyCaptionTextStyle,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.heightIn(min = if (compact) detailRoom else 0.dp))
                    }
                }
                SkydownPremiumInlineSurface(modifier = Modifier.weight(1f).testTag(when (label) {
                    R.string.home_capture_reminder -> "home.capture.reminder"
                    R.string.home_capture_task -> "home.capture.task"
                    else -> "home.capture.note"
                }), shape = RoundedCornerShape(14.dp), accent = MaterialTheme.colorScheme.primary, onClick = action) {
                    if (compact) {
                        Column(Modifier.fillMaxWidth().padding(12.dp).heightIn(min = 80.dp),
                            verticalArrangement = Arrangement.spacedBy(8.dp)) { symbol(); labels(Modifier.fillMaxWidth()) }
                    } else {
                        Row(Modifier.fillMaxWidth().padding(12.dp).heightIn(min = 48.dp),
                            horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
                            symbol(); labels(Modifier.weight(1f))
                            Icon(Icons.Default.Add, null, tint = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                }
            }
        }
    }
}
