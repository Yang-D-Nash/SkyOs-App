package com.nash.skyos.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import coil3.compose.SubcomposeAsyncImage
import com.nash.skyos.R
import com.nash.skyos.ui.model.ProfileGalleryItem

internal data class ProfileGallerySelection private constructor(
    val items: List<ProfileGalleryItem>,
    val initialPage: Int,
    val sourceId: String,
) {
    companion object {
        fun open(item: ProfileGalleryItem, gallery: List<ProfileGalleryItem>): ProfileGallerySelection {
            val index = gallery.indexOfFirst { it.id == item.id }
            val sourceId = SkydownHeroSourceId.profileGallery(item.id)
            return if (index >= 0) ProfileGallerySelection(gallery.toList(), index, sourceId)
                else ProfileGallerySelection(listOf(item), 0, sourceId)
        }
    }
}

@Composable
internal fun ProfileImageViewerDialog(
    selection: ProfileGallerySelection,
    heroRegistry: SkydownHeroRegistry,
    onDismiss: () -> Unit,
) {
    val stage = rememberSkydownHeroStageState(selection.sourceId, heroRegistry, onClosed = onDismiss)
    val pager = rememberPagerState(initialPage = selection.initialPage) { selection.items.size }
    val item = selection.items[pager.currentPage]
    val largeText = LocalDensity.current.fontScale >= 1.5f
    Dialog(onDismissRequest = stage::close, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        SkydownHeroStage(stage) {
            Column(Modifier.fillMaxSize().background(Color.Black).safeDrawingPadding()) {
                Row(
                    Modifier.fillMaxWidth().padding(SkydownUiTokens.cardPadding),
                    verticalAlignment = Alignment.Top,
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
                ) {
                    Column(Modifier.weight(1f)) {
                        Text(item.title, style = MaterialTheme.typography.titleMedium, color = Color.White,
                            maxLines = if (largeText) Int.MAX_VALUE else 2)
                        if (!item.caption.isNullOrBlank()) {
                            Text(item.caption.orEmpty(), style = MaterialTheme.typography.bodyMedium,
                                color = Color.White.copy(alpha = 0.85f), maxLines = if (largeText) Int.MAX_VALUE else 2)
                        }
                        if (selection.items.size > 1) {
                            Text("${pager.currentPage + 1} / ${selection.items.size}", color = Color.White,
                                style = MaterialTheme.typography.labelMedium)
                        }
                    }
                    SkydownPremiumIconAction(
                        contentDescription = stringResource(R.string.common_close),
                        onClick = stage::close, accent = Color.White, icon = Icons.Default.Close,
                        modifier = Modifier.testTag("profile.gallery.viewer.close"), size = 48.dp, iconSize = 20.dp,
                    )
                }
                HorizontalPager(pager, Modifier.fillMaxWidth().weight(1f)) { index ->
                    ProfileGalleryImagePage(selection.items[index])
                }
            }
        }
    }
}

@Composable
private fun ProfileGalleryImagePage(item: ProfileGalleryItem) {
    var loadAttempt by remember(item.id, item.mediaUrl) { mutableIntStateOf(0) }
    key(item.mediaUrl, loadAttempt) {
        SubcomposeAsyncImage(
            model = item.mediaUrl,
            contentDescription = item.title,
            modifier = Modifier.fillMaxSize().padding(SkydownUiTokens.cardPadding),
            contentScale = ContentScale.Fit,
            loading = {
                Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                    SkydownPremiumStatePanel(
                        title = "Bildvorschau wird geladen",
                        body = "Das Originalbild wird abgerufen. Deine Galerie bleibt unverändert.",
                        loading = true,
                    )
                }
            },
            error = {
                Column(
                    Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(24.dp),
                    verticalArrangement = Arrangement.Center, horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                    SkydownPremiumStatePanel(title = stringResource(R.string.profile_gallery_load_failed),
                        body = "Prüfe deine Verbindung. Erneut laden ruft nur die Vorschau ab und ändert deine Galerie nicht.",
                        modifier = Modifier.testTag("profile.gallery.viewer.error"), tone = SkydownFeedbackTone.Error)
                    if (item.mediaUrl.isNotBlank()) {
                        TextButton(onClick = { loadAttempt += 1 }, modifier = Modifier.testTag("profile.gallery.viewer.retry")) {
                            Text(stringResource(R.string.video_library_retry), color = Color.White)
                        }
                    }
                }
            },
        )
    }
}
