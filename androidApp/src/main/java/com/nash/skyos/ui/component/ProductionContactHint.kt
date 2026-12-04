package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Info
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.model.ProductionContactReadiness

@Composable
internal fun ProductionContactHint(readiness: ProductionContactReadiness) {
    val message = when (readiness) {
        ProductionContactReadiness.Name -> R.string.production_contact_need_name
        ProductionContactReadiness.Email -> R.string.production_contact_need_email
        ProductionContactReadiness.Consent -> R.string.production_contact_need_consent
        ProductionContactReadiness.Ready -> R.string.production_contact_ready
    }
    Row(Modifier.testTag("production.contact.guidance"), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        SkydownAnimatedIcon(if (readiness == ProductionContactReadiness.Ready) Icons.Default.CheckCircle else Icons.Default.Info,
            null, modifier = Modifier.size(18.dp), tint = MaterialTheme.colorScheme.onSurfaceVariant)
        Text(stringResource(message), style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant)
    }
}
