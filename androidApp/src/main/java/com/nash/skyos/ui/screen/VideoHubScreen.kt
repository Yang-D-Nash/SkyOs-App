package com.nash.skyos.ui.screen
import com.nash.skyos.ui.component.SkydownAtmosphereWorld

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.animation.AnimatedVisibility
import com.nash.skyos.ui.component.SkydownStandardEasing
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import com.nash.skyos.ui.component.SkydownMotionTokens
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.pager.VerticalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Language
import androidx.compose.material.icons.filled.Movie
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Sync
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.semantics
import com.nash.skyos.R
import androidx.compose.ui.viewinterop.AndroidView
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.resolveYouTubeThumbnailUrl
import com.nash.skyos.data.resolveYouTubeVideoId
import com.nash.skyos.data.ExternalMediaProvider
import com.nash.skyos.data.mediaAttributionContext
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.ui.PlayerView
import com.nash.skyos.ui.component.AppTopBarSessionActions
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.BrandArtwork
import com.nash.skyos.ui.component.EditableImageFieldCard
import com.nash.skyos.ui.component.BrandHeroCard
import com.nash.skyos.ui.component.BrandHeroMetricCard
import com.nash.skyos.ui.component.BrandPreviewFrame
import com.nash.skyos.ui.component.BrandSectionBanner
import com.nash.skyos.ui.component.BrandStatusChip
import com.nash.skyos.ui.component.BrandPill
import com.nash.skyos.ui.component.ExternalVideoWebPlayer
import com.nash.skyos.ui.component.OriginalVideoViewerDialog
import com.nash.skyos.ui.component.SkydownHeroRegistry
import com.nash.skyos.ui.component.SkydownHeroSourceId
import com.nash.skyos.ui.component.SkydownHeroStage
import com.nash.skyos.ui.component.rememberSkydownHeroStageState
import com.nash.skyos.ui.component.skydownHeroSource
import com.nash.skyos.ui.component.YouTubePlayerDialog
import com.nash.skyos.ui.component.SkydownFullscreenChromeIconButton
import com.nash.skyos.ui.component.SkydownFullscreenVideoControlBar
import com.nash.skyos.ui.component.isLikelyDirectVideoUrl
import com.nash.skyos.ui.component.seekByAppOffset
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownPremiumCircularProgress
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownPremiumSheetDragHandle
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.ToastHost
import com.nash.skyos.ui.component.ToastType
import com.nash.skyos.ui.component.dismissKeyboardOnTap
import com.nash.skyos.ui.component.rememberSkydownScreenSectionSpacing
import com.nash.skyos.ui.component.rememberUsesCompactVisualDensity
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.skydownContentPadding
import com.nash.skyos.ui.component.skydownPremiumSheetContainerColor
import com.nash.skyos.ui.component.skydownPremiumSheetContentColor
import com.nash.skyos.ui.component.skydownPremiumSheetScrimColor
import com.nash.skyos.ui.component.skydownPremiumSheetShape
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.model.ProducedWithArtist
import com.nash.skyos.ui.model.VideoEquipmentItem
import com.nash.skyos.ui.model.VideoHubItem
import com.nash.skyos.ui.model.VideoHubSelectionDecision
import com.nash.skyos.ui.model.VideoYouTubeItem
import com.nash.skyos.ui.theme.InstagramOrange
import com.nash.skyos.ui.theme.InstagramPink
import com.nash.skyos.ui.theme.InstagramPurple
import com.nash.skyos.ui.theme.SpotifyGreen
import com.nash.skyos.ui.theme.YouTubeRed
import com.nash.skyos.ui.theme.skydownAccent
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownAccentMystic
import com.nash.skyos.ui.theme.skydownCardBackground
import com.nash.skyos.ui.theme.skydownCinematicShadow
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownYoutube
import com.nash.skyos.ui.viewmodel.VideoHubViewModel
import coil3.compose.AsyncImage
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun VideoHubScreen(
    onBack: (() -> Unit)? = null,
    initialSelectedVideoId: String? = null,
    autoplayInitialSelection: Boolean = false,
    onOpenCart: (() -> Unit)? = null,
    onOpenProfile: (() -> Unit)? = null,
    onOpenSettings: (() -> Unit)? = null,
    onGuestSignIn: (() -> Unit)? = null,
    viewModel: VideoHubViewModel = viewModel(),
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val resources = LocalResources.current
    val defaultOriginalTitle = stringResource(R.string.video_label_original)
    val compactVisualDensity = rememberUsesCompactVisualDensity()
    val editableImageAssetRepository = remember { AppContainer.editableImageAssetRepository }
    val mediaContext = remember(context) { context.mediaAttributionContext() }
    val musicPreview = com.nash.skyos.ui.component.rememberMusicPreviewSession()
    val artistPages by com.nash.skyos.data.ArtistPagesStore.pages.collectAsStateWithLifecycle()
    val artistGeneration by com.nash.skyos.data.AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()
    val artistPresentation = remember(musicPreview) { com.nash.skyos.ui.component.VideoArtistPresentation(musicPreview) {
        com.nash.skyos.data.AppSessionStore.sessionGeneration.value } }
    androidx.compose.runtime.SideEffect { artistPresentation.bindAccount() }
    DisposableEffect(artistPresentation) { onDispose { artistPresentation.reset() } }
    val coroutineScope = rememberCoroutineScope()
    val focusManager = LocalFocusManager.current
    val keyboardController = LocalSoftwareKeyboardController.current
    val player = remember(mediaContext) {
        com.nash.skyos.data.createSkydownMediaPlayer(mediaContext, com.nash.skyos.data.SkydownMediaAudio.Video).apply {
            playWhenReady = false
        }
    }
    val nativeCheckpoint = remember { com.nash.skyos.ui.model.NativeVideoPlaybackCheckpoint() }
    val playerAlive = remember(player) { java.util.concurrent.atomic.AtomicBoolean(true) }
    val nativePosition = remember(player, artistGeneration) { com.nash.skyos.ui.model.NativeVideoPlaybackSession(nativeCheckpoint,
        com.nash.skyos.data.music.AndroidNativeVideoPositionSource(player)) { com.nash.skyos.data.AppSessionStore.sessionGeneration.value } }
    val currentNativePosition by androidx.compose.runtime.rememberUpdatedState(nativePosition)
    DisposableEffect(nativePosition) { onDispose { nativePosition.close() } }
    val dismissKeyboard: () -> Unit = {
        focusManager.clearFocus(force = true)
        keyboardController?.hide()
        Unit
    }
    var selectedVideoId by rememberSaveable { mutableStateOf(initialSelectedVideoId?.trim()?.takeIf(String::isNotEmpty)) }
    var selectedVideoUnavailable by rememberSaveable { mutableStateOf(false) }
    var handledInitialRequestId by rememberSaveable { mutableStateOf<String?>(null) }
    var showReelViewer by rememberSaveable { mutableStateOf(false) }
    var reelVideos by remember { mutableStateOf<List<VideoHubItem>>(emptyList()) }
    var showUploadSheet by rememberSaveable { mutableStateOf(false) }
    var showAdminSheet by rememberSaveable { mutableStateOf(false) }
    var showProductionCalculatorSheet by rememberSaveable { mutableStateOf(false) }
    var showsEquipment by rememberSaveable { mutableStateOf(false) }
    var showsCollaborations by rememberSaveable { mutableStateOf(false) }
    var selectedEquipmentItem by remember { mutableStateOf<VideoEquipmentItem?>(null) }
    var pendingConfigImageTarget by remember { mutableStateOf<VideoConfigImageTarget?>(null) }
    var activeConfigImageUploadTarget by remember { mutableStateOf<VideoConfigImageTarget?>(null) }
    var hasHandledInitialSelection by rememberSaveable { mutableStateOf(false) }
    var localFeedbackMessage by remember { mutableStateOf<String?>(null) }
    var localFeedbackIsError by remember { mutableStateOf(false) }
    var selectionNoticeMessage by remember { mutableStateOf<String?>(null) }
    var selectedYouTubeVideo by remember { mutableStateOf<VideoYouTubeItem?>(null) }
    val heroRegistry = remember { SkydownHeroRegistry() }
    /** Quelle des laufenden Hero-Moments; wird beim Schließen jedes Viewers freigegeben. */
    var heroSourceId by remember { mutableStateOf<String?>(null) }
    var inAppOriginalUrl by rememberSaveable { mutableStateOf<String?>(null) }
    var inAppOriginalCatalogVideoId by rememberSaveable { mutableStateOf<String?>(null) }
    var inAppOriginalTitle by rememberSaveable {
        mutableStateOf(resources.getString(R.string.video_label_original))
    }
    var inAppImageUrl by rememberSaveable { mutableStateOf<String?>(null) }
    val listState = rememberLazyListState()
    val reduceMotion = rememberSkydownReduceMotion()
    val scrollVideoHubToEquipment: () -> Unit = {
        showsEquipment = true
        coroutineScope.launch {
            if (reduceMotion) {
                listState.scrollToItem(3)
            } else {
                listState.animateScrollToItem(3)
            }
        }
    }
    val scrollVideoHubToCollaborations: () -> Unit = {
        showsCollaborations = true
        coroutineScope.launch {
            if (reduceMotion) {
                listState.scrollToItem(4)
            } else {
                listState.animateScrollToItem(4)
            }
        }
    }
    val fallbackSelectedVideo = uiState.videos.firstOrNull { it.supportsInlinePlayback } ?: uiState.videos.firstOrNull()
    val selectedVideo = if (selectedVideoUnavailable) null else uiState.videos.firstOrNull { it.id == selectedVideoId }
    val inlineVideoID = selectedVideo?.id
    val inlineSource = selectedVideo?.nativePlaybackUrl.orEmpty()
    val inlineMediaVisible = !showReelViewer && inAppOriginalUrl == null && selectedYouTubeVideo == null &&
        artistPresentation.active == null && !selectedVideoUnavailable
    val inlineContextIsCurrent: () -> Boolean = {
        playerAlive.get() && artistGeneration == com.nash.skyos.data.AppSessionStore.sessionGeneration.value && inlineVideoID != null &&
            player.currentMediaItem?.mediaId == inlineVideoID &&
            player.currentMediaItem?.localConfiguration?.uri?.toString() == inlineSource
    }
    com.nash.skyos.ui.component.NativeVideoInterruptionLifecycle(player,
        ownerKey = Triple(artistGeneration, inlineVideoID, inlineSource), isCurrent = inlineContextIsCurrent) { nativePosition.capture() }
    com.nash.skyos.ui.component.NativeVideoMediaOwnershipLifecycle(player,
        ownerKey = Triple(artistGeneration, inlineVideoID, inlineSource),
        isCurrent = inlineContextIsCurrent, capture = { nativePosition.capture() }, isMediaVisible = inlineMediaVisible)
    val selectVideo: (VideoHubItem) -> Unit = { video ->
        val current = viewModel.uiState.value
        val wasConfirmedMissing = selectedVideoUnavailable && selectedVideoId == video.id
        selectedVideoId = video.id
        selectedVideoUnavailable = if (current.isVideoCatalogAuthoritative) current.videos.none { it.id == video.id }
            else wasConfirmedMissing
        hasHandledInitialSelection = true
    }
    val resolveActionVideo: (VideoHubItem) -> VideoHubItem? = { proposed ->
        val current = viewModel.uiState.value
        val wasConfirmedMissing = selectedVideoUnavailable && selectedVideoId == proposed.id
        val video = current.videos.firstOrNull { it.id == proposed.id }
            ?.takeUnless { wasConfirmedMissing && !current.isVideoCatalogAuthoritative }
        if (video == null) {
            selectedVideoId = proposed.id
            hasHandledInitialSelection = true
            selectedVideoUnavailable = if (current.isVideoCatalogAuthoritative) !current.isLoadingVideos && !current.videoLoadFailed
                else wasConfirmedMissing
            player.pause()
            showReelViewer = false
            selectedYouTubeVideo = null
            inAppOriginalUrl = null
            if (selectedVideoUnavailable) selectionNoticeMessage = resources.getString(R.string.video_selection_unavailable_message)
        }
        video
    }
    val openVideoDestination: (VideoHubItem) -> Unit = open@{ proposed ->
        val video = resolveActionVideo(proposed) ?: return@open
        nativePosition.capture()
        musicPreview.pause()
        selectVideo(video)
        player.pause()
        if (video.isYouTubeSource) {
            selectedYouTubeVideo = VideoYouTubeItem(
                id = video.id,
                title = video.title.ifBlank { defaultOriginalTitle },
                subtitle = video.projectName,
                highlight = video.notes,
                url = video.openUrl,
            )
        } else {
            val originalUrl = video.inAppOriginalUrl.trim()
            if (originalUrl.isNotBlank()) {
                inAppOriginalCatalogVideoId = video.id
                inAppOriginalTitle = video.title.ifBlank { defaultOriginalTitle }
                inAppOriginalUrl = originalUrl
            }
        }
    }
    val openSpecificVideoPlayer: (VideoHubItem) -> Unit = open@{ proposed ->
        val video = resolveActionVideo(proposed) ?: return@open
        nativePosition.capture()
        musicPreview.pause()
        if (video.isYouTubeSource || !video.supportsInlinePlayback) {
            openVideoDestination(video)
        } else {
            selectVideo(video)
            reelVideos = uiState.videos
            player.pause()
            showReelViewer = true
        }
    }
    val openVideoPlayer: () -> Unit = { selectedVideo?.let(openSpecificVideoPlayer) }
    val currentConfigImageUrl: (VideoConfigImageTarget) -> String = { target ->
        when (target) {
            is VideoConfigImageTarget.Equipment ->
                uiState.publicConfig.equipmentItems.firstOrNull { it.id == target.itemId }?.imageUrl.orEmpty()
            is VideoConfigImageTarget.Collaboration ->
                uiState.publicConfig.collaborationItems.firstOrNull { it.id == target.itemId }?.imageUrl.orEmpty()
        }
    }
    val configImagePickerLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia(),
    ) { uri ->
        val target = pendingConfigImageTarget ?: return@rememberLauncherForActivityResult
        if (uri != null) {
            activeConfigImageUploadTarget = target
            coroutineScope.launch {
                val previousImageUrl = currentConfigImageUrl(target)
                val result = editableImageAssetRepository.uploadImageAsset(
                    uri = uri,
                    contentResolver = context.contentResolver,
                )
                if (result.isSuccess) {
                    val uploadedImage = result.getOrNull()
                    if (uploadedImage != null) {
                        when (target) {
                            is VideoConfigImageTarget.Equipment ->
                                viewModel.updateEquipmentItem(target.itemId, imageUrl = uploadedImage.downloadUrl)
                            is VideoConfigImageTarget.Collaboration ->
                                viewModel.updateCollaborationItem(target.itemId, imageUrl = uploadedImage.downloadUrl)
                        }
                        if (previousImageUrl.isNotBlank() && previousImageUrl != uploadedImage.downloadUrl) {
                            editableImageAssetRepository.deleteImageAsset(previousImageUrl)
                        }
                    }
                    localFeedbackMessage = resources.getString(R.string.video_feedback_image_uploaded)
                    localFeedbackIsError = false
                } else {
                    localFeedbackMessage = result.exceptionOrNull()?.message
                        ?: resources.getString(R.string.video_feedback_image_failed)
                    localFeedbackIsError = true
                }
                activeConfigImageUploadTarget = null
                pendingConfigImageTarget = null
            }
        } else {
            activeConfigImageUploadTarget = null
            pendingConfigImageTarget = null
        }
    }

    DisposableEffect(player) {
        onDispose { currentNativePosition.close(); playerAlive.set(false); player.release() }
    }
    androidx.lifecycle.compose.LifecycleEventEffect(androidx.lifecycle.Lifecycle.Event.ON_PAUSE) {
        if (playerAlive.get()) { nativePosition.capture(); player.pause() }
    }

    LaunchedEffect(artistGeneration) {
        nativeCheckpoint.invalidate()
        player.pause()
        showReelViewer = false; selectedYouTubeVideo = null; inAppOriginalUrl = null
    }
    LaunchedEffect(selectedVideo?.id, selectedVideo?.nativePlaybackUrl, artistGeneration,
        showReelViewer, inAppOriginalUrl, artistPresentation.active?.id) {
        nativePosition.capture()
        if (showReelViewer || inAppOriginalUrl != null || artistPresentation.active != null) { player.pause(); return@LaunchedEffect }
        val url = selectedVideo?.nativePlaybackUrl
        if (url.isNullOrBlank()) {
            if (selectedVideo != null) nativeCheckpoint.invalidate()
            player.stop()
            player.clearMediaItems()
        } else {
            val id = selectedVideo.id
            val position = nativePosition.activate(id, url) ?: return@LaunchedEffect
            if (player.currentMediaItem?.mediaId != id || player.currentMediaItem?.localConfiguration?.uri?.toString() != url) {
                player.setMediaItem(MediaItem.Builder().setMediaId(id).setUri(url).build(), position)
                player.prepare()
            } else if (player.currentPosition != position) player.seekTo(position)
            // Autoplay only enters the requested destination after a confirmed initial selection.
            player.pause()
        }
    }

    LaunchedEffect(uiState.videoCatalogRevision, initialSelectedVideoId) {
        val requested = initialSelectedVideoId?.trim()?.takeIf(String::isNotEmpty)
        if (requested != null && requested != handledInitialRequestId) {
            handledInitialRequestId = requested
            hasHandledInitialSelection = false
            selectedVideoId = requested
            selectedVideoUnavailable = false
            player.pause()
            showReelViewer = false
            selectedYouTubeVideo = null
            inAppOriginalUrl = null
        }
        if (uiState.videoCatalogRevision == 0L || uiState.isLoadingVideos || uiState.videoLoadFailed) return@LaunchedEffect
        val decision = VideoHubSelectionDecision.resolve(selectedVideoId, selectedVideoUnavailable,
            initialSelectedVideoId, hasHandledInitialSelection, autoplayInitialSelection,
            uiState.videos.map { it.id }, fallbackSelectedVideo?.id, uiState.isVideoCatalogAuthoritative)
        val becameUnavailable = decision.isUnavailable && !selectedVideoUnavailable
        selectedVideoId = decision.selectedId
        selectedVideoUnavailable = decision.isUnavailable
        hasHandledInitialSelection = decision.handledInitialSelection
        if (decision.isUnavailable) {
            nativeCheckpoint.invalidate()
            player.stop()
            player.clearMediaItems()
            showReelViewer = false
            if (selectedYouTubeVideo?.id == decision.selectedId) selectedYouTubeVideo = null
            if (inAppOriginalCatalogVideoId == decision.selectedId) inAppOriginalUrl = null
            if (becameUnavailable) selectionNoticeMessage = resources.getString(R.string.video_selection_unavailable_message)
        } else if (decision.shouldAutoplayInitialSelection &&
            viewModel.uiState.value.videoCatalogRevision == uiState.videoCatalogRevision &&
            viewModel.uiState.value.isVideoCatalogAuthoritative) {
            uiState.videos.firstOrNull { it.id == decision.selectedId }?.let(openSpecificVideoPlayer)
        }
        if (uiState.isVideoCatalogAuthoritative) {
            selectedYouTubeVideo?.let { opened ->
                if (opened.id == selectedVideoId && uiState.videos.none { it.id == opened.id && it.openUrl == opened.url }) selectedYouTubeVideo = null
            }
            inAppOriginalCatalogVideoId?.let { id ->
                if (inAppOriginalUrl != null && uiState.videos.none { it.id == id && it.inAppOriginalUrl == inAppOriginalUrl }) inAppOriginalUrl = null
            }
            if (showReelViewer && reelVideos.any { old -> old.id == selectedVideoId &&
                uiState.videos.none { it.id == old.id && it.nativePlaybackUrl == old.nativePlaybackUrl && it.inlineEmbedUrl == old.inlineEmbedUrl } }) {
                showReelViewer = false
            }
        }
    }

    LaunchedEffect(uiState.isAdmin) {
        if (!uiState.isAdmin) {
            player.stop()
            showReelViewer = false
            selectedYouTubeVideo = null
            inAppOriginalUrl = null
        }
    }

    LaunchedEffect(selectionNoticeMessage) {
        if (selectionNoticeMessage != null) {
            delay(3_000)
            selectionNoticeMessage = null
        }
    }

    LaunchedEffect(uiState.feedbackMessage) {
        if (!uiState.feedbackMessage.isNullOrBlank()) {
            delay(3_000)
            viewModel.dismissFeedback()
        }
    }

    LaunchedEffect(localFeedbackMessage) {
        if (!localFeedbackMessage.isNullOrBlank()) {
            delay(3_000)
            localFeedbackMessage = null
        }
    }
    val colorScheme = MaterialTheme.colorScheme
    val videoAccent = colorScheme.skydownAccent()
    val videoMysticAccent = colorScheme.skydownAccentMystic()
    val sectionSpacing = rememberSkydownScreenSectionSpacing()

    Scaffold(
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            TopAppBar(
                // Premium-Audit 04.12.: Der Hero trägt „Video“ groß – die Leiste wiederholt es nicht (iOS gleich).
                title = {},
                actions = {
                    if (uiState.isUploading) {
                        SkydownPremiumCircularProgress(
                            modifier = Modifier
                                .padding(end = 8.dp)
                                .size(20.dp),
                            accent = videoMysticAccent,
                            strokeWidth = 2.dp,
                        )
                    }

                    if (uiState.isAdmin) {
                        SkydownPremiumIconAction(
                            icon = Icons.Default.PlayArrow,
                            contentDescription = stringResource(R.string.video_cd_open_upload),
                            onClick = { showUploadSheet = true },
                            accent = videoMysticAccent,
                            size = 40.dp,
                            iconSize = 19.dp,
                        )
                    }

                    if (onOpenSettings != null) {
                        AppTopBarSessionActions(
                            onOpenCart = onOpenCart,
                            onOpenProfile = onOpenProfile,
                            onOpenSettings = onOpenSettings,
                            onGuestSignIn = onGuestSignIn,
                            dense = compactVisualDensity,
                        )
                    }
                },
                navigationIcon = if (onBack != null) {
                    {
                        SkydownPremiumIconAction(
                            icon = Icons.AutoMirrored.Filled.ArrowBack,
                            contentDescription = stringResource(R.string.video_cd_back),
                            onClick = onBack,
                            modifier = Modifier.padding(start = 4.dp),
                            accent = videoMysticAccent,
                            size = 40.dp,
                            iconSize = 19.dp,
                        )
                    }
                } else {
                    {}
                },
                colors = skydownTopBarColors(),
            )
        },
        floatingActionButton = {
            Column(
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                horizontalAlignment = Alignment.End,
            ) {
                if (uiState.isAdmin) {
                    SkydownPremiumIconAction(
                        icon = Icons.Default.PlayArrow,
                        contentDescription = stringResource(R.string.video_cd_fab_upload),
                        onClick = {
                            showUploadSheet = true
                        },
                        accent = videoMysticAccent,
                        size = 56.dp,
                        iconSize = 22.dp,
                    )
                }

            }
        },
    ) { innerPadding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .imePadding()
                .dismissKeyboardOnTap(onDismissKeyboard = dismissKeyboard)
                .skydownAtmosphereBackground(
                    world = com.nash.skyos.ui.component.SkydownAtmosphereWorld.Video,
                    primaryColor = videoAccent,
                    secondaryColor = videoMysticAccent,
                    primaryAlpha = 0.022f,
                    secondaryAlpha = 0.016f,
                ),
        ) {
            LazyColumn(
                modifier = Modifier
                    .fillMaxSize()
                    .testTag("video.hub.root"),
                state = listState,
                contentPadding = skydownContentPadding(innerPadding),
                verticalArrangement = Arrangement.spacedBy(sectionSpacing),
            ) {
                item {
                    Box(Modifier.skydownHeroSource(SkydownHeroSourceId.videoHubHero, heroRegistry)) {
                        VideoHubHeroCard(
                            onOpenInAppOriginal = { url, title ->
                                heroSourceId = SkydownHeroSourceId.videoHubHero
                                inAppOriginalCatalogVideoId = null
                                inAppOriginalTitle = title
                                inAppOriginalUrl = url
                            },
                            onOpenVideos = openVideoPlayer,
                            onOpenEquipment = scrollVideoHubToEquipment,
                            onOpenCollaborations = scrollVideoHubToCollaborations,
                        )
                    }
                }

                item(key = "video.catalog") {
                    com.nash.skyos.ui.component.VideoCatalogBrowser(
                        uiState.videos, selectedVideo?.id,
                        onRevealPlayer = reveal@{ offsetPx ->
                            val item = listState.layoutInfo.visibleItemsInfo.firstOrNull { it.key == "video.catalog" }
                                ?: return@reveal
                            coroutineScope.launch {
                                if (reduceMotion) listState.scrollToItem(item.index, offsetPx)
                                else listState.animateScrollToItem(item.index, offsetPx)
                            }
                        },
                        playerContent = {
                    if (uiState.isLoadingVideos && uiState.videos.isEmpty()) {
                        SkydownPremiumStatePanel(title = "Videos werden geladen",
                            body = "Die Videobibliothek wird abgerufen. Es startet keine Wiedergabe.", loading = true)
                    } else if (uiState.videoLoadFailed) {
                        SkydownPremiumStatePanel(
                            title = stringResource(R.string.video_library_load_error),
                            body = stringResource(R.string.video_library_load_error_body),
                            icon = Icons.Default.Sync,
                            accent = videoMysticAccent,
                            actionLabel = stringResource(R.string.video_library_retry),
                            onAction = viewModel::retryLoadingVideos,
                            modifier = Modifier.testTag("video.player.load_error"),
                            tone = com.nash.skyos.ui.component.SkydownFeedbackTone.Error,
                        )
                    } else if (selectedVideoUnavailable) {
                        SkydownPremiumStatePanel(title = stringResource(R.string.video_selection_unavailable_title),
                            body = stringResource(R.string.video_selection_unavailable_message), icon = Icons.Default.Movie,
                            modifier = Modifier.testTag("video.player.selection_unavailable"))
                    } else if (selectedVideoId != null && selectedVideo == null) {
                        SkydownPremiumStatePanel(title = stringResource(R.string.video_selection_checking_title),
                            body = stringResource(R.string.video_selection_checking_message), icon = Icons.Default.Movie,
                            modifier = Modifier.testTag("video.player.selection_checking"))
                    } else {
                        val stageHeroId = selectedVideo?.id?.let(SkydownHeroSourceId::videoStage)
                        Box(if (stageHeroId != null) Modifier.skydownHeroSource(stageHeroId, heroRegistry) else Modifier) {
                            VideoPlayerCard(
                                video = selectedVideo,
                                player = player,
                                onOpenOriginal = { video ->
                                    heroSourceId = SkydownHeroSourceId.videoStage(video.id)
                                    openVideoDestination(video)
                                },
                                onOpenReel = if (selectedVideo != null) {
                                    {
                                        heroSourceId = stageHeroId
                                        openVideoPlayer()
                                    }
                                } else {
                                    null
                                },
                                isMediaVisible = inlineMediaVisible,
                            )
                        }
                        selectedVideo?.let { source ->
                            com.nash.skyos.ui.component.VideoArtistLinks(com.nash.skyos.ui.model.VideoCatalogQuery.labels(source), artistPages) { link ->
                                if (artistPresentation.active != null) return@VideoArtistLinks
                                val fresh = viewModel.uiState.value
                                val current = fresh.videos.singleOrNull { it.id == source.id }
                                if (com.nash.skyos.ui.model.ArtistMediaSourceSelection.allows(source.id, selectedVideoId, selectedVideoUnavailable,
                                    current?.id, current?.let { com.nash.skyos.ui.model.VideoCatalogQuery.labels(it) }.orEmpty(), link.credit,
                                    showAdminSheet || showUploadSheet || fresh.isUploading || fresh.isSavingPublicConfig || activeConfigImageUploadTarget != null) && link.pageID != null &&
                                    artistPresentation.open(java.util.UUID.randomUUID().toString(), source.id, link.credit, link.pageID,
                                        com.nash.skyos.data.ArtistPagesStore.pages.value, artistGeneration)) {
                                    nativePosition.capture(); player.pause(); showReelViewer = false; selectedYouTubeVideo = null; inAppOriginalUrl = null
                                } else selectionNoticeMessage = resources.getString(R.string.artist_media_open_failed)
                            }
                        }
                    }
                        },
                    ) selectClip@{ video ->
                        val fresh = viewModel.uiState.value
                        val current = fresh.videos.singleOrNull { it.id == video.id }
                        if (current == null || (!current.isPublic && !fresh.isAdmin) ||
                            (selectedVideoUnavailable && selectedVideoId == video.id && !fresh.isVideoCatalogAuthoritative) ||
                            current.nativePlaybackUrl != video.nativePlaybackUrl ||
                            current.embedUrl != video.embedUrl ||
                            current.inAppOriginalUrl != video.inAppOriginalUrl
                        ) {
                            selectionNoticeMessage = resources.getString(R.string.video_selection_unavailable_message)
                            return@selectClip false
                        }
                        if (selectedVideoId != current.id) { nativePosition.capture(); player.pause() }
                        selectionNoticeMessage = null
                        selectVideo(current)
                        true
                    }
                }
                item {
                    // Eine durchgehende Zeilengruppe (iOS gleich): einfache Linien, kein Abstand, keine Doppellinie.
                    Column {
                    com.nash.skyos.ui.component.VideoSlateLinkRow(
                        stringResource(R.string.video_production_open), onClick = { showProductionCalculatorSheet = true },
                    )
                    com.nash.skyos.ui.component.VideoDisclosureSection(
                        title = stringResource(R.string.video_compact_equipment), expanded = showsEquipment,
                        onToggle = { showsEquipment = !showsEquipment }, drawsTopHairline = false,
                    ) {
                        VideoEquipmentCard(items = uiState.publicConfig.equipmentItems,
                            onSelectItem = { selectedEquipmentItem = it })
                    }
                    com.nash.skyos.ui.component.VideoDisclosureSection(
                        title = stringResource(R.string.video_compact_collaborations), expanded = showsCollaborations,
                        onToggle = { showsCollaborations = !showsCollaborations }, drawsTopHairline = false,
                    ) {
                        VideoCollaborationsCard(items = uiState.publicConfig.collaborationItems.filterNot { it.belongsToMainRoster },
                            videos = uiState.videos,
                            isAdmin = uiState.isAdmin, onOpenEditor = { showAdminSheet = true },
                            onOpenLink = { url ->
                                musicPreview.pause()
                                val videoId = resolveYouTubeVideoId(url)
                                if (videoId != null) {
                                    nativePosition.capture(); player.pause()
                                    val catalogVideo = uiState.videos.firstOrNull {
                                        it.sourceFileId == videoId || resolveYouTubeVideoId(it.openUrl) == videoId
                                    }
                                    if (catalogVideo != null) openVideoDestination(catalogVideo)
                                    else selectedYouTubeVideo = VideoYouTubeItem(
                                        id = "collab-$videoId", title = defaultOriginalTitle, subtitle = "", url = url)
                                } else openExternalLink(context, url)
                            })
                    }
                }
                }

                if (uiState.isAdmin) {
                    item {
                        VideoAdminToolsCard(
                            onOpenEditor = { showAdminSheet = true },
                        )
                    }
                }
            }

            ToastHost(
                message = selectionNoticeMessage ?: localFeedbackMessage ?: uiState.feedbackMessage,
                type = if (selectionNoticeMessage != null) ToastType.Info else if (localFeedbackMessage != null) {
                    if (localFeedbackIsError) ToastType.Error else ToastType.Success
                } else {
                    if (uiState.feedbackIsError) ToastType.Error else ToastType.Success
                },
                modifier = Modifier
                    .align(Alignment.TopCenter)
                    .padding(
                        top = innerPadding.calculateTopPadding() + com.nash.skyos.ui.component.SkydownUiTokens.screenTopPadding,
                    ),
            )

            com.nash.skyos.ui.component.VideoArtistDestinationHost(artistPresentation, artistPages,
                com.nash.skyos.ui.model.ArtistVideoCatalogSnapshot(uiState.videos.filter { it.isPublic && it.isYouTubeSource },
                    uiState.isLoadingVideos, uiState.videoLoadFailed, uiState.videoCatalogRevision), viewModel::retryLoadingVideos)
            if (showReelViewer && reelVideos.isNotEmpty()) {
                VideoReelViewerDialog(
                    videos = reelVideos,
                    selectedVideoId = selectedVideoId,
                    checkpoint = nativeCheckpoint,
                    onSelectVideo = chooseVideo@{ video ->
                        if (artistGeneration != com.nash.skyos.data.AppSessionStore.sessionGeneration.value) return@chooseVideo false
                        val fresh = viewModel.uiState.value
                        val current = fresh.videos.singleOrNull { it.id == video.id && it.nativePlaybackUrl == video.nativePlaybackUrl && it.inlineEmbedUrl == video.inlineEmbedUrl }
                        if (current != null) {
                            selectVideo(current)
                            true
                        } else {
                            selectedVideoId = video.id
                            hasHandledInitialSelection = true
                            selectedVideoUnavailable = fresh.isVideoCatalogAuthoritative && fresh.videos.none { it.id == video.id }
                            showReelViewer = false
                            if (selectedVideoUnavailable) selectionNoticeMessage = resources.getString(R.string.video_selection_unavailable_message)
                            false
                        }
                    },
                    onOpenOriginal = { video ->
                        showReelViewer = false
                        openVideoDestination(video)
                    },
                    onDismiss = { showReelViewer = false; heroSourceId = null },
                    heroId = heroSourceId,
                    heroRegistry = heroRegistry,
                )
            }

            selectedEquipmentItem?.let { item ->
                VideoEquipmentDetailSheet(
                    item = item,
                    onDismiss = { selectedEquipmentItem = null },
                    onOpenImageFullscreen = { url ->
                        inAppImageUrl = url
                    },
                )
            }

            inAppOriginalUrl?.let { url ->
                OriginalVideoViewerDialog(
                    url = url,
                    title = inAppOriginalTitle,
                    checkpoint = nativeCheckpoint,
                    workID = inAppOriginalCatalogVideoId,
                    onDismiss = { inAppOriginalUrl = null; heroSourceId = null },
                    heroId = heroSourceId,
                    heroRegistry = heroRegistry,
                )
            }

            selectedYouTubeVideo?.let { item ->
                YouTubePlayerDialog(
                    item = item,
                    onDismiss = { selectedYouTubeVideo = null; heroSourceId = null },
                    heroId = heroSourceId,
                    heroRegistry = heroRegistry,
                    onOpenExternal = { url -> musicPreview.pause(); openExternalLink(context, url) },
                )
            }

            inAppImageUrl?.let { imageUrl ->
                VideoHubImageViewerDialog(
                    imageUrl = imageUrl,
                    onDismiss = { inAppImageUrl = null },
                )
            }

            if (showProductionCalculatorSheet) {
                ProductionPackageSheet(
                    onDismiss = { showProductionCalculatorSheet = false },
                )
            }

            if (showUploadSheet && uiState.isAdmin) {
                ModalBottomSheet(
                    onDismissRequest = { showUploadSheet = false },
                    shape = skydownPremiumSheetShape(),
                    containerColor = skydownPremiumSheetContainerColor(),
                    contentColor = skydownPremiumSheetContentColor(),
                    scrimColor = skydownPremiumSheetScrimColor(),
                    tonalElevation = 0.dp,
                    dragHandle = { SkydownPremiumSheetDragHandle() },
                ) {
                    LazyColumn(
                        contentPadding = PaddingValues(start = 20.dp, end = 20.dp, top = 12.dp, bottom = 24.dp),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
                    ) {
                        item {
                            VideoUploadCard(
                                uiState = uiState,
                                onUpdateTitle = viewModel::updateTitle,
                                onUpdateProjectName = viewModel::updateProjectName,
                                onUpdateNotes = viewModel::updateNotes,
                                onUpdateExternalVideoUrl = viewModel::updateExternalVideoUrl,
                                onUpdateVisibility = viewModel::updateNewVideoVisibility,
                                onUpdateCatalogMetadata = viewModel::updateCatalogMetadata,
                                onAddExternalVideo = {
                                    dismissKeyboard()
                                    viewModel.addExternalVideo()
                                },
                            )
                        }
                    }
                }
            }

            if (showAdminSheet && uiState.isAdmin) {
                ModalBottomSheet(
                    onDismissRequest = { showAdminSheet = false },
                    shape = skydownPremiumSheetShape(),
                    containerColor = skydownPremiumSheetContainerColor(),
                    contentColor = skydownPremiumSheetContentColor(),
                    scrimColor = skydownPremiumSheetScrimColor(),
                    tonalElevation = 0.dp,
                    dragHandle = { SkydownPremiumSheetDragHandle() },
                ) {
                    LazyColumn(
                        contentPadding = PaddingValues(start = 20.dp, end = 20.dp, top = 12.dp, bottom = 24.dp),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
                    ) {
                        item {
                            VideoFormatCard()
                        }

                        item {
                            VideoLibraryCard(
                                onRetry = viewModel::retryLoadingVideos,
                                uiState = uiState,
                                selectedVideoId = selectedVideoId,
                                onSelectVideo = selectVideo,
                                onOpenReel = { video ->
                                    showAdminSheet = false
                                    openSpecificVideoPlayer(video)
                                },
                                onOpenOriginal = { video ->
                                    showAdminSheet = false
                                    openVideoDestination(video)
                                },
                                onToggleHomeFeatured = viewModel::toggleHomeFeatured,
                                onDeleteVideo = viewModel::deleteVideo,
                                onEditVideo = viewModel::updateVideo,
                                onCreateVideo = {
                                    showAdminSheet = false
                                    showUploadSheet = true
                                },
                            )
                        }

                        item {
                            VideoPublicConfigEditorCard(
                                uiState = uiState,
                                activeImageUploadTarget = activeConfigImageUploadTarget,
                                onAddEquipment = viewModel::addEquipmentItem,
                                onUpdateEquipmentTitle = { itemId, value ->
                                    viewModel.updateEquipmentItem(itemId, title = value)
                                },
                                onUpdateEquipmentDetail = { itemId, value ->
                                    viewModel.updateEquipmentItem(itemId, detail = value)
                                },
                                onUpdateEquipmentImageUrl = { itemId, value ->
                                    viewModel.updateEquipmentItem(itemId, imageUrl = value)
                                },
                                onPickEquipmentImage = { itemId ->
                                    pendingConfigImageTarget = VideoConfigImageTarget.Equipment(itemId)
                                    configImagePickerLauncher.launch(
                                        PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly),
                                    )
                                },
                                onRemoveEquipmentImage = { itemId ->
                                    val previousImageUrl = uiState.publicConfig.equipmentItems
                                        .firstOrNull { it.id == itemId }
                                        ?.imageUrl
                                        .orEmpty()
                                    viewModel.updateEquipmentItem(itemId, imageUrl = "")
                                    coroutineScope.launch {
                                        editableImageAssetRepository.deleteImageAsset(previousImageUrl)
                                        localFeedbackMessage = resources.getString(R.string.video_feedback_image_removed)
                                        localFeedbackIsError = false
                                    }
                                },
                                onRemoveEquipment = viewModel::removeEquipmentItem,
                                onAddCollaboration = viewModel::addCollaborationItem,
                                onUpdateCollaborationName = { itemId, value ->
                                    viewModel.updateCollaborationItem(itemId, name = value)
                                },
                                onUpdateCollaborationRole = { itemId, value ->
                                    viewModel.updateCollaborationItem(itemId, role = value)
                                },
                                onUpdateCollaborationHighlight = { itemId, value ->
                                    viewModel.updateCollaborationItem(itemId, highlight = value)
                                },
                                onUpdateCollaborationVibe = { itemId, value ->
                                    viewModel.updateCollaborationItem(itemId, vibe = value)
                                },
                                onUpdateCollaborationImageUrl = { itemId, value ->
                                    viewModel.updateCollaborationItem(itemId, imageUrl = value)
                                },
                                onPickCollaborationImage = { itemId ->
                                    pendingConfigImageTarget = VideoConfigImageTarget.Collaboration(itemId)
                                    configImagePickerLauncher.launch(
                                        PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly),
                                    )
                                },
                                onRemoveCollaborationImage = { itemId ->
                                    val previousImageUrl = uiState.publicConfig.collaborationItems
                                        .firstOrNull { it.id == itemId }
                                        ?.imageUrl
                                        .orEmpty()
                                    viewModel.updateCollaborationItem(itemId, imageUrl = "")
                                    coroutineScope.launch {
                                        editableImageAssetRepository.deleteImageAsset(previousImageUrl)
                                        localFeedbackMessage = resources.getString(R.string.video_feedback_image_removed)
                                        localFeedbackIsError = false
                                    }
                                },
                                onUpdateCollaborationSpotifyArtistId = { itemId, value ->
                                    viewModel.updateCollaborationItem(itemId, spotifyArtistId = value)
                                },
                                onUpdateCollaborationInstagramUrl = { itemId, value ->
                                    viewModel.updateCollaborationItem(itemId, instagramUrl = value)
                                },
                                onUpdateCollaborationYoutubeUrl = { itemId, value ->
                                    viewModel.updateCollaborationItem(itemId, youtubeUrl = value)
                                },
                                onRemoveCollaboration = viewModel::removeCollaborationItem,
                                onSave = viewModel::savePublicConfig,
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun VideoHubHeroCard(
    onOpenInAppOriginal: (String, String) -> Unit,
    onOpenVideos: () -> Unit,
    onOpenEquipment: () -> Unit,
    onOpenCollaborations: () -> Unit,
) {
    val screenHeaderSettings by AppContainer.screenHeaderSettingsRepository.settings.collectAsStateWithLifecycle()
    val colorScheme = MaterialTheme.colorScheme
    val mysticAccent = colorScheme.skydownAccentMystic()
    val highlightAccent = colorScheme.skydownAccentHighlight()
    val defaultVideoTitle = stringResource(R.string.video_topbar_title)
    val defaultEyebrow = defaultVideoTitle
    val defaultHeroSubtitle = stringResource(R.string.video_hero_subtitle_default)
    val onHeroHeaderClick: () -> Unit = {
        val heroVideoUrl = screenHeaderSettings.videoHubHeroVideoUrl.trim()
        val headerImageUrl = screenHeaderSettings.videoHubImageUrl.trim()
        when {
            heroVideoUrl.isNotEmpty() -> onOpenInAppOriginal(
                heroVideoUrl,
                screenHeaderSettings.videoHubTitle.ifBlank { defaultVideoTitle },
            )
            headerImageUrl.isNotEmpty() && isLikelyDirectVideoUrl(headerImageUrl) -> onOpenInAppOriginal(
                headerImageUrl,
                screenHeaderSettings.videoHubTitle.ifBlank { defaultVideoTitle },
            )
            else -> onOpenVideos()
        }
    }
    BrandHeroCard(
        world = SkydownAtmosphereWorld.Video,
        eyebrow = screenHeaderSettings.videoHubEyebrow.ifBlank { defaultEyebrow },
        title = screenHeaderSettings.videoHubTitle.ifBlank { defaultVideoTitle },
        subtitle = screenHeaderSettings.videoHubSubtitle.ifBlank { defaultHeroSubtitle },
        detail = screenHeaderSettings.videoHubDetail.takeIf { it.isNotBlank() },
        backgroundImageUrl = screenHeaderSettings.videoHubImageUrl.ifBlank { null },
        backgroundImageRes = R.drawable.skydown_live_production,
        cinematic = true,
        blendsWithWorld = true,
        artDirection = com.nash.skyos.ui.component.SkydownPhotoArtDirection.Film,
        accent = mysticAccent,
        secondaryAccent = highlightAccent,
        marks = listOf(BrandArtwork.Skydown),
        edgeToEdge = true,
        onSurfaceClick = onHeroHeaderClick,
    ) {
        Row(
            modifier = Modifier.horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        ) {
            // Premium-Audit 04.12.: Schiefertafel-Links ohne Rahmen (wie iOS MusicBadge).
            com.nash.skyos.ui.component.SkydownSlateLink(
                text = stringResource(R.string.home_media_video_title),
                onClick = onOpenVideos,
            )
            com.nash.skyos.ui.component.SkydownSlateLink(
                text = stringResource(R.string.video_hero_pill_equipment),
                onClick = onOpenEquipment,
            )
            com.nash.skyos.ui.component.SkydownSlateLink(
                text = stringResource(R.string.video_stat_collabs),
                onClick = onOpenCollaborations,
            )
        }
    }
}

@Composable
private fun ProductionCalculatorEntryCard(
    onOpen: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val accent = colorScheme.skydownAccentMystic()
    val highlight = colorScheme.skydownAccentHighlight()
    SkydownCard {
        BrandSectionBanner(
            title = stringResource(R.string.production_calculator_entry_title),
            subtitle = stringResource(R.string.production_calculator_entry_subtitle),
            accent = accent,
            icon = Icons.Default.Movie,
            tag = stringResource(R.string.production_calculator_entry_tag),
        )
        Text(
            text = stringResource(R.string.production_calculator_entry_body),
            style = MaterialTheme.typography.bodyMedium,
            color = colorScheme.onSurface.copy(alpha = 0.74f),
            modifier = Modifier.padding(top = 8.dp),
        )
        Row(
            modifier = Modifier.padding(top = 14.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        ) {
            VideoHubHeroStatCard(
                label = stringResource(R.string.production_calculator_entry_metric_budget),
                value = stringResource(R.string.production_calculator_entry_metric_budget_value),
                icon = Icons.Default.Movie,
                accent = accent,
                isActive = true,
                modifier = Modifier.weight(1f),
            )
            VideoHubHeroStatCard(
                label = stringResource(R.string.production_calculator_entry_metric_steps),
                value = stringResource(R.string.production_calculator_entry_metric_steps_value),
                icon = Icons.Default.Sync,
                accent = colorScheme.skydownAccent(),
                isActive = true,
                modifier = Modifier.weight(1f),
            )
            VideoHubHeroStatCard(
                label = stringResource(R.string.production_calculator_entry_metric_request),
                value = stringResource(R.string.production_calculator_entry_metric_request_value),
                icon = Icons.Default.CheckCircle,
                accent = highlight,
                isActive = true,
                modifier = Modifier.weight(1f),
            )
        }
        Row(
            modifier = Modifier
                .padding(top = 14.dp)
                .horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        ) {
            BrandPill(
                text = stringResource(R.string.production_calculator_entry_pill_budget),
                tint = accent,
            )
            BrandPill(
                text = stringResource(R.string.production_calculator_entry_pill_live),
                tint = colorScheme.skydownAccent(),
            )
            BrandPill(
                text = stringResource(R.string.production_calculator_entry_pill_lead),
                tint = highlight,
            )
        }
        BrandActionButton(
            text = stringResource(R.string.production_calculator_entry_cta),
            onClick = onOpen,
            accent = accent,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 14.dp),
            icon = Icons.Default.PlayArrow,
        )
    }
}

@Composable
private fun VideoAdminToolsCard(
    onOpenEditor: () -> Unit,
) {
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    SkydownCard {
        BrandSectionBanner(
            title = stringResource(R.string.video_admin_title),
            subtitle = stringResource(R.string.video_admin_subtitle),
            accent = accent,
            icon = Icons.Default.Home,
            tag = stringResource(R.string.video_tag_admin),
        )

        BrandActionButton(
            text = stringResource(R.string.video_admin_open_editor),
            onClick = onOpenEditor,
            accent = accent,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 12.dp),
            icon = Icons.Default.Movie,
        )
    }
}

@Composable
private fun VideoHubHeroStatCard(
    label: String,
    value: String,
    icon: ImageVector,
    accent: Color,
    isActive: Boolean,
    modifier: Modifier = Modifier,
) {
    BrandHeroMetricCard(
        label = label,
        value = value,
        accent = accent,
        modifier = modifier,
        icon = icon,
        isActive = isActive,
    )
}

@Composable
private fun VideoHubSectionBanner(
    title: String,
    subtitle: String,
    icon: ImageVector,
    accent: Color,
    tag: String,
) {
    BrandSectionBanner(
        title = title,
        subtitle = subtitle,
        accent = accent,
        icon = icon,
        tag = tag,
    )
}

@Composable
private fun VideoControlDeckCard(
    title: String,
    subtitle: String,
    icon: ImageVector,
    accent: Color,
    tag: String,
    modifier: Modifier = Modifier,
    content: @Composable ColumnScope.() -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .background(
                Brush.linearGradient(
                    colors = listOf(
                        colorScheme.skydownCardBackground().copy(alpha = 0.98f),
                        accent.copy(alpha = 0.10f),
                        colorScheme.skydownSecondaryBackground().copy(alpha = 0.34f),
                    ),
                ),
            )
            .border(
                width = 1.dp,
                color = accent.copy(alpha = 0.18f),
                shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius),
            )
            .padding(14.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        content = {
            VideoHubSectionBanner(
                title = title,
                subtitle = subtitle,
                icon = icon,
                accent = accent,
                tag = tag,
            )
            content()
        },
    )
}

@Composable
private fun VideoFormatCard() {
    val accent = MaterialTheme.colorScheme.skydownAccent()
    SkydownCard {
        VideoHubSectionBanner(
            title = stringResource(R.string.video_format_title),
            subtitle = stringResource(R.string.video_format_subtitle),
            icon = Icons.Default.CheckCircle,
            accent = accent,
            tag = stringResource(R.string.video_tag_format),
        )
        Text(
            text = stringResource(R.string.video_format_body),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
            modifier = Modifier.padding(top = 8.dp),
        )
        Row(
            modifier = Modifier.padding(top = 14.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        ) {
            VideoPill(text = stringResource(R.string.video_pill_mp4), isActive = true)
            VideoPill(text = stringResource(R.string.video_pill_916), isActive = false)
            VideoPill(text = stringResource(R.string.video_pill_compressed), isActive = false)
        }
        Text(
            text = stringResource(R.string.video_format_body2),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.64f),
            modifier = Modifier.padding(top = 10.dp),
        )
    }
}

@Composable
private fun VideoCollaborationsCard(
    items: List<ProducedWithArtist>,
    videos: List<VideoHubItem>,
    isAdmin: Boolean,
    onOpenEditor: () -> Unit,
    onOpenLink: (String) -> Unit,
) {
    var peopleSearch by rememberSaveable { mutableStateOf("") }
    var disciplineName by rememberSaveable { mutableStateOf<String?>(null) }
    val discipline = com.nash.skyos.ui.model.CollaborationDiscipline.entries.firstOrNull { it.name == disciplineName }
    val matchingItems = remember(items, peopleSearch, discipline) {
        items.filter { artist -> (discipline == null || discipline in com.nash.skyos.ui.model.CollaborationDiscipline.groups(artist.role)) &&
            com.nash.skyos.ui.model.VideoCatalogSearch.matches(peopleSearch,
                listOf(artist.name, artist.role, artist.highlight, artist.vibe).joinToString(" ")) }
    }
    val accent = MaterialTheme.colorScheme.skydownAccentMystic()
    SkydownCard {
        VideoHubSectionBanner(
            title = stringResource(R.string.video_collab_featured_title),
            subtitle = stringResource(R.string.video_collab_featured_subtitle),
            icon = Icons.Default.Sync,
            accent = accent,
            tag = stringResource(R.string.video_tag_crew),
        )
        Text(
            text = stringResource(R.string.video_collab_featured_body),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
            modifier = Modifier.padding(top = 8.dp),
        )

        if (items.isEmpty()) {
            Text(
                text = stringResource(R.string.video_collab_featured_empty),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                modifier = Modifier.padding(top = 14.dp),
            )
            if (isAdmin) {
                BrandActionButton(
                    text = stringResource(R.string.video_admin_open_editor),
                    onClick = onOpenEditor,
                    accent = accent,
                    modifier = Modifier.padding(top = 12.dp),
                    filled = false,
                )
                Text(
                    text = stringResource(R.string.video_admin_hint),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.64f),
                    modifier = Modifier.padding(top = 8.dp),
                )
            }
        } else {
            Column(
                modifier = Modifier.padding(top = 14.dp),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
            ) {
                androidx.compose.material3.OutlinedTextField(value = peopleSearch, onValueChange = { peopleSearch = it },
                    label = { Text(stringResource(R.string.collaboration_people_search)) },
                    singleLine = true, modifier = Modifier.fillMaxWidth())
                com.nash.skyos.ui.component.CollaborationDisciplinePicker(selected = discipline,
                    onSelect = { disciplineName = it?.name })
                Text("${stringResource(R.string.collaboration_portfolio_results)}: ${matchingItems.size}",
                    style = MaterialTheme.typography.bodySmall)
                if (matchingItems.isEmpty()) Text(stringResource(R.string.collaboration_people_no_results))
                if (peopleSearch.isNotEmpty() || discipline != null) androidx.compose.material3.TextButton(
                    onClick = { peopleSearch = ""; disciplineName = null }, modifier = Modifier.heightIn(min = 48.dp)) {
                    Text(stringResource(R.string.collaboration_group_reset))
                }
                matchingItems.forEach { artist ->
                    ProducedWithArtistRow(
                        artist = artist,
                        onOpenLink = onOpenLink,
                    )
                    val works = videos.filter { video ->
                        video.catalogArtists.any { it.trim().equals(artist.name.trim(), ignoreCase = true) } &&
                            resolveYouTubeVideoId(video.openUrl) != null
                    }
                    androidx.compose.runtime.key(artist.id) {
                        com.nash.skyos.ui.component.CollaborationPortfolio(
                            artistId = artist.id, works = works, onOpen = onOpenLink)
                    }
                }
            }
        }
    }
}

@Composable
private fun VideoEquipmentCard(
    items: List<VideoEquipmentItem>,
    onSelectItem: (VideoEquipmentItem) -> Unit,
) {
    val accent = MaterialTheme.colorScheme.skydownAccent()
    SkydownCard {
        VideoHubSectionBanner(
            title = stringResource(R.string.video_equipment_title),
            subtitle = stringResource(R.string.video_equipment_subtitle),
            icon = Icons.Default.CameraAlt,
            accent = accent,
            tag = stringResource(R.string.video_tag_stack),
        )
        Text(
            text = stringResource(R.string.video_equipment_body),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
            modifier = Modifier.padding(top = 8.dp),
        )

        if (items.isEmpty()) {
            Text(
                text = stringResource(R.string.video_equipment_empty),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                modifier = Modifier.padding(top = 14.dp),
            )
        } else {
            Column(
                modifier = Modifier.padding(top = 14.dp),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
            ) {
                items.forEach { item ->
                    VideoEquipmentRow(
                        item = item,
                        onClick = { onSelectItem(item) },
                    )
                }
            }
        }
    }
}

@Composable
private fun VideoEquipmentRow(
    item: VideoEquipmentItem,
    onClick: () -> Unit = {},
) {
    val interactionSource = remember { MutableInteractionSource() }
    val colorScheme = MaterialTheme.colorScheme
    val accent = colorScheme.skydownAccent()
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(
                Brush.linearGradient(
                    colors = listOf(
                        colorScheme.skydownCardBackground().copy(alpha = 0.96f),
                        accent.copy(alpha = 0.10f),
                        colorScheme.skydownAccentHighlight().copy(alpha = 0.08f),
                    ),
                ),
            )
            .border(
                width = 1.dp,
                color = accent.copy(alpha = 0.18f),
                shape = RoundedCornerShape(SkydownUiTokens.messageBubbleRadius),
            )
            .skydownPressable(
                interactionSource = interactionSource,
                pressedScale = 0.988f,
            )
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = onClick,
            )
            .padding(horizontal = 14.dp, vertical = 14.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        verticalAlignment = Alignment.Top,
    ) {
        BrandPreviewFrame(
            accent = accent,
            modifier = Modifier
                .size(76.dp),
        ) {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(
                        Brush.linearGradient(
                            colors = listOf(
                                MaterialTheme.colorScheme.tertiary.copy(alpha = 0.90f),
                                MaterialTheme.colorScheme.primary.copy(alpha = 0.72f),
                            ),
                        ),
                    ),
                contentAlignment = Alignment.Center,
            ) {
                if (!item.imageUrl.isNullOrBlank()) {
                    AsyncImage(
                        model = item.imageUrl,
                        contentDescription = null,
                        modifier = Modifier.fillMaxSize(),
                        contentScale = ContentScale.Crop,
                    )
                } else {
                    Icon(
                        imageVector = Icons.Default.CameraAlt,
                        contentDescription = null,
                        tint = Color.White.copy(alpha = 0.92f),
                        modifier = Modifier.size(24.dp),
                    )
                }
            }
        }

        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
        ) {
            VideoPill(text = stringResource(R.string.video_pill_visual_stack), isActive = true)
            Text(
                text = item.title,
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(top = 4.dp),
            )
            Text(
                text = item.detail,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                maxLines = 3,
            )
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun VideoEquipmentDetailSheet(
    item: VideoEquipmentItem,
    onDismiss: () -> Unit,
    onOpenImageFullscreen: (String) -> Unit,
) {
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        shape = skydownPremiumSheetShape(),
        containerColor = skydownPremiumSheetContainerColor(),
        contentColor = skydownPremiumSheetContentColor(),
        scrimColor = skydownPremiumSheetScrimColor(),
        tonalElevation = 0.dp,
        dragHandle = { SkydownPremiumSheetDragHandle() },
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 20.dp, vertical = 12.dp),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        ) {
            VideoPill(text = stringResource(R.string.video_pill_visual_stack), isActive = true)
            Text(
                text = item.title,
                style = com.nash.skyos.ui.theme.SkydownCardTitleTextStyle,
                fontWeight = FontWeight.Bold,
            )
            Text(
                text = item.detail,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.78f),
            )

            if (!item.imageUrl.isNullOrBlank()) {
                BrandPreviewFrame(
                    accent = MaterialTheme.colorScheme.skydownAccent(),
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(210.dp),
                ) {
                    AsyncImage(
                        model = item.imageUrl,
                        contentDescription = null,
                        modifier = Modifier.fillMaxSize(),
                        contentScale = ContentScale.Crop,
                    )
                }

                BrandActionButton(
                    text = stringResource(R.string.video_image_fullscreen),
                    onClick = { onOpenImageFullscreen(item.imageUrl.orEmpty()) },
                    accent = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxWidth(),
                    filled = false,
                )
            }

            BrandActionButton(
                text = stringResource(R.string.common_close),
                onClick = onDismiss,
                accent = MaterialTheme.colorScheme.primary,
                modifier = Modifier.fillMaxWidth(),
            )
        }
    }
}

@Composable
private fun VideoPublicConfigEditorCard(
    uiState: com.nash.skyos.ui.model.VideoHubUiState,
    activeImageUploadTarget: VideoConfigImageTarget?,
    onAddEquipment: () -> Unit,
    onUpdateEquipmentTitle: (String, String) -> Unit,
    onUpdateEquipmentDetail: (String, String) -> Unit,
    onUpdateEquipmentImageUrl: (String, String) -> Unit,
    onPickEquipmentImage: (String) -> Unit,
    onRemoveEquipmentImage: (String) -> Unit,
    onRemoveEquipment: (String) -> Unit,
    onAddCollaboration: () -> Unit,
    onUpdateCollaborationName: (String, String) -> Unit,
    onUpdateCollaborationRole: (String, String) -> Unit,
    onUpdateCollaborationHighlight: (String, String) -> Unit,
    onUpdateCollaborationVibe: (String, String) -> Unit,
    onUpdateCollaborationImageUrl: (String, String) -> Unit,
    onPickCollaborationImage: (String) -> Unit,
    onRemoveCollaborationImage: (String) -> Unit,
    onUpdateCollaborationSpotifyArtistId: (String, String) -> Unit,
    onUpdateCollaborationInstagramUrl: (String, String) -> Unit,
    onUpdateCollaborationYoutubeUrl: (String, String) -> Unit,
    onRemoveCollaboration: (String) -> Unit,
    onSave: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val adminAccent = colorScheme.skydownAccentHighlight()
    val equipmentAccent = colorScheme.skydownAccent()
    val collabAccent = colorScheme.skydownAccentMystic()
    val collabRoleDefault = stringResource(R.string.video_label_collab_default)
    SkydownCard {
        VideoHubSectionBanner(
            title = stringResource(R.string.video_control_title),
            subtitle = stringResource(R.string.video_control_subtitle),
            icon = Icons.Default.Sync,
            accent = adminAccent,
            tag = stringResource(R.string.video_tag_admin),
        )
        Text(
            text = stringResource(R.string.video_control_body1),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
            modifier = Modifier.padding(top = 8.dp),
        )
        Text(
            text = stringResource(R.string.video_control_body2),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
            modifier = Modifier.padding(top = 8.dp),
        )

        Row(
            modifier = Modifier.padding(top = 14.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        ) {
            VideoPill(text = stringResource(R.string.video_pill_picker_first), isActive = true)
            VideoPill(text = stringResource(R.string.video_pill_public_save), isActive = false)
            VideoPill(text = stringResource(R.string.video_pill_admin_only), isActive = false)
        }

        VideoControlDeckCard(
            title = stringResource(R.string.video_equip_library_title),
            subtitle = stringResource(R.string.video_equip_library_subtitle),
            icon = Icons.Default.CameraAlt,
            accent = equipmentAccent,
            tag = stringResource(R.string.video_tag_stack),
            modifier = Modifier.padding(top = 18.dp),
        ) {
            Column(
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
            ) {
                uiState.publicConfig.equipmentItems.forEach { item ->
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
                            .background(
                                Brush.linearGradient(
                                    colors = listOf(
                                        colorScheme.skydownCardBackground().copy(alpha = 0.98f),
                                        equipmentAccent.copy(alpha = 0.10f),
                                        colorScheme.skydownAccentHighlight().copy(alpha = 0.06f),
                                    ),
                                ),
                            )
                            .border(
                                width = 1.dp,
                                color = equipmentAccent.copy(alpha = 0.18f),
                                shape = RoundedCornerShape(SkydownUiTokens.messageBubbleRadius),
                            )
                            .padding(14.dp),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                    ) {
                        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                            VideoPill(text = stringResource(R.string.video_pill_gear), isActive = true)
                            VideoPill(
                                text = if (item.imageUrl.isNullOrBlank()) {
                                    stringResource(R.string.video_pill_no_image)
                                } else {
                                    stringResource(R.string.video_pill_image_ready)
                                },
                                isActive = false,
                            )
                        }
                        SkydownPremiumTextField(
                            value = item.title,
                            onValueChange = { onUpdateEquipmentTitle(item.id, it) },
                            label = stringResource(R.string.video_field_title),
                            modifier = Modifier.fillMaxWidth(),
                        )
                        SkydownPremiumTextField(
                            value = item.detail,
                            onValueChange = { onUpdateEquipmentDetail(item.id, it) },
                            label = stringResource(R.string.video_field_detail),
                            modifier = Modifier.fillMaxWidth(),
                            singleLine = false,
                            minLines = 2,
                        )
                        EditableImageFieldCard(
                            title = stringResource(R.string.video_equipment_image_title),
                            imageUrl = item.imageUrl.orEmpty(),
                            isUploading = activeImageUploadTarget == VideoConfigImageTarget.Equipment(item.id),
                            uploadStatusText = stringResource(R.string.video_equipment_image_uploading),
                            onPickImage = { onPickEquipmentImage(item.id) },
                            onImageUrlChange = { onUpdateEquipmentImageUrl(item.id, it) },
                            onRemoveImage = { onRemoveEquipmentImage(item.id) },
                        )
                        BrandActionButton(
                            text = stringResource(R.string.video_remove_entry),
                            onClick = { onRemoveEquipment(item.id) },
                            accent = MaterialTheme.colorScheme.error,
                            modifier = Modifier.fillMaxWidth(),
                            filled = false,
                        )
                    }
                }
            }

            BrandActionButton(
                text = stringResource(R.string.video_add_equipment),
                onClick = onAddEquipment,
                accent = equipmentAccent,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 4.dp),
                filled = false,
            )
        }

        VideoControlDeckCard(
            title = stringResource(R.string.video_collab_profiles_title),
            subtitle = stringResource(R.string.video_collab_profiles_subtitle),
            icon = Icons.Default.CheckCircle,
            accent = collabAccent,
            tag = stringResource(R.string.video_tag_crew),
            modifier = Modifier.padding(top = 18.dp),
        ) {
            Column(
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
            ) {
                uiState.publicConfig.collaborationItems.forEach { item ->
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
                            .background(
                                Brush.linearGradient(
                                    colors = listOf(
                                        colorScheme.skydownCardBackground().copy(alpha = 0.98f),
                                        collabAccent.copy(alpha = 0.10f),
                                        colorScheme.skydownAccentHighlight().copy(alpha = 0.06f),
                                    ),
                                ),
                            )
                            .border(
                                width = 1.dp,
                                color = collabAccent.copy(alpha = 0.18f),
                                shape = RoundedCornerShape(SkydownUiTokens.messageBubbleRadius),
                            )
                            .padding(14.dp),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                    ) {
                        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                            VideoPill(
                                text = item.role.ifBlank { collabRoleDefault },
                                isActive = true,
                            )
                            if (item.vibe.isNotBlank()) {
                                VideoPill(text = item.vibe, isActive = false)
                            }
                        }
                        SkydownPremiumTextField(
                            value = item.name,
                            onValueChange = { onUpdateCollaborationName(item.id, it) },
                            label = stringResource(R.string.video_field_name),
                            modifier = Modifier.fillMaxWidth(),
                        )
                        SkydownPremiumTextField(
                            value = item.role,
                            onValueChange = { onUpdateCollaborationRole(item.id, it) },
                            label = stringResource(R.string.video_field_role),
                            modifier = Modifier.fillMaxWidth(),
                        )
                        SkydownPremiumTextField(
                            value = item.highlight,
                            onValueChange = { onUpdateCollaborationHighlight(item.id, it) },
                            label = stringResource(R.string.video_field_highlight),
                            modifier = Modifier.fillMaxWidth(),
                            singleLine = false,
                            minLines = 2,
                        )
                        SkydownPremiumTextField(
                            value = item.vibe,
                            onValueChange = { onUpdateCollaborationVibe(item.id, it) },
                            label = stringResource(R.string.video_field_vibe),
                            modifier = Modifier.fillMaxWidth(),
                        )
                        EditableImageFieldCard(
                            title = stringResource(R.string.video_collab_image_title),
                            imageUrl = item.imageUrl.orEmpty(),
                            isUploading = activeImageUploadTarget == VideoConfigImageTarget.Collaboration(item.id),
                            uploadStatusText = stringResource(R.string.video_collab_image_uploading),
                            onPickImage = { onPickCollaborationImage(item.id) },
                            onImageUrlChange = { onUpdateCollaborationImageUrl(item.id, it) },
                            onRemoveImage = { onRemoveCollaborationImage(item.id) },
                        )
                        SkydownPremiumTextField(
                            value = item.spotifyArtistId.orEmpty(),
                            onValueChange = { onUpdateCollaborationSpotifyArtistId(item.id, it) },
                            label = stringResource(R.string.video_field_spotify_artist_id),
                            modifier = Modifier.fillMaxWidth(),
                        )
                        SkydownPremiumTextField(
                            value = item.instagramUrl.orEmpty(),
                            onValueChange = { onUpdateCollaborationInstagramUrl(item.id, it) },
                            label = stringResource(R.string.video_field_instagram_url),
                            modifier = Modifier.fillMaxWidth(),
                        )
                        SkydownPremiumTextField(
                            value = item.youtubeUrl.orEmpty(),
                            onValueChange = { onUpdateCollaborationYoutubeUrl(item.id, it) },
                            label = stringResource(R.string.video_field_youtube_url),
                            modifier = Modifier.fillMaxWidth(),
                        )
                        BrandActionButton(
                            text = stringResource(R.string.video_remove_collab),
                            onClick = { onRemoveCollaboration(item.id) },
                            accent = MaterialTheme.colorScheme.error,
                            modifier = Modifier.fillMaxWidth(),
                            filled = false,
                        )
                    }
                }
            }

            BrandActionButton(
                text = stringResource(R.string.video_add_collab),
                onClick = onAddCollaboration,
                accent = collabAccent,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 4.dp),
                filled = false,
            )
        }

        BrandActionButton(
            text = stringResource(R.string.video_save_changes),
            onClick = onSave,
            accent = adminAccent,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 16.dp),
            isLoading = uiState.isSavingPublicConfig,
            enabled = !uiState.isSavingPublicConfig,
        )
    }
}

@Composable
private fun ProducedWithArtistRow(
    artist: com.nash.skyos.ui.model.ProducedWithArtist,
    onOpenLink: (String) -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val collabAccent = colorScheme.skydownAccentMystic()
    val highlightAccent = colorScheme.skydownAccentHighlight()
    val collabRoleDefault = stringResource(R.string.video_label_collab_default)
    val spotifyTitle = stringResource(R.string.video_artist_social_spotify)
    val instagramTitle = stringResource(R.string.video_artist_social_instagram)
    val youtubeTitle = stringResource(R.string.video_artist_social_youtube)
    val socialPendingTitle = stringResource(R.string.video_artist_social_pending)
    val highlightPendingTitle = stringResource(R.string.video_collab_highlight_pending)
    val roleLabel = artist.role.ifBlank { collabRoleDefault }
    val spotifyDestination = com.nash.skyos.ui.model.canonicalSpotifyArtistUrl(artist.spotifyArtistId)
    val hasSocialLinks = spotifyDestination != null ||
        !artist.instagramUrl.isNullOrBlank() ||
        !artist.featuredYouTubeUrl.isNullOrBlank()
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(SkydownUiTokens.messageBubbleRadius))
            .background(
                Brush.linearGradient(
                    colors = listOf(
                        colorScheme.skydownCardBackground().copy(alpha = 0.98f),
                        collabAccent.copy(alpha = 0.08f),
                    ),
                ),
            )
            .border(
                width = 0.8.dp,
                color = collabAccent.copy(alpha = 0.10f),
                shape = RoundedCornerShape(SkydownUiTokens.messageBubbleRadius),
            )
            .padding(horizontal = 10.dp, vertical = 8.dp),
        horizontalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        Box(
            modifier = Modifier
                .size(60.dp)
                .clip(RoundedCornerShape(16.dp))
                .background(
                    Brush.linearGradient(
                        colors = listOf(
                            collabAccent.copy(alpha = 0.80f),
                            colorScheme.skydownAccent().copy(alpha = 0.70f),
                        ),
                    ),
                ),
            contentAlignment = Alignment.Center,
        ) {
            if (!artist.imageUrl.isNullOrBlank()) {
                AsyncImage(
                    model = artist.imageUrl,
                    contentDescription = null,
                    modifier = Modifier.fillMaxSize(),
                    contentScale = ContentScale.Crop,
                )
            } else {
                Text(
                    text = artist.name.take(1).uppercase(),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = Color.White,
                )
            }
        }

        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(4.dp),
        ) {
            Text(
                text = if (artist.vibe.isNotBlank()) {
                    "$roleLabel · ${artist.vibe}"
                } else {
                    roleLabel
                },
                style = MaterialTheme.typography.labelSmall,
                fontWeight = FontWeight.SemiBold,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.76f),
            )

            Text(
                text = artist.name,
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Black,
                color = MaterialTheme.colorScheme.onSurface,
            )

            Text(
                text = if (artist.highlight.isNotBlank()) artist.highlight else highlightPendingTitle,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.78f),
            )

            androidx.compose.foundation.layout.FlowRow(
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            ) {
                spotifyDestination?.let { spotifyUrl ->
                    SocialActionChip(
                        title = spotifyTitle,
                        icon = Icons.Default.PlayArrow,
                        gradient = Brush.linearGradient(
                            colors = listOf(
                                SpotifyGreen,
                                SpotifyGreen.copy(alpha = 0.72f),
                            ),
                        ),
                        onClick = { onOpenLink(spotifyUrl) },
                    )
                }
                artist.instagramUrl?.takeIf { it.isNotBlank() }?.let { instagramUrl ->
                    SocialActionChip(
                        title = instagramTitle,
                        icon = Icons.Default.CameraAlt,
                        gradient = Brush.linearGradient(
                            colors = listOf(
                                InstagramPurple,
                                InstagramPink,
                                InstagramOrange,
                            ),
                        ),
                        onClick = { onOpenLink(instagramUrl) },
                    )
                }
                artist.featuredYouTubeUrl?.takeIf { it.isNotBlank() }?.let { youtubeUrl ->
                    SocialActionChip(
                        title = youtubeTitle,
                        icon = Icons.Default.PlayArrow,
                        gradient = Brush.linearGradient(
                            colors = listOf(
                                YouTubeRed,
                                MaterialTheme.colorScheme.skydownYoutube().copy(alpha = 0.82f),
                            ),
                        ),
                        onClick = { onOpenLink(youtubeUrl) },
                    )
                }
                if (!hasSocialLinks) {
                    VideoPill(text = socialPendingTitle, isActive = false)
                }
            }
        }
    }
}

@Composable
private fun SocialActionChip(
    title: String,
    icon: ImageVector,
    gradient: Brush,
    onClick: () -> Unit,
) {
    val interactionSource = remember { MutableInteractionSource() }

    Row(
        modifier = Modifier
            .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .background(gradient)
            .heightIn(min = 44.dp)
            .semantics(mergeDescendants = true) {
                role = Role.Button
                contentDescription = title
            }
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = onClick,
            )
            .skydownPressable(interactionSource)
            .padding(horizontal = 9.dp, vertical = 6.dp),
        horizontalArrangement = Arrangement.spacedBy(5.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = Color.White,
            modifier = Modifier.size(12.dp),
        )
        Text(
            text = title,
            style = MaterialTheme.typography.labelSmall,
            fontWeight = FontWeight.SemiBold,
            color = Color.White,
        )
    }
}

@Composable
private fun YouTubeLinkPreview(
    url: String,
    modifier: Modifier = Modifier,
) {
    val trimmedUrl = url.trim()
    if (trimmedUrl.isBlank()) return

    val thumbnailUrl = remember(trimmedUrl) { resolveYouTubeThumbnailUrl(trimmedUrl) }
    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
    ) {
        if (thumbnailUrl != null) {
            BrandPreviewFrame(
                accent = YouTubeRed,
                modifier = Modifier
                    .fillMaxWidth()
                    .aspectRatio(16f / 9f),
            ) {
                Box(modifier = Modifier.fillMaxSize()) {
                    AsyncImage(
                        model = thumbnailUrl,
                        contentDescription = null,
                        modifier = Modifier.fillMaxSize(),
                        contentScale = ContentScale.Crop,
                    )
                    Box(
                        modifier = Modifier
                            .align(Alignment.Center)
                            .size(56.dp)
                            .clip(CircleShape)
                            .background(YouTubeRed.copy(alpha = 0.94f)),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            imageVector = Icons.Default.PlayArrow,
                            contentDescription = null,
                            tint = Color.White,
                            modifier = Modifier.size(32.dp),
                        )
                    }
                }
            }
        }

        Text(
            text = if (thumbnailUrl != null) {
                stringResource(R.string.video_youtube_link_valid)
            } else {
                stringResource(R.string.video_youtube_link_invalid)
            },
            style = MaterialTheme.typography.labelMedium,
            fontWeight = FontWeight.SemiBold,
            color = if (thumbnailUrl != null) YouTubeRed else MaterialTheme.colorScheme.error,
        )
    }
}

@Composable
private fun VideoUploadCard(
    uiState: com.nash.skyos.ui.model.VideoHubUiState,
    onUpdateTitle: (String) -> Unit,
    onUpdateProjectName: (String) -> Unit,
    onUpdateNotes: (String) -> Unit,
    onUpdateExternalVideoUrl: (String) -> Unit,
    onUpdateVisibility: (Boolean) -> Unit,
    onUpdateCatalogMetadata: (com.nash.skyos.ui.model.VideoCatalogMetadata) -> Unit,
    onAddExternalVideo: () -> Unit,
) {
    val uploadAccent = YouTubeRed
    SkydownCard {
        VideoHubSectionBanner(
            title = stringResource(R.string.video_upload_title),
            subtitle = stringResource(R.string.video_upload_subtitle),
            icon = Icons.Default.PlayArrow,
            accent = uploadAccent,
            tag = stringResource(R.string.video_tag_upload),
        )
        Text(
            text = stringResource(R.string.video_upload_body),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
            modifier = Modifier.padding(top = 8.dp),
        )

        Row(
            modifier = Modifier.padding(top = 14.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        ) {
            VideoPill(text = "YouTube", isActive = true)
            VideoPill(text = stringResource(R.string.video_pill_video_link), isActive = false)
        }

        SkydownPremiumTextField(
            value = uiState.externalVideoUrl,
            onValueChange = onUpdateExternalVideoUrl,
            label = stringResource(R.string.video_field_external_url_label),
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 16.dp),
            singleLine = true,
        )
        YouTubeLinkPreview(
            url = uiState.externalVideoUrl,
            modifier = Modifier.padding(top = 10.dp),
        )
        com.nash.skyos.ui.component.VideoCatalogEditor(uiState.newCatalogMetadata, uiState.videos, onUpdateCatalogMetadata)
        SkydownPremiumTextField(
            value = uiState.videoTitle,
            onValueChange = onUpdateTitle,
            label = stringResource(R.string.video_field_title),
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
        )
        SkydownPremiumTextField(
            value = uiState.projectName,
            onValueChange = onUpdateProjectName,
            label = stringResource(R.string.video_field_project_artist),
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
            singleLine = true,
        )
        SkydownPremiumTextField(
            value = uiState.notes,
            onValueChange = onUpdateNotes,
            label = stringResource(R.string.video_field_note),
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
            singleLine = false,
            minLines = 3,
        )

        BrandActionButton(
            text = if (uiState.isNewVideoPublic) {
                stringResource(R.string.common_public)
            } else {
                stringResource(R.string.common_private)
            },
            onClick = { onUpdateVisibility(!uiState.isNewVideoPublic) },
            accent = uploadAccent,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 10.dp),
            icon = if (uiState.isNewVideoPublic) Icons.Default.CheckCircle else Icons.Default.Close,
            filled = false,
        )

        uiState.validationMessage?.let { message ->
            Text(
                text = message,
                color = MaterialTheme.colorScheme.error,
                modifier = Modifier.padding(top = 12.dp),
            )
        }

        BrandActionButton(
            text = stringResource(R.string.video_add_external),
            onClick = onAddExternalVideo,
            accent = uploadAccent,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 16.dp),
            icon = Icons.Default.PlayArrow,
            enabled = !uiState.isUploading && resolveYouTubeVideoId(uiState.externalVideoUrl) != null,
            isLoading = uiState.isUploading,
        )
    }
}

@Composable
private fun VideoPlayerCard(
    video: VideoHubItem?,
    player: ExoPlayer,
    onOpenOriginal: (VideoHubItem) -> Unit,
    onOpenReel: (() -> Unit)?,
    isMediaVisible: Boolean = true,
) {
    val colorScheme = MaterialTheme.colorScheme
    var showsNotes by rememberSaveable(video?.id) { mutableStateOf(false) }
    val playerAccent = colorScheme.skydownAccentMystic()
    val homeBadge = stringResource(R.string.common_home_badge)
    val youTubeThumbnail = remember(video?.openUrl, video?.isYouTubeSource) {
        if (video?.isYouTubeSource == true) resolveYouTubeThumbnailUrl(video.openUrl) else null
    }
    SkydownCard {
        VideoHubSectionBanner(
            title = stringResource(R.string.video_player_section_title),
            subtitle = stringResource(R.string.video_player_subtitle),
            icon = Icons.Default.Movie,
            accent = playerAccent,
            tag = stringResource(R.string.video_tag_live),
        )

        Text(
            text = stringResource(R.string.video_player_body),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
            modifier = Modifier.padding(top = 8.dp),
        )

        if (video == null) {
            Text(
                text = stringResource(R.string.video_player_empty),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
                modifier = Modifier.padding(top = 12.dp),
            )
            return@SkydownCard
        }

        BrandPreviewFrame(
            accent = videoHubProviderAccent(video),
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = 14.dp)
                .then(
                    if (video.isYouTubeSource) {
                        Modifier.aspectRatio(16f / 9f)
                    } else {
                        Modifier.height(560.dp)
                    },
                ),
        ) {
            Box(modifier = Modifier.fillMaxSize()) {
                when {
                    video.isYouTubeSource -> {
                        if (youTubeThumbnail != null) {
                            AsyncImage(
                                model = youTubeThumbnail,
                                contentDescription = null,
                                modifier = Modifier.fillMaxSize(),
                                contentScale = ContentScale.Crop,
                            )
                        } else {
                            Box(
                                modifier = Modifier
                                    .fillMaxSize()
                                    .background(YouTubeRed.copy(alpha = 0.28f)),
                            )
                        }
                    }

                    video.usesEmbeddedPreview -> {
                        ExternalVideoWebPlayer(
                            url = video.inlineEmbedUrl,
                            modifier = Modifier.fillMaxSize(),
                            isMediaVisible = isMediaVisible,
                        )
                    }

                    video.nativePlaybackUrl.isNotBlank() -> {
                        AndroidView(
                            modifier = Modifier.fillMaxSize(),
                            factory = { playerContext ->
                                PlayerView(playerContext).apply {
                                    useController = true
                                    this.player = player
                                }
                            },
                            update = { view ->
                                view.player = player
                            },
                        )
                    }

                    else -> {
                        Box(
                            modifier = Modifier
                                .fillMaxSize()
                                .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.58f)),
                            contentAlignment = Alignment.Center,
                        ) {
                            Text(
                                text = video.originalDestinationDescription,
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                            )
                        }
                    }
                }

                if (video.isYouTubeSource) {
                    Box(
                        modifier = Modifier
                            .align(Alignment.Center)
                            .size(64.dp)
                            .clip(CircleShape)
                            .background(YouTubeRed.copy(alpha = 0.94f)),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            imageVector = Icons.Default.PlayArrow,
                            contentDescription = null,
                            tint = Color.White,
                            modifier = Modifier.size(36.dp),
                        )
                    }
                }

            }
        }

        // Keep work identity and credits outside native/Web playback controls, like iOS VideoFocusDetails.
        Column(Modifier.fillMaxWidth().padding(top = 14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(video.title, style = com.nash.skyos.ui.theme.SkydownCardTitleTextStyle,
                fontWeight = FontWeight.SemiBold, color = colorScheme.onSurface,
                modifier = Modifier.semantics { heading() })
            Text(listOfNotNull(video.projectName.takeIf { it.isNotBlank() }, video.providerBadge,
                formatVideoDate(video.createdAtMillis), homeBadge.takeIf { video.isHomeFeatured }).joinToString(" · "),
                style = MaterialTheme.typography.bodySmall, color = colorScheme.onSurfaceVariant)
            if (video.notes.isNotBlank()) com.nash.skyos.ui.component.VideoDisclosureSection(
                title = stringResource(R.string.video_field_notes), expanded = showsNotes,
                onToggle = { showsNotes = !showsNotes }) {
                SelectionContainer { Text(video.notes, style = MaterialTheme.typography.bodyMedium,
                    color = colorScheme.onSurfaceVariant) }
            }
        }

        if (video.supportsInlinePlayback) {
            onOpenReel?.let { openReel ->
                BrandActionButton(
                    text = stringResource(R.string.video_player_open),
                    onClick = openReel,
                    // Kino statt Farbe: helle Hauptaktion wie „Eintreten“ (wie iOS).
                    accent = colorScheme.onSurface,
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("video.hub.player.open")
                        .padding(top = 14.dp),
                    icon = Icons.Default.PlayArrow,
                    filled = true,
                )
            }
        } else if (video.opensOriginalInApp) {
            BrandActionButton(
                text = if (video.isYouTubeSource) {
                    stringResource(R.string.video_youtube_play_in_app)
                } else {
                    video.directOpenActionLabel
                },
                onClick = { onOpenOriginal(video) },
                accent = colorScheme.onSurface,
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("video.hub.player.original.open")
                    .padding(top = 14.dp),
                icon = if (video.isYouTubeSource) Icons.Default.PlayArrow else Icons.Default.Language,
                filled = true,
            )
        }
    }
}

private enum class VideoLibraryRowPresentation {
    Featured,
    Secondary,
    Catalog,
}

private fun videoHubPreviewImageUrl(video: VideoHubItem): String? {
    val youTubeRef = when {
        video.embedUrl.isNotBlank() -> video.embedUrl
        video.externalUrl.isNotBlank() -> video.externalUrl
        else -> ""
    }
    if (youTubeRef.isNotBlank()) {
        val thumb = resolveYouTubeThumbnailUrl(youTubeRef)
        if (thumb != null) return thumb
    }
    if (video.isPlayable && video.nativePlaybackUrl.isNotBlank()) {
        return video.nativePlaybackUrl
    }
    return null
}

@Composable
@ReadOnlyComposable
private fun videoHubLibraryMetaLineText(
    video: VideoHubItem,
    isAdmin: Boolean,
    presentation: VideoLibraryRowPresentation,
): String {
    val date = formatVideoDate(video.createdAtMillis)
    val public = stringResource(R.string.common_public)
    val private = stringResource(R.string.common_private)
    val home = stringResource(R.string.common_home_badge)
    return when (presentation) {
        VideoLibraryRowPresentation.Catalog -> {
            "${video.projectName} · $date"
        }
        VideoLibraryRowPresentation.Featured -> {
            buildString {
                append(video.projectName)
                append(" · ")
                append(date)
                if (isAdmin) {
                    append(" · ")
                    append(if (video.isPublic) public else private)
                    if (video.isHomeFeatured) {
                        append(" · ")
                        append(home)
                    }
                }
            }
        }
        else -> {
            buildString {
                append(video.projectName)
                append(" · ")
                append(date)
                append(" · ")
                append(video.providerBadge)
                if (isAdmin) {
                    append(" · ")
                    append(if (video.isPublic) public else private)
                    if (video.isHomeFeatured) {
                        append(" · ")
                        append(home)
                    }
                }
            }
        }
    }
}

@Composable
private fun VideoLibraryCard(
    onRetry: () -> Unit,
    uiState: com.nash.skyos.ui.model.VideoHubUiState,
    selectedVideoId: String?,
    onSelectVideo: (VideoHubItem) -> Unit,
    onOpenReel: (VideoHubItem) -> Unit,
    onOpenOriginal: (VideoHubItem) -> Unit,
    onToggleHomeFeatured: (VideoHubItem) -> Unit,
    onDeleteVideo: (VideoHubItem) -> Unit,
    onEditVideo: (VideoHubItem, String, String, String, String, Boolean) -> Boolean,
    onCreateVideo: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    var editingVideoId by rememberSaveable { mutableStateOf<String?>(null) }
    var libraryPage by rememberSaveable { mutableIntStateOf(0) }
    SkydownCard {
        Column(
            modifier = Modifier.testTag("video.hub.library.header"),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        ) {
            Text(
                text = if (uiState.isAdmin) {
                    stringResource(R.string.video_lib_header_owner)
                } else {
                    stringResource(
                        R.string.video_lib_header_guest,
                        uiState.videos.size,
                    )
                },
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.SemiBold,
                color = colorScheme.onSurface,
            )
            Text(
                text = if (uiState.isAdmin) {
                    stringResource(
                        R.string.video_lib_subtitle_admin,
                        uiState.videos.size,
                    )
                } else {
                    stringResource(
                        R.string.video_lib_subtitle_guest,
                        uiState.videos.size,
                    )
                },
                style = MaterialTheme.typography.bodySmall,
                color = colorScheme.onSurface.copy(alpha = 0.64f),
            )
            if (uiState.isAdmin) {
                BrandActionButton(
                    text = stringResource(R.string.video_lib_new_video),
                    onClick = onCreateVideo,
                    accent = colorScheme.skydownAccentMystic(),
                    modifier = Modifier
                        .fillMaxWidth()
                        .testTag("video.hub.owner.create"),
                    icon = Icons.Default.Movie,
                )
            }
        }

        when {
            uiState.isLoadingVideos -> {
                SkydownPremiumStatePanel(
                    title = stringResource(R.string.video_lib_loading),
                    body = "Die Videobibliothek wird abgerufen. Es startet keine Wiedergabe.",
                    icon = Icons.Default.Sync,
                    accent = colorScheme.skydownAccentMystic(),
                    loading = true,
                    modifier = Modifier.padding(top = 16.dp),
                )
            }

            uiState.videoLoadFailed -> {
                SkydownPremiumStatePanel(
                    title = stringResource(R.string.video_library_load_error),
                    body = stringResource(R.string.video_library_load_error_body),
                    icon = Icons.Default.Sync,
                    accent = colorScheme.skydownAccentMystic(),
                    actionLabel = stringResource(R.string.video_library_retry),
                    onAction = onRetry,
                    modifier = Modifier.padding(top = 16.dp).testTag("video.library.error"),
                    tone = com.nash.skyos.ui.component.SkydownFeedbackTone.Error,
                )
            }

            uiState.videos.isEmpty() -> {
                SkydownPremiumStatePanel(
                    title = stringResource(R.string.video_lib_header_guest, 0),
                    body = stringResource(R.string.video_lib_empty),
                    icon = Icons.Default.Movie,
                    accent = colorScheme.skydownAccentMystic(),
                    actionLabel = if (uiState.isAdmin) stringResource(R.string.video_lib_new_video) else null,
                    onAction = if (uiState.isAdmin) onCreateVideo else null,
                    modifier = Modifier.padding(top = 16.dp),
                )
            }

            else -> {
                Column(
                    modifier = Modifier.padding(top = 18.dp),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                ) {
                    val lastPage = ((uiState.videos.size - 1).coerceAtLeast(0) / 6)
                    val currentPage = libraryPage.coerceIn(0, lastPage)
                    uiState.videos.drop(currentPage * 6).take(6).forEachIndexed { index, video ->
                        VideoLibraryRow(
                            video = video,
                            isSelected = video.id == selectedVideoId,
                            isAdmin = uiState.isAdmin,
                            rowIndex = index,
                            presentation = VideoLibraryRowPresentation.Secondary,
                            onSelect = { onSelectVideo(video) },
                            onOpenReel = { onOpenReel(video) },
                            onOpenOriginal = { onOpenOriginal(video) },
                            onToggleHomeFeatured = { onToggleHomeFeatured(video) },
                            onDelete = { onDeleteVideo(video) },
                            onEdit = { editingVideoId = video.id },
                            modifier = Modifier,
                        )
                        if (uiState.isAdmin && editingVideoId == video.id) {
                            VideoOwnerEditPanel(
                                video = video,
                                catalogVideos = uiState.videos,
                                onCancel = { editingVideoId = null },
                                onSave = { title, projectName, notes, externalUrl, isPublic, metadata ->
                                    val edited = video.copy(catalogSongTitle = metadata.songTitle,
                                        catalogSongId = metadata.songId, catalogArtists = metadata.artists,
                                        catalogFormat = metadata.format, catalogChannel = metadata.channel,
                                        catalogCategory = metadata.category)
                                    if (onEditVideo(edited, title, projectName, notes, externalUrl, isPublic)) {
                                        editingVideoId = null
                                    }
                                },
                            )
                        }
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        androidx.compose.material3.TextButton(onClick = { libraryPage = currentPage - 1 }, enabled = currentPage > 0 && editingVideoId == null) { Text(stringResource(R.string.video_cd_back)) }
                        androidx.compose.material3.TextButton(onClick = { libraryPage = currentPage + 1 }, enabled = currentPage < lastPage && editingVideoId == null) { Text(stringResource(R.string.production_calculator_next)) }
                    }
                }
            }
        }
    }
}

@Composable
private fun VideoOwnerEditPanel(
    video: VideoHubItem,
    catalogVideos: List<VideoHubItem>,
    onCancel: () -> Unit,
    onSave: (String, String, String, String, Boolean, com.nash.skyos.ui.model.VideoCatalogMetadata) -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    var title by rememberSaveable(video.id) { mutableStateOf(video.title) }
    var projectName by rememberSaveable(video.id) { mutableStateOf(video.projectName) }
    var notes by rememberSaveable(video.id) { mutableStateOf(video.notes) }
    var externalUrl by rememberSaveable(video.id) { mutableStateOf(video.openUrl) }
    var isPublic by rememberSaveable(video.id) { mutableStateOf(video.isPublic) }
    var metadata by remember(video.id) { mutableStateOf(com.nash.skyos.ui.model.VideoCatalogMetadata(
        video.catalogSongTitle, video.catalogSongId, video.catalogArtists, video.catalogFormat,
        video.catalogChannel, video.catalogCategory)) }

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(top = 8.dp)
            .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .background(colorScheme.skydownSecondaryBackground().copy(alpha = 0.72f))
            .border(
                width = 1.dp,
                color = colorScheme.skydownAccentMystic().copy(alpha = 0.22f),
                shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius),
            )
            .padding(14.dp)
            .testTag("video.hub.owner.edit"),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
    ) {
        Text(
            text = stringResource(R.string.video_edit_heading),
            style = MaterialTheme.typography.titleSmall,
            fontWeight = FontWeight.SemiBold,
            color = colorScheme.onSurface,
        )
        Text(
            text = stringResource(
                R.string.video_edit_provider_date,
                video.providerBadge,
                formatVideoDate(video.createdAtMillis),
            ),
            style = MaterialTheme.typography.labelSmall,
            color = colorScheme.onSurface.copy(alpha = 0.58f),
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
        SkydownPremiumTextField(
            value = title,
            onValueChange = { title = it.take(120) },
            label = stringResource(R.string.video_field_title),
            modifier = Modifier.fillMaxWidth(),
            singleLine = true,
        )
        SkydownPremiumTextField(
            value = projectName,
            onValueChange = { projectName = it.take(80) },
            label = stringResource(R.string.video_field_project_artist),
            modifier = Modifier.fillMaxWidth(),
            singleLine = true,
        )
        SkydownPremiumTextField(
            value = externalUrl,
            onValueChange = { externalUrl = it },
            label = stringResource(R.string.video_field_external_url_label),
            modifier = Modifier.fillMaxWidth(),
            singleLine = false,
            minLines = 2,
        )
        YouTubeLinkPreview(url = externalUrl)
        com.nash.skyos.ui.component.VideoCatalogEditor(metadata, catalogVideos) { metadata = it }
        SkydownPremiumTextField(
            value = notes,
            onValueChange = { notes = it.take(1_000) },
            label = stringResource(R.string.video_field_notes),
            modifier = Modifier.fillMaxWidth(),
            singleLine = false,
            minLines = 2,
            maxLines = 4,
        )

        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
            BrandActionButton(
                text = if (isPublic) {
                    stringResource(R.string.common_public)
                } else {
                    stringResource(R.string.common_private)
                },
                onClick = { isPublic = !isPublic },
                accent = colorScheme.skydownAccentMystic(),
                modifier = Modifier.weight(1f),
                icon = if (isPublic) Icons.Default.CheckCircle else Icons.Default.Close,
                filled = false,
            )
            BrandActionButton(
                text = stringResource(R.string.video_action_save),
                onClick = { onSave(title, projectName, notes, externalUrl, isPublic, metadata.normalized()) },
                accent = colorScheme.skydownAccent(),
                modifier = Modifier.weight(1f),
                enabled = title.isNotBlank() &&
                    projectName.isNotBlank() &&
                    resolveYouTubeVideoId(externalUrl) != null,
            )
        }
        BrandActionButton(
            text = stringResource(R.string.video_action_cancel),
            onClick = onCancel,
            accent = colorScheme.primary,
            modifier = Modifier.align(Alignment.End),
            filled = false,
            compact = true,
        )
    }
}

@Composable
private fun VideoLibraryRow(
    video: VideoHubItem,
    isSelected: Boolean,
    isAdmin: Boolean,
    rowIndex: Int,
    presentation: VideoLibraryRowPresentation,
    modifier: Modifier = Modifier,
    onSelect: () -> Unit,
    onOpenReel: () -> Unit,
    onOpenOriginal: () -> Unit,
    onToggleHomeFeatured: () -> Unit,
    onDelete: () -> Unit,
    onEdit: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val largeText = androidx.compose.ui.platform.LocalDensity.current.fontScale >= 1.5f
    val providerAccent = videoHubProviderAccent(video)
    val catalog = presentation == VideoLibraryRowPresentation.Catalog
    val isFeatured = presentation == VideoLibraryRowPresentation.Featured
    val isSecondary = presentation == VideoLibraryRowPresentation.Secondary
    val catalogStripe = catalog && rowIndex % 2 == 1
    val thumbWidth = when (presentation) {
        VideoLibraryRowPresentation.Featured -> 0.dp
        VideoLibraryRowPresentation.Secondary -> 96.dp
        VideoLibraryRowPresentation.Catalog -> 70.dp
    }
    val thumbHeight = when (presentation) {
        VideoLibraryRowPresentation.Featured -> 0.dp
        VideoLibraryRowPresentation.Secondary -> 54.dp
        VideoLibraryRowPresentation.Catalog -> 40.dp
    }
    val cardShape = when (presentation) {
        VideoLibraryRowPresentation.Featured -> RoundedCornerShape(SkydownUiTokens.sheetHeroRadius)
        VideoLibraryRowPresentation.Secondary -> RoundedCornerShape(SkydownUiTokens.cardCornerRadius)
        VideoLibraryRowPresentation.Catalog -> RoundedCornerShape(SkydownUiTokens.catalogCornerRadius)
    }
    val innerH = when (presentation) {
        VideoLibraryRowPresentation.Featured -> 18.dp
        VideoLibraryRowPresentation.Secondary -> 15.dp
        VideoLibraryRowPresentation.Catalog -> 12.dp
    }
    val innerV = when (presentation) {
        VideoLibraryRowPresentation.Featured -> 0.dp
        VideoLibraryRowPresentation.Secondary -> 12.dp
        VideoLibraryRowPresentation.Catalog -> 9.dp
    }
    val previewModel = remember(video) { videoHubPreviewImageUrl(video) }
    val unselectedBaseAlpha = if (catalog) {
        if (catalogStripe) 0.86f else 0.9f
    } else {
        0.96f
    }
    Column(
        modifier = modifier
            .fillMaxWidth()
            .clip(cardShape)
            .background(
                Brush.linearGradient(
                    colors = if (isSelected) {
                        listOf(
                            colorScheme.skydownAccent().copy(alpha = if (isFeatured) 0.2f else 0.15f),
                            colorScheme.skydownAccentHighlight().copy(alpha = if (isFeatured) 0.12f else 0.1f),
                            colorScheme.skydownCardBackground().copy(alpha = 0.97f),
                        )
                    } else {
                        listOf(
                            colorScheme.skydownCardBackground().copy(alpha = unselectedBaseAlpha),
                            colorScheme.skydownSecondaryBackground().copy(
                                alpha = if (catalog) {
                                    if (catalogStripe) 0.42f else 0.5f
                                } else {
                                    0.55f
                                },
                            ),
                        )
                    },
                ),
            )
            .border(
                width = when {
                    isFeatured && isSelected -> 1.25.dp
                    isFeatured -> 1.1.dp
                    isSecondary && isSelected -> 0.9.dp
                    isSecondary -> 0.8.dp
                    isSelected && catalog -> 0.85.dp
                    else -> 0.7.dp
                },
                color = if (isSelected) {
                    colorScheme.skydownAccentHighlight().copy(
                        alpha = if (isFeatured) 0.35f else if (isSecondary) 0.28f else 0.22f,
                    )
                } else {
                    colorScheme.outline.copy(
                        alpha = when {
                            isFeatured -> 0.12f
                            isSecondary -> 0.1f
                            catalogStripe -> 0.11f
                            else -> 0.08f
                        },
                    )
                },
                shape = cardShape,
            ),
    ) {
        if (isFeatured) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .aspectRatio(16f / 9f),
            ) {
                if (previewModel != null) {
                    AsyncImage(
                        model = previewModel,
                        contentDescription = null,
                        modifier = Modifier
                            .fillMaxSize()
                            .clip(
                                RoundedCornerShape(
                                    topStart = 26.dp,
                                    topEnd = 26.dp,
                                    bottomStart = 0.dp,
                                    bottomEnd = 0.dp,
                                ),
                            ),
                        contentScale = ContentScale.Crop,
                    )
                } else {
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .background(
                                Brush.linearGradient(
                                    listOf(
                                        providerAccent.copy(alpha = 0.9f),
                                        colorScheme.skydownCinematicShadow().copy(alpha = 0.8f),
                                    ),
                                ),
                            ),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            imageVector = if (isSelected) Icons.Default.PlayArrow else Icons.Default.Movie,
                            contentDescription = null,
                            tint = Color.White,
                            modifier = Modifier.size(44.dp),
                        )
                    }
                }
                Box(
                    modifier = Modifier
                        .align(Alignment.BottomCenter)
                        .fillMaxWidth()
                        .height(104.dp)
                        .background(
                            Brush.verticalGradient(
                                colors = listOf(
                                    Color.Transparent,
                                    Color.Black.copy(alpha = 0.7f),
                                ),
                            ),
                        ),
                )
                Text(
                    text = video.title,
                    modifier = Modifier
                        .align(Alignment.BottomStart)
                        .padding(horizontal = 16.dp, vertical = 16.dp)
                        .fillMaxWidth(0.92f),
                    style = com.nash.skyos.ui.theme.SkydownCardTitleTextStyle,
                    fontWeight = FontWeight.SemiBold,
                    color = Color.White,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                )
                Icon(
                    imageVector = if (isSelected) Icons.Default.PlayArrow else Icons.Default.Movie,
                    contentDescription = null,
                    tint = Color.White.copy(alpha = 0.5f),
                    modifier = Modifier
                        .align(Alignment.BottomEnd)
                        .padding(12.dp)
                        .size(22.dp),
                )
            }
        }

        Column(
            modifier = Modifier.padding(
                horizontal = innerH,
                vertical = if (isFeatured) 14.dp else innerV,
            ),
            verticalArrangement = Arrangement.spacedBy(if (isFeatured) SkydownUiTokens.stackSpacingPill else if (catalog) SkydownUiTokens.stackSpacingDense else SkydownUiTokens.stackSpacingMicro),
        ) {
            if (!isFeatured) {
                val thumbnail: @Composable () -> Unit = {
                    BrandPreviewFrame(
                        accent = providerAccent,
                        modifier = Modifier
                            .size(thumbWidth, thumbHeight),
                    ) {
                        Box(modifier = Modifier.fillMaxSize()) {
                            if (previewModel != null) {
                                AsyncImage(
                                    model = previewModel,
                                    contentDescription = null,
                                    modifier = Modifier
                                        .fillMaxSize()
                                        .clip(RoundedCornerShape(SkydownUiTokens.compactRadius)),
                                    contentScale = ContentScale.Crop,
                                )
                            } else {
                                Box(
                                    modifier = Modifier
                                        .fillMaxSize()
                                        .background(
                                            Brush.linearGradient(
                                                colors = listOf(
                                                    providerAccent.copy(alpha = 0.88f),
                                                    colorScheme.skydownCinematicShadow().copy(alpha = 0.76f),
                                                ),
                                            ),
                                        ),
                                    contentAlignment = Alignment.Center,
                                ) {
                                    Icon(
                                        imageVector = if (isSelected) Icons.Default.PlayArrow else Icons.Default.Movie,
                                        contentDescription = null,
                                        tint = Color.White,
                                        modifier = Modifier.size(
                                            if (isSecondary) 24.dp else 22.dp,
                                        ),
                                    )
                                }
                            }
                        }
                    }
                }
                val metadata: @Composable (Modifier) -> Unit = { metadataModifier ->
                    Column(
                        modifier = metadataModifier,
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
                    ) {
                        Text(
                            text = video.title,
                            style = if (isSecondary) {
                                MaterialTheme.typography.titleSmall
                            } else {
                                MaterialTheme.typography.titleSmall
                            },
                            fontWeight = if (isSecondary) FontWeight.SemiBold else FontWeight.SemiBold,
                            color = colorScheme.onSurface,
                            maxLines = if (largeText) Int.MAX_VALUE else 2,
                            overflow = TextOverflow.Ellipsis,
                        )
                        Text(
                            text = videoHubLibraryMetaLineText(
                                video = video,
                                isAdmin = isAdmin,
                                presentation = presentation,
                            ),
                            style = if (isSecondary) {
                                MaterialTheme.typography.labelSmall
                            } else {
                                MaterialTheme.typography.labelMedium
                            },
                            color = colorScheme.onSurfaceVariant,
                            maxLines = if (largeText) Int.MAX_VALUE else 2,
                            overflow = TextOverflow.Ellipsis,
                        )
                        if (isAdmin && video.fileName.isNotBlank() && isSecondary) {
                            Text(
                                text = video.fileName,
                                style = MaterialTheme.typography.labelSmall,
                                color = colorScheme.onSurfaceVariant,
                                maxLines = if (largeText) Int.MAX_VALUE else 1,
                            )
                        }
                        if (video.notes.isNotBlank() && isSecondary) {
                            Text(
                                text = video.notes,
                                style = MaterialTheme.typography.labelSmall,
                                color = colorScheme.onSurfaceVariant,
                                maxLines = if (largeText) Int.MAX_VALUE else 1,
                                overflow = TextOverflow.Ellipsis,
                            )
                        }
                    }
                }
                if (largeText) {
                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                        thumbnail()
                        metadata(Modifier.fillMaxWidth())
                    }
                } else {
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                        verticalAlignment = Alignment.Top,
                    ) {
                        thumbnail()
                        metadata(Modifier.weight(1f))
                    }
                }
            } else {
                Text(
                    text = videoHubLibraryMetaLineText(
                        video = video,
                        isAdmin = isAdmin,
                        presentation = presentation,
                    ),
                    style = MaterialTheme.typography.labelSmall,
                    color = colorScheme.onSurface.copy(
                        alpha = if (isAdmin) 0.6f else 0.55f,
                    ),
                    maxLines = 1,
                )
                if (isAdmin && video.fileName.isNotBlank()) {
                    Text(
                        text = video.fileName,
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.48f),
                        maxLines = 1,
                    )
                }
                if (isAdmin && video.notes.isNotBlank()) {
                    Text(
                        text = video.notes,
                        style = MaterialTheme.typography.labelSmall,
                        color = colorScheme.onSurface.copy(alpha = 0.5f),
                        maxLines = 1,
                    )
                }
            }

            if (!catalog && !isFeatured) {
                val hintText = when {
                    isSecondary && isAdmin -> stringResource(R.string.video_row_hint_secondary_admin)
                    isSecondary -> stringResource(R.string.video_row_hint_secondary_user)
                    else -> videoLibraryInteractionHintText(
                        video = video,
                        isAdmin = isAdmin,
                        isSelected = isSelected,
                    )
                }
                Text(
                    text = hintText,
                    style = MaterialTheme.typography.labelSmall,
                    color = colorScheme.onSurfaceVariant,
                    maxLines = if (largeText) Int.MAX_VALUE else 2,
                    overflow = TextOverflow.Ellipsis,
                )
            }

            if (isAdmin) {
                if (video.supportsInlinePlayback) {
                    BrandActionButton(
                        text = when {
                            isSelected && video.usesEmbeddedPreview -> stringResource(R.string.video_btn_active_in_preview)
                            isSelected -> stringResource(R.string.video_btn_active_in_player)
                            video.usesEmbeddedPreview -> stringResource(R.string.video_btn_load_in_preview)
                            else -> stringResource(R.string.video_btn_load_in_player)
                        },
                        onClick = onSelect,
                        accent = providerAccent,
                        modifier = Modifier.fillMaxWidth(),
                    )
                } else if (video.openUrl.isNotBlank()) {
                    BrandActionButton(
                        text = if (video.isYouTubeSource) {
                            stringResource(R.string.video_youtube_play_in_app)
                        } else {
                            video.originalActionLabel
                        },
                        onClick = onOpenOriginal,
                        accent = providerAccent,
                        modifier = Modifier.fillMaxWidth(),
                        filled = false,
                    )
                }

                val managementActions: @Composable (Modifier, Modifier) -> Unit = { homeModifier, editModifier ->
                    BrandActionButton(
                        text = if (video.isHomeFeatured) {
                            stringResource(R.string.video_btn_home_on)
                        } else {
                            stringResource(R.string.video_btn_home_add)
                        },
                        onClick = onToggleHomeFeatured,
                        accent = colorScheme.primary,
                        modifier = homeModifier.heightIn(min = 48.dp),
                        icon = Icons.Default.Home,
                        filled = false,
                    )

                    BrandActionButton(
                        text = stringResource(R.string.video_action_edit),
                        onClick = onEdit,
                        accent = colorScheme.primary,
                        modifier = editModifier.heightIn(min = 48.dp),
                        icon = Icons.Default.Sync,
                        filled = false,
                    )
                }
                if (largeText) {
                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                        managementActions(Modifier.fillMaxWidth(), Modifier.fillMaxWidth())
                    }
                } else {
                    Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                        managementActions(Modifier.weight(1f), Modifier.weight(1f))
                    }
                }

                Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                    BrandActionButton(
                        text = stringResource(R.string.video_action_delete),
                        onClick = onDelete,
                        accent = MaterialTheme.colorScheme.error,
                        modifier = Modifier.fillMaxWidth(),
                        icon = Icons.Default.Delete,
                        filled = false,
                    )
                }
            } else {
                if (video.supportsInlinePlayback) {
                    BrandActionButton(
                        text = videoHubInlineCompactActionLabelText(video),
                        onClick = onOpenReel,
                        accent = providerAccent,
                        modifier = Modifier.fillMaxWidth(),
                    )
                } else if (video.opensOriginalInApp) {
                    BrandActionButton(
                        text = if (video.isYouTubeSource) {
                            stringResource(R.string.video_youtube_play_in_app)
                        } else {
                            video.originalActionLabel
                        },
                        onClick = onOpenOriginal,
                        accent = providerAccent,
                        modifier = Modifier.fillMaxWidth(),
                        filled = false,
                    )
                }
            }
        }
    }
}

@Composable
@ReadOnlyComposable
private fun videoLibraryInteractionHintText(
    video: VideoHubItem,
    isAdmin: Boolean,
    isSelected: Boolean,
): String {
    if (isAdmin) {
        if (video.isPlayable) {
            return if (isSelected) {
                stringResource(R.string.video_row_hint_admin_selected)
            } else {
                stringResource(R.string.video_row_hint_admin_tap)
            }
        }
        if (video.supportsInlinePlayback) {
            return stringResource(R.string.video_row_hint_inline_reel)
        }
        if (video.opensOriginalInApp) {
            return stringResource(R.string.video_row_hint_original_in_app)
        }
        return stringResource(R.string.video_row_hint_external_only)
    }

    if (video.supportsInlinePlayback) {
        return stringResource(R.string.video_row_hint_user_inline)
    }
    if (video.opensOriginalInApp) {
        return stringResource(R.string.video_row_hint_user_original_in_app)
    }
    return stringResource(R.string.video_row_hint_user_external)
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun VideoReelViewerDialog(
    videos: List<VideoHubItem>,
    selectedVideoId: String?,
    onSelectVideo: (VideoHubItem) -> Boolean,
    onOpenOriginal: (VideoHubItem) -> Unit,
    onDismiss: () -> Unit,
    heroId: String? = null,
    heroRegistry: SkydownHeroRegistry? = null,
    checkpoint: com.nash.skyos.ui.model.NativeVideoPlaybackCheckpoint,
) {
    val context = LocalContext.current
    val mediaContext = remember(context) { context.mediaAttributionContext() }
    val reelPlayer = remember(mediaContext) {
        com.nash.skyos.data.createSkydownMediaPlayer(mediaContext, com.nash.skyos.data.SkydownMediaAudio.Video).apply {
            playWhenReady = false
        }
    }
    val boundGeneration = remember(reelPlayer) { com.nash.skyos.data.AppSessionStore.sessionGeneration.value }
    val reelPlayerAlive = remember(reelPlayer) { java.util.concurrent.atomic.AtomicBoolean(true) }
    val generation by com.nash.skyos.data.AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()
    val position = remember(reelPlayer, checkpoint) { com.nash.skyos.ui.model.NativeVideoPlaybackSession(checkpoint,
        com.nash.skyos.data.music.AndroidNativeVideoPositionSource(reelPlayer)) { com.nash.skyos.data.AppSessionStore.sessionGeneration.value } }
    val dismissWithCheckpoint: () -> Unit = { position.capture(); onDismiss() }
    val heroStage = rememberSkydownHeroStageState(heroId, heroRegistry, onClosed = dismissWithCheckpoint)
    val closeWithHero: () -> Unit = heroStage::close
    androidx.lifecycle.compose.LifecycleEventEffect(androidx.lifecycle.Lifecycle.Event.ON_PAUSE) {
        if (reelPlayerAlive.get()) { position.capture(); reelPlayer.pause() }
    }
    val reelTitlePreview = stringResource(R.string.video_reel_title_preview)
    val reelTitleReel = stringResource(R.string.video_reel_title_reel)
    val reelTitleVideo = stringResource(R.string.video_reel_title_video)
    val initialPage = remember(videos, selectedVideoId) {
        videos.indexOfFirst { it.id == selectedVideoId }.takeIf { it >= 0 } ?: 0
    }
    val pagerState = rememberPagerState(
        initialPage = initialPage,
        pageCount = { videos.size.coerceAtLeast(1) },
    )
    val coroutineScope = rememberCoroutineScope()
    val reduceMotion = rememberSkydownReduceMotion()
    var isTransitioning by remember { mutableStateOf(true) }
    var isVideoPlaying by remember { mutableStateOf(false) }
    var initialRequestConsumed by rememberSaveable { mutableStateOf(false) }
    var preparedThisInstance by remember { mutableStateOf(false) }
    LaunchedEffect(generation, reelPlayer) {
        if (boundGeneration != com.nash.skyos.data.AppSessionStore.sessionGeneration.value) {
            position.close(); reelPlayer.pause(); isVideoPlaying = false
        }
    }
    val currentVideo = videos.getOrNull(pagerState.currentPage)
    val currentReelVideo by androidx.compose.runtime.rememberUpdatedState(currentVideo)
    fun ownsCurrentReelItem(): Boolean {
        if (!reelPlayerAlive.get()) return false
        val video = currentReelVideo ?: return false
        return boundGeneration == com.nash.skyos.data.AppSessionStore.sessionGeneration.value &&
            reelPlayer.currentMediaItem?.mediaId == video.id &&
            reelPlayer.currentMediaItem?.localConfiguration?.uri?.toString() == video.nativePlaybackUrl
    }
    fun reelPlaybackRequested(): Boolean = reelPlayer.playWhenReady && reelPlayer.playerError == null &&
        reelPlayer.playbackState in setOf(Player.STATE_BUFFERING, Player.STATE_READY)
    val currentVideoSupportsPlayback =
        generation == boundGeneration && currentVideo != null && !currentVideo.usesEmbeddedPreview && currentVideo.nativePlaybackUrl.isNotBlank()
    val reelContextIsCurrent: () -> Boolean = {
        reelPlayerAlive.get() && boundGeneration == com.nash.skyos.data.AppSessionStore.sessionGeneration.value &&
            currentVideo != null && reelPlayer.currentMediaItem?.mediaId == currentVideo.id &&
            reelPlayer.currentMediaItem?.localConfiguration?.uri?.toString() == currentVideo.nativePlaybackUrl
    }
    com.nash.skyos.ui.component.NativeVideoInterruptionLifecycle(reelPlayer,
        ownerKey = Triple(boundGeneration, currentVideo?.id, currentVideo?.nativePlaybackUrl), isCurrent = reelContextIsCurrent) { position.capture() }
    com.nash.skyos.ui.component.NativeVideoMediaOwnershipLifecycle(reelPlayer,
        ownerKey = Triple(boundGeneration, currentVideo?.id, currentVideo?.nativePlaybackUrl),
        isCurrent = reelContextIsCurrent, capture = { position.capture() }, isMediaVisible = currentVideoSupportsPlayback)

    LaunchedEffect(currentVideo?.id, currentVideo?.nativePlaybackUrl, currentVideo?.inlineEmbedUrl) {
        position.capture()
        val video = videos.getOrNull(pagerState.currentPage)
        if (boundGeneration != com.nash.skyos.data.AppSessionStore.sessionGeneration.value || video == null || !onSelectVideo(video)) {
            reelPlayer.stop()
            reelPlayer.clearMediaItems()
            isVideoPlaying = false
            return@LaunchedEffect
        }
        isTransitioning = true
        val shouldPlay = preparedThisInstance || !initialRequestConsumed
        initialRequestConsumed = true; preparedThisInstance = true
        val url = video.nativePlaybackUrl
        if (video.usesEmbeddedPreview || url.isNullOrBlank()) {
            checkpoint.invalidate()
            reelPlayer.stop()
            reelPlayer.clearMediaItems()
            isVideoPlaying = false
        } else {
            val start = position.activate(video.id, url) ?: return@LaunchedEffect
            reelPlayer.setMediaItem(MediaItem.Builder().setMediaId(video.id).setUri(url).build(), start)
            reelPlayer.prepare()
            if (shouldPlay) reelPlayer.play() else reelPlayer.pause()
            isVideoPlaying = reelPlaybackRequested()
        }
        delay(if (reduceMotion) 0 else 220)
        isTransitioning = false
    }

    DisposableEffect(reelPlayer) {
        val listener = object : Player.Listener {
            override fun onIsPlayingChanged(isPlaying: Boolean) {
                if (ownsCurrentReelItem() && isPlaying == reelPlayer.isPlaying) isVideoPlaying = reelPlaybackRequested()
            }

            override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) {
                if (ownsCurrentReelItem() && playWhenReady == reelPlayer.playWhenReady) isVideoPlaying = reelPlaybackRequested()
            }

            override fun onPlaybackStateChanged(playbackState: Int) {
                if (ownsCurrentReelItem() && playbackState == reelPlayer.playbackState) {
                    isVideoPlaying = reelPlaybackRequested()
                }
            }
        }
        reelPlayer.addListener(listener)
        onDispose {
            position.close()
            reelPlayerAlive.set(false)
            reelPlayer.removeListener(listener)
            reelPlayer.release()
        }
    }

    Dialog(
        onDismissRequest = closeWithHero,
        properties = DialogProperties(usePlatformDefaultWidth = false),
    ) {
        SkydownHeroStage(heroStage, dragToDismiss = false) {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .testTag("video.reel.viewer.root")
                    .background(androidx.compose.ui.graphics.Color.Black),
            ) {
                VerticalPager(
                    state = pagerState,
                    modifier = Modifier.fillMaxSize(),
                ) { page ->
                    val video = videos.getOrNull(page)
                    Box(
                        modifier = Modifier.fillMaxSize(),
                        contentAlignment = Alignment.BottomStart,
                    ) {
                        if (video != null && page == pagerState.currentPage && video.usesEmbeddedPreview) {
                            ExternalVideoWebPlayer(
                                url = video.inlineEmbedUrl,
                                modifier = Modifier.fillMaxSize(),
                            )
                        } else if (video != null && page == pagerState.currentPage && video.nativePlaybackUrl.isNotBlank()) {
                            AndroidView(
                                modifier = Modifier.fillMaxSize(),
                                factory = { playerContext ->
                                    PlayerView(playerContext).apply {
                                        useController = false
                                        this.player = reelPlayer
                                    }
                                },
                                update = { view ->
                                    view.player = reelPlayer
                                },
                            )
                        } else {
                            Box(
                                modifier = Modifier
                                    .fillMaxSize()
                                    .background(
                                        Brush.verticalGradient(
                                            colors = listOf(
                                                MaterialTheme.colorScheme.surface.copy(alpha = 0.16f),
                                                MaterialTheme.colorScheme.primary.copy(alpha = 0.22f),
                                                androidx.compose.ui.graphics.Color.Black,
                                            ),
                                        ),
                                    ),
                                contentAlignment = Alignment.Center,
                            ) {
                                Column(
                                    horizontalAlignment = Alignment.CenterHorizontally,
                                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                                ) {
                                    Icon(
                                        imageVector = Icons.Default.PlayArrow,
                                        contentDescription = null,
                                        modifier = Modifier.size(56.dp),
                                        tint = MaterialTheme.colorScheme.onPrimary,
                                    )
                                    if (video != null) {
                                        Text(
                                            text = video.title,
                                            style = com.nash.skyos.ui.theme.SkydownCardTitleTextStyle,
                                            fontWeight = FontWeight.Bold,
                                            color = MaterialTheme.colorScheme.onPrimary,
                                        )
                                    }
                                }
                            }
                        }

                        Box(
                            modifier = Modifier
                                .fillMaxSize()
                                .background(
                                    Brush.verticalGradient(
                                        colors = listOf(
                                            androidx.compose.ui.graphics.Color.Transparent,
                                            androidx.compose.ui.graphics.Color.Black.copy(alpha = 0.20f),
                                            androidx.compose.ui.graphics.Color.Black.copy(alpha = 0.84f),
                                        ),
                                    ),
                                ),
                        )

                        video?.let {
                            Column(
                                modifier = Modifier
                                    .align(Alignment.BottomStart)
                                    .padding(start = 22.dp, end = 90.dp, bottom = 30.dp),
                                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                            ) {
                                Text(
                                    text = it.projectName.uppercase(),
                                    style = MaterialTheme.typography.labelMedium,
                                    color = MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.66f),
                                )
                                Text(
                                    text = it.title,
                                    style = com.nash.skyos.ui.theme.SkydownCardTitleTextStyle,
                                    fontWeight = FontWeight.SemiBold,
                                    color = MaterialTheme.colorScheme.onPrimary,
                                    maxLines = 2,
                                    overflow = TextOverflow.Ellipsis,
                                )
                                if (it.notes.isNotBlank()) {
                                    Text(
                                        text = it.notes,
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.72f),
                                        maxLines = 3,
                                        overflow = TextOverflow.Ellipsis,
                                    )
                                }
                                if (it.opensOriginalInApp && !it.supportsInlinePlayback) {
                                    BrandActionButton(
                                        text = it.directOpenActionLabel,
                                        onClick = { position.capture(); onOpenOriginal(it) },
                                        accent = MaterialTheme.colorScheme.onPrimary,
                                        modifier = Modifier.fillMaxWidth(),
                                        icon = Icons.Default.Language,
                                        filled = false,
                                        compact = true,
                                    )
                                }
                            }
                        }
                    }
                }

                if (videos.size > 1) {
                    Column(
                        modifier = Modifier
                            .align(Alignment.CenterEnd)
                            .padding(end = 14.dp)
                            .background(
                                color = androidx.compose.ui.graphics.Color.Black.copy(alpha = 0.30f),
                                shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                            )
                            .padding(horizontal = 6.dp, vertical = 10.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                    ) {
                        videos.forEachIndexed { index, _ ->
                            val isActive = index == pagerState.currentPage
                            Box(
                                modifier = Modifier
                                    .size(width = 4.dp, height = if (isActive) 28.dp else 9.dp)
                                    .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
                                    .background(
                                        androidx.compose.ui.graphics.Color.White.copy(
                                            alpha = if (isActive) 0.96f else 0.34f,
                                        ),
                                    ),
                            )
                        }
                    }
                }

                Row(
                    modifier = Modifier
                        .align(Alignment.TopCenter)
                        .fillMaxWidth()
                        .statusBarsPadding()
                        .padding(horizontal = 18.dp, vertical = 18.dp),
                    verticalAlignment = Alignment.Top,
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = videos
                                .getOrNull(pagerState.currentPage)
                                ?.let { video ->
                                    if (video.usesEmbeddedPreview) reelTitlePreview else reelTitleReel
                                }
                                ?: reelTitleVideo,
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.SemiBold,
                            color = MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.92f),
                        )
                        Text(
                            text = stringResource(
                                R.string.video_reel_page_of,
                                pagerState.currentPage + 1,
                                videos.size,
                            ),
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.70f),
                        )
                        if (videos.size > 1) {
                            Text(
                                text = stringResource(R.string.video_reel_swipe_hint),
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.58f),
                            )
                        }
                    }

                    SkydownFullscreenChromeIconButton(
                        imageVector = Icons.Default.Close,
                        contentDescription = stringResource(R.string.video_cd_close_video),
                        onClick = closeWithHero,
                    )
                }

                Box(
                    modifier = Modifier
                        .align(Alignment.BottomEnd)
                        .navigationBarsPadding()
                        .padding(end = 18.dp, bottom = 82.dp),
                ) {
                    SkydownFullscreenVideoControlBar(
                        isPlaying = isVideoPlaying,
                        playbackControlsEnabled = currentVideoSupportsPlayback,
                        showsClipNavigation = videos.size > 1,
                        canGoToPreviousClip = pagerState.currentPage > 0,
                        canGoToNextClip = pagerState.currentPage < videos.lastIndex,
                        onPreviousClip = {
                            val targetPage = (pagerState.currentPage - 1).coerceAtLeast(0)
                            coroutineScope.launch {
                                if (reduceMotion) {
                                    pagerState.scrollToPage(targetPage)
                                } else {
                                    pagerState.animateScrollToPage(targetPage)
                                }
                            }
                        },
                        onRewind = { reelPlayer.seekByAppOffset(-10_000L) },
                        onPlayPause = {
                            if (currentVideoSupportsPlayback && ownsCurrentReelItem()) {
                                if (reelPlayer.playWhenReady) {
                                    reelPlayer.pause()
                                } else {
                                    reelPlayer.play()
                                }
                                isVideoPlaying = reelPlaybackRequested()
                            }
                        },
                        onForward = { reelPlayer.seekByAppOffset(10_000L) },
                        onNextClip = {
                            val targetPage = (pagerState.currentPage + 1).coerceAtMost(videos.lastIndex)
                            coroutineScope.launch {
                                if (reduceMotion) {
                                    pagerState.scrollToPage(targetPage)
                                } else {
                                    pagerState.animateScrollToPage(targetPage)
                                }
                            }
                        },
                        onClose = closeWithHero,
                    )
                }

                AnimatedVisibility(
                    visible = isTransitioning,
                    modifier = Modifier.align(Alignment.Center),
                    enter = fadeIn(
                        animationSpec = if (reduceMotion) {
                            snap()
                        } else {
                            tween(
                                durationMillis = SkydownMotionTokens.statusEnterDurationMillis,
                                easing = SkydownStandardEasing,
                            )
                        },
                    ),
                ) {
                    Row(
                        modifier = Modifier
                            .clip(RoundedCornerShape(SkydownUiTokens.compactRadius))
                            .background(androidx.compose.ui.graphics.Color.Black.copy(alpha = 0.48f))
                            .padding(horizontal = 14.dp, vertical = 10.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                    ) {
                        SkydownPremiumCircularProgress(
                            modifier = Modifier.size(16.dp),
                            accent = MaterialTheme.colorScheme.onPrimary,
                            strokeWidth = 2.dp,
                        )
                        Text(
                            text = stringResource(R.string.video_reel_preparing),
                            style = MaterialTheme.typography.labelLarge,
                            color = MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.90f),
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun videoHubProviderAccent(video: VideoHubItem): Color {
    return when {
        video.usesEmbeddedPreview -> MaterialTheme.colorScheme.skydownYoutube()
        video.providerBadge.equals("Drive", ignoreCase = true) -> MaterialTheme.colorScheme.skydownAccent()
        video.providerBadge.equals("MEGA", ignoreCase = true) -> MaterialTheme.colorScheme.skydownAccentHighlight()
        else -> MaterialTheme.colorScheme.skydownAccentMystic()
    }
}

@Composable
@ReadOnlyComposable
private fun videoHubInlineCompactActionLabelText(video: VideoHubItem): String {
    return if (video.usesEmbeddedPreview) {
        stringResource(R.string.video_inline_in_preview)
    } else {
        stringResource(R.string.video_inline_in_video)
    }
}

@Composable
private fun VideoHubImageViewerDialog(
    imageUrl: String,
    onDismiss: () -> Unit,
) {
    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false),
    ) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(MaterialTheme.colorScheme.scrim.copy(alpha = 0.94f)),
        ) {
            AsyncImage(
                model = imageUrl,
                contentDescription = null,
                modifier = Modifier
                    .fillMaxSize()
                    .padding(horizontal = 16.dp, vertical = 48.dp),
                contentScale = ContentScale.Fit,
            )

            Row(
                modifier = Modifier
                    .align(Alignment.TopCenter)
                    .fillMaxWidth()
                    .statusBarsPadding()
                    .padding(horizontal = 18.dp, vertical = 18.dp),
                verticalAlignment = Alignment.Top,
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
            ) {
                Text(
                    text = stringResource(R.string.video_image_preview_title),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onPrimary,
                    modifier = Modifier.weight(1f),
                )

                BrandActionButton(
                    text = stringResource(R.string.common_close),
                    onClick = onDismiss,
                    accent = MaterialTheme.colorScheme.onPrimary,
                    icon = Icons.Default.Close,
                    filled = false,
                    compact = true,
                )
            }
        }
    }
}

@Composable
private fun VideoPill(
    text: String,
    isActive: Boolean,
    onClick: (() -> Unit)? = null,
) {
    BrandStatusChip(
        text = text,
        accent = MaterialTheme.colorScheme.skydownAccentHighlight(),
        isActive = isActive,
        onClick = onClick,
    )
}

private fun formatVideoDate(timestamp: Long): String {
    return SimpleDateFormat("dd.MM.yyyy", Locale.getDefault()).format(Date(timestamp))
}

private sealed interface VideoConfigImageTarget {
    data class Equipment(val itemId: String) : VideoConfigImageTarget
    data class Collaboration(val itemId: String) : VideoConfigImageTarget
}
