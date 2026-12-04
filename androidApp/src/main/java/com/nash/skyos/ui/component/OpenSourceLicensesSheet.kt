package com.nash.skyos.ui.component

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownFontLicense
import com.nash.skyos.ui.theme.SkydownFontLicenses
import com.nash.skyos.ui.theme.SkydownListTitleTextStyle
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Open-Source-Lizenzen (Settings → Hilfe & Rechtliches). One entry per bundled typeface with name,
 * copyright, licence type and the full licence text from `res/raw`. iOS twin: `OpenSourceLicensesView`.
 * Only one display face (the sheet title) so the licence text itself stays in Inter.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun OpenSourceLicensesSheet(onDismiss: () -> Unit) {
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        shape = skydownPremiumSheetShape(),
        containerColor = skydownPremiumSheetContainerColor(),
        contentColor = skydownPremiumSheetContentColor(),
        scrimColor = skydownPremiumSheetScrimColor(),
        tonalElevation = 0.dp,
        dragHandle = { SkydownPremiumSheetDragHandle() },
    ) {
        LazyColumn(
            contentPadding = PaddingValues(start = 20.dp, top = SkydownUiTokens.screenTopPadding, end = 20.dp, bottom = 36.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed),
        ) {
            item {
                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                    Text(
                        text = stringResource(R.string.settings_open_source_licenses),
                        style = MaterialTheme.typography.headlineSmall,
                        modifier = Modifier.semantics { heading() },
                    )
                    Text(
                        text = stringResource(R.string.open_source_licenses_intro),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
            }
            items(SkydownFontLicenses, key = { it.name }) { license -> OpenSourceLicenseEntry(license) }
        }
    }
}

@Composable
private fun OpenSourceLicenseEntry(license: SkydownFontLicense) {
    var expanded by rememberSaveable(license.name) { mutableStateOf(false) }
    val context = LocalContext.current
    val fullText by produceState(initialValue = "", license.licenseResource, expanded) {
        if (expanded && value.isEmpty()) {
            value = withContext(Dispatchers.IO) {
                context.resources.openRawResource(license.licenseResource).bufferedReader().use { it.readText() }
            }
        }
    }
    SettingsQuietSection {
        Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            Text(license.name, style = SkydownListTitleTextStyle, modifier = Modifier.semantics { heading() })
            Text(license.role, style = SkydownBodyCaptionTextStyle, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text(license.copyright, style = MaterialTheme.typography.bodySmall)
            Text(
                stringResource(R.string.open_source_licenses_type, license.licenseName),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
            TextButton(onClick = { expanded = !expanded }) {
                Text(
                    stringResource(
                        if (expanded) R.string.open_source_licenses_hide_text else R.string.open_source_licenses_show_text,
                    ),
                )
            }
            if (expanded) {
                SelectionContainer {
                    Text(fullText, style = MaterialTheme.typography.bodySmall)
                }
            }
        }
    }
}
