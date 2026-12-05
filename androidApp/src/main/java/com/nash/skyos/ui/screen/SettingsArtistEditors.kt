package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.LibraryMusic
import androidx.compose.material.icons.filled.Person
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.remember
import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.disabled
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.ui.model.ArtistPageDeletionState
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownPanelAppearance
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.theme.skydownAccent
import com.skydown.shared.model.User
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.launch

@Composable
internal fun ArtistPageAdminCard(
    contextKey: String,
    page: ArtistPageUi,
    users: List<User>,
    roleTitle: (User) -> String,
    canDelete: Boolean = false,
    onSave: suspend (ArtistPageUi) -> Boolean,
    onDelete: suspend (ArtistPageUi) -> Boolean = { false },
) {
    var draft by rememberArtistEditorDraft(contextKey, page)
    val deletion = remember(contextKey, page.slug) { mutableStateOf(ArtistPageDeletionState()) }
    val selectedEditorUids = draft.editorUids
    val isSaving = draft.pending != null || !deletion.value.allowsEditing
    val scope = rememberCoroutineScope()
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current

    SkydownCard(appearance = SkydownPanelAppearance.Quiet) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                verticalAlignment = Alignment.Top,
            ) {
                Column(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
                ) {
                    Text(
                        text = page.artistName,
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.SemiBold,
                    )
                    Text(
                        text = stringResource(R.string.settings_artist_page_metadata_hint),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f),
                    )
                }

                Column(
                    horizontalAlignment = Alignment.End,
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                ) {
                    SettingsBadge(
                        text = if (page.hasCustomPresentation) "Live" else stringResource(R.string.settings_artist_copy_placeholder),
                        icon = Icons.Default.LibraryMusic,
                        isActive = page.hasCustomPresentation,
                    )
                    SettingsBadge(
                        text = if (page.brand == ArtistPageBrand.Nicma && selectedEditorUids.isEmpty()) {
                            stringResource(R.string.settings_artist_copy_no_editor)
                        } else {
                            val count = if (page.brand == ArtistPageBrand.Nicma) 1 else selectedEditorUids.size
                            pluralStringResource(R.plurals.settings_artist_copy_editor_count, count, count)
                        },
                        icon = Icons.Default.Person,
                        isActive = selectedEditorUids.isNotEmpty(),
                    )
                }
            }

            SkydownPremiumTextField(
                value = draft.name,
                onValueChange = { draft = draft.editName(it) },
                label = stringResource(R.string.settings_artist_copy_name),
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
                enabled = !isSaving,
                supportingText = "Ändert den sichtbaren Namen. Bestehende Song- und Videozuordnungen bleiben erhalten.",
            )

            if (users.isEmpty()) {
                Text(
                    text = stringResource(R.string.settings_admin_artists_editors_hint),
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f),
                    style = MaterialTheme.typography.bodySmall,
                )
            } else {
                Text(
                    text = stringResource(if (page.brand == ArtistPageBrand.Nicma) R.string.settings_artist_copy_editor else R.string.settings_artist_copy_editors),
                    style = MaterialTheme.typography.labelLarge,
                    fontWeight = FontWeight.SemiBold,
                )

                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                    users.forEach { user ->
                        val userId = user.id.orEmpty()
                        val isSelected = selectedEditorUids.contains(userId)

                        SettingsSelectableRow(
                            selected = isSelected,
                            onClick = {
                                if (draft.pending != null || userId.isBlank()) return@SettingsSelectableRow
                                val current = draft.editorUids
                                draft = draft.editEditors(if (page.brand == ArtistPageBrand.Nicma) {
                                    if (userId in current) emptySet() else setOf(userId)
                                } else {
                                    if (userId in current) current - userId else current + userId
                                })
                            },
                            modifier = Modifier.fillMaxWidth().then(
                                if (isSaving) Modifier.alpha(0.55f).semantics { disabled() } else Modifier),
                            accent = MaterialTheme.colorScheme.primary,
                            solidSelected = true,
                        ) {
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(horizontal = 14.dp, vertical = 10.dp),
                                verticalAlignment = Alignment.CenterVertically,
                            ) {
                                Text(
                                    text = user.username,
                                    modifier = Modifier.weight(1f),
                                    color = if (isSelected) {
                                        MaterialTheme.colorScheme.onPrimary
                                    } else {
                                        MaterialTheme.colorScheme.onSurface
                                    },
                                )
                                Text(
                                    text = roleTitle(user),
                                    style = MaterialTheme.typography.labelMedium,
                                    color = if (isSelected) {
                                        MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.92f)
                                    } else {
                                        MaterialTheme.colorScheme.onSurface.copy(alpha = 0.78f)
                                    },
                                )
                            }
                        }
                    }
                }
            }

            BrandActionButton(
                text = "Artist speichern",
                onClick = {
                    if (!deletion.value.allowsEditing) return@BrandActionButton
                    val started = draft.startingSave()
                    val attempt = started.pending?.takeIf { draft.pending == null } ?: return@BrandActionButton
                    draft = started
                    focus.clearFocus(); keyboard?.hide()
                    val updatedPage = page.copy(
                        artistName = attempt.name,
                        editorUids = if (page.brand == ArtistPageBrand.Nicma) {
                            attempt.editorUids.take(1)
                        } else {
                            attempt.editorUids.toList().sorted()
                        },
                        updatedAtEpochMillis = System.currentTimeMillis(),
                        isPlaceholder = false,
                    )
                    val save = onSave
                    scope.launch {
                        try {
                            val succeeded = save(updatedPage)
                            draft = draft.finished(attempt, succeeded)
                        } catch (error: CancellationException) { draft = draft.cancelling(); throw error }
                        catch (_: Exception) { draft = draft.finished(attempt, false) }
                    }
                },
                accent = MaterialTheme.colorScheme.skydownAccent(),
                enabled = draft.canSave && deletion.value.allowsEditing,
                isLoading = draft.pending != null,
                modifier = Modifier.fillMaxWidth(),
            )

            if (draft.saveFailed) {
                SkydownPremiumStatePanel(
                    title = stringResource(R.string.settings_artist_page_save_unconfirmed_title),
                    body = stringResource(R.string.settings_artist_page_save_unconfirmed_body),
                    accent = MaterialTheme.colorScheme.error,
                    tone = com.nash.skyos.ui.component.SkydownFeedbackTone.Warning,
                )
            } else if (draft.isDirty && !isSaving) {
                Text(stringResource(R.string.settings_artist_page_unsaved), style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant)
            }

            SettingsArtistDeleteAction(page, canDelete, draft.pending != null, deletion, onDelete)
        }
    }
}
