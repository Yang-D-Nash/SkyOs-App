package com.nash.skyos.ui.screen

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.LibraryMusic
import androidx.compose.material.icons.filled.Person
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.theme.skydownAccent
import com.skydown.shared.model.User
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue

@Composable
internal fun ArtistPageAdminCard(
    page: ArtistPageUi,
    users: List<User>,
    roleTitle: (User) -> String,
    canDelete: Boolean = false,
    onSave: (ArtistPageUi) -> Unit,
    onDelete: () -> Unit = {},
) {
    var artistNameDraft by rememberSaveable(page.slug, page.artistName) {
        mutableStateOf(page.artistName)
    }
    var selectedEditorUids by rememberSaveable(page.slug, page.editorUids) {
        mutableStateOf(
            if (page.brand == ArtistPageBrand.Nicma) {
                page.editorUids.take(1).toSet()
            } else {
                page.editorUids.toSet()
            },
        )
    }

    SkydownCard {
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
                        text = if (page.hasCustomPresentation) {
                            "Seite hat schon Inhalt."
                        } else {
                            "Noch als Platzhalter. Nach dem ersten Speichern ist die Artist-Seite live."
                        },
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f),
                    )
                }

                Column(
                    horizontalAlignment = Alignment.End,
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                ) {
                    SettingsBadge(
                        text = if (page.hasCustomPresentation) "Live" else "Platzhalter",
                        icon = Icons.Default.LibraryMusic,
                        isActive = page.hasCustomPresentation,
                    )
                    SettingsBadge(
                        text = if (page.brand == ArtistPageBrand.Nicma) {
                            if (selectedEditorUids.isEmpty()) "Kein Editor" else "1 Editor"
                        } else {
                            "${selectedEditorUids.size} Editoren"
                        },
                        icon = Icons.Default.Person,
                        isActive = selectedEditorUids.isNotEmpty(),
                    )
                }
            }

            SkydownPremiumTextField(
                value = artistNameDraft,
                onValueChange = { artistNameDraft = it.take(64) },
                label = "Artist-Name",
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
                supportingText = "Aendert den sichtbaren Namen und die Artist-Page-Adresse.",
            )

            if (users.isEmpty()) {
                Text(
                    text = stringResource(R.string.settings_admin_artists_editors_hint),
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f),
                    style = MaterialTheme.typography.bodySmall,
                )
            } else {
                Text(
                    text = if (page.brand == ArtistPageBrand.Nicma) "Editor" else "Editoren",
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
                                selectedEditorUids = if (page.brand == ArtistPageBrand.Nicma) {
                                    if (isSelected) emptySet() else setOf(userId)
                                } else {
                                    if (isSelected) selectedEditorUids - userId else selectedEditorUids + userId
                                }
                            },
                            modifier = Modifier.fillMaxWidth(),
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
                    val normalizedArtistName = artistNameDraft.trim().take(64).trim()
                    if (normalizedArtistName.isBlank()) {
                        return@BrandActionButton
                    }
                    onSave(
                        page.copy(
                            artistName = normalizedArtistName,
                            editorUids = if (page.brand == ArtistPageBrand.Nicma) {
                                selectedEditorUids.take(1)
                            } else {
                                selectedEditorUids.toList().sorted()
                            },
                            updatedAtEpochMillis = System.currentTimeMillis(),
                            isPlaceholder = false,
                        ),
                    )
                },
                accent = MaterialTheme.colorScheme.skydownAccent(),
                modifier = Modifier.fillMaxWidth(),
            )

            if (canDelete) {
                BrandActionButton(
                    text = "Artist loeschen",
                    onClick = onDelete,
                    accent = MaterialTheme.colorScheme.error,
                    modifier = Modifier.fillMaxWidth(),
                )
            }
        }
    }
}
