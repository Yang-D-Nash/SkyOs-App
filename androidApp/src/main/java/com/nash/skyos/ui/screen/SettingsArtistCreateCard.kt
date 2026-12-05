package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import com.nash.skyos.ui.model.ArtistCreationAttempt
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.launch
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import com.nash.skyos.R
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownUiTokens
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue

@Composable
internal fun ArtistPageCreateCard(
    contextKey: String,
    onCreate: suspend (ArtistPageUi) -> Boolean,
) {
    var artistNameDraft by rememberSaveable(contextKey) { mutableStateOf("") }
    var isSaving by remember(contextKey) { mutableStateOf(false) }
    var saveFailed by remember(contextKey) { mutableStateOf(false) }
    val scope = rememberCoroutineScope()
    SkydownCard {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed)) {
            Text(
                text = stringResource(R.string.settings_artist_create_card_new_artist_page),
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.SemiBold,
            )
            SkydownPremiumTextField(
                value = artistNameDraft,
                onValueChange = { artistNameDraft = it.take(64) },
                label = stringResource(R.string.settings_artist_page_create_name_placeholder),
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
                supportingText = stringResource(R.string.settings_artist_page_create_visibility_hint),
            )
            BrandActionButton(
                text = "Artist hinzufügen",
                onClick = {
                    val attempt = ArtistCreationAttempt.begin(artistNameDraft, isSaving)
                        ?: return@BrandActionButton
                    isSaving = true
                    saveFailed = false
                    scope.launch {
                        try {
                            val succeeded = onCreate(
                                ArtistPageUi(
                                    slug = ArtistPagesStore.documentIdFor(ArtistPageBrand.Zweizwei, attempt.name),
                                    brand = ArtistPageBrand.Zweizwei,
                                    artistName = attempt.name,
                                    isPlaceholder = true,
                                ),
                            )
                            if (attempt.shouldClear(artistNameDraft, succeeded, true)) artistNameDraft = ""
                            saveFailed = !succeeded
                        } catch (error: Exception) {
                            if (error is CancellationException) throw error
                            saveFailed = true
                        } finally {
                            isSaving = false
                        }
                    }
                },
                accent = MaterialTheme.colorScheme.secondary,
                enabled = !isSaving && artistNameDraft.isNotBlank(),
                isLoading = isSaving,
                modifier = Modifier.fillMaxWidth(),
            )
            if (saveFailed) {
                Text(
                    text = stringResource(R.string.settings_admin_artist_page_save_failed),
                    color = MaterialTheme.colorScheme.error,
                )
            }
        }
    }
}
