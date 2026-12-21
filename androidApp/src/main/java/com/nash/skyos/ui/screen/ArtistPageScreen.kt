package com.nash.skyos.ui.screen
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.BackHandler
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.OpenInNew
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.PhotoCamera
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.GraphicEq
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.PlayCircleFilled
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.key
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.viewinterop.AndroidView
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.nash.skyos.ui.component.skydownLatestReleaseDateText
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.data.StudioPriceItemUi
import com.nash.skyos.data.mediaAttributionContext
import com.nash.skyos.ui.component.BrandArtwork
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.BrandSectionBanner
import com.nash.skyos.ui.component.EditableImageFieldCard
import com.nash.skyos.ui.component.EditableVideoFieldCard
import com.nash.skyos.ui.component.LocalSessionUser
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownPremiumInlineSurface
import com.nash.skyos.ui.component.SkydownPremiumLinkSurface
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.SkydownTopBarTitle
import com.nash.skyos.ui.component.ToastHost
import com.nash.skyos.ui.component.ToastType
import com.nash.skyos.ui.component.YouTubePlayerDialog
import com.nash.skyos.ui.component.VideoDisclosureSection
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.rememberSkydownScreenSectionSpacing
import com.nash.skyos.ui.component.skydownContentPadding
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.model.VideoYouTubeItem
import com.nash.skyos.ui.model.canonicalZweizweiArtistName
import com.nash.skyos.ui.theme.InstagramPink
import com.nash.skyos.ui.theme.SpotifyGreen
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.ui.PlayerView
import com.skydown.shared.model.Track
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.isActive
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.withTimeoutOrNull

private sealed class StudioPriceEditRequest {
    data object New : StudioPriceEditRequest()
    data class AtIndex(val index: Int) : StudioPriceEditRequest()
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ArtistPageScreen(
    artistName: String,
    brand: ArtistPageBrand,
    onBack: () -> Unit,
    onNicmaProfileChange: ((String) -> Unit)? = null,
    boundPageID: String? = null,
    heroAutoplayAllowed: Boolean = true,
    videoSnapshot: com.nash.skyos.ui.model.ArtistVideoCatalogSnapshot? = null,
    onRetryVideos: (() -> Unit)? = null,
) {
    val currentUser = LocalSessionUser.current
    val playbackLifecycleState by androidx.lifecycle.compose.LocalLifecycleOwner.current.lifecycle.currentStateFlow.collectAsState()
    val mediaIsVisible = playbackLifecycleState.isAtLeast(androidx.lifecycle.Lifecycle.State.RESUMED)
    val playbackGeneration by com.nash.skyos.data.AppSessionStore.sessionGeneration.collectAsState()
    val pages by ArtistPagesStore.pages.collectAsState()
    val context = LocalContext.current
    val density = LocalDensity.current
    val resources = LocalResources.current
    val editableImageAssetRepository = remember { AppContainer.editableImageAssetRepository }
    val mediaContext = remember(context) { context.mediaAttributionContext() }
    val coroutineScope = rememberCoroutineScope()
    val musicPreview = com.nash.skyos.ui.component.rememberMusicPreviewSession()
    val playback by musicPreview.state.collectAsState()
    val page = remember(pages, artistName, brand, boundPageID) {
        if (boundPageID != null) pages.singleOrNull { !it.isPlaceholder && it.slug == boundPageID }
        else ArtistPagesStore.pageFor(brand = brand, artistName = artistName.trim())
    }
    if (page == null) {
        com.nash.skyos.ui.component.ArtistMediaUnavailable(onBack)
        return
    }
    val heroVideoPlayer = remember(mediaContext, heroAutoplayAllowed, playbackGeneration) {
        val audio = if (heroAutoplayAllowed) com.nash.skyos.data.SkydownMediaAudio.SilentVideo else com.nash.skyos.data.SkydownMediaAudio.Video
        com.nash.skyos.data.createSkydownMediaPlayer(mediaContext, audio).apply {
            repeatMode = if (heroAutoplayAllowed) Player.REPEAT_MODE_ONE else Player.REPEAT_MODE_OFF
            volume = if (heroAutoplayAllowed) 0f else 1f
        }
    }
    val heroPlayerAlive = remember(heroVideoPlayer) { java.util.concurrent.atomic.AtomicBoolean(true) }
    val routeArtistName = page.artistName
    val catalogLookupResult = remember(pages, page.slug, routeArtistName, boundPageID) {
        if (boundPageID != null) com.nash.skyos.data.ArtistPageCatalog.providerLookupForPage(pages, boundPageID)
        else com.nash.skyos.data.ArtistPageCatalog.providerLookup(pages, routeArtistName) }
    val catalogLookupName = catalogLookupResult.getOrNull()?.let(::canonicalZweizweiArtistName)
    val currentPageSlug by rememberUpdatedState(page.slug)
    val canEdit = ArtistPagesStore.canEdit(page, currentUser)
    // Display names may change; the actual source document keeps Nicma's studio/music roles stable.
    val allowsStudioPriceEditing = brand == ArtistPageBrand.Nicma &&
        page.slug == "nicma-nicma-studio"
    val sectionSpacing = rememberSkydownScreenSectionSpacing()
    val listState = key(page.slug) { rememberLazyListState() }
    val reduceMotion = rememberSkydownReduceMotion()
    val visualStyle = artistPageVisualStyle(brand = brand, artistName = catalogLookupName ?: routeArtistName)
    // Studio: kompakter Hub (Preise, Links). Music: vollwertige Artist Page (Katalog, Songs) — eigenes Firestore-Dokument `nicma-nicma-music`.
    val isNicmaStudioPage = brand == ArtistPageBrand.Nicma && page.slug == "nicma-nicma-studio"
    val showNicmaProfileSwitch = brand == ArtistPageBrand.Nicma && onNicmaProfileChange != null
    val postHeroScrollItemIndex = if (showNicmaProfileSwitch) 2 else 1

    var isEditing by rememberSaveable(page.slug) { mutableStateOf(false) }
    var showsLeaveConfirmation by remember(page.slug) { mutableStateOf(false) }
    var pendingLeaveAction by remember(page.slug) { mutableStateOf<(() -> Unit)?>(null) }
    var pendingLeaveSession by remember(page.slug) { mutableStateOf<Long?>(null) }
    var isDiscarding by remember(page.slug) { mutableStateOf(false) }
    var artistNameDraft by rememberSaveable(page.slug) { mutableStateOf(routeArtistName) }
    var taglineDraft by rememberSaveable(page.slug) { mutableStateOf(page.tagline.orEmpty()) }
    var bioDraft by rememberSaveable(page.slug) { mutableStateOf(page.bio.orEmpty()) }
    var profileImageDraft by rememberSaveable(page.slug) { mutableStateOf(page.profileImageURL.orEmpty()) }
    var heroImageDraft by rememberSaveable(page.slug) { mutableStateOf(page.heroImageURL.orEmpty()) }
    var heroVideoDraft by rememberSaveable(page.slug) { mutableStateOf(page.heroVideoURL.orEmpty()) }
    var instagramDraft by rememberSaveable(page.slug) { mutableStateOf(page.instagramURL.orEmpty()) }
    var spotifyDraft by rememberSaveable(page.slug) { mutableStateOf(page.spotifyURL.orEmpty()) }
    var youtubeDraft by rememberSaveable(page.slug) { mutableStateOf(page.youtubeURL.orEmpty()) }
    val studioPriceItems = remember(page.slug) {
        mutableStateListOf<StudioPriceItemUi>().apply { addAll(page.studioPriceList) }
    }
    var studioPriceEdit by remember { mutableStateOf<StudioPriceEditRequest?>(null) }
    var isSaving by rememberSaveable { mutableStateOf(false) }
    var tracks by remember(page.slug) { mutableStateOf<List<Track>>(emptyList()) }
    var isLoadingTracks by remember(page.slug) { mutableStateOf(true) }
    var tracksError by remember(page.slug) { mutableStateOf<String?>(null) }
    var tracksReloadRevision by remember(page.slug) { mutableIntStateOf(0) }
    var miniBarHeightPx by remember(page.slug) { mutableIntStateOf(0) }
    var selectedYouTubeItem by remember(page.slug) { mutableStateOf<VideoYouTubeItem?>(null) }
    var pendingImageTarget by remember { mutableStateOf<ArtistPageImageTarget?>(null) }
    var activeImageUploadTarget by remember { mutableStateOf<ArtistPageImageTarget?>(null) }
    var isUploadingHeroVideo by remember(page.slug) { mutableStateOf(false) }
    var feedbackMessage by remember(page.slug) { mutableStateOf<String?>(null) }
    var feedbackType by remember(page.slug) { mutableStateOf(ToastType.Info) }
    var editingBaseProfileImageUrl by rememberSaveable(page.slug) { mutableStateOf(page.profileImageURL.orEmpty()) }
    var editingBaseHeroImageUrl by rememberSaveable(page.slug) { mutableStateOf(page.heroImageURL.orEmpty()) }
    var editingBaseHeroVideoUrl by rememberSaveable(page.slug) { mutableStateOf(page.heroVideoURL.orEmpty()) }
    val temporaryUploadedAssetUrls = remember(page.slug) { mutableStateListOf<String>() }
    val isUploadingAsset = activeImageUploadTarget != null || isUploadingHeroVideo

    val displayPage: ArtistPageUi = if (!isEditing) {
        page
    } else {
        val normalizedArtistName = artistNameDraft.trim().take(64).trim().ifBlank { routeArtistName }
        page.copy(
            artistName = normalizedArtistName,
            tagline = taglineDraft.trimmedOrNull(),
            bio = bioDraft.trimmedOrNull(),
            profileImageURL = profileImageDraft.trimmedOrNull(),
            heroImageURL = heroImageDraft.trimmedOrNull(),
            heroVideoURL = heroVideoDraft.trimmedOrNull(),
            instagramURL = instagramDraft.trimmedOrNull(),
            spotifyURL = spotifyDraft.trimmedOrNull(),
            youtubeURL = youtubeDraft.trimmedOrNull(),
            studioPriceList = if (allowsStudioPriceEditing) studioPriceItems.toList() else page.studioPriceList,
            isPlaceholder = false,
        )
    }
    var heroVideoRequested by rememberSaveable(page.slug, displayPage.heroVideoURL, playbackGeneration) { mutableStateOf(heroAutoplayAllowed) }
    val heroSource = displayPage.heroVideoURL.orEmpty()
    val heroOwnerKey = Triple(playbackGeneration, page.slug, heroSource)
    val heroContextIsCurrent = {
        heroPlayerAlive.get() && playbackGeneration == com.nash.skyos.data.AppSessionStore.sessionGeneration.value &&
            heroVideoPlayer.currentMediaItem?.mediaId == page.slug &&
            heroVideoPlayer.currentMediaItem?.localConfiguration?.uri?.toString() == heroSource
    }
    com.nash.skyos.ui.component.ArtistHeroPlaybackLifecycle(heroVideoPlayer, explicit = !heroAutoplayAllowed,
        ownerKey = heroOwnerKey, isCurrent = heroContextIsCurrent) { heroVideoRequested = false }
    if (!heroAutoplayAllowed) {
        com.nash.skyos.ui.component.NativeVideoMediaOwnershipLifecycle(heroVideoPlayer, heroOwnerKey,
            heroContextIsCurrent, capture = { heroVideoRequested = false }, isMediaVisible = heroVideoRequested && mediaIsVisible)
    }
    fun pauseHeroForHandoff() {
        if (heroPlayerAlive.get()) { heroVideoPlayer.pause() }
        if (!heroAutoplayAllowed) { heroVideoRequested = false }
    }

    val nicmaStudioPage = remember(pages) {
        ArtistPagesStore.pageFor(ArtistPageBrand.Nicma, "NICMA STUDIO")
    }
    val pageForConnect: ArtistPageUi = remember(
        displayPage,
        nicmaStudioPage,
        brand,
        isNicmaStudioPage,
        isEditing,
        routeArtistName,
    ) {
        if (isEditing) {
            displayPage
        } else if (brand == ArtistPageBrand.Nicma && !isNicmaStudioPage) {
            val merged = mergeNicmaMusicConnectFromStudio(displayPage, nicmaStudioPage)
            if (routeArtistName.equals("NICMA MUSIC", ignoreCase = true)) {
                applyNicmaMusicPublicLinkDefaults(merged)
            } else {
                merged
            }
        } else {
            displayPage
        }
    }

    val miniBarTrack = playback.track

    val currentEditableImageUrl: (ArtistPageImageTarget) -> String = { target ->
        when (target) {
            ArtistPageImageTarget.Profile -> profileImageDraft
            ArtistPageImageTarget.Hero -> heroImageDraft
        }
    }
    val applyEditableImageUrl: (ArtistPageImageTarget, String) -> Unit = { target, imageUrl ->
        when (target) {
            ArtistPageImageTarget.Profile -> profileImageDraft = imageUrl
            ArtistPageImageTarget.Hero -> heroImageDraft = imageUrl
        }
    }

    fun resetDraftsFromPage() {
        artistNameDraft = routeArtistName
        taglineDraft = page.tagline.orEmpty()
        bioDraft = page.bio.orEmpty()
        profileImageDraft = page.profileImageURL.orEmpty()
        heroImageDraft = page.heroImageURL.orEmpty()
        heroVideoDraft = page.heroVideoURL.orEmpty()
        instagramDraft = page.instagramURL.orEmpty()
        spotifyDraft = page.spotifyURL.orEmpty()
        youtubeDraft = page.youtubeURL.orEmpty()
        studioPriceItems.clear()
        studioPriceItems.addAll(page.studioPriceList)
    }

    fun beginEditing() {
        editingBaseProfileImageUrl = page.profileImageURL.orEmpty()
        editingBaseHeroImageUrl = page.heroImageURL.orEmpty()
        editingBaseHeroVideoUrl = page.heroVideoURL.orEmpty()
        temporaryUploadedAssetUrls.clear()
        resetDraftsFromPage()
        if (allowsStudioPriceEditing && page.studioPriceList.isEmpty() && studioPriceItems.isEmpty()) {
            studioPriceItems.addAll(nicmaDefaultStudioPriceItems())
        }
        pendingImageTarget = null
        activeImageUploadTarget = null
        isUploadingHeroVideo = false
        isEditing = true
    }

    fun discardEditing(onDiscarded: (() -> Unit)? = null) {
        val discardedPageSlug = page.slug
        val discardedSession = com.nash.skyos.data.AppSessionStore.sessionGeneration.value
        val cleanupUrls = temporaryUploadedAssetUrls.toList()
        temporaryUploadedAssetUrls.clear()
        resetDraftsFromPage()
        pendingImageTarget = null
        activeImageUploadTarget = null
        isUploadingHeroVideo = false
        isEditing = false
        feedbackMessage = resources.getString(R.string.artist_feedback_changes_discarded)
        feedbackType = ToastType.Info
        if (cleanupUrls.isNotEmpty()) {
            isDiscarding = true
            coroutineScope.launch {
                try {
                    withTimeoutOrNull(8_000) {
                        cleanupUrls.forEach { assetUrl ->
                            ensureActive()
                            if (currentPageSlug != discardedPageSlug ||
                                com.nash.skyos.data.AppSessionStore.sessionGeneration.value != discardedSession) return@withTimeoutOrNull
                            runCatching { editableImageAssetRepository.deleteAsset(assetUrl) }
                                .onFailure { if (it is CancellationException) throw it }
                        }
                    }
                } finally {
                    isDiscarding = false
                }
                if (isActive && currentPageSlug == discardedPageSlug &&
                    com.nash.skyos.data.AppSessionStore.sessionGeneration.value == discardedSession) onDiscarded?.invoke()
            }
        } else {
            onDiscarded?.invoke()
        }
    }

    fun requestLeave(onLeave: () -> Unit = onBack) {
        if (isSaving || isUploadingAsset || isDiscarding) return
        if (isEditing && canEdit) {
            pendingLeaveAction = onLeave
            pendingLeaveSession = com.nash.skyos.data.AppSessionStore.sessionGeneration.value
            showsLeaveConfirmation = true
        } else onLeave()
    }
    BackHandler(onBack = { requestLeave() })

    val imagePicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia(),
    ) { uri ->
        val target = pendingImageTarget ?: return@rememberLauncherForActivityResult
        if (uri != null) {
            activeImageUploadTarget = target
            coroutineScope.launch {
                val previousImageUrl = currentEditableImageUrl(target)
                val result = editableImageAssetRepository.uploadImageAsset(
                    uri = uri,
                    contentResolver = context.contentResolver,
                )
                if (result.isSuccess) {
                    val uploadedImage = result.getOrNull()
                    if (uploadedImage != null) {
                        if (previousImageUrl.isNotBlank() && previousImageUrl != uploadedImage.downloadUrl) {
                            val removedTemporaryImage = temporaryUploadedAssetUrls.remove(previousImageUrl)
                            if (removedTemporaryImage) {
                                editableImageAssetRepository.deleteAsset(previousImageUrl)
                            }
                        }
                        applyEditableImageUrl(target, uploadedImage.downloadUrl)
                        if (!temporaryUploadedAssetUrls.contains(uploadedImage.downloadUrl)) {
                            temporaryUploadedAssetUrls.add(uploadedImage.downloadUrl)
                        }
                    }
                    feedbackMessage = resources.getString(R.string.artist_feedback_image_uploaded)
                    feedbackType = ToastType.Success
                } else {
                    feedbackMessage = result.exceptionOrNull()?.message
                        ?: resources.getString(R.string.artist_feedback_image_upload_failed)
                    feedbackType = ToastType.Error
                }
                activeImageUploadTarget = null
                pendingImageTarget = null
            }
        } else {
            activeImageUploadTarget = null
            pendingImageTarget = null
        }
    }

    val videoPicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia(),
    ) { uri ->
        if (uri != null) {
            isUploadingHeroVideo = true
            coroutineScope.launch {
                val previousVideoUrl = heroVideoDraft
                val result = editableImageAssetRepository.uploadVideoAsset(
                    uri = uri,
                    context = context,
                )
                if (result.isSuccess) {
                    val uploadedVideo = result.getOrNull()
                    if (uploadedVideo != null) {
                        if (previousVideoUrl.isNotBlank() && previousVideoUrl != uploadedVideo.downloadUrl) {
                            val removedTemporaryVideo = temporaryUploadedAssetUrls.remove(previousVideoUrl)
                            if (removedTemporaryVideo) {
                                editableImageAssetRepository.deleteAsset(previousVideoUrl)
                            }
                        }
                        heroVideoDraft = uploadedVideo.downloadUrl
                        if (!temporaryUploadedAssetUrls.contains(uploadedVideo.downloadUrl)) {
                            temporaryUploadedAssetUrls.add(uploadedVideo.downloadUrl)
                        }
                    }
                    feedbackMessage = resources.getString(R.string.artist_feedback_hero_video_uploaded)
                    feedbackType = ToastType.Success
                } else {
                    feedbackMessage = result.exceptionOrNull()?.message
                        ?: resources.getString(R.string.artist_feedback_hero_video_upload_failed)
                    feedbackType = ToastType.Error
                }
                isUploadingHeroVideo = false
            }
        } else {
            isUploadingHeroVideo = false
        }
    }

    DisposableEffect(heroVideoPlayer) {
        onDispose {
            heroPlayerAlive.set(false)
            heroVideoPlayer.release()
        }
    }

    androidx.lifecycle.compose.LifecycleEventEffect(androidx.lifecycle.Lifecycle.Event.ON_PAUSE) {
        pauseHeroForHandoff()
    }

    LaunchedEffect(page.slug, page.updatedAtEpochMillis, isEditing) {
        if (!isEditing) {
            resetDraftsFromPage()
        }
    }

    LaunchedEffect(page.slug, catalogLookupName, isNicmaStudioPage, tracksReloadRevision) {
        if (isNicmaStudioPage) {
            tracks = emptyList()
            isLoadingTracks = false
            tracksError = null
            return@LaunchedEffect
        }
        isLoadingTracks = true
        tracksError = null

        val result = catalogLookupResult
            .fold(onSuccess = { AppContainer.musicService.fetchTracks(canonicalZweizweiArtistName(it)) }, onFailure = { Result.failure(it) })
        kotlinx.coroutines.currentCoroutineContext().ensureActive()
        result.onSuccess { fetchedTracks ->
                tracks = fetchedTracks
            }
            .onFailure { error ->
                tracks = emptyList()
                tracksError = error.message ?: "Songs konnten gerade nicht geladen werden."
            }

        isLoadingTracks = false
    }

    LaunchedEffect(heroVideoPlayer, page.slug, displayPage.heroVideoURL, mediaIsVisible, heroVideoRequested) {
        if (!mediaIsVisible || !heroVideoRequested || playbackGeneration != com.nash.skyos.data.AppSessionStore.sessionGeneration.value) {
            heroVideoPlayer.pause()
            return@LaunchedEffect
        }
        val heroVideoUrl = displayPage.heroVideoURL
        if (heroVideoUrl.isNullOrBlank()) {
            heroVideoPlayer.stop()
            heroVideoPlayer.clearMediaItems()
        } else {
            val mediaItem = MediaItem.Builder().setMediaId(page.slug).setUri(heroVideoUrl).build()
            // Resume the existing item; do not reset it just for a visibility change.
            if (heroVideoPlayer.currentMediaItem?.mediaId != page.slug || heroVideoPlayer.currentMediaItem?.localConfiguration?.uri != mediaItem.localConfiguration?.uri) {
                heroVideoPlayer.setMediaItem(mediaItem)
                heroVideoPlayer.prepare()
            }
            if (!heroAutoplayAllowed && heroVideoPlayer.playbackState == Player.STATE_ENDED) heroVideoPlayer.seekToDefaultPosition()
            heroVideoPlayer.play()
        }
    }

    LaunchedEffect(feedbackMessage) {
        if (!feedbackMessage.isNullOrBlank()) {
            delay(3000)
            feedbackMessage = null
        }
    }

    Scaffold(
        modifier = Modifier.testTag("artist.page.screen"),
        topBar = {
            TopAppBar(
                title = {
                    SkydownTopBarTitle(
                        title = routeArtistName,
                        subtitle = if (isNicmaStudioPage) {
                            nicmaTopBarSubtitle(routeArtistName, page.tagline)
                        } else {
                            if (brand == ArtistPageBrand.Nicma) {
                                page.tagline?.takeIf { it.isNotBlank() }
                                    ?: stringResource(R.string.artist_topbar_subtitle_songs_links)
                            } else {
                                // Kein „22 Künstlerseite“ mehr: die Crew zeigt das Logo im Hero.
                                stringResource(R.string.artist_topbar_subtitle_songs_links)
                            }
                        },
                        accent = if (isNicmaStudioPage) {
                            MaterialTheme.colorScheme.tertiary
                        } else {
                            visualStyle.accent
                        },
                    )
                },
                navigationIcon = {
                    SkydownPremiumIconAction(
                        icon = Icons.AutoMirrored.Filled.ArrowBack,
                        contentDescription = stringResource(R.string.common_back),
                        onClick = { requestLeave() },
                        enabled = !isSaving && !isUploadingAsset && !isDiscarding,
                        modifier = Modifier.padding(start = 4.dp).testTag("artist.page.back"),
                        accent = MaterialTheme.colorScheme.primary,
                        size = 48.dp,
                        iconSize = 19.dp,
                    )
                },
                actions = {
                    if (canEdit) {
                        if (isEditing) {
                            BrandActionButton(
                                text = stringResource(R.string.common_cancel),
                                onClick = { discardEditing() },
                                accent = MaterialTheme.colorScheme.primary,
                                filled = false,
                                compact = true,
                                enabled = !isSaving && !isUploadingAsset && !isDiscarding,
                            )
                            BrandActionButton(
                                text = stringResource(R.string.common_save),
                                onClick = {
                                    coroutineScope.launch {
                                        isSaving = true
                                        val updatedPage = displayPage.copy(
                                            updatedAtEpochMillis = System.currentTimeMillis(),
                                            isPlaceholder = false,
                                        )
                                        val savedAssetUrls = setOfNotNull(
                                            updatedPage.profileImageURL?.trimmedOrNull(),
                                            updatedPage.heroImageURL?.trimmedOrNull(),
                                            updatedPage.heroVideoURL?.trimmedOrNull(),
                                        )
                                        val cleanupUrls = buildSet {
                                            editingBaseProfileImageUrl.trimmedOrNull()
                                                ?.takeIf { it !in savedAssetUrls }
                                                ?.let(::add)
                                            editingBaseHeroImageUrl.trimmedOrNull()
                                                ?.takeIf { it !in savedAssetUrls }
                                                ?.let(::add)
                                            editingBaseHeroVideoUrl.trimmedOrNull()
                                                ?.takeIf { it !in savedAssetUrls }
                                                ?.let(::add)
                                            temporaryUploadedAssetUrls
                                                .filter { it !in savedAssetUrls }
                                                .forEach(::add)
                                        }
                                        val didRenameArtist = page.artistName.trim() != updatedPage.artistName.trim()
                                        val result = if (didRenameArtist) {
                                            ArtistPagesStore.renameAndSave(page, updatedPage)
                                        } else {
                                            ArtistPagesStore.save(updatedPage)
                                        }
                                        isSaving = false
                                        if (result.isSuccess) {
                                            cleanupUrls.forEach { assetUrl ->
                                                runCatching { editableImageAssetRepository.deleteAsset(assetUrl) }
                                            }
                                            temporaryUploadedAssetUrls.clear()
                                            editingBaseProfileImageUrl = updatedPage.profileImageURL.orEmpty()
                                            editingBaseHeroImageUrl = updatedPage.heroImageURL.orEmpty()
                                            editingBaseHeroVideoUrl = updatedPage.heroVideoURL.orEmpty()
                                            pendingImageTarget = null
                                            activeImageUploadTarget = null
                                            isUploadingHeroVideo = false
                                            isEditing = false
                                            feedbackMessage = if (didRenameArtist) {
                                                "Artist umbenannt: ${updatedPage.artistName}"
                                            } else {
                                                resources.getString(R.string.artist_feedback_page_saved)
                                            }
                                            feedbackType = ToastType.Success
                                            if (didRenameArtist) {
                                                onBack()
                                            }
                                        } else {
                                            feedbackMessage = result.exceptionOrNull()?.message
                                                ?: resources.getString(R.string.artist_feedback_page_save_failed)
                                            feedbackType = ToastType.Error
                                        }
                                    }
                                },
                                accent = MaterialTheme.colorScheme.primary,
                                compact = true,
                                enabled = !isSaving && !isUploadingAsset,
                                isLoading = isSaving,
                            )
                        } else {
                            SkydownPremiumIconAction(
                                icon = Icons.Filled.Edit,
                                contentDescription = stringResource(R.string.artist_action_edit),
                                onClick = ::beginEditing,
                                enabled = !isSaving && !isDiscarding,
                                accent = MaterialTheme.colorScheme.primary,
                                size = 40.dp,
                                iconSize = 19.dp,
                            )
                        }
                    }
                },
                colors = skydownTopBarColors(),
            )
        },
    ) { innerPadding ->
        val baseContentPadding = skydownContentPadding(innerPadding)
        // Retain the existing dock clearance, adding a larger system inset when necessary.
        val miniBarBottomInset = maxOf(70.dp, innerPadding.calculateBottomPadding() + 16.dp)
        val miniBarHeight = with(density) { miniBarHeightPx.toDp() }
        Box(
            modifier = Modifier
                .fillMaxSize()
                .skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Music)
        ) {
            LazyColumn(
                state = listState,
                modifier = Modifier
                    .fillMaxSize()
                    .padding(horizontal = 0.dp),
                contentPadding = PaddingValues(
                    start = SkydownUiTokens.screenHorizontalPadding,
                    end = SkydownUiTokens.screenHorizontalPadding,
                    top = baseContentPadding.calculateTopPadding(),
                    bottom = if (miniBarTrack != null) {
                        maxOf(baseContentPadding.calculateBottomPadding(), miniBarHeight + miniBarBottomInset + 16.dp)
                    } else {
                        baseContentPadding.calculateBottomPadding()
                    },
                ),
                verticalArrangement = Arrangement.spacedBy(
                    if (isNicmaStudioPage) SkydownUiTokens.stackSpacingComfortable else sectionSpacing,
                ),
            ) {
                if (isNicmaStudioPage) {
                    onNicmaProfileChange?.let { switch ->
                        item {
                            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            NicmaProfileSelectorRow(
                                selectedProfile = routeArtistName,
                                onSelectProfile = switch,
                                enabled = !isEditing && !isSaving,
                            )
                            if (isEditing || isSaving) Text(stringResource(R.string.studio_profile_editing),
                                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                            }
                        }
                    }
                    item {
                        NicmaHubHeroCard(
                            isStudioProfile = true,
                            headline = displayPage.artistName,
                            body = displayPage.bio ?: nicmaProfileFallbackBio(routeArtistName),
                            tagline = nicmaHubTagline(routeArtistName, displayPage.tagline),
                            heroImageUrl = displayPage.heroImageURL?.takeIf { it.isNotBlank() } ?: displayPage.profileImageURL,
                        )
                    }
                    val showStudioLinks = listOf(
                        displayPage.instagramURL?.trim().orEmpty().ifBlank { nicmaDefaultInstagramUrl },
                        displayPage.spotifyURL?.trim().orEmpty(),
                        displayPage.youtubeURL?.trim().orEmpty(),
                    ).any { it.isNotBlank() }
                    if (showStudioLinks) {
                        item {
                            Column(modifier = Modifier.padding(top = 4.dp).testTag("studio.contact.actions")) {
                                Text(
                                    text = stringResource(R.string.artist_contact_title),
                                    style = MaterialTheme.typography.labelLarge,
                                    fontWeight = FontWeight.SemiBold,
                                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.85f),
                                )
                                NicmaStudioInlineLinkRow(
                                    instagramUrl = displayPage.instagramURL?.trim().orEmpty()
                                        .ifBlank { nicmaDefaultInstagramUrl },
                                    spotifyUrl = displayPage.spotifyURL,
                                    youtubeUrl = displayPage.youtubeURL,
                                    onOpenLink = { url -> musicPreview.pause(); openExternalLink(context, url) },
                                )
                            }
                        }
                    }
                    item {
                        if (canEdit && allowsStudioPriceEditing && isEditing) {
                            NicmaPriceListEditorCard(
                                items = studioPriceItems.toList(),
                                enabled = !isSaving,
                                onAdd = { studioPriceEdit = StudioPriceEditRequest.New },
                                onEdit = { index ->
                                    studioPriceEdit = StudioPriceEditRequest.AtIndex(index)
                                },
                                onDelete = { index ->
                                    if (index in studioPriceItems.indices) {
                                        studioPriceItems.removeAt(index)
                                    }
                                },
                            )
                        } else {
                            NicmaPriceListCard(
                                priceList = resolvedNicmaProducerPackages(displayPage.studioPriceList),
                            )
                        }
                    }
                } else {
                    if (showNicmaProfileSwitch) {
                        val selectProfile = requireNotNull(onNicmaProfileChange)
                        item {
                            NicmaProfileSelectorRow(
                                selectedProfile = routeArtistName,
                                onSelectProfile = { profile ->
                                    if (!profile.equals(routeArtistName, ignoreCase = true)) requestLeave { selectProfile(profile) }
                                },
                            )
                        }
                    }
                    item {
                        ArtistPageHeroCard(
                            page = pageForConnect,
                            brand = brand,
                            trackCount = tracks.size,
                            latestReleaseText = skydownLatestReleaseDateText(tracks.map { it.releaseDate }),
                            visualStyle = visualStyle,
                            onSurfaceClick = {
                                coroutineScope.launch {
                                    if (reduceMotion) {
                                        listState.scrollToItem(postHeroScrollItemIndex)
                                    } else {
                                        listState.animateScrollToItem(postHeroScrollItemIndex)
                                    }
                                }
                            },
                        )
                    }
                    item(key = "artist-catalog:$playbackGeneration:${page.slug}") {
                        com.nash.skyos.ui.component.ArtistMusicVideoCatalog(
                            artist = routeArtistName,
                            catalogContextID = "$playbackGeneration|${page.slug}",
                            artistPageID = page.slug.takeUnless { page.isPlaceholder },
                            videoSnapshot = videoSnapshot,
                            onRetryVideos = onRetryVideos,
                            artistContext = true,
                            showsActiveTransport = false,
                            tracks = tracks,
                            tracksLoading = isLoadingTracks,
                            tracksError = tracksError,
                            onRetryTracks = {
                                if (!isLoadingTracks && currentPageSlug == page.slug &&
                                    playbackGeneration == com.nash.skyos.data.AppSessionStore.sessionGeneration.value) {
                                    isLoadingTracks = true; tracksReloadRevision += 1
                                }
                            },
                            isArtistContextCurrent = {
                                currentPageSlug == page.slug && playbackGeneration == com.nash.skyos.data.AppSessionStore.sessionGeneration.value
                            },
                            onTrackSourceChanged = {
                                if (currentPageSlug == page.slug && playbackGeneration == com.nash.skyos.data.AppSessionStore.sessionGeneration.value) {
                                    feedbackMessage = resources.getString(R.string.artist_workspace_source_changed)
                                    feedbackType = ToastType.Info
                                }
                            },
                            onBeforeVideo = {
                                pauseHeroForHandoff()
                            },
                        )
                    }
                    if (!displayPage.bio.isNullOrBlank() || !displayPage.heroVideoURL.isNullOrBlank()) {
                        item(key = "artist-story:${page.slug}") {
                            ArtistPageStoryCard(page = displayPage, heroVideoPlayer = heroVideoPlayer,
                                heroRequested = heroVideoRequested, onRequestHero = { heroVideoRequested = true })
                        }
                    }
                    item {
                        ArtistPageLinksCard(
                            page = pageForConnect,
                            onOpenYouTube = { item ->
                                musicPreview.pause()
                                pauseHeroForHandoff()
                                selectedYouTubeItem = item
                            },
                            visualStyle = visualStyle,
                        )
                    }
                }

                if (canEdit && isEditing) {
                    item {
                        SkydownCard {
                            if (isNicmaStudioPage) {
                                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                                    BrandSectionBanner(
                                        title = stringResource(R.string.artist_studio_editor_title),
                                        subtitle = stringResource(R.string.artist_studio_editor_subtitle),
                                        accent = MaterialTheme.colorScheme.tertiary,
                                        icon = Icons.Default.AutoAwesome,
                                        tag = stringResource(R.string.artist_studio_tag),
                                    )
                                    ArtistPageInput(
                                        title = stringResource(R.string.artist_field_tagline),
                                        value = taglineDraft,
                                        onValueChange = { taglineDraft = it },
                                    )
                                    ArtistPageInput(
                                        title = stringResource(R.string.artist_field_bio_long),
                                        value = bioDraft,
                                        onValueChange = { bioDraft = it },
                                        singleLine = false,
                                    )
                                    EditableImageFieldCard(
                                        title = stringResource(R.string.artist_field_hero_image_tile),
                                        imageUrl = heroImageDraft,
                                        isUploading = activeImageUploadTarget == ArtistPageImageTarget.Hero,
                                        enabled = !isSaving && !isUploadingAsset,
                                        uploadStatusText = stringResource(R.string.artist_upload_status_studio_tile),
                                        onPickImage = {
                                            pendingImageTarget = ArtistPageImageTarget.Hero
                                            imagePicker.launch(
                                                PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly),
                                            )
                                        },
                                        onImageUrlChange = { heroImageDraft = it },
                                        onRemoveImage = {
                                            val previousImageUrl = heroImageDraft
                                            heroImageDraft = ""
                                            if (temporaryUploadedAssetUrls.remove(previousImageUrl)) {
                                                coroutineScope.launch {
                                                    editableImageAssetRepository.deleteAsset(previousImageUrl)
                                                }
                                            }
                                            feedbackMessage = resources.getString(R.string.artist_feedback_image_removed_pending_save)
                                            feedbackType = ToastType.Info
                                        },
                                    )
                                    ArtistPageInput(title = stringResource(R.string.social_instagram), value = instagramDraft, onValueChange = { instagramDraft = it })
                                    ArtistPageInput(title = stringResource(R.string.social_spotify), value = spotifyDraft, onValueChange = { spotifyDraft = it })
                                    ArtistPageInput(title = stringResource(R.string.social_youtube), value = youtubeDraft, onValueChange = { youtubeDraft = it })
                                }
                            } else {
                                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                                    BrandSectionBanner(
                                        title = stringResource(R.string.artist_editor_title),
                                        subtitle = stringResource(R.string.artist_editor_subtitle),
                                        accent = visualStyle.secondaryAccent,
                                        icon = Icons.Default.AutoAwesome,
                                        tag = stringResource(R.string.artist_admin_tag),
                                    )
                                    ArtistPageInput(title = stringResource(R.string.artist_field_tagline), value = taglineDraft, onValueChange = { taglineDraft = it })
                                    if (brand == ArtistPageBrand.Zweizwei) {
                                        ArtistPageInput(
                                            title = stringResource(R.string.settings_artist_page_create_name_placeholder),
                                            value = artistNameDraft,
                                            onValueChange = { artistNameDraft = it.take(64) },
                                            supportingText = "Ändert den Anzeigenamen; vorhandene Song- und Videozuordnungen bleiben erhalten.",
                                        )
                                    }
                                    ArtistPageInput(title = stringResource(R.string.artist_field_bio), value = bioDraft, onValueChange = { bioDraft = it }, singleLine = false)
                                    EditableImageFieldCard(
                                        title = stringResource(R.string.artist_field_profile_image),
                                        imageUrl = profileImageDraft,
                                        isUploading = activeImageUploadTarget == ArtistPageImageTarget.Profile,
                                        enabled = !isSaving && !isUploadingAsset,
                                        uploadStatusText = stringResource(R.string.artist_upload_status_profile_image),
                                        onPickImage = {
                                            pendingImageTarget = ArtistPageImageTarget.Profile
                                            imagePicker.launch(
                                                PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly),
                                            )
                                        },
                                        onImageUrlChange = { profileImageDraft = it },
                                        onRemoveImage = {
                                            val previousImageUrl = profileImageDraft
                                            profileImageDraft = ""
                                            if (temporaryUploadedAssetUrls.remove(previousImageUrl)) {
                                                coroutineScope.launch {
                                                    editableImageAssetRepository.deleteAsset(previousImageUrl)
                                                }
                                            }
                                            feedbackMessage = resources.getString(R.string.artist_feedback_image_removed_pending_save)
                                            feedbackType = ToastType.Info
                                        },
                                    )
                                    EditableImageFieldCard(
                                        title = stringResource(R.string.artist_field_hero_image),
                                        imageUrl = heroImageDraft,
                                        isUploading = activeImageUploadTarget == ArtistPageImageTarget.Hero,
                                        enabled = !isSaving && !isUploadingAsset,
                                        uploadStatusText = stringResource(R.string.artist_upload_status_hero_image),
                                        onPickImage = {
                                            pendingImageTarget = ArtistPageImageTarget.Hero
                                            imagePicker.launch(
                                                PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly),
                                            )
                                        },
                                        onImageUrlChange = { heroImageDraft = it },
                                        onRemoveImage = {
                                            val previousImageUrl = heroImageDraft
                                            heroImageDraft = ""
                                            if (temporaryUploadedAssetUrls.remove(previousImageUrl)) {
                                                coroutineScope.launch {
                                                    editableImageAssetRepository.deleteAsset(previousImageUrl)
                                                }
                                            }
                                            feedbackMessage = resources.getString(R.string.artist_feedback_image_removed_pending_save)
                                            feedbackType = ToastType.Info
                                        },
                                    )
                                    EditableVideoFieldCard(
                                        title = stringResource(R.string.artist_field_hero_video),
                                        videoUrl = heroVideoDraft,
                                        isUploading = isUploadingHeroVideo,
                                        enabled = !isSaving && !isUploadingAsset,
                                        uploadStatusText = stringResource(R.string.artist_upload_status_hero_video),
                                        onPickVideo = {
                                            videoPicker.launch(
                                                PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.VideoOnly),
                                            )
                                        },
                                        onRemoveVideo = {
                                            val previousVideoUrl = heroVideoDraft
                                            heroVideoDraft = ""
                                            if (temporaryUploadedAssetUrls.remove(previousVideoUrl)) {
                                                coroutineScope.launch {
                                                    editableImageAssetRepository.deleteAsset(previousVideoUrl)
                                                }
                                            }
                                            feedbackMessage = resources.getString(R.string.artist_feedback_hero_video_removed_pending_save)
                                            feedbackType = ToastType.Info
                                        },
                                    )
                                    ArtistPageInput(title = stringResource(R.string.social_instagram), value = instagramDraft, onValueChange = { instagramDraft = it })
                                    ArtistPageInput(title = stringResource(R.string.social_spotify), value = spotifyDraft, onValueChange = { spotifyDraft = it })
                                    ArtistPageInput(title = stringResource(R.string.social_youtube), value = youtubeDraft, onValueChange = { youtubeDraft = it })
                                }
                            }
                        }
                    }
                }
            }

            ToastHost(
                message = feedbackMessage,
                type = feedbackType,
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .padding(bottom = if (miniBarTrack != null) miniBarHeight + miniBarBottomInset + 12.dp else 16.dp),
            )

            miniBarTrack?.let { track ->
                ArtistNowPlayingMiniBar(
                    track = track,
                    artist = playback.artistScope.orEmpty(),
                    modifier = Modifier
                        .align(Alignment.BottomCenter)
                        .padding(start = 16.dp, end = 16.dp, bottom = miniBarBottomInset)
                        .onSizeChanged { miniBarHeightPx = it.height },
                    onOpenSpotify = {
                        musicPreview.pause()
                        spotifyUrlForTrack(track)?.let { url ->
                            openExternalLink(context, url)
                        }
                    },
                    onPlayPause = { pauseHeroForHandoff(); musicPreview.toggle(track, playback.artistScope) },
                    isPlaying = playback.phase == com.nash.skyos.ui.model.MusicPreviewPhase.Playing,
                    waiting = playback.phase == com.nash.skyos.ui.model.MusicPreviewPhase.Loading,
                    paused = playback.phase == com.nash.skyos.ui.model.MusicPreviewPhase.Paused,
                    playbackFailed = playback.phase == com.nash.skyos.ui.model.MusicPreviewPhase.Failed,
                    onStop = musicPreview::clear,
                )
            }
        }
    }

    if (showsLeaveConfirmation) AlertDialog(
        onDismissRequest = { if (!isDiscarding) { showsLeaveConfirmation = false; pendingLeaveAction = null } },
        title = { Text(stringResource(R.string.project_draft_discard)) },
        text = { if (isDiscarding) androidx.compose.material3.CircularProgressIndicator() },
        confirmButton = {
            TextButton(enabled = canEdit && !isDiscarding && !isSaving && !isUploadingAsset, onClick = {
                val confirmedAction = pendingLeaveAction
                if (confirmedAction == null || pendingLeaveSession != com.nash.skyos.data.AppSessionStore.sessionGeneration.value) {
                    showsLeaveConfirmation = false
                    pendingLeaveAction = null
                } else discardEditing {
                    showsLeaveConfirmation = false
                    pendingLeaveAction = null
                    confirmedAction()
                }
            }) { Text(stringResource(R.string.project_draft_discard_action)) }
        },
        dismissButton = {
            TextButton(enabled = !isDiscarding, onClick = { showsLeaveConfirmation = false; pendingLeaveAction = null }) {
                Text(stringResource(R.string.common_cancel))
            }
        },
    )

    when (val req = studioPriceEdit) {
        is StudioPriceEditRequest.New -> {
            StudioPriceItemEditorDialog(
                isAdd = true,
                item = StudioPriceItemUi(title = "", detail = "", price = ""),
                onDismiss = { studioPriceEdit = null },
                onConfirm = { new ->
                    studioPriceItems.add(new)
                    studioPriceEdit = null
                },
            )
        }
        is StudioPriceEditRequest.AtIndex -> {
            if (req.index in studioPriceItems.indices) {
                val idx = req.index
                key(
                    idx,
                    studioPriceItems[idx].title,
                    studioPriceItems[idx].detail,
                    studioPriceItems[idx].price,
                ) {
                    StudioPriceItemEditorDialog(
                        isAdd = false,
                        item = studioPriceItems[idx],
                        onDismiss = { studioPriceEdit = null },
                        onConfirm = { new ->
                            if (idx in studioPriceItems.indices) {
                                studioPriceItems[idx] = new
                            }
                            studioPriceEdit = null
                        },
                    )
                }
            } else {
                LaunchedEffect(Unit) {
                    studioPriceEdit = null
                }
            }
        }
        null -> Unit
    }

    selectedYouTubeItem?.let { item ->
        YouTubePlayerDialog(
            item = item,
            originArtist = displayPage.artistName,
            onDismiss = { selectedYouTubeItem = null },
            onOpenExternal = { url -> musicPreview.pause(); openExternalLink(context, url) },
        )
    }
}

private enum class ArtistPageImageTarget {
    Profile,
    Hero,
}

@Composable
private fun ArtistNowPlayingMiniBar(
    track: Track,
    modifier: Modifier = Modifier,
    artist: String = "",
    onOpenSpotify: () -> Unit,
    onPlayPause: () -> Unit,
    isPlaying: Boolean,
    playbackFailed: Boolean,
    onStop: () -> Unit,
    waiting: Boolean = false,
    paused: Boolean = false,
) {
    val colorScheme = MaterialTheme.colorScheme
    val largeText = LocalDensity.current.fontScale >= 1.5f
    val stateAccent = if (playbackFailed) colorScheme.error else colorScheme.primary
    val hasPreview = com.nash.skyos.ui.model.MusicPreviewIdentity.hasPreview(track)
    SkydownPremiumInlineSurface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius),
        accent = stateAccent,
        borderAlpha = 0.18f,
        containerAlpha = 1f,
    ) {
        BoxWithConstraints(
            modifier = Modifier
                .fillMaxWidth()
                .padding(SkydownUiTokens.cardPadding),
        ) {
            val metadata: @Composable (Modifier) -> Unit = { metadataModifier ->
                Row(
                    modifier = metadataModifier,
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Box(
                        modifier = Modifier
                            .size(48.dp)
                            .clip(RoundedCornerShape(SkydownUiTokens.tightRadius))
                            .background(colorScheme.skydownSecondaryBackground()),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(Icons.Default.MusicNote, contentDescription = null, tint = colorScheme.onSurfaceVariant)
                        if (!track.artworkUrl100.isNullOrBlank()) {
                            AsyncImage(
                                model = track.artworkUrl100,
                                contentDescription = null,
                                modifier = Modifier.fillMaxSize(),
                                contentScale = ContentScale.Crop,
                            )
                        }
                    }
                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline),
                    ) {
                        Text(
                            text = stringResource(when {
                                !hasPreview -> R.string.music_preview_unavailable
                                playbackFailed -> R.string.music_player_failed
                                isPlaying -> R.string.music_player_playing
                                waiting -> R.string.music_player_waiting
                                else -> R.string.music_player_paused
                            }),
                            style = MaterialTheme.typography.labelMedium,
                            color = if (playbackFailed) colorScheme.error else colorScheme.onSurfaceVariant,
                        )
                        Text(
                            text = track.trackName,
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.SemiBold,
                            maxLines = if (largeText) Int.MAX_VALUE else 2,
                            overflow = TextOverflow.Ellipsis,
                        )
                        (track.artistName?.takeIf { it.isNotBlank() } ?: artist.takeIf { it.isNotBlank() })?.let { artist ->
                            Text(
                                text = artist,
                                style = MaterialTheme.typography.bodySmall,
                                color = colorScheme.onSurfaceVariant,
                                maxLines = if (largeText) Int.MAX_VALUE else 1,
                                overflow = TextOverflow.Ellipsis,
                            )
                        }
                    }
                }
            }
            val controls: @Composable (Modifier, Boolean) -> Unit = { controlsModifier, expanded ->
                Row(
                    modifier = controlsModifier,
                    horizontalArrangement = if (expanded) Arrangement.SpaceBetween else Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    if (hasPreview) SkydownPremiumIconAction(
                            icon = if (isPlaying || waiting) Icons.Filled.Pause else Icons.Filled.PlayArrow,
                            contentDescription = stringResource(when {
                                playbackFailed -> R.string.music_player_retry_preview
                                isPlaying || waiting -> R.string.music_player_pause
                                paused -> R.string.music_player_resume
                                else -> R.string.music_player_play_preview
                            }),
                            onClick = onPlayPause,
                            accent = stateAccent,
                            size = 48.dp,
                            iconSize = 22.dp,
                            shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                        )
                    SkydownPremiumIconAction(
                        icon = Icons.AutoMirrored.Filled.OpenInNew,
                        contentDescription = stringResource(R.string.music_card_spotify),
                        onClick = onOpenSpotify,
                        enabled = spotifyUrlForTrack(track) != null,
                        accent = SpotifyGreen,
                        size = 48.dp,
                        iconSize = SkydownUiTokens.buttonStandardIconSize,
                        shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                    )
                    SkydownPremiumIconAction(
                        icon = Icons.Default.Close,
                        contentDescription = stringResource(R.string.music_player_stop_preview),
                        onClick = onStop,
                        accent = colorScheme.onSurfaceVariant,
                        size = 48.dp,
                        iconSize = SkydownUiTokens.buttonStandardIconSize,
                        shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                    )
                }
            }
            val minimumInlineWidth = if (playbackFailed) 400.dp else 300.dp
            if (largeText || maxWidth < minimumInlineWidth) {
                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                    metadata(Modifier.fillMaxWidth())
                    controls(Modifier.fillMaxWidth(), true)
                }
            } else {
                Row(
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    metadata(Modifier.weight(1f))
                    controls(Modifier, false)
                }
            }
        }
    }
}

@Composable
private fun ArtistPageHeroCard(
    page: ArtistPageUi,
    brand: ArtistPageBrand,
    trackCount: Int,
    visualStyle: ArtistPageVisualStyle,
    latestReleaseText: String? = null,
    onSurfaceClick: (() -> Unit)? = null,
) {
    ArtistPageWorldHero(
        metaLine = listOfNotNull(visualStyle.eyebrow.takeIf { it.isNotBlank() },
            artistTrackCountLabel(trackCount).takeIf { trackCount > 0 }).joinToString(" · "),
        affiliation = if (brand == ArtistPageBrand.Nicma) null
            else com.nash.skyos.ui.model.artistAffiliation(page.artistName),
        artistName = page.artistName,
        tagline = page.tagline ?: if (brand == ArtistPageBrand.Nicma) {
            stringResource(R.string.artist_profile_fallback, brand.displayTitle)
        } else "",
        backgroundImageUrl = page.heroImageURL?.takeIf { it.isNotBlank() } ?: page.profileImageURL,
        profileImageUrl = page.profileImageURL,
        latestReleaseText = latestReleaseText,
        onSurfaceClick = onSurfaceClick,
    )
}

@Composable
private fun ArtistPageStoryCard(page: ArtistPageUi, heroVideoPlayer: ExoPlayer,
    heroRequested: Boolean = true, onRequestHero: () -> Unit = {}) {
    var expanded by rememberSaveable(page.slug) { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
        // A real video is separate from both the photo mask and the clipped biography panel.
        if (!page.heroVideoURL.isNullOrBlank()) {
            if (heroRequested) ArtistPageHeroMotionStage(heroVideoPlayer = heroVideoPlayer)
            else BrandActionButton(text = stringResource(R.string.artist_media_play_hero), onClick = onRequestHero,
                accent = MaterialTheme.colorScheme.primary, filled = false, modifier = Modifier.fillMaxWidth())
        }
        page.bio?.takeIf { it.isNotBlank() }?.let { bio ->
            // SKYDOWN Deep: keine Box um die Aufklappzeile (wie iOS).
            VideoDisclosureSection(title = stringResource(R.string.artist_story_title), expanded = expanded,
                onToggle = { expanded = !expanded }) {
                Text(text = bio, style = MaterialTheme.typography.bodyLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}

@Composable
private fun ArtistPageLinksCard(
    page: ArtistPageUi,
    onOpenYouTube: (VideoYouTubeItem) -> Unit,
    visualStyle: ArtistPageVisualStyle,
) {
    val context = LocalContext.current
    val preview = com.nash.skyos.ui.component.rememberMusicPreviewSession()
    val links = artistConnectLinks(page)
    val primaryLinks = links.filter { it.kind == ArtistPageLinkKind.Instagram || it.kind == ArtistPageLinkKind.Spotify }
    val secondaryLinks = links.filter { it.kind != ArtistPageLinkKind.Instagram && it.kind != ArtistPageLinkKind.Spotify }

    // SKYDOWN Deep: Connect kantenlos; Untertitel nennt nur vorhandene Kanäle (wie iOS).
    Column(Modifier.padding(top = SkydownUiTokens.stackSpacingCompact)) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            BrandSectionBanner(
                title = stringResource(R.string.artist_connect_title),
                subtitle = if (links.isEmpty()) stringResource(R.string.artist_connect_subtitle)
                    else links.joinToString(" · ") { it.title },
                accent = visualStyle.secondaryAccent,
                icon = Icons.AutoMirrored.Filled.OpenInNew,
                tag = if (links.isEmpty()) {
                    stringResource(R.string.artist_connect_tag_offline)
                } else {
                    stringResource(R.string.artist_connect_tag_live_count, links.size)
                },
            )

            if (links.isEmpty()) {
                ArtistPageSupportMessage(
                    message = stringResource(R.string.artist_connect_empty),
                    accent = visualStyle.secondaryAccent,
                )
            } else {
                if (primaryLinks.isNotEmpty()) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                    ) {
                        primaryLinks.forEach { link ->
                            SkydownPremiumLinkSurface(
                                onClick = { preview.pause(); openExternalLink(context, link.url) },
                                accent = link.accentColor,
                                modifier = Modifier.weight(1f),
                                shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                                baseColor = link.backgroundColor.copy(alpha = 0.70f),
                            ) {
                                Row(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .padding(
                                            horizontal = SkydownUiTokens.linkCompactHorizontalPadding,
                                            vertical = SkydownUiTokens.linkCompactVerticalPadding,
                                        ),
                                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.linkCompactContentSpacing),
                                    verticalAlignment = Alignment.CenterVertically,
                                ) {
                                    Icon(
                                        imageVector = link.icon,
                                        contentDescription = null,
                                        modifier = Modifier.size(SkydownUiTokens.linkCompactIconSize),
                                        tint = link.accentColor,
                                    )
                                    Text(
                                        text = link.title,
                                        style = MaterialTheme.typography.labelSmall,
                                        color = link.accentColor,
                                        fontWeight = FontWeight.Bold,
                                        maxLines = 1,
                                        overflow = TextOverflow.Ellipsis,
                                    )
                                }
                            }
                        }
                    }
                }

                secondaryLinks.forEach { link ->
                    val linkShape = RoundedCornerShape(SkydownUiTokens.messageBubbleRadius)
                    SkydownPremiumLinkSurface(
                        onClick = {
                            if (link.kind == ArtistPageLinkKind.YouTube) {
                                onOpenYouTube(
                                    VideoYouTubeItem(
                                        id = "artist-${page.slug}-links-youtube",
                                        title = page.artistName,
                                        subtitle = link.subtitle,
                                        url = link.url,
                                    ),
                                )
                            } else {
                                preview.pause()
                                openExternalLink(context, link.url)
                            }
                        },
                        accent = link.accentColor,
                        modifier = Modifier.fillMaxWidth(),
                        shape = linkShape,
                        borderAlpha = 0.22f,
                        baseColor = link.backgroundColor.copy(alpha = 0.62f),
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(
                                    horizontal = SkydownUiTokens.linkStandardHorizontalPadding,
                                    vertical = SkydownUiTokens.linkStandardVerticalPadding,
                                ),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Icon(link.icon, contentDescription = null, tint = link.accentColor)
                            Column(
                                modifier = Modifier
                                    .weight(1f)
                                    .padding(start = 10.dp),
                                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline),
                            ) {
                                Text(
                                    text = link.title,
                                    fontWeight = FontWeight.SemiBold,
                                    color = link.foregroundColor,
                                )
                                Text(
                                    text = link.subtitle,
                                    style = MaterialTheme.typography.bodySmall,
                                    color = link.foregroundColor.copy(alpha = 0.74f),
                                )
                            }
                            Icon(
                                imageVector = Icons.AutoMirrored.Filled.OpenInNew,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.52f),
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ArtistPageTracksCard(
    artistName: String,
    tracks: List<Track>,
    isLoading: Boolean,
    errorMessage: String?,
    selectedTrackId: Int?,
    currentlyPlayingId: Int?,
    onSelectTrack: (Int) -> Unit,
    onPlayToggle: (Track) -> Unit,
) {
    SkydownCard {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
            BrandSectionBanner(
                title = stringResource(R.string.artist_top_songs_title),
                subtitle = when {
                    isLoading -> stringResource(R.string.artist_top_songs_subtitle_loading)
                    !errorMessage.isNullOrBlank() -> stringResource(R.string.artist_top_songs_subtitle_retry)
                    tracks.isEmpty() -> stringResource(R.string.artist_top_songs_subtitle_feed)
                    else -> stringResource(R.string.artist_top_songs_subtitle_named, artistName)
                },
                accent = SpotifyGreen,
                icon = Icons.Default.GraphicEq,
                tag = when {
                    isLoading -> stringResource(R.string.artist_top_songs_tag_sync)
                    !errorMessage.isNullOrBlank() -> stringResource(R.string.artist_top_songs_tag_check)
                    tracks.isEmpty() -> stringResource(R.string.artist_top_songs_tag_empty)
                    else -> stringResource(R.string.artist_top_songs_tag_live_count, tracks.size)
                },
            )

            when {
                isLoading -> {
                    ArtistPageSupportMessage(
                        message = stringResource(R.string.artist_top_songs_loading),
                        accent = SpotifyGreen,
                    )
                }

                !errorMessage.isNullOrBlank() -> {
                    ArtistPageSupportMessage(
                        message = errorMessage.orEmpty(),
                        accent = MaterialTheme.colorScheme.error,
                    )
                }

                tracks.isEmpty() -> {
                    ArtistPageSupportMessage(
                        message = stringResource(R.string.artist_top_songs_empty),
                        accent = MaterialTheme.colorScheme.secondary,
                    )
                }

                else -> {
                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                        tracks.forEachIndexed { index, track ->
                            ArtistCompactTrackRow(
                                track = track,
                                isPlaying = currentlyPlayingId == track.trackId,
                                isSelected = selectedTrackId == track.trackId,
                                onSelectTrack = { onSelectTrack(track.trackId) },
                                onPlayToggle = { onPlayToggle(track) },
                            )
                            if (index < tracks.lastIndex) {
                                androidx.compose.material3.HorizontalDivider(
                                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.12f),
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ArtistCompactTrackRow(
    track: Track,
    isPlaying: Boolean,
    isSelected: Boolean,
    onSelectTrack: () -> Unit,
    onPlayToggle: () -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.compactRadius))
            .clickable { onSelectTrack() }
            .padding(vertical = 4.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        AsyncImage(
            model = track.artworkUrl100,
            contentDescription = null,
            modifier = Modifier
                .size(42.dp)
                .clip(RoundedCornerShape(SkydownUiTokens.microCorner)),
            contentScale = ContentScale.Crop,
        )
        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline),
        ) {
            Text(
                text = track.trackName,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.SemiBold,
                maxLines = 1,
                color = if (isSelected) SpotifyGreen else MaterialTheme.colorScheme.onSurface,
            )
            Text(
                text = track.collectionName ?: "",
                style = MaterialTheme.typography.bodySmall,
                maxLines = 1,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.62f),
            )
        }
        SkydownPremiumIconAction(
            icon = if (isPlaying) Icons.Filled.GraphicEq else Icons.Filled.PlayCircleFilled,
            contentDescription = if (isPlaying) "Pause preview" else "Play preview",
            onClick = onPlayToggle,
            accent = SpotifyGreen,
            size = 40.dp,
            iconSize = 20.dp,
        )
    }
}

@Composable
private fun ArtistPageHeroMotionStage(
    heroVideoPlayer: ExoPlayer,
) {
    // Distinct playable media; the atmospheric photo is handled by the world hero above.
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .height(200.dp)
            .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.2f)),
    ) {
        AndroidView(
            modifier = Modifier.fillMaxSize(),
            factory = { playerContext ->
                PlayerView(playerContext).apply {
                    useController = false
                    player = heroVideoPlayer
                }
            },
            update = { view ->
                view.player = heroVideoPlayer
            },
        )
    }
}

@Composable
private fun ArtistPageSupportMessage(
    message: String,
    accent: Color,
) {
    Text(
        text = message,
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(accent.copy(alpha = 0.10f))
            .padding(horizontal = 14.dp, vertical = 14.dp),
        style = MaterialTheme.typography.bodyMedium,
        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
    )
}

private data class ArtistPageVisualStyle(
    val eyebrow: String,
    val accent: Color,
    val secondaryAccent: Color,
    val marks: List<BrandArtwork>,
)

@Composable
private fun artistPageVisualStyle(brand: ArtistPageBrand, artistName: String = ""): ArtistPageVisualStyle {
    val colorScheme = MaterialTheme.colorScheme
    return when (brand) {
        ArtistPageBrand.Zweizwei -> ArtistPageVisualStyle(
            eyebrow = "", // Crew-Logo statt „22“-Text (ArtistAffiliationBadge)
            accent = SpotifyGreen,
            secondaryAccent = colorScheme.primary,
            marks = listOf(BrandArtwork.Zweizwei),
        )
        ArtistPageBrand.Skydown -> ArtistPageVisualStyle(
            eyebrow = "SKYDOWN ARTIST",
            accent = colorScheme.primary,
            secondaryAccent = colorScheme.tertiary,
            marks = listOf(BrandArtwork.Skydown),
        )
        ArtistPageBrand.Nicma -> {
            // Kurz halten: `BrandHeroCard` blendet die Eyebrow aus, sobald `title` mit `eyebrow` beginnt
            // (z. B. wäre "NICMA STUDIO" + Titel "NICMA STUDIO" unsichtbar).
            val nicmaEyebrow = when {
                artistName.equals("NICMA STUDIO", ignoreCase = true) -> "STUDIO"
                artistName.equals("NICMA MUSIC", ignoreCase = true) -> "PRODUCER"
                else -> "NICMA"
            }
            ArtistPageVisualStyle(
                eyebrow = nicmaEyebrow,
                accent = colorScheme.tertiary,
                secondaryAccent = colorScheme.primary,
                marks = emptyList(),
            )
        }
    }
}

private fun artistTrackCountLabel(trackCount: Int): String = when {
    trackCount <= 0 -> "No songs"
    trackCount == 1 -> "1 Song"
    else -> "$trackCount Songs"
}

private data class ArtistPageLinkUi(
    val title: String,
    val subtitle: String,
    val url: String,
    val kind: ArtistPageLinkKind,
    val icon: ImageVector,
    val accentColor: Color,
    val backgroundColor: Color,
    val foregroundColor: Color,
)

private enum class ArtistPageLinkKind {
    Instagram,
    Spotify,
    YouTube,
}

@Composable
private fun artistConnectLinks(page: ArtistPageUi): List<ArtistPageLinkUi> {
    val youtubeTint = MaterialTheme.colorScheme.error
    val surfaceVariant = MaterialTheme.colorScheme.surfaceVariant
    val onSurface = MaterialTheme.colorScheme.onSurface
    return buildList {
        page.instagramURL?.trimmedOrNull()?.let {
            add(
                ArtistPageLinkUi(
                    title = stringResource(R.string.social_instagram),
                    subtitle = stringResource(R.string.artist_connect_instagram_subtitle, page.artistName),
                    url = it,
                    kind = ArtistPageLinkKind.Instagram,
                    icon = Icons.Default.PhotoCamera,
                    accentColor = InstagramPink,
                    backgroundColor = InstagramPink.copy(alpha = 0.14f),
                    foregroundColor = onSurface,
                )
            )
        }
        page.spotifyURL?.trimmedOrNull()?.let {
            add(
                ArtistPageLinkUi(
                    title = stringResource(R.string.social_spotify),
                    subtitle = stringResource(R.string.artist_connect_spotify_subtitle),
                    url = it,
                    kind = ArtistPageLinkKind.Spotify,
                    icon = Icons.Default.MusicNote,
                    accentColor = SpotifyGreen,
                    backgroundColor = SpotifyGreen.copy(alpha = 0.16f),
                    foregroundColor = onSurface,
                )
            )
        }
        page.youtubeURL?.trimmedOrNull()?.let {
            add(
                ArtistPageLinkUi(
                    title = stringResource(R.string.social_youtube),
                    subtitle = stringResource(R.string.artist_connect_youtube_subtitle),
                    url = it,
                    kind = ArtistPageLinkKind.YouTube,
                    icon = Icons.Default.PlayCircleFilled,
                    accentColor = youtubeTint,
                    backgroundColor = surfaceVariant.copy(alpha = 0.92f),
                    foregroundColor = onSurface,
                )
            )
        }
    }
}

private fun spotifyUrlForTrack(track: Track): String? {
    val trackId = track.spotifyTrackId?.trim().orEmpty()
    if (trackId.isNotEmpty()) {
        return "https://open.spotify.com/track/$trackId"
    }
    val artistId = track.spotifyArtistId?.trim().orEmpty()
    if (artistId.isNotEmpty()) {
        return "https://open.spotify.com/artist/$artistId"
    }
    val external = track.externalUrl?.trim().orEmpty()
    if (external.contains("spotify.com", ignoreCase = true)) {
        return external
    }
    return null
}

@Composable
private fun ArtistEditorBadge(count: Int) {
    Text(
        text = if (count == 1) {
            stringResource(R.string.artist_editor_count_one, count)
        } else {
            stringResource(R.string.artist_editor_count_other, count)
        },
        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.58f),
        style = MaterialTheme.typography.bodySmall,
    )
}

@Composable
private fun ArtistPageInput(
    title: String,
    value: String,
    onValueChange: (String) -> Unit,
    singleLine: Boolean = true,
    supportingText: String? = null,
) {
    SkydownPremiumTextField(
        value = value,
        onValueChange = onValueChange,
        modifier = Modifier.fillMaxWidth(),
        label = title,
        singleLine = singleLine,
        minLines = if (singleLine) 1 else 4,
        supportingText = supportingText,
    )
}

private fun String?.trimmedOrNull(): String? {
    val trimmed = this?.trim().orEmpty()
    return trimmed.ifBlank { null }
}

/** Wenn Links nur im STUDIO-Doc stehen, Music-Ansicht trotzdem fuellen (gleiches Admin-Set wie STUDIO-Hub). */
private fun mergeNicmaMusicConnectFromStudio(
    music: ArtistPageUi,
    studio: ArtistPageUi,
): ArtistPageUi {
    if (studio.slug == music.slug) return music
    return music.copy(
        instagramURL = music.instagramURL?.trimmedOrNull() ?: studio.instagramURL?.trimmedOrNull(),
        spotifyURL = music.spotifyURL?.trimmedOrNull() ?: studio.spotifyURL?.trimmedOrNull(),
        youtubeURL = music.youtubeURL?.trimmedOrNull() ?: studio.youtubeURL?.trimmedOrNull(),
    )
}

/**
 * Wenn Firestore / STUDIO leer ist: dieselben oeffentlichen Kanaele wie in der alten Nicma-Hub-UI
 * (iOS: `nicmaLinks` + Default-Instagram) — sonst bleibt Connect trotz funktionierendem Katalog leer.
 */
private fun applyNicmaMusicPublicLinkDefaults(page: ArtistPageUi): ArtistPageUi {
    if (page.brand != ArtistPageBrand.Nicma) return page
    return page.copy(
        instagramURL = page.instagramURL?.trimmedOrNull() ?: nicmaDefaultInstagramUrl,
        spotifyURL = page.spotifyURL?.trimmedOrNull() ?: nicmaDefaultSpotifyArtistUrl,
        youtubeURL = page.youtubeURL?.trimmedOrNull(),
    )
}
