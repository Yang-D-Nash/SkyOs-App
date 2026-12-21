package com.nash.skyos.ui.screen

import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R
import com.nash.skyos.ui.model.SettingsLegalDocumentType

internal enum class SettingsPublicWebsitePage(private val path: String) {
    Privacy("/privacy"),
    Terms("/terms"),
    Imprint("/imprint"),
    Support("/support");

    val url: String get() = "https://www.skydown.de$path"
}

internal val SettingsLegalDocumentType.publicWebsitePage: SettingsPublicWebsitePage?
    get() = when (this) {
        SettingsLegalDocumentType.PrivacyPolicy -> SettingsPublicWebsitePage.Privacy
        SettingsLegalDocumentType.TermsOfService -> SettingsPublicWebsitePage.Terms
        SettingsLegalDocumentType.ImprintInfo -> SettingsPublicWebsitePage.Imprint
        else -> null
    }

@Composable
internal fun SettingsPublicWebsiteLink(page: SettingsPublicWebsitePage, modifier: Modifier = Modifier) {
    val context = LocalContext.current
    val label = when (page) {
        SettingsPublicWebsitePage.Support -> R.string.settings_legal_online_support
        else -> R.string.settings_legal_read_online
    }
    TextButton(onClick = { openExternalLink(context, page.url) }, modifier = modifier.testTag("settings.publicWeb.${page.name}")) {
        Text(stringResource(label))
    }
}
