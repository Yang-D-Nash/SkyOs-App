package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import java.text.DateFormat
import java.util.Date

@Composable
fun DirectChatDaySeparator(sentAt: Long, modifier: Modifier = Modifier) {
    Surface(modifier.padding(vertical = 6.dp), shape = CircleShape,
        color = MaterialTheme.colorScheme.surfaceContainerHigh) {
        Text(DateFormat.getDateInstance(DateFormat.LONG).format(Date(sentAt)),
            modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),
            style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}
