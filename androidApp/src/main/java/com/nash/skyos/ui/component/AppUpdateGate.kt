package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.data.AppFeatureFlagsStore
import com.nash.skyos.ui.screen.openExternalLink
import kotlinx.coroutines.launch

@Composable
internal fun AppUpdateGate(content: @Composable () -> Unit) {
    val required by AppFeatureFlagsStore.requiresAppUpdate.collectAsStateWithLifecycle()
    if (!required) {
        content()
        return
    }

    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val accent = MaterialTheme.colorScheme.primary
    Column(
        Modifier.fillMaxWidth().safeDrawingPadding().verticalScroll(rememberScrollState()).padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        Text("Update erforderlich", style = MaterialTheme.typography.headlineSmall,
            modifier = Modifier.semantics { heading() })
        Text("Installiere die aktuelle Version von Skydown, um weiterzumachen.")
        BrandActionButton("Google Play öffnen", onClick = {
            openExternalLink(context, "https://play.google.com/store/apps/details?id=com.nash.skyos")
        }, accent = accent)
        BrandActionButton("Erneut prüfen", onClick = {
            scope.launch { AppFeatureFlagsStore.refresh() }
        }, accent = accent, filled = false)
    }
}
