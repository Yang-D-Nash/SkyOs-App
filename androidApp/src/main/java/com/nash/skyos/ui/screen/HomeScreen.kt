package com.nash.skyos.ui.screen
import com.nash.skyos.ui.component.rememberSkydownSheetState
import androidx.compose.ui.draw.shadow
import com.skydown.shared.model.isPlatformOwner

import android.app.Application
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.util.Log
import android.widget.Toast
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.shrinkVertically
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.background
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.imePadding
import androidx.compose.ui.platform.LocalWindowInfo
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Schedule
import androidx.compose.material.icons.filled.EditNote
import androidx.compose.material.icons.filled.ChatBubbleOutline
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.Groups
import androidx.compose.material.icons.filled.Movie
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.PhotoCamera
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.outlined.Delete
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.DatePicker
import androidx.compose.material3.DatePickerDialog
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.TimePicker
import androidx.compose.material3.TimePickerDialog
import androidx.compose.material3.rememberDatePickerState
import androidx.compose.material3.rememberTimePickerState
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.ui.unit.sp
import androidx.compose.material3.TopAppBar
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.key
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.draw.clip
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.viewinterop.AndroidView
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.animation.core.FiniteAnimationSpec
import androidx.compose.animation.core.snap
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.functions.FirebaseFunctions
import org.json.JSONArray
import org.json.JSONObject
import java.text.DateFormat
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import com.nash.skyos.R
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.data.callWithAppCheckRetry
import com.nash.skyos.data.mediaAttributionContext
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.ui.PlayerView
import com.nash.skyos.ui.component.skydownPanelSurface
import com.nash.skyos.ui.component.openTrackInSpotify
import coil3.compose.AsyncImage
import com.nash.skyos.ui.component.AppTopBarSessionActions
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.BrandPreviewFrame
import com.nash.skyos.ui.component.BrandStatusChip
import com.nash.skyos.ui.component.ExternalVideoWebPlayer
import com.nash.skyos.ui.component.OriginalVideoViewerDialog
import com.nash.skyos.ui.component.SkydownHeroRegistry
import com.nash.skyos.ui.component.SkydownHeroSourceId
import com.nash.skyos.ui.component.skydownHeroSource
import com.nash.skyos.ui.component.SkydownHapticKind
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownMotionTokens
import com.nash.skyos.ui.component.SkydownPremiumCircularProgress
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownPremiumInlineSurface
import com.nash.skyos.ui.component.SkydownPremiumLinkSurface
import com.nash.skyos.ui.component.SkydownPremiumSheetDragHandle
import com.nash.skyos.ui.component.SkydownPremiumSwitch
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.skydownExitTween
import com.nash.skyos.ui.component.skydownTween
import com.nash.skyos.ui.component.SkydownTopBarTitle
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.performSkydownHaptic
import com.nash.skyos.ui.component.rememberSkydownScreenSectionSpacing
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.skydownPremiumSheetContainerColor
import com.nash.skyos.ui.component.skydownPremiumSheetContentColor
import com.nash.skyos.ui.component.skydownPremiumSheetScrimColor
import com.nash.skyos.ui.component.skydownPremiumSheetShape
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.model.FeaturedVideoHighlight
import com.nash.skyos.ui.model.HomeUiState
import com.nash.skyos.ui.theme.InstagramOrange
import com.nash.skyos.ui.theme.SpotifyGreen
import com.nash.skyos.ui.theme.skydownAccent
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownSpotify
import com.nash.skyos.ui.viewmodel.HomeViewModel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen(
    onOpenCart: () -> Unit = {},
    onOpenShop: (() -> Unit)? = null,
    onOpenProfile: () -> Unit = {},
    onOpenSettings: () -> Unit = {},
    onOpenChats: (() -> Unit)? = null,
    onGuestSignIn: (() -> Unit)? = null,
    onOpenWorkflow: (() -> Unit)? = null,
    onOpenWorkflowWithPrompt: ((String) -> Unit)? = null,
    onOpenArtistPage: ((String) -> Unit)? = null,
    onOpenMusicForArtist: ((String) -> Unit)? = null,
    onOpenMusic: (() -> Unit)? = null,
    onOpenVideos: (() -> Unit)? = null,
    deferHeroPhoto: Boolean = false,
    coWriterEntry: com.nash.skyos.ui.model.CoWriterHomeEntry = com.nash.skyos.ui.model.CoWriterHomeEntry.Hidden,
    onOpenCoWriter: () -> Unit = {},
) {
    val app = LocalContext.current.applicationContext as Application
    val viewModel: HomeViewModel = viewModel(
        factory = remember(app) { HomeViewModel.provideFactory(app) },
    )
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val currentUser by AppContainer.currentUser.collectAsStateWithLifecycle()
    val ownerSessionGeneration by com.nash.skyos.data.AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()
    val homeProductivitySheetRequest by AppContainer.homeProductivitySheetRequest.collectAsStateWithLifecycle()
    val screenHeaderSettings by AppContainer.screenHeaderSettingsRepository.settings.collectAsStateWithLifecycle()
    val artistPages by ArtistPagesStore.pages.collectAsStateWithLifecycle()
    var activeDestination by rememberSaveable { mutableStateOf<String?>(null) }
    var selectedVideoHubId by rememberSaveable { mutableStateOf<String?>(null) }
    // Keep Home's position while the existing in-Home media destination is shown.
    val listState = rememberLazyListState()
    var homeVideoSelected by rememberSaveable { mutableStateOf(false) }

    if (activeDestination == homeDestinationNicmaProducer) {
        NicmaProducerScreen(
            onBack = { activeDestination = null },
        )
        return
    }

    if (activeDestination == homeDestinationVideoHub) {
        VideoHubScreen(
            onBack = {
                activeDestination = null
                selectedVideoHubId = null
            },
            initialSelectedVideoId = selectedVideoHubId,
            autoplayInitialSelection = true,
        )
        return
    }

    val context = LocalContext.current
    val founderBriefingErrorLogin = stringResource(R.string.home_owner_briefing_error_login)
    val founderBriefingErrorUnavailable = stringResource(R.string.home_owner_briefing_error_unavailable)
    val founderBriefingTitlePrivate = stringResource(R.string.home_owner_briefing_title_private)
    val founderBriefingTitleGroup = stringResource(R.string.home_owner_briefing_title_group)
    val founderBriefingErrorEmpty = stringResource(R.string.home_owner_briefing_error_empty)
    val founderBriefingEmptyBody = stringResource(R.string.home_owner_briefing_empty_body)
    val founderBriefingSuccess = stringResource(R.string.home_owner_briefing_success)
    val founderBriefingCopyLabel = stringResource(R.string.home_owner_briefing_copy_label)
    val agentFeedbackCopied = stringResource(R.string.agent_feedback_copied)
    val view = LocalView.current
    val focusManager = LocalFocusManager.current
    val keyboardController = LocalSoftwareKeyboardController.current
    val mediaContext = remember(context) { context.mediaAttributionContext() }
    var inAppOriginalVideoUrl by rememberSaveable { mutableStateOf<String?>(null) }
    val homeHeroRegistry = remember { SkydownHeroRegistry() }
    val defaultOriginalVideoTitle = stringResource(R.string.video_label_original)
    var inAppOriginalVideoTitle by rememberSaveable { mutableStateOf(defaultOriginalVideoTitle) }
    val musicPreview = com.nash.skyos.ui.component.rememberMusicPreviewSession()
    val previewState by musicPreview.state.collectAsStateWithLifecycle()
    val videoPlayer = remember(mediaContext, ownerSessionGeneration) {
        com.nash.skyos.data.createSkydownMediaPlayer(mediaContext, com.nash.skyos.data.SkydownMediaAudio.Video).apply {
            playWhenReady = false
        }
    }
    val boundVideoEpoch = remember(videoPlayer) { com.nash.skyos.data.AppSessionStore.sessionGeneration.value }
    var currentVideoId by rememberSaveable { mutableStateOf<String?>(null) }
    val featuredVideoID = uiState.featuredVideo?.id
    val featuredVideoSource = uiState.featuredVideo?.nativePlaybackUrl.orEmpty()
    val currentFeaturedVideo by rememberUpdatedState(uiState.featuredVideo)
    fun ownsHomeVideoItem(): Boolean {
        val featured = currentFeaturedVideo ?: return false
        return boundVideoEpoch == com.nash.skyos.data.AppSessionStore.sessionGeneration.value &&
            videoPlayer.currentMediaItem?.mediaId == featured.id &&
            videoPlayer.currentMediaItem?.localConfiguration?.uri?.toString() == featured.nativePlaybackUrl
    }
    fun homeVideoPlaybackRequested(): Boolean = videoPlayer.playWhenReady && videoPlayer.playerError == null &&
        videoPlayer.playbackState in setOf(Player.STATE_BUFFERING, Player.STATE_READY)
    val homeVideoOwnerCurrent: () -> Boolean = {
        boundVideoEpoch == com.nash.skyos.data.AppSessionStore.sessionGeneration.value && featuredVideoID != null &&
            videoPlayer.currentMediaItem?.mediaId == featuredVideoID &&
            videoPlayer.currentMediaItem?.localConfiguration?.uri?.toString() == featuredVideoSource
    }
    com.nash.skyos.ui.component.NativeVideoMediaOwnershipLifecycle(videoPlayer,
        ownerKey = Triple(boundVideoEpoch, featuredVideoID, featuredVideoSource),
        isCurrent = homeVideoOwnerCurrent, capture = {}, isMediaVisible = homeVideoSelected && inAppOriginalVideoUrl == null)
    com.nash.skyos.ui.component.NativeVideoInterruptionLifecycle(videoPlayer,
        ownerKey = Triple(boundVideoEpoch, featuredVideoID, featuredVideoSource),
        isCurrent = homeVideoOwnerCurrent, capture = {})
    androidx.lifecycle.compose.LifecycleEventEffect(androidx.lifecycle.Lifecycle.Event.ON_PAUSE) {
        videoPlayer.pause(); currentVideoId = null
    }
    val coroutineScope = rememberCoroutineScope()
    val reduceMotion = rememberSkydownReduceMotion()
    val scrollHomeToMediaCluster: () -> Unit = {
        coroutineScope.launch {
            if (reduceMotion) {
                listState.scrollToItem(homeMediaClusterSectionIndex)
            } else {
                listState.animateScrollToItem(homeMediaClusterSectionIndex)
            }
        }
    }
    val openMusicDestination: () -> Unit = {
        if (onOpenMusic != null) {
            videoPlayer.pause()
            currentVideoId = null
            onOpenMusic()
        } else {
            videoPlayer.pause()
            currentVideoId = null
            homeVideoSelected = false
            scrollHomeToMediaCluster()
        }
    }
    val openVideoDestination: () -> Unit = {
        if (onOpenVideos != null) {
            musicPreview.pause()
            videoPlayer.pause()
            currentVideoId = null
            onOpenVideos()
        } else {
            musicPreview.pause()
            homeVideoSelected = true
            scrollHomeToMediaCluster()
        }
    }

    DisposableEffect(videoPlayer) {
        var listening = true
        val listener = object : Player.Listener {
            override fun onIsPlayingChanged(isPlaying: Boolean) {
                if (listening && ownsHomeVideoItem() && isPlaying == videoPlayer.isPlaying) {
                    currentVideoId = currentFeaturedVideo?.id?.takeIf { homeVideoPlaybackRequested() }
                }
            }
            override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) {
                if (listening && ownsHomeVideoItem() && playWhenReady == videoPlayer.playWhenReady) {
                    currentVideoId = currentFeaturedVideo?.id?.takeIf { homeVideoPlaybackRequested() }
                }
            }
            override fun onPlaybackStateChanged(playbackState: Int) {
                if (!listening || !ownsHomeVideoItem() || playbackState != videoPlayer.playbackState) return
                currentVideoId = currentFeaturedVideo?.id?.takeIf { homeVideoPlaybackRequested() }
                if (playbackState == Player.STATE_ENDED) {
                    videoPlayer.pause()
                    videoPlayer.seekTo(0)
                    currentVideoId = null
                }
            }
        }
        videoPlayer.addListener(listener)

        onDispose {
            listening = false
            videoPlayer.removeListener(listener)
            videoPlayer.release()
        }
    }

    LaunchedEffect(videoPlayer, uiState.featuredVideo?.id, uiState.featuredVideo?.nativePlaybackUrl) {
        val featuredVideo = uiState.featuredVideo
        if (featuredVideo == null || featuredVideo.nativePlaybackUrl.isBlank()) {
            videoPlayer.stop()
            videoPlayer.clearMediaItems()
            currentVideoId = null
        } else {
            videoPlayer.setMediaItem(MediaItem.Builder().setMediaId(featuredVideo.id).setUri(featuredVideo.nativePlaybackUrl).build())
            videoPlayer.prepare()
            videoPlayer.pause()
            currentVideoId = null
        }
    }

    val activeSignalCount = homeTrackedSignalCount(uiState)
    val featuredHomeTrack = uiState.featuredTrack
    val featuredArtistPageName = featuredHomeTrack?.artistName?.trim()?.takeIf { it.isNotEmpty() }?.let { credit ->
        com.nash.skyos.data.ArtistPageCatalog.resolve(artistPages, credit)?.artistName
    }
    val openFeaturedMusicDestination: () -> Unit = {
        // The shared Home action opens the catalog, not an explicit replacement of an audible work.
        if (previewState.track == null) featuredHomeTrack?.let { musicPreview.select(it, featuredArtistPageName) }
        if (featuredArtistPageName != null && onOpenMusicForArtist != null) {
            videoPlayer.pause()
            currentVideoId = null
            onOpenMusicForArtist(featuredArtistPageName)
        } else {
            openMusicDestination()
        }
    }
    val colorScheme = MaterialTheme.colorScheme
    val homeAccent = colorScheme.skydownAccent()
    val homeSpotifyAccent = colorScheme.skydownSpotify()
    val sectionSpacing = rememberSkydownScreenSectionSpacing()
    var isQuickActionCoolingDown by rememberSaveable { mutableStateOf(false) }
    var activeProductivitySheet by rememberSaveable { mutableStateOf<String?>(null) }
    var reminderTitleDraft by rememberSaveable { mutableStateOf("") }
    var taskTitleDraft by rememberSaveable { mutableStateOf("") }
    var taskDetailDraft by rememberSaveable { mutableStateOf("") }
    var taskUseDue by remember { mutableStateOf(false) }
    var taskDueMillis by remember { mutableLongStateOf(System.currentTimeMillis() + 2 * 3_600_000L) }
    var taskShowDatePicker by remember { mutableStateOf(false) }
    var taskShowTimePicker by remember { mutableStateOf(false) }
    var noteTitleDraft by rememberSaveable { mutableStateOf("") }
    var noteContentDraft by rememberSaveable { mutableStateOf("") }
    var founderBriefingSheet by remember { mutableStateOf<FounderBriefingSheetState?>(null) }
    var founderBriefingModeInFlight by remember { mutableStateOf<FounderBriefingMode?>(null) }
    var founderBriefingFeedbackMessage by rememberSaveable { mutableStateOf<String?>(null) }
    var founderBriefingFeedbackIsError by rememberSaveable { mutableStateOf(false) }
    var founderBriefingRequestToken by remember { mutableStateOf<String?>(null) }
    var workspaceExpanded by remember(currentUser?.id, ownerSessionGeneration) { mutableStateOf(false) }
    var worldExpanded by remember(currentUser?.id, ownerSessionGeneration) { mutableStateOf(false) }
    var artistLinksExpanded by remember(currentUser?.id, ownerSessionGeneration) { mutableStateOf(false) }
    LaunchedEffect(founderBriefingFeedbackMessage) {
        if (!founderBriefingFeedbackMessage.isNullOrBlank()) workspaceExpanded = true
    }
    LaunchedEffect(currentUser?.id, ownerSessionGeneration) { homeVideoSelected = false }
    val workspaceNeedsAttention = uiState.syncPaused || !uiState.recoverableError.isNullOrBlank() ||
        founderBriefingModeInFlight != null || (founderBriefingFeedbackIsError && !founderBriefingFeedbackMessage.isNullOrBlank())
    val reminderCreation by viewModel.reminderCreationState.collectAsStateWithLifecycle()
    val captureState by viewModel.captureState.collectAsStateWithLifecycle()
    var reminderDraftUID by rememberSaveable { mutableStateOf(currentUser?.id) }
    var reminderDraftEpoch by rememberSaveable { mutableLongStateOf(ownerSessionGeneration) }
    val reminderDraftCurrent = reminderDraftUID == currentUser?.id && reminderDraftEpoch == ownerSessionGeneration
    LaunchedEffect(currentUser?.id, ownerSessionGeneration) {
        if (!reminderDraftCurrent) {
            taskTitleDraft = ""
            taskDetailDraft = ""
            taskUseDue = false
            taskDueMillis = System.currentTimeMillis() + 2 * 3_600_000L
            taskShowDatePicker = false
            taskShowTimePicker = false
            noteTitleDraft = ""
            noteContentDraft = ""
            reminderTitleDraft = ""
            if (activeProductivitySheet in listOf("reminder", "task", "note")) activeProductivitySheet = null
            reminderDraftUID = currentUser?.id; reminderDraftEpoch = ownerSessionGeneration
        }
    }
    LaunchedEffect(ownerSessionGeneration, currentUser?.isPlatformOwner) {
        founderBriefingRequestToken = null
        founderBriefingSheet = null; founderBriefingModeInFlight = null
        founderBriefingFeedbackMessage = null; founderBriefingFeedbackIsError = false
    }
    fun openHomeProductivityCapture(sheet: String) {
        if (viewModel.reminderCreationState.value.saving || viewModel.captureState.value.saving) return
        if (isQuickActionCoolingDown) return
        isQuickActionCoolingDown = true
        // Productivity capture is for signed-in users (direct Firestore). Do not gate on AI / workflow
        // — onGuestSignIn is always non-null in SkydownApp, so the old logic sent everyone to login.
        when {
            currentUser == null && onGuestSignIn != null -> onGuestSignIn.invoke()
            else -> activeProductivitySheet = sheet
        }
        coroutineScope.launch {
            delay(700)
            isQuickActionCoolingDown = false
        }
    }
    LaunchedEffect(homeProductivitySheetRequest, reminderCreation.saving, captureState.saving) {
        val request = homeProductivitySheetRequest ?: return@LaunchedEffect
        if (reminderCreation.saving || captureState.saving) return@LaunchedEffect
        activeProductivitySheet = request
        AppContainer.clearHomeProductivitySheetRequest()
    }
    val topBarActionDescription = stringResource(
        if (onOpenWorkflow != null) {
            R.string.home_topbar_workflow_a11y
        } else {
            R.string.home_topbar_refresh_a11y
        },
    )

    Scaffold(
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            TopAppBar(
                title = {
                    SkydownTopBarTitle(
                        "Skydown",
                        accent = homeAccent,
                    )
                },
                actions = {
                    AppTopBarSessionActions(
                        onOpenCart = onOpenCart,
                        onOpenProfile = onOpenProfile,
                        onOpenSettings = onOpenSettings,
                        onGuestSignIn = onGuestSignIn,
                    ) {
                        onOpenChats?.let { open ->
                            SkydownPremiumIconAction(
                                icon = androidx.compose.material.icons.Icons.Default.ChatBubbleOutline,
                                contentDescription = "Chats", onClick = open,
                                accent = MaterialTheme.colorScheme.primary,
                                shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                            )
                        }
                        SkydownPremiumIconAction(
                            icon = if (onOpenWorkflow != null) {
                                Icons.Default.AutoAwesome
                            } else {
                                Icons.Default.Refresh
                            },
                            contentDescription = topBarActionDescription,
                            onClick = onOpenWorkflow ?: viewModel::refresh,
                            accent = MaterialTheme.colorScheme.primary,
                            shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                        )
                    }
                },
                colors = skydownTopBarColors(),
            )
        },
    ) { innerPadding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .skydownAtmosphereBackground(
                    primaryColor = homeAccent,
                    secondaryColor = homeSpotifyAccent,
                    primaryAlpha = 0.016f,
                    secondaryAlpha = 0.012f,
                ),
        ) {
            com.nash.skyos.ui.component.SkydownBrandWatermark()
            BoxWithConstraints(
                modifier = Modifier.fillMaxSize(),
            ) {
                val contentMaxWidth = if (maxWidth > 1040.dp) 1040.dp else Dp.Unspecified
                val contentWidthFraction = if (contentMaxWidth != Dp.Unspecified && maxWidth > 0.dp) {
                    contentMaxWidth.value / maxWidth.value
                } else {
                    1f
                }

                LazyColumn(
                    modifier = Modifier
                        .fillMaxHeight()
                        .fillMaxWidth(contentWidthFraction)
                        .align(Alignment.TopCenter)
                        .testTag("home.root"),
                    state = listState,
                    contentPadding = PaddingValues(
                        start = SkydownUiTokens.screenHorizontalPadding,
                        end = SkydownUiTokens.screenHorizontalPadding,
                        top = innerPadding.calculateTopPadding(),
                        bottom = innerPadding.calculateBottomPadding() + SkydownUiTokens.screenBottomPadding),
                    verticalArrangement = Arrangement.spacedBy(sectionSpacing),
                ) {
                item {
                    Column(
                        Modifier
                            .fillMaxWidth(),
                    ) {
                        // The edge-to-edge poster must not be clipped by an inset fade layer.
                        Box {
                            Column(Modifier.fillMaxWidth()) {
                                HomeOpeningScene(
                                    eyebrow = screenHeaderSettings.homeEyebrow.ifBlank { stringResource(R.string.home_cinema_eyebrow) },
                                    title = screenHeaderSettings.homeTitle.ifBlank { stringResource(R.string.home_cinema_title) },
                                    subtitle = screenHeaderSettings.homeSubtitle.ifBlank { stringResource(R.string.home_cinema_subtitle) },
                                    detail = screenHeaderSettings.homeDetail,
                                    imageUrl = screenHeaderSettings.homeImageUrl.takeIf { !deferHeroPhoto && it.isNotBlank() },
                                    modifier = Modifier.homeCinemaBleed(),
                                    onOpenWork = openFeaturedMusicDestination,
                                ) {
                                    Column(
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .padding(top = 8.dp),
                                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                                    ) {
                                        val cinemaActionInteraction = remember { MutableInteractionSource() }
                                        TextButton(onClick = openFeaturedMusicDestination,
                                            interactionSource = cinemaActionInteraction,
                                            modifier = Modifier.fillMaxWidth().heightIn(min = 54.dp).testTag("home.music.open"),
                                            contentPadding = PaddingValues(vertical = 12.dp)) {
                                            Text(stringResource(R.string.home_cinema_action_music),
                                                color = colorScheme.onSurface, style = com.nash.skyos.ui.theme.SkydownPrimaryActionTextStyle,
                                                modifier = Modifier.weight(1f))
                                            HomeCinemaActionIndicator(cinemaActionInteraction)
                                        }
                                        androidx.compose.material3.HorizontalDivider(color = colorScheme.onSurfaceVariant.copy(alpha = 0.25f))
                                        featuredArtistPageName?.let { artist ->
                                            onOpenArtistPage?.let { open ->
                                                TextButton(onClick = {
                                                    videoPlayer.pause()
                                                    currentVideoId = null
                                                    open(artist)
                                                }, modifier = Modifier.fillMaxWidth().heightIn(min = com.nash.skyos.ui.component.SkydownActionTokens.minimumTarget)
                                                    .testTag("home.artist.open"), contentPadding = PaddingValues(0.dp)) {
                                                    Icon(Icons.Default.Person, contentDescription = null,
                                                        modifier = Modifier.size(18.dp), tint = colorScheme.onSurfaceVariant)
                                                    Text(stringResource(R.string.music_journey_artist_named, artist),
                                                        modifier = Modifier.weight(1f).padding(horizontal = SkydownUiTokens.stackSpacingCompact),
                                                        style = com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle, color = colorScheme.onSurfaceVariant)
                                                    Icon(Icons.Default.ChevronRight, contentDescription = null,
                                                        modifier = Modifier.size(18.dp), tint = colorScheme.onSurfaceVariant)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Let the list measure the chapter photos when their row approaches the viewport.
                item {
                    HomeDestinationAccess(
                        onOpenFilm = openVideoDestination,
                        onOpenPieces = onOpenShop ?: onOpenCart,
                        onOpenStudio = onOpenArtistPage?.let { open -> { open("NICMA STUDIO") } },
                    )
                }

                // Eigene Hero-Karte: führt direkt in den Co-Writer (oder zur Anmeldung/Freischaltung). iOS gleich.
                if (coWriterEntry != com.nash.skyos.ui.model.CoWriterHomeEntry.Hidden) {
                    item(key = "home.cowriter") {
                        HomeCoWriterCard(entry = coWriterEntry, onClick = onOpenCoWriter)
                    }
                }

                item {
                    HomeAnimatedItem(order = 1) {
                        val homeMediaColorScheme = MaterialTheme.colorScheme
                        Column(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(horizontal = 2.dp),
                            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                        ) {
                            Text(
                                text = stringResource(R.string.home_composition_media),
                                style = MaterialTheme.typography.labelSmall,
                                fontWeight = FontWeight.Medium,
                                color = homeMediaColorScheme.onSurfaceVariant,
                            )
                        HomeMediaCluster(
                            heroRegistry = homeHeroRegistry,
                            uiState = uiState,
                            showVideo = homeVideoSelected,
                            onSelectVideo = { next ->
                                if (next != homeVideoSelected) {
                                    if (next) musicPreview.pause()
                                    videoPlayer.pause()
                                    currentVideoId = null
                                    homeVideoSelected = next
                                }
                            },
                            isTrackPlaying = uiState.featuredTrack?.let(previewState::isTrack) == true && previewState.active,
                            isVideoPlaying = currentVideoId == uiState.featuredVideo?.id,
                            player = videoPlayer,
                            onPlayTrackToggle = { track ->
                                videoPlayer.pause()
                                currentVideoId = null
                                musicPreview.toggle(track, featuredArtistPageName)
                            },
                            onPlayVideoToggle = { video ->
                                val playbackUrl = video.nativePlaybackUrl
                                val fresh = viewModel.uiState.value.featuredVideo
                                if (playbackUrl.isBlank() || !homeVideoSelected ||
                                    boundVideoEpoch != com.nash.skyos.data.AppSessionStore.sessionGeneration.value ||
                                    fresh == null || fresh.id != video.id || fresh.nativePlaybackUrl != playbackUrl) return@HomeMediaCluster
                                if (ownsHomeVideoItem() && videoPlayer.playWhenReady) {
                                    videoPlayer.pause()
                                    currentVideoId = null
                                } else {
                                    musicPreview.pause()
                                    if (!ownsHomeVideoItem() || videoPlayer.playerError != null) {
                                        videoPlayer.setMediaItem(MediaItem.Builder().setMediaId(video.id).setUri(playbackUrl).build())
                                        videoPlayer.prepare()
                                    } else if (videoPlayer.playbackState == Player.STATE_IDLE) videoPlayer.prepare()
                                    videoPlayer.play()
                                    currentVideoId = video.id.takeIf { homeVideoPlaybackRequested() }
                                }
                            },
                            onOpenSpotify = { track ->
                                musicPreview.pause()
                                videoPlayer.pause()
                                openTrackInSpotify(
                                    context = context,
                                    spotifyArtistId = track.spotifyArtistId,
                                    spotifyTrackId = track.spotifyTrackId,
                                    externalUrl = track.externalUrl,
                                )
                            },
                            onOpenVideoHub = { video ->
                                musicPreview.pause()
                                videoPlayer.pause()
                                currentVideoId = null
                                selectedVideoHubId = video.id
                                activeDestination = homeDestinationVideoHub
                            },
                            onOpenOriginal = { video ->
                                val originalUrl = video.openUrl.trim().ifBlank { video.inlineEmbedUrl.trim() }
                                if (originalUrl.isBlank()) return@HomeMediaCluster
                                musicPreview.pause()
                                videoPlayer.pause()
                                currentVideoId = null
                                inAppOriginalVideoTitle = video.title.ifBlank { defaultOriginalVideoTitle }
                                inAppOriginalVideoUrl = originalUrl
                            },
                        )
                        }
                    }
                }

                item {
                    Column(
                        modifier = Modifier.fillMaxWidth(),
                        verticalArrangement = Arrangement.spacedBy(sectionSpacing),
                    ) {
                        HomeAnimatedItem(order = 3) {
                            Column(verticalArrangement = Arrangement.spacedBy(sectionSpacing)) {
                                onOpenChats?.let { open ->
                                    com.nash.skyos.ui.component.DirectChatHomeEntry(onOpen = open)
                                }
                            }
                        }
                        HomeAnimatedItem(order = 4) {
                            HomeCompositionDisclosure(
                                title = stringResource(R.string.home_composition_workspace),
                                summary = stringResource(R.string.home_composition_workspace_summary),
                                expanded = workspaceExpanded || workspaceNeedsAttention,
                                canCollapse = !workspaceNeedsAttention,
                                onToggle = { workspaceExpanded = !workspaceExpanded },
                                tag = "home.workspace.expand",
                            ) {
                            HomeProductivityOverviewCard(
                                remindersToday = uiState.dueTodayReminders,
                                remindersUpcoming = uiState.upcomingReminders,
                                openTasks = uiState.openTasks,
                                recentNotes = uiState.recentNotes,
                                syncPaused = uiState.syncPaused,
                                recoverableError = uiState.recoverableError,
                                onRequestFounderBriefing = if (onOpenWorkflowWithPrompt == null) null else { mode ->
                                    if (founderBriefingModeInFlight != null) return@HomeProductivityOverviewCard
                                    if (currentUser == null) {
                                        onGuestSignIn?.invoke()
                                        return@HomeProductivityOverviewCard
                                    }
                                    founderBriefingFeedbackMessage = null
                                    founderBriefingModeInFlight = mode
                                    val requestToken = java.util.UUID.randomUUID().toString()
                                    founderBriefingRequestToken = requestToken
                                    coroutineScope.launch {
                                        if (founderBriefingRequestToken != requestToken) return@launch
                                        val uid = FirebaseAuth.getInstance().currentUser?.uid
                                        if (uid.isNullOrBlank()) {
                                            founderBriefingModeInFlight = null
                                            founderBriefingFeedbackMessage = founderBriefingErrorLogin
                                            founderBriefingFeedbackIsError = true
                                            Toast.makeText(
                                                context,
                                                founderBriefingErrorLogin,
                                                Toast.LENGTH_SHORT,
                                            ).show()
                                            return@launch
                                        }
                                        val lease = com.nash.skyos.data.AppSessionStore.captureSession(uid)
                                        if (lease == null) { founderBriefingModeInFlight = null; return@launch }
                                        val result = try {
                                            val response = requestFounderBriefingFromCallable(context = context, uid = uid, mode = mode)
                                            if (founderBriefingRequestToken != requestToken || !com.nash.skyos.data.AppSessionStore.isCurrent(lease) ||
                                                AppContainer.currentUser.value?.isPlatformOwner != true) return@launch
                                            response
                                        } catch (error: Throwable) {
                                            if (founderBriefingRequestToken != requestToken || !com.nash.skyos.data.AppSessionStore.isCurrent(lease) ||
                                                AppContainer.currentUser.value?.isPlatformOwner != true) return@launch
                                            founderBriefingModeInFlight = null
                                            val message = error.message?.trim().takeUnless { it.isNullOrBlank() }
                                                ?: founderBriefingErrorUnavailable
                                            founderBriefingFeedbackMessage = message
                                            founderBriefingFeedbackIsError = true
                                            founderBriefingSheet = FounderBriefingSheetState(
                                                mode = mode,
                                                title = if (mode == FounderBriefingMode.Private) {
                                                    founderBriefingTitlePrivate
                                                } else {
                                                    founderBriefingTitleGroup
                                                },
                                                body = message,
                                                isShareable = false,
                                            )
                                            return@launch
                                        }
                                        founderBriefingModeInFlight = null
                                        if (result == null) {
                                            founderBriefingFeedbackMessage = founderBriefingErrorEmpty
                                            founderBriefingFeedbackIsError = true
                                            founderBriefingSheet = FounderBriefingSheetState(
                                                mode = mode,
                                                title = if (mode == FounderBriefingMode.Private) {
                                                    founderBriefingTitlePrivate
                                                } else {
                                                    founderBriefingTitleGroup
                                                },
                                                body = founderBriefingEmptyBody,
                                                isShareable = false,
                                            )
                                        } else {
                                            founderBriefingFeedbackMessage = founderBriefingSuccess
                                            founderBriefingFeedbackIsError = false
                                            founderBriefingSheet = result
                                        }
                                    }
                                },
                                founderBriefingModeInFlight = founderBriefingModeInFlight,
                                founderBriefingFeedbackMessage = founderBriefingFeedbackMessage,
                                founderBriefingFeedbackIsError = founderBriefingFeedbackIsError,
                                onOpenToday = {
                                    openHomeProductivityCapture("reminder_manage")
                                },
                                onOpenUpcoming = {
                                    openHomeProductivityCapture("reminder_manage")
                                },
                                onOpenTasks = {
                                    openHomeProductivityCapture("task_manage")
                                },
                                onOpenNotes = {
                                    openHomeProductivityCapture("note_manage")
                                },
                                onCreateReminder = {
                                    openHomeProductivityCapture("reminder")
                                },
                                onCreateTask = {
                                    openHomeProductivityCapture("task")
                                },
                                onCreateNote = {
                                    openHomeProductivityCapture("note")
                                },
                                onRetryRecovery = {
                                    view.performSkydownHaptic(SkydownHapticKind.Selection)
                                    viewModel.refresh()
                                },
                            )
                            }
                        }
                        HomeCompositionDisclosure(
                            title = stringResource(R.string.home_composition_world_projects),
                            icon = Icons.Default.AutoAwesome,
                            summary = stringResource(R.string.home_composition_world_summary),
                            expanded = worldExpanded,
                            onToggle = { worldExpanded = !worldExpanded },
                            tag = "home.world.expand",
                        ) {
                            HomeServicesOverview(onOpenMerch = onOpenShop ?: onOpenCart,
                                onOpenStudio = onOpenArtistPage?.let { open -> { open("NICMA STUDIO") } })
                            com.nash.skyos.ui.component.HomeHorizonStatement()
                            HomeArtistLinksAccess(artistLinksExpanded, { artistLinksExpanded = !artistLinksExpanded }) {
                                HomeArtistSocialLinksRow(onOpenMusic = openMusicDestination, onOpenArtistPage = onOpenArtistPage)
                            }
                        }
                    }
                }

                item {
                    HomeAnimatedItem(order = 5) {
                        Text(
                            text = stringResource(R.string.home_hero_tagline),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.66f),
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(horizontal = 4.dp, vertical = 6.dp),
                        )
                    }
                }
                }
            }

            inAppOriginalVideoUrl?.let { url ->
                OriginalVideoViewerDialog(
                    url = url,
                    title = inAppOriginalVideoTitle,
                    onDismiss = { inAppOriginalVideoUrl = null },
                    heroId = SkydownHeroSourceId.homeFeaturedVideo,
                    heroRegistry = homeHeroRegistry,
                )
            }

            if (activeProductivitySheet != null && reminderDraftCurrent) {
                val sheetType = activeProductivitySheet
                val reminderSaving = (sheetType == "reminder" && reminderCreation.saving) || captureState.saving
                val windowHeightPx = LocalWindowInfo.current.containerSize.height
                val reminderHeight = with(LocalDensity.current) { windowHeightPx.toDp() } * 0.8f
                val reminderScroll = rememberScrollState()
                ModalBottomSheet(
                    onDismissRequest = { if (!reminderSaving) {
                        if (activeProductivitySheet == "reminder") reminderTitleDraft = ""
                        activeProductivitySheet = null
                    } },
                    sheetState = rememberSkydownSheetState(skipPartiallyExpanded = true,
                        confirmValueChange = { it != androidx.compose.material3.SheetValue.Hidden || (!viewModel.reminderCreationState.value.saving && !viewModel.captureState.value.saving) }),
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
                            .then(if (sheetType in listOf("reminder", "task", "note")) Modifier.heightIn(max = reminderHeight).imePadding().verticalScroll(reminderScroll) else Modifier)
                            .padding(horizontal = SkydownUiTokens.cardPadding, vertical = SkydownUiTokens.stackSpacingCompact),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                    ) {
                        if (captureState.failed && sheetType in listOf("task", "note") && captureState.collection == sheetType + "s") {
                            Text(stringResource(R.string.home_reminder_form_unconfirmed), color = MaterialTheme.colorScheme.error)
                        }
                        when (sheetType) {
                            "reminder" -> {
                                if (reminderDraftCurrent) key(currentUser?.id, ownerSessionGeneration) {
                                    com.nash.skyos.ui.component.HomeReminderCaptureSheet(
                                        title = reminderTitleDraft, onTitle = { reminderTitleDraft = it },
                                        saving = reminderCreation.saving, error = reminderCreation.error,
                                        onCreate = { title, due -> viewModel.createReminder(title, due) {
                                            if (activeProductivitySheet == "reminder" && reminderTitleDraft.trim() == title) {
                                                reminderTitleDraft = ""; activeProductivitySheet = null
                                            }
                                        } }, onCancel = { reminderTitleDraft = ""; activeProductivitySheet = null })
                                }
                            }
                            "reminder_manage" -> {
                                Column(
                                    modifier = Modifier.fillMaxWidth(),
                                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                                ) {
                                    Text(
                                        text = stringResource(R.string.home_manager_reminders_title),
                                        style = MaterialTheme.typography.titleMedium,
                                        fontWeight = FontWeight.SemiBold,
                                    )
                                    HomeReminderManagerSheet(
                                        reminders = (uiState.dueTodayReminders + uiState.upcomingReminders)
                                            .distinctBy { it.id }
                                            .take(16),
                                        onUpdate = { id, title ->
                                            viewModel.updateReminderTitle(id, title)
                                        },
                                        onDelete = { id ->
                                            viewModel.deleteReminder(id)
                                        },
                                    )
                                }
                            }
                            "task" -> {
                                val taskWhenFormatter = remember {
                                    DateFormat.getDateTimeInstance(DateFormat.MEDIUM, DateFormat.SHORT, Locale.getDefault())
                                }
                                Text(stringResource(R.string.home_quick_create_task), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                                Text(stringResource(R.string.home_sheet_task_hint), style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f))
                                SkydownPremiumTextField(
                                    value = taskTitleDraft,
                                    onValueChange = { taskTitleDraft = it },
                                    label = stringResource(R.string.tasks_input_title_hint),
                                    modifier = Modifier.fillMaxWidth(),
                                    singleLine = true,
                                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                                    keyboardActions = KeyboardActions(
                                        onDone = {
                                            focusManager.clearFocus(force = true)
                                            keyboardController?.hide()
                                        },
                                    ),
                                )
                                SkydownPremiumTextField(
                                    value = taskDetailDraft,
                                    onValueChange = { taskDetailDraft = it },
                                    label = stringResource(R.string.tasks_input_details_hint),
                                    modifier = Modifier.fillMaxWidth(),
                                    singleLine = true,
                                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                                    keyboardActions = KeyboardActions(
                                        onDone = {
                                            focusManager.clearFocus(force = true)
                                            keyboardController?.hide()
                                        },
                                    ),
                                )
                                Row(
                                    modifier = Modifier.fillMaxWidth(),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.SpaceBetween,
                                ) {
                                    Text(
                                        stringResource(R.string.home_task_due_sublabel),
                                        style = MaterialTheme.typography.labelMedium,
                                    )
                                    SkydownPremiumSwitch(
                                        checked = taskUseDue,
                                        onCheckedChange = { taskUseDue = it },
                                    )
                                }
                                if (taskUseDue) {
                                    Text(
                                        text = taskWhenFormatter.format(java.util.Date(taskDueMillis)),
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.88f),
                                    )
                                    Row(
                                        modifier = Modifier.fillMaxWidth(),
                                        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                                    ) {
                                        BrandActionButton(
                                            text = stringResource(R.string.home_sheet_reminder_pick_date),
                                            onClick = { focusManager.clearFocus(force = true); keyboardController?.hide(); taskShowDatePicker = true },
                                            accent = MaterialTheme.colorScheme.primary,
                                            modifier = Modifier.weight(1f),
                                            filled = false,
                                            compact = true,
                                        )
                                        BrandActionButton(
                                            text = stringResource(R.string.home_sheet_reminder_pick_time),
                                            onClick = { focusManager.clearFocus(force = true); keyboardController?.hide(); taskShowTimePicker = true },
                                            accent = MaterialTheme.colorScheme.primary,
                                            modifier = Modifier.weight(1f),
                                            filled = false,
                                            compact = true,
                                        )
                                    }
                                }
                                BrandActionButton(
                                    text = stringResource(R.string.tasks_input_add),
                                    onClick = {
                                        val title = taskTitleDraft.trim()
                                        if (title.isBlank()) return@BrandActionButton
                                        val due = if (taskUseDue) java.util.Date(taskDueMillis) else null
                                        focusManager.clearFocus(force = true)
                                        keyboardController?.hide()
                                        val details = taskDetailDraft
                                        viewModel.createTask(title, details, due) {
                                            if (activeProductivitySheet == "task" && taskTitleDraft.trim() == title && taskDetailDraft == details &&
                                                (if (taskUseDue) taskDueMillis else null) == due?.time) {
                                                taskTitleDraft = ""
                                                taskDetailDraft = ""
                                                taskUseDue = false
                                                activeProductivitySheet = null
                                            }
                                        }
                                    },
                                    accent = MaterialTheme.colorScheme.tertiary,
                                    modifier = Modifier.fillMaxWidth(),
                                    enabled = taskTitleDraft.isNotBlank(),
                                    isLoading = captureState.saving,
                                )
                                if (taskShowDatePicker) {
                                    val datePickerState = rememberDatePickerState(
                                        initialSelectedDateMillis = com.nash.skyos.productivity.ReminderDateSelection.initialDay(taskDueMillis),
                                    )
                                    DatePickerDialog(
                                        onDismissRequest = { taskShowDatePicker = false },
                                        confirmButton = {
                                            BrandActionButton(
                                                text = stringResource(android.R.string.ok),
                                                onClick = {
                                                    datePickerState.selectedDateMillis?.let { selectedDay ->
                                                        taskDueMillis = com.nash.skyos.productivity.ReminderDateSelection.applyingDay(taskDueMillis, selectedDay)
                                                    }
                                                    taskShowDatePicker = false
                                                },
                                                accent = MaterialTheme.colorScheme.primary,
                                                filled = false,
                                                compact = true,
                                            )
                                        },
                                        dismissButton = {
                                            BrandActionButton(
                                                text = stringResource(R.string.common_cancel),
                                                onClick = { taskShowDatePicker = false },
                                                accent = MaterialTheme.colorScheme.primary,
                                                filled = false,
                                                compact = true,
                                            )
                                        },
                                    ) {
                                        DatePicker(state = datePickerState)
                                    }
                                }
                                if (taskShowTimePicker) {
                                    key(taskDueMillis) {
                                        val cal = java.util.Calendar.getInstance().apply { timeInMillis = taskDueMillis }
                                        val timeState = rememberTimePickerState(
                                            initialHour = cal.get(java.util.Calendar.HOUR_OF_DAY),
                                            initialMinute = cal.get(java.util.Calendar.MINUTE),
                                            is24Hour = android.text.format.DateFormat.is24HourFormat(context),
                                        )
                                        TimePickerDialog(
                                            onDismissRequest = { taskShowTimePicker = false },
                                            confirmButton = {
                                                BrandActionButton(
                                                    text = stringResource(android.R.string.ok),
                                                    onClick = {
                                                        val c = java.util.Calendar.getInstance().apply { timeInMillis = taskDueMillis }
                                                        c.set(java.util.Calendar.HOUR_OF_DAY, timeState.hour)
                                                        c.set(java.util.Calendar.MINUTE, timeState.minute)
                                                        c.set(java.util.Calendar.SECOND, 0)
                                                        c.set(java.util.Calendar.MILLISECOND, 0)
                                                        taskDueMillis = c.timeInMillis
                                                        taskShowTimePicker = false
                                                    },
                                                    accent = MaterialTheme.colorScheme.primary,
                                                    filled = false,
                                                    compact = true,
                                                )
                                            },
                                            dismissButton = {
                                                BrandActionButton(
                                                    text = stringResource(R.string.common_cancel),
                                                    onClick = { taskShowTimePicker = false },
                                                    accent = MaterialTheme.colorScheme.primary,
                                                    filled = false,
                                                    compact = true,
                                                )
                                            },
                                            title = {
                                                Text(stringResource(R.string.home_sheet_reminder_pick_time))
                                            },
                                        ) {
                                            TimePicker(state = timeState)
                                        }
                                    }
                                }
                            }
                            "task_manage" -> {
                                Column(
                                    modifier = Modifier.fillMaxWidth(),
                                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                                ) {
                                    Text(
                                        text = stringResource(R.string.tasks_title),
                                        style = MaterialTheme.typography.titleMedium,
                                        fontWeight = FontWeight.SemiBold,
                                    )
                                    HomeTaskManagerSheet(
                                        tasks = uiState.openTasks.take(16),
                                        onUpdate = { id, title ->
                                            viewModel.updateTaskTitle(id, title)
                                        },
                                        onDelete = { id ->
                                            viewModel.deleteTask(id)
                                        },
                                    )
                                }
                            }
                            "note_manage" -> {
                                Column(
                                    modifier = Modifier.fillMaxWidth(),
                                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                                ) {
                                    Text(
                                        text = stringResource(R.string.notes_title),
                                        style = MaterialTheme.typography.titleMedium,
                                        fontWeight = FontWeight.SemiBold,
                                    )
                                    HomeNoteManagerSheet(
                                        notes = uiState.recentNotes.take(16),
                                        onUpdate = { id, title ->
                                            viewModel.updateNoteTitle(id, title)
                                        },
                                        onDelete = { id ->
                                            viewModel.deleteNote(id)
                                        },
                                    )
                                }
                            }
                            else -> {
                                Text(stringResource(R.string.home_quick_create_note), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                                Text(stringResource(R.string.home_sheet_note_hint), style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f))
                                SkydownPremiumTextField(
                                    value = noteTitleDraft,
                                    onValueChange = { noteTitleDraft = it },
                                    label = stringResource(R.string.notes_input_title_hint),
                                    modifier = Modifier.fillMaxWidth(),
                                    singleLine = true,
                                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                                    keyboardActions = KeyboardActions(
                                        onDone = {
                                            focusManager.clearFocus(force = true)
                                            keyboardController?.hide()
                                        },
                                    ),
                                )
                                SkydownPremiumTextField(
                                    value = noteContentDraft,
                                    onValueChange = { noteContentDraft = it },
                                    label = stringResource(R.string.notes_input_content_hint),
                                    modifier = Modifier.fillMaxWidth(),
                                    singleLine = false,
                                    minLines = 3,
                                    maxLines = 5,
                                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                                    keyboardActions = KeyboardActions(
                                        onDone = {
                                            focusManager.clearFocus(force = true)
                                            keyboardController?.hide()
                                        },
                                    ),
                                )
                                BrandActionButton(
                                    text = stringResource(R.string.notes_input_add),
                                    onClick = {
                                        val title = noteTitleDraft.trim()
                                        val content = noteContentDraft.trim()
                                        if (title.isBlank() && content.isBlank()) return@BrandActionButton
                                        focusManager.clearFocus(force = true)
                                        keyboardController?.hide()
                                        viewModel.createNote(title, content) {
                                            if (activeProductivitySheet == "note" && noteTitleDraft.trim() == title && noteContentDraft.trim() == content) {
                                                noteTitleDraft = ""
                                                noteContentDraft = ""
                                                activeProductivitySheet = null
                                            }
                                        }
                                    },
                                    accent = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.fillMaxWidth(),
                                    enabled = noteTitleDraft.isNotBlank() || noteContentDraft.isNotBlank(),
                                    isLoading = captureState.saving,
                                )
                            }
                        }
                    }
                }
            }

            if (founderBriefingSheet != null) {
                val sheet = founderBriefingSheet ?: return@Box
                ModalBottomSheet(
                    onDismissRequest = { founderBriefingSheet = null },
                    sheetState = rememberSkydownSheetState(skipPartiallyExpanded = true),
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
                            .padding(horizontal = SkydownUiTokens.cardPadding, vertical = SkydownUiTokens.stackSpacingCompact),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                    ) {
                        Text(
                            text = sheet.title,
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.SemiBold,
                        )
                        Text(
                            text = if (sheet.mode == FounderBriefingMode.Private) {
                                stringResource(R.string.home_owner_briefing_caption_private)
                            } else {
                                stringResource(R.string.home_owner_briefing_caption_group)
                            },
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.62f),
                        )
                        if (!sheet.metaLine.isNullOrBlank()) {
                            Text(
                                text = sheet.metaLine,
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.52f),
                            )
                        }
                        Text(
                            "Momentaufnahme, kein Livebericht. Quelldaten können älter sein; spätere Änderungen sind nicht enthalten.",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                        SkydownPremiumInlineSurface(
                            shape = RoundedCornerShape(SkydownUiTokens.compactRadius),
                            accent = MaterialTheme.colorScheme.primary,
                            containerAlpha = 0.48f,
                        ) {
                            val scrollState = rememberScrollState()
                            Column(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .heightIn(min = 180.dp, max = 420.dp)
                                    .verticalScroll(scrollState)
                                    .padding(SkydownUiTokens.segmentHorizontalPadding),
                            ) {
                                FounderBriefingReadableBody(raw = sheet.body)
                            }
                        }
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                        ) {
                            BrandActionButton(
                                text = stringResource(R.string.home_owner_briefing_action_whatsapp),
                                onClick = { shareFounderBriefingToWhatsApp(context, sheet.shareText) },
                                accent = MaterialTheme.colorScheme.primary,
                                modifier = Modifier.weight(1f),
                                enabled = sheet.isShareable,
                            )
                            BrandActionButton(
                                text = stringResource(R.string.agent_action_copy),
                                onClick = {
                                    copyAiText(context, founderBriefingCopyLabel, sheet.shareText)
                                    Toast.makeText(
                                        context,
                                        agentFeedbackCopied,
                                        Toast.LENGTH_SHORT,
                                    ).show()
                                },
                                accent = MaterialTheme.colorScheme.tertiary,
                                modifier = Modifier.weight(1f),
                                filled = false,
                                enabled = sheet.isShareable,
                            )
                            BrandActionButton(
                                text = stringResource(R.string.agent_action_share),
                                onClick = { shareAiText(context, sheet.title, sheet.shareText) },
                                accent = MaterialTheme.colorScheme.primary,
                                modifier = Modifier.weight(1f),
                                filled = false,
                                enabled = sheet.isShareable,
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun HomeManageableItemCard(
    title: String,
    subtitle: String?,
    isEditing: Boolean,
    isSaving: Boolean,
    mutationInProgress: Boolean,
    renameFailed: Boolean,
    draftTitle: String,
    onDraftTitleChange: (String) -> Unit,
    onEdit: () -> Unit,
    onDelete: () -> Unit,
    onSave: () -> Unit,
) {
    val reduceMotion = rememberSkydownReduceMotion()
    val focusRequester = remember { FocusRequester() }
    val editRevealEnter = if (reduceMotion) {
        fadeIn(animationSpec = snap())
    } else {
        fadeIn(skydownTween<Float>(SkydownMotionTokens.contentRevealEnterMillis)) + expandVertically()
    }
    val editRevealExit = if (reduceMotion) {
        fadeOut(animationSpec = snap())
    } else {
        fadeOut(skydownExitTween<Float>(SkydownMotionTokens.contentRevealExitMillis)) + shrinkVertically()
    }
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .skydownPanelSurface(
                cornerRadius = SkydownUiTokens.cardCornerRadius,
                shadowRadius = 8.dp,
                shadowYOffset = 4.dp,
            )
            .padding(14.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.Top,
        ) {
            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
            ) {
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                )
                subtitle?.takeIf { it.isNotBlank() }?.let { line ->
                    Text(
                        text = line,
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.62f),
                    )
                }
            }
            Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano)) {
                SkydownPremiumIconAction(
                    icon = Icons.Outlined.Edit,
                    contentDescription = stringResource(R.string.common_edit),
                    onClick = onEdit,
                    enabled = !mutationInProgress && !isEditing,
                    accent = MaterialTheme.colorScheme.primary.copy(alpha = 0.92f),
                    size = 40.dp,
                    iconSize = 18.dp,
                )
                SkydownPremiumIconAction(
                    icon = Icons.Outlined.Delete,
                    contentDescription = stringResource(R.string.common_delete),
                    onClick = onDelete,
                    enabled = !mutationInProgress,
                    accent = MaterialTheme.colorScheme.error.copy(alpha = 0.86f),
                    size = 40.dp,
                    iconSize = 18.dp,
                )
            }
        }
        AnimatedVisibility(
            visible = isEditing,
            enter = editRevealEnter,
            exit = editRevealExit,
        ) {
            LaunchedEffect(isEditing) { if (isEditing) focusRequester.requestFocus() }
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                SkydownPremiumTextField(
                    value = draftTitle,
                    onValueChange = onDraftTitleChange,
                    modifier = Modifier.fillMaxWidth().focusRequester(focusRequester),
                    singleLine = true,
                    label = stringResource(R.string.home_manager_rename_placeholder),
                    isError = renameFailed,
                    supportingText = if (renameFailed) stringResource(R.string.home_mutation_error) else null,
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                    keyboardActions = KeyboardActions(onDone = { onSave() }),
                )
                BrandActionButton(
                    text = stringResource(R.string.common_save),
                    onClick = onSave,
                    enabled = draftTitle.isNotBlank(),
                    isLoading = isSaving,
                    accent = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxWidth(),
                    compact = true,
                )
            }
        }
    }
}

@Composable
private fun HomeReminderManagerSheet(
    reminders: List<com.nash.skyos.ui.model.ProductivityReminderItem>,
    onUpdate: suspend (String, String) -> Boolean,
    onDelete: (String) -> Unit,
) {
    val whenFormatter = remember {
        DateFormat.getDateTimeInstance(DateFormat.MEDIUM, DateFormat.SHORT, Locale.getDefault())
    }

    HomeManageableListSheet(
        items = reminders,
        itemId = { it.id },
        itemTitle = { it.title },
        itemSubtitle = { reminder -> reminder.dueAt?.let { whenFormatter.format(it) } },
        onUpdate = onUpdate,
        onDelete = onDelete,
    )
}

@Composable
private fun HomeTaskManagerSheet(
    tasks: List<com.nash.skyos.ui.model.ProductivityTaskItem>,
    onUpdate: suspend (String, String) -> Boolean,
    onDelete: (String) -> Unit,
) {
    HomeManageableListSheet(
        items = tasks,
        itemId = { it.id },
        itemTitle = { it.title },
        itemSubtitle = { null },
        onUpdate = onUpdate,
        onDelete = onDelete,
    )
}

@Composable
private fun HomeNoteManagerSheet(
    notes: List<com.nash.skyos.ui.model.ProductivityNoteItem>,
    onUpdate: suspend (String, String) -> Boolean,
    onDelete: (String) -> Unit,
) {
    val whenFormatter = remember {
        DateFormat.getDateTimeInstance(DateFormat.MEDIUM, DateFormat.SHORT, Locale.getDefault())
    }

    HomeManageableListSheet(
        items = notes,
        itemId = { it.id },
        itemTitle = { it.title },
        itemSubtitle = { note -> note.updatedAt?.let { whenFormatter.format(it) } },
        onUpdate = onUpdate,
        onDelete = onDelete,
    )
}

@Composable
private fun <T> HomeManageableListSheet(
    items: List<T>,
    itemId: (T) -> String,
    itemTitle: (T) -> String,
    itemSubtitle: (T) -> String?,
    onUpdate: suspend (String, String) -> Boolean,
    onDelete: (String) -> Unit,
) {
    var editingId by rememberSaveable { mutableStateOf<String?>(null) }
    var draftTitle by rememberSaveable { mutableStateOf("") }
    var savingId by remember { mutableStateOf<String?>(null) }
    var renameFailed by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()

    if (items.isEmpty()) {
        Text(
            text = stringResource(R.string.home_manager_empty),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.66f),
            modifier = Modifier.padding(vertical = 6.dp),
        )
        return
    }

    Column(
        modifier = Modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
    ) {
        items.forEach { item ->
            val id = itemId(item)
            val title = itemTitle(item)
            key(id) {
                HomeManageableItemCard(
                    title = title,
                    subtitle = itemSubtitle(item),
                    isEditing = editingId == id,
                    isSaving = savingId == id,
                    mutationInProgress = savingId != null,
                    renameFailed = editingId == id && renameFailed,
                    draftTitle = draftTitle,
                    onDraftTitleChange = {
                        if (editingId == id && savingId == null) {
                            draftTitle = it
                            renameFailed = false
                        }
                    },
                    onEdit = {
                        editingId = id
                        draftTitle = title
                        renameFailed = false
                    },
                    onDelete = { onDelete(id) },
                    onSave = save@{
                        if (editingId != id || savingId != null) return@save
                        val normalized = draftTitle.trim()
                        if (normalized.isBlank()) return@save
                        savingId = id
                        renameFailed = false
                        scope.launch {
                            try {
                                if (onUpdate(id, normalized)) editingId = null
                                else renameFailed = true
                            } finally {
                                savingId = null
                            }
                        }
                    },
                )
            }
        }
    }
}


@Composable
private fun HomeServicesOverview(onOpenMerch: () -> Unit, onOpenStudio: (() -> Unit)?) {
    var showsProjectDraft by rememberSaveable { mutableStateOf(false) }
    if (showsProjectDraft) ProjectInquiryDraftDialog(onDismiss = { showsProjectDraft = false })
    com.nash.skyos.ui.component.HomeBrandChapters(onOpenMerch, onOpenStudio, { showsProjectDraft = true })
}

@Composable
private fun HomeArtistSocialLinksRow(
    onOpenMusic: () -> Unit,
    onOpenArtistPage: ((String) -> Unit)?,
) {
    val colorScheme = MaterialTheme.colorScheme
    val context = LocalContext.current
    val view = LocalView.current
    val artistPages by ArtistPagesStore.pages.collectAsStateWithLifecycle()
    data class ArtistSocialEntry(
        val title: String,
        val isPrimaryProfile: Boolean = false,
        val subtitle: String? = null,
        val instagramUrl: String,
        val spotifyUrl: String? = null,
    )
    val yangPage = remember(artistPages) { ArtistPagesStore.pageFor(ArtistPageBrand.Zweizwei, "Yang D. Nash") }
    val skydownPage = remember(artistPages) { ArtistPagesStore.pageFor(ArtistPageBrand.Skydown, "Skydown") }
    val entries = listOf(
        ArtistSocialEntry(
            title = "Yang D. Nash",
            isPrimaryProfile = true,
            subtitle = stringResource(R.string.home_artist_primary_subtitle),
            instagramUrl = resolvedHomeSocialUrl(
                yangPage.instagramURL,
                fallback = "https://www.instagram.com/y.d.nash/",
            ),
            spotifyUrl = resolvedHomeSocialUrl(
                yangPage.spotifyURL,
                fallback = "https://open.spotify.com/artist/63Sh0kQAWW3ZWn2aKDksbo",
            ),
        ),
        ArtistSocialEntry(
            title = "Skydown",
            instagramUrl = resolvedHomeSocialUrl(
                skydownPage.instagramURL,
                fallback = "https://www.instagram.com/skydown_entertainment/",
            ),
        ),
        ArtistSocialEntry(
            title = "Zweizwei",
            instagramUrl = "https://www.instagram.com/zweizwei_music/",
        ),
    )
    val instagramTint = colorScheme.skydownAccentHighlight().copy(alpha = 0.94f)
    val artistPageTint = colorScheme.skydownAccent().copy(alpha = 0.94f)
    val spotifyTint = SpotifyGreen.copy(alpha = 0.94f)

    Column(
        modifier = Modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
    ) {
        Column(
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
        ) {
            entries.forEach { entry ->
                if (entry.isPrimaryProfile) {
                    Text(
                        text = entry.title,
                        style = MaterialTheme.typography.titleSmall,
                        fontWeight = FontWeight.SemiBold,
                        color = colorScheme.onSurface,
                    )
                    entry.subtitle?.let { subtitle ->
                        Text(
                            text = subtitle,
                            style = MaterialTheme.typography.bodySmall,
                            color = colorScheme.onSurface.copy(alpha = 0.66f),
                        )
                    }
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                    ) {
                        HomeArtistSocialButton(
                            label = stringResource(R.string.home_artist_links_artist_page),
                            icon = Icons.Default.Person,
                            tint = artistPageTint,
                            modifier = Modifier.weight(1f),
                        ) {
                            view.performSkydownHaptic(SkydownHapticKind.Selection)
                            onOpenArtistPage?.invoke(entry.title) ?: onOpenMusic()
                        }
                        HomeArtistSocialButton(
                            label = stringResource(R.string.home_artist_links_instagram),
                            icon = Icons.Default.PhotoCamera,
                            tint = instagramTint,
                            modifier = Modifier.weight(1f),
                        ) {
                            view.performSkydownHaptic(SkydownHapticKind.Selection)
                            openExternalLink(context, entry.instagramUrl)
                        }
                        entry.spotifyUrl?.let { spotifyUrl ->
                            HomeArtistSocialButton(
                                label = stringResource(R.string.home_artist_links_spotify),
                                icon = Icons.Default.MusicNote,
                                tint = spotifyTint,
                                modifier = Modifier.weight(1f),
                            ) {
                                view.performSkydownHaptic(SkydownHapticKind.Selection)
                                openExternalLink(context, spotifyUrl)
                            }
                        }
                    }
                } else {
                    HomeArtistSocialButton(
                        label = "${entry.title} · ${stringResource(R.string.home_artist_links_instagram)}",
                        icon = Icons.Default.PhotoCamera,
                        tint = instagramTint,
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        view.performSkydownHaptic(SkydownHapticKind.Selection)
                        openExternalLink(context, entry.instagramUrl)
                    }
                }
            }
        }
    }
}

@Composable
private fun HomeArtistSocialButton(
    label: String,
    icon: ImageVector,
    tint: Color,
    modifier: Modifier = Modifier,
    onClick: () -> Unit,
) {
    val pillShape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius)
    SkydownPremiumLinkSurface(
        onClick = onClick,
        accent = tint,
        modifier = modifier,
        shape = pillShape,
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
                imageVector = icon,
                contentDescription = null,
                modifier = Modifier.size(SkydownUiTokens.linkCompactIconSize),
                tint = tint,
            )
            Text(
                text = label,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                color = tint,
                style = MaterialTheme.typography.labelSmall,
                fontWeight = FontWeight.Bold,
            )
        }
    }
}

private fun resolvedHomeSocialUrl(value: String?, fallback: String): String {
    val trimmed = value?.trim().orEmpty()
    return if (trimmed.isNotEmpty()) trimmed else fallback
}

@Composable
private fun HomeProductivityOverviewCard(
    remindersToday: List<com.nash.skyos.ui.model.ProductivityReminderItem>,
    remindersUpcoming: List<com.nash.skyos.ui.model.ProductivityReminderItem>,
    openTasks: List<com.nash.skyos.ui.model.ProductivityTaskItem>,
    recentNotes: List<com.nash.skyos.ui.model.ProductivityNoteItem>,
    syncPaused: Boolean,
    recoverableError: String?,
    onRequestFounderBriefing: ((FounderBriefingMode) -> Unit)?,
    founderBriefingModeInFlight: FounderBriefingMode?,
    founderBriefingFeedbackMessage: String?,
    founderBriefingFeedbackIsError: Boolean,
    onOpenToday: () -> Unit,
    onOpenUpcoming: () -> Unit,
    onOpenTasks: () -> Unit,
    onOpenNotes: () -> Unit,
    onCreateReminder: () -> Unit,
    onCreateTask: () -> Unit,
    onCreateNote: () -> Unit,
    onRetryRecovery: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val view = LocalView.current
    val reduceMotion = rememberSkydownReduceMotion()
    val motionEnabled = !reduceMotion
    val enterSpec = if (motionEnabled) {
        skydownTween<Float>(SkydownMotionTokens.contentRevealEnterMillis)
    } else {
        snap()
    }
    val exitSpec = if (motionEnabled) {
        skydownExitTween<Float>(SkydownMotionTokens.contentRevealExitMillis)
    } else {
        snap()
    }
    val enterSizeSpec = if (motionEnabled) {
        skydownTween<IntSize>(SkydownMotionTokens.contentRevealEnterMillis)
    } else {
        snap()
    }
    val exitSizeSpec = if (motionEnabled) {
        skydownExitTween<IntSize>(SkydownMotionTokens.contentRevealExitMillis)
    } else {
        snap()
    }
    var showsExtendedSignals by rememberSaveable { mutableStateOf(false) }
    val hiddenSectionCount = 3
    val hasNoProductivitySignals = remindersToday.isEmpty() && remindersUpcoming.isEmpty() && openTasks.isEmpty() && recentNotes.isEmpty()
    SkydownCard(contentPadding = PaddingValues(12.dp)) {
        HomeSectionEyebrow(
            text = stringResource(R.string.home_productivity_ask_anything),
            emphasis = HomeSectionEyebrowEmphasis.Strong,
        )
        if (syncPaused || !recoverableError.isNullOrBlank()) {
            Spacer(modifier = Modifier.height(6.dp))
            com.nash.skyos.ui.component.HomeSyncFeedback(
                message = recoverableError?.takeIf { it.isNotBlank() } ?: stringResource(R.string.home_recovery_sync_paused),
                onRetry = onRetryRecovery,
            )
        }
        if (hasNoProductivitySignals && !syncPaused && recoverableError.isNullOrBlank()) {
            Spacer(modifier = Modifier.height(6.dp))
            SkydownPremiumInlineSurface(
                shape = RoundedCornerShape(SkydownUiTokens.pillSoftRadius),
                accent = MaterialTheme.colorScheme.primary,
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(
                            horizontal = SkydownUiTokens.inlinePanelHorizontalPadding,
                            vertical = SkydownUiTokens.inlinePanelVerticalPadding,
                        ),
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingTick),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(
                        imageVector = Icons.Default.AutoAwesome,
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.primary.copy(alpha = 0.84f),
                        modifier = Modifier.size(SkydownUiTokens.inlinePanelIconSize),
                    )
                    Text(
                        text = stringResource(R.string.home_productivity_empty_prompt),
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
                    )
                }
            }
        }
        Spacer(modifier = Modifier.height(8.dp))
        HomeProductivityListRow(
            title = stringResource(R.string.home_productivity_today),
            emptyText = stringResource(R.string.home_productivity_empty_today),
            onOpen = onOpenToday,
            count = remindersToday.size,
            items = remindersToday.map { item ->
                item.dueAt?.let { "${item.title} • ${java.text.DateFormat.getTimeInstance(java.text.DateFormat.SHORT).format(it)}" }
                    ?: item.title
            },
        )
        AnimatedVisibility(
            visible = showsExtendedSignals,
            enter = fadeIn(enterSpec) + expandVertically(animationSpec = enterSizeSpec),
            exit = fadeOut(exitSpec) + shrinkVertically(animationSpec = exitSizeSpec),
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                HomeProductivityListRow(
                    title = stringResource(R.string.home_productivity_upcoming),
                    emptyText = stringResource(R.string.home_productivity_empty_upcoming),
                    onOpen = onOpenUpcoming,
                    count = remindersUpcoming.size,
                    items = remindersUpcoming.map { it.title },
                )
                HomeProductivityTaskListRow(
                    title = stringResource(R.string.home_productivity_open_tasks),
                    emptyText = stringResource(R.string.home_productivity_empty_tasks),
                    onOpen = onOpenTasks,
                    count = openTasks.size,
                    tasks = openTasks,
                )
                HomeProductivityListRow(
                    title = stringResource(R.string.home_productivity_recent_notes),
                    emptyText = stringResource(R.string.home_productivity_empty_notes),
                    onOpen = onOpenNotes,
                    count = recentNotes.size,
                    items = recentNotes.map { it.title },
                )
            }
        }
        AnimatedVisibility(
            visible = !showsExtendedSignals,
            enter = fadeIn(enterSpec) + expandVertically(animationSpec = enterSizeSpec),
            exit = fadeOut(exitSpec) + shrinkVertically(animationSpec = exitSizeSpec),
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline)) {
                TextButton(
                    modifier = Modifier.heightIn(min = 48.dp),
                    onClick = {
                        view.performSkydownHaptic(SkydownHapticKind.Selection)
                        showsExtendedSignals = true
                    },
                ) {
                    Text(
                        text = stringResource(
                            R.string.home_productivity_more_sections_count,
                            hiddenSectionCount,
                        ),
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.SemiBold,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.58f),
                    )
                }
                Spacer(modifier = Modifier.height(4.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline),
                ) {
                    HomeCollapsedMetricChip(
                        title = stringResource(R.string.home_capture_upcoming),
                        icon = Icons.Default.Schedule,
                        count = remindersUpcoming.size,
                        onClick = onOpenUpcoming,
                        modifier = Modifier.weight(1f),
                    )
                    HomeCollapsedMetricChip(
                        title = stringResource(R.string.home_capture_tasks),
                        icon = Icons.Default.CheckCircle,
                        count = openTasks.size,
                        onClick = onOpenTasks,
                        modifier = Modifier.weight(1f),
                    )
                    HomeCollapsedMetricChip(
                        title = stringResource(R.string.home_capture_notes),
                        icon = Icons.Default.EditNote,
                        count = recentNotes.size,
                        onClick = onOpenNotes,
                        modifier = Modifier.weight(1f),
                    )
                }
            }
        }
        AnimatedVisibility(
            visible = showsExtendedSignals,
            enter = fadeIn(enterSpec),
            exit = fadeOut(exitSpec),
        ) {
            TextButton(
                modifier = Modifier.heightIn(min = 48.dp),
                onClick = {
                    view.performSkydownHaptic(SkydownHapticKind.Selection)
                    showsExtendedSignals = false
                },
            ) { Text(stringResource(R.string.home_productivity_show_less_sections)) }
        }
        Spacer(modifier = Modifier.height(6.dp))
        HomeSectionEyebrow(
            text = stringResource(R.string.home_productivity_quick_hint),
            emphasis = HomeSectionEyebrowEmphasis.Subtle,
        )
        Spacer(modifier = Modifier.height(10.dp))
        HomeCaptureShortcuts(onCreateReminder, onCreateTask, onCreateNote)
        if (onRequestFounderBriefing != null) {
            Spacer(modifier = Modifier.height(8.dp))
            HomeOwnerWorkflowRow(
                onRequestFounderBriefing = onRequestFounderBriefing,
                founderBriefingModeInFlight = founderBriefingModeInFlight,
                founderBriefingFeedbackMessage = founderBriefingFeedbackMessage,
                founderBriefingFeedbackIsError = founderBriefingFeedbackIsError,
            )
        }
    }
}

private enum class HomeSectionEyebrowEmphasis { Strong, Subtle }

@Composable
private fun HomeSectionEyebrow(
    text: String,
    emphasis: HomeSectionEyebrowEmphasis,
) {
    val alpha = when (emphasis) {
        HomeSectionEyebrowEmphasis.Strong -> 0.56f
        HomeSectionEyebrowEmphasis.Subtle -> 0.52f
    }
    Text(
        text = text,
        style = MaterialTheme.typography.labelSmall,
        color = MaterialTheme.colorScheme.onSurface.copy(alpha = alpha),
    )
}

@Composable
private fun HomeCollapsedMetricChip(
    title: String,
    icon: ImageVector,
    count: Int,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    SkydownPremiumInlineSurface(
        modifier = modifier
            .defaultMinSize(minHeight = SkydownUiTokens.inlinePanelMinHeight)
            .semantics { contentDescription = "$title, $count" },
        shape = RoundedCornerShape(SkydownUiTokens.pillSoftRadius),
        accent = MaterialTheme.colorScheme.onSurface,
        containerAlpha = 0.62f,
        onClick = {
            onClick()
        },
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(
                    horizontal = SkydownUiTokens.segmentCenteredHorizontalPadding,
                    vertical = SkydownUiTokens.linkCompactVerticalPadding,
                ),
            verticalArrangement = Arrangement.spacedBy(8.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
                Icon(icon, null, Modifier.size(18.dp))
                HomeCountBadge(count = count)
            }
            Text(
                text = title,
                style = MaterialTheme.typography.labelSmall,
                fontWeight = FontWeight.SemiBold,
                color = MaterialTheme.colorScheme.onSurface,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }
}

@Composable
private fun HomeOwnerWorkflowRow(
    onRequestFounderBriefing: (FounderBriefingMode) -> Unit,
    founderBriefingModeInFlight: FounderBriefingMode?,
    founderBriefingFeedbackMessage: String?,
    founderBriefingFeedbackIsError: Boolean,
) {
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Text(
            text = stringResource(R.string.home_owner_workflows_title),
            style = MaterialTheme.typography.labelSmall,
            fontWeight = FontWeight.SemiBold,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.58f),
        )
        Text(
            text = stringResource(R.string.home_owner_workflows_subtitle),
            style = MaterialTheme.typography.labelSmall,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.5f),
        )
        com.nash.skyos.ui.component.HomeBriefingFeedback(
            loading = founderBriefingModeInFlight != null, message = founderBriefingFeedbackMessage,
            failed = founderBriefingFeedbackIsError,
        )
        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            HomeQuickActionChip(
                text = if (founderBriefingModeInFlight == FounderBriefingMode.Private) {
                    stringResource(R.string.home_owner_workflows_creating)
                } else {
                    stringResource(R.string.home_owner_workflows_private_analysis)
                },
                icon = Icons.Default.Person,
                onClick = { onRequestFounderBriefing(FounderBriefingMode.Private) },
                enabled = founderBriefingModeInFlight == null,
                isLoading = founderBriefingModeInFlight == FounderBriefingMode.Private,
                modifier = Modifier.weight(1f),
            )
            HomeQuickActionChip(
                text = if (founderBriefingModeInFlight == FounderBriefingMode.Group) {
                    stringResource(R.string.home_owner_workflows_creating)
                } else {
                    stringResource(R.string.home_owner_workflows_group_update)
                },
                icon = Icons.Default.Groups,
                onClick = { onRequestFounderBriefing(FounderBriefingMode.Group) },
                enabled = founderBriefingModeInFlight == null,
                isLoading = founderBriefingModeInFlight == FounderBriefingMode.Group,
                modifier = Modifier.weight(1f),
            )
        }
    }
}

@Composable
private fun HomeProductivityTaskListRow(
    title: String,
    emptyText: String,
    onOpen: () -> Unit,
    count: Int,
    tasks: List<com.nash.skyos.ui.model.ProductivityTaskItem>,
) {
    val now = remember { Date() }
    val dayFormatter = remember { DateFormat.getDateTimeInstance(DateFormat.MEDIUM, DateFormat.SHORT, Locale.getDefault()) }
    val maxVisibleItems = 2
    var isExpanded by rememberSaveable(tasks.size, title) { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingTick)) {
        Row(
            modifier = Modifier.clickable(onClick = onOpen),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(text = title, style = MaterialTheme.typography.labelMedium, fontWeight = FontWeight.SemiBold)
            HomeCountBadge(count = count)
            Icon(
                imageVector = Icons.Default.ChevronRight,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.5f),
                modifier = Modifier.size(14.dp),
            )
        }
        if (tasks.isEmpty()) {
            HomeProductivityEmptyLine(text = emptyText)
        } else {
            val visible = if (isExpanded) tasks else tasks.take(maxVisibleItems)
            visible.forEach { task ->
                val showDueBanner = task.dueAt?.after(now) == true
                val line = buildString {
                    append(task.title)
                    task.dueAt?.let { append(" • ").append(dayFormatter.format(it)) }
                }
                SkydownPremiumInlineSurface(
                    shape = RoundedCornerShape(8.dp),
                    modifier = Modifier.fillMaxWidth(),
                    accent = MaterialTheme.colorScheme.primary,
                    containerAlpha = if (showDueBanner) 0.16f else 0f,
                ) {
                    Text(
                        text = "• $line",
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.9f),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.padding(
                            horizontal = SkydownUiTokens.countBadgeHorizontalPadding,
                            vertical = SkydownUiTokens.stackSpacingNano,
                        ),
                    )
                }
            }
            if (tasks.size > maxVisibleItems) {
                Text(
                    text = if (isExpanded) {
                        stringResource(R.string.home_productivity_show_less)
                    } else {
                        stringResource(R.string.home_productivity_more_count, tasks.size - maxVisibleItems)
                    },
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.58f),
                    modifier = Modifier.clickable { isExpanded = !isExpanded },
                )
            }
        }
    }
}

@Composable
private fun HomeProductivityListRow(
    title: String,
    emptyText: String,
    onOpen: () -> Unit,
    count: Int,
    items: List<String>,
) {
    val maxVisibleItems = 2
    var isExpanded by rememberSaveable(title, items.size) { mutableStateOf(false) }
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingTick)) {
        Row(
            modifier = Modifier.clickable(onClick = onOpen),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(text = title, style = MaterialTheme.typography.labelMedium, fontWeight = FontWeight.SemiBold)
            HomeCountBadge(count = count)
            Icon(
                imageVector = Icons.Default.ChevronRight,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.5f),
                modifier = Modifier.size(14.dp),
            )
        }
        if (items.isEmpty()) {
            HomeProductivityEmptyLine(text = emptyText)
        } else {
            val visibleItems = if (isExpanded) items else items.take(maxVisibleItems)
            visibleItems.forEach { item ->
                Text(
                    text = "• $item",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
            }
            if (items.size > maxVisibleItems) {
                Text(
                    text = if (isExpanded) {
                        stringResource(R.string.home_productivity_show_less)
                    } else {
                        stringResource(R.string.home_productivity_more_count, items.size - maxVisibleItems)
                    },
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.58f),
                    modifier = Modifier.clickable { isExpanded = !isExpanded },
                )
            }
        }
    }
}

@Composable
private fun HomeProductivityEmptyLine(
    text: String,
    modifier: Modifier = Modifier,
) {
    SkydownPremiumInlineSurface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(SkydownUiTokens.pillSoftRadius),
        accent = MaterialTheme.colorScheme.primary,
        borderAlpha = 0.08f,
        containerAlpha = 0.36f,
    ) {
        Row(
            modifier = Modifier.padding(
                horizontal = SkydownUiTokens.inlinePanelHorizontalPadding,
                vertical = SkydownUiTokens.stackSpacingDense,
            ),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(
                modifier = Modifier
                    .size(SkydownUiTokens.statusDotSize)
                    .clip(CircleShape)
                    .background(MaterialTheme.colorScheme.primary.copy(alpha = 0.58f)),
            )
            Text(
                text = text,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }
}

@Composable
private fun HomeCountBadge(count: Int) {
    SkydownPremiumInlineSurface(
        shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
        accent = MaterialTheme.colorScheme.onSurface,
        containerAlpha = 0.10f,
    ) {
        Text(
            text = count.toString(),
            style = MaterialTheme.typography.labelSmall,
            fontWeight = FontWeight.Bold,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.75f),
            modifier = Modifier.padding(
                horizontal = SkydownUiTokens.countBadgeHorizontalPadding,
                vertical = SkydownUiTokens.countBadgeVerticalPadding,
            ),
        )
    }
}

@Composable
private fun HomeQuickActionChip(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    icon: ImageVector? = null,
    countBadge: Int? = null,
    enabled: Boolean = true,
    isLoading: Boolean = false,
) {
    val accessibilityLabel = remember(text, countBadge) {
        if (countBadge != null) "$text, $countBadge" else text
    }
    SkydownPremiumInlineSurface(
        modifier = modifier
            .defaultMinSize(minHeight = 44.dp)
            .semantics { contentDescription = accessibilityLabel },
        shape = RoundedCornerShape(SkydownUiTokens.pillSoftRadius),
        onClick = onClick,
        accent = MaterialTheme.colorScheme.primary,
        containerAlpha = if (enabled) 0.62f else 0.38f,
        enabled = enabled,
    ) {
        Row(
            modifier = Modifier.padding(horizontal = SkydownUiTokens.stackSpacingMicro, vertical = SkydownUiTokens.stackSpacingMicro),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            if (isLoading) {
                SkydownPremiumCircularProgress(
                    modifier = Modifier.size(12.dp),
                    accent = MaterialTheme.colorScheme.primary,
                    strokeWidth = 2.dp,
                )
            }
            if (icon != null) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.82f),
                    modifier = Modifier.size(14.dp),
                )
            }
            Text(
                text = text,
                style = MaterialTheme.typography.labelSmall,
                fontWeight = FontWeight.SemiBold,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
                color = MaterialTheme.colorScheme.onSurface,
            )
        }
        // When countBadge is supplied (owner workflow chips), show it even at 0 — same signal as productivity rows.
        countBadge?.let { count ->
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 2.dp, end = 2.dp),
                contentAlignment = Alignment.TopEnd,
            ) {
                val muted = count == 0
                Box(
                    modifier = Modifier
                        .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
                        .background(
                            if (muted) {
                                MaterialTheme.colorScheme.onSurface.copy(alpha = 0.10f)
                            } else {
                                MaterialTheme.colorScheme.primary.copy(alpha = 0.9f)
                            },
                        )
                        .padding(horizontal = 5.dp, vertical = 1.dp),
                ) {
                    Text(
                        text = count.toString(),
                        style = MaterialTheme.typography.labelSmall,
                        color = if (muted) {
                            MaterialTheme.colorScheme.onSurface.copy(alpha = 0.75f)
                        } else {
                            MaterialTheme.colorScheme.onPrimary
                        },
                        fontWeight = FontWeight.Bold,
                    )
                }
            }
        }
    }
}


@Composable
private fun HomeMediaCluster(
    uiState: HomeUiState,
    showVideo: Boolean,
    onSelectVideo: (Boolean) -> Unit,
    isTrackPlaying: Boolean,
    isVideoPlaying: Boolean,
    player: ExoPlayer,
    onPlayTrackToggle: (com.skydown.shared.model.Track) -> Unit,
    onPlayVideoToggle: (FeaturedVideoHighlight) -> Unit,
    onOpenSpotify: (com.skydown.shared.model.Track) -> Unit,
    onOpenVideoHub: (FeaturedVideoHighlight) -> Unit,
    onOpenOriginal: (FeaturedVideoHighlight) -> Unit,
    heroRegistry: SkydownHeroRegistry? = null,
) {
    Column(
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
    ) {
        HomeMediaSelection(showVideo, onSelectVideo)
        if (showVideo) {
            com.nash.skyos.ui.component.ActiveMusicPreviewTransport()
            Box(Modifier.skydownHeroSource(SkydownHeroSourceId.homeFeaturedVideo, heroRegistry)) {
                HomeLatestVideoCard(
                    uiState = uiState,
                    isPlaying = isVideoPlaying,
                    player = player,
                    onPlayToggle = onPlayVideoToggle,
                    onOpenVideoHub = onOpenVideoHub,
                    onOpenOriginal = onOpenOriginal,
                )
            }
        } else {
        HomeReleasePlaybackCompanion(
            uiState = uiState,
            isPlaying = isTrackPlaying,
            onPlayToggle = onPlayTrackToggle,
            onOpenSpotify = onOpenSpotify,
        )
        }
    }
}

@Composable
private fun HomeAnimatedItem(
    order: Int,
    content: @Composable () -> Unit,
) {
    val reduceMotion = rememberSkydownReduceMotion()
    var visible by remember(order) { mutableStateOf(false) }

    LaunchedEffect(order, reduceMotion) {
        if (!reduceMotion) {
            delay(order.coerceAtMost(4) * SkydownMotionTokens.staggerStepMillis.toLong())
        }
        visible = true
    }

    val fadeSpec: FiniteAnimationSpec<Float> = if (reduceMotion) {
        snap()
    } else {
        skydownTween(SkydownMotionTokens.contentRevealEnterMillis)
    }
    AnimatedVisibility(
        visible = visible,
        enter = fadeIn(animationSpec = fadeSpec),
    ) {
        content()
    }
}


@Composable
private fun HomeSectionBanner(
    title: String,
    subtitle: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    accent: Color,
    tag: String? = null,
) {
    SkydownPremiumInlineSurface(
        modifier = Modifier
            .fillMaxWidth(),
        accent = accent,
        shape = RoundedCornerShape(SkydownUiTokens.compactRadius),
        borderAlpha = 0.16f,
        containerAlpha = 0.62f,
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(
                    horizontal = SkydownUiTokens.inlinePanelHorizontalPadding,
                    vertical = SkydownUiTokens.inlinePanelVerticalPadding,
                ),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(
                modifier = Modifier
                    .size(SkydownUiTokens.portalChipIconSurfaceSize)
                    .clip(CircleShape)
                    .background(accent.copy(alpha = 0.14f)),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = accent,
                    modifier = Modifier.size(SkydownUiTokens.inlinePanelIconSize),
                )
            }
            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline),
            ) {
                Text(
                    text = title,
                    style = MaterialTheme.typography.labelLarge,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurface,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                )
            }
            tag?.takeIf { it.isNotBlank() }?.let { label ->
                BrandStatusChip(
                    text = label,
                    accent = accent,
                    isActive = true,
                )
            }
        }
    }
}

@Composable
private fun HomeReleasePlaybackCompanion(
    uiState: HomeUiState,
    isPlaying: Boolean,
    onPlayToggle: (com.skydown.shared.model.Track) -> Unit,
    onOpenSpotify: (com.skydown.shared.model.Track) -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val preview = com.nash.skyos.ui.component.rememberMusicPreviewSession()
    val playback by preview.state.collectAsStateWithLifecycle()
    val selected = uiState.featuredTrack?.let(playback::isTrack) == true
    val loading = selected && playback.phase == com.nash.skyos.ui.model.MusicPreviewPhase.Loading
    val paused = selected && playback.phase == com.nash.skyos.ui.model.MusicPreviewPhase.Paused
    val failed = selected && playback.phase == com.nash.skyos.ui.model.MusicPreviewPhase.Failed
    Column(
        modifier = Modifier.fillMaxWidth().padding(vertical = SkydownUiTokens.stackSpacingPill)
            .testTag("home.release.companion"),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
    ) {
        if (playback.track != null && !selected) com.nash.skyos.ui.component.ActiveMusicPreviewTransport()
        Text(
            text = stringResource(R.string.home_media_music_subtitle),
            style = MaterialTheme.typography.labelSmall,
            color = colorScheme.onSurfaceVariant,
        )
        val track = uiState.featuredTrack

        if (track == null) {
            Text(
                text = uiState.homeTrackMessage ?: stringResource(R.string.home_track_placeholder),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
            )
            return@Column
        }

        // Release als Bühne: großes Cover, Titel in Bodoni (wie iOS).
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(18.dp),
            verticalAlignment = Alignment.Bottom,
        ) {
            Box(
                modifier = Modifier.size(HomeReleaseStageTokens.coverSize)
                    .shadow(18.dp, RoundedCornerShape(SkydownUiTokens.compactRadius))
                    .clip(RoundedCornerShape(SkydownUiTokens.compactRadius))
                    .background(colorScheme.surfaceVariant),
                contentAlignment = Alignment.Center,
            ) {
                var artworkReady by remember(track.artworkUrl100) { mutableStateOf(false) }
                if (!artworkReady) {
                    Icon(
                        imageVector = Icons.Default.MusicNote,
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.size(24.dp),
                    )
                }
                AsyncImage(
                    model = track.artworkUrl100,
                    contentDescription = null,
                    onLoading = { artworkReady = false },
                    onSuccess = { artworkReady = true },
                    onError = { artworkReady = false },
                    modifier = Modifier.fillMaxSize(),
                    contentScale = ContentScale.Crop,
                )
            }

            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
            ) {
                Text(text = track.trackName, style = HomeReleaseTitleStyle, color = colorScheme.onSurface)
                Text(
                    text = (track.artistName?.takeIf { it.isNotBlank() } ?: "—").uppercase(),
                    style = com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
                )
                val metadata = homeReleaseLine(track.collectionName, track.releaseDate)
                if (metadata.isNotEmpty()) {
                    Text(
                        text = metadata,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.64f),
                    )
                }
            }
        }

        val hasPreview = !track.previewUrl.isNullOrBlank()
        val hasSpotifyTarget = homeHasSpotifyTarget(track)

        Text(
            text = when {
                hasPreview -> stringResource(R.string.home_track_preview_here)
                hasSpotifyTarget -> stringResource(R.string.home_track_open_spotify)
                else -> stringResource(R.string.home_track_ready)
            },
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.64f),
        )

        val controls: @Composable () -> Unit = {
            if (hasPreview) {
                TextButton(
                    onClick = { onPlayToggle(track) },
                    modifier = Modifier.heightIn(min = 48.dp).testTag("home.release.preview"),
                ) {
                    HomeReleasePlayCircle(playing = isPlaying, loading = loading, failed = failed)
                    Spacer(Modifier.width(8.dp))
                    Text(stringResource(when {
                        loading -> R.string.music_player_pause
                        failed -> R.string.music_player_retry_preview
                        isPlaying -> R.string.music_player_pause
                        paused -> R.string.music_player_resume
                        else -> R.string.home_media_play
                    }),
                        color = colorScheme.onSurface)
                }
                if (selected) Text(stringResource(when {
                    failed -> R.string.music_player_failed
                    loading -> R.string.music_player_waiting
                    paused -> R.string.music_player_paused
                    else -> R.string.music_player_playing
                }), style = MaterialTheme.typography.bodySmall,
                    color = if (failed) colorScheme.error else colorScheme.onSurfaceVariant)
            }

            if (hasSpotifyTarget) {
                val spotifyView = LocalView.current
                TextButton(
                    // Premium-Audit 04.12.: kantenloser Link mit Haptik (iOS gleich).
                    onClick = { spotifyView.performSkydownHaptic(SkydownHapticKind.Selection); onOpenSpotify(track) },
                    modifier = Modifier.heightIn(min = 48.dp).testTag("home.release.spotify"),
                ) {
                    Icon(Icons.Default.MusicNote, contentDescription = null, tint = colorScheme.onSurface)
                    Spacer(Modifier.width(8.dp))
                    Text(stringResource(R.string.home_spotify_open), color = colorScheme.onSurface)
                }
            }
        }
        if (LocalDensity.current.fontScale >= 1.5f) {
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) { controls() }
        } else {
            Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) { controls() }
        }
    }
}

@Composable
private fun HomeLatestVideoCard(
    uiState: HomeUiState,
    isPlaying: Boolean,
    player: ExoPlayer,
    onPlayToggle: (FeaturedVideoHighlight) -> Unit,
    onOpenVideoHub: (FeaturedVideoHighlight) -> Unit,
    onOpenOriginal: (FeaturedVideoHighlight) -> Unit,
) {
    SkydownCard(contentPadding = PaddingValues(SkydownUiTokens.cardPadding)) {
        HomeSectionBanner(
            title = stringResource(R.string.home_media_video_title),
            subtitle = stringResource(R.string.home_media_video_subtitle),
            icon = Icons.Default.Movie,
            accent = InstagramOrange,
        )
        val video = uiState.featuredVideo

        if (video == null) {
            Text(
                text = uiState.homeVideoMessage ?: stringResource(R.string.home_video_placeholder),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                modifier = Modifier.padding(top = 8.dp),
            )
            return@SkydownCard
        }

        Row(
            modifier = Modifier.padding(top = 12.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed),
            verticalAlignment = Alignment.Top,
        ) {
            BrandPreviewFrame(
                accent = InstagramOrange,
                modifier = Modifier
                    .size(86.dp),
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .background(MaterialTheme.colorScheme.secondaryContainer),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(
                        imageVector = Icons.Default.Movie,
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.onSecondaryContainer,
                        modifier = Modifier.size(34.dp),
                    )
                }
            }

            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
            ) {
                Text(
                    text = video.title,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                )
                if (video.projectName.isNotBlank()) {
                    Text(
                        text = video.projectName,
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
                    )
                }
                if (video.notes.isNotBlank()) {
                    Text(
                        text = video.notes,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.64f),
                    )
                }
            }
        }

        Text(
            text = when {
                video.usesEmbeddedPreview -> stringResource(R.string.home_video_preview_here)
                video.supportsInlinePlayback -> stringResource(R.string.home_video_in_app)
                else -> stringResource(R.string.home_video_open_original)
            },
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.64f),
            modifier = Modifier.padding(top = 14.dp),
        )

        if (video.usesEmbeddedPreview) {
            ExternalVideoWebPlayer(
                url = video.inlineEmbedUrl,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(220.dp)
                    .padding(top = 14.dp)
                    .clip(MaterialTheme.shapes.extraLarge),
            )
        } else if (video.nativePlaybackUrl.isNotBlank()) {
            AndroidView(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(220.dp)
                    .padding(top = 14.dp)
                    .clip(MaterialTheme.shapes.extraLarge),
                factory = { playerContext ->
                    PlayerView(playerContext).apply {
                        useController = false
                        this.player = player
                    }
                },
                update = { view ->
                    view.player = player
                },
            )
        } else {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(220.dp)
                    .padding(top = 14.dp)
                    .clip(MaterialTheme.shapes.extraLarge)
                    .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.58f)),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = if (video.openUrl.isBlank()) {
                        stringResource(R.string.home_video_no_link)
                    } else {
                        stringResource(R.string.home_video_open_original)
                    },
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                )
            }
        }

        if (video.nativePlaybackUrl.isNotBlank()) {
            HomeMediaActionButton(
                label = if (isPlaying) {
                    stringResource(R.string.track_action_preview_pause)
                } else {
                    stringResource(R.string.home_media_play)
                },
                isActive = isPlaying,
                accent = InstagramOrange,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 14.dp),
                onClick = { onPlayToggle(video) },
            )
        } else if (video.openUrl.isNotBlank() || video.inlineEmbedUrl.isNotBlank()) {
            HomeMediaActionButton(
                label = stringResource(R.string.home_video_open),
                isActive = false,
                accent = InstagramOrange,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 14.dp),
                onClick = { onOpenOriginal(video) },
            )
        } else if (video.supportsInlinePlayback) {
            HomeMediaActionButton(
                label = stringResource(R.string.home_video_open_hub),
                isActive = false,
                accent = InstagramOrange,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 14.dp),
                onClick = { onOpenVideoHub(video) },
            )
        }
    }
}

@Composable
private fun HomeMediaActionButton(
    label: String,
    isActive: Boolean,
    accent: Color,
    modifier: Modifier = Modifier,
    onClick: () -> Unit,
) {
    BrandActionButton(
        text = label,
        onClick = onClick,
        accent = accent,
        modifier = modifier,
        icon = if (isActive) Icons.Default.Pause else Icons.Default.PlayArrow,
        filled = isActive,
    )
}


private fun homeTrackedSignalCount(uiState: HomeUiState): Int = listOf(
    uiState.featuredTrack,
    uiState.featuredVideo,
).count { it != null }

private fun homeHasSpotifyTarget(track: com.skydown.shared.model.Track): Boolean {
    return homeResolvedSpotifyTrackId(track) != null ||
        homeResolvedSpotifyArtistId(track) != null ||
        !track.externalUrl.isNullOrBlank()
}

private fun homeResolvedSpotifyTrackId(track: com.skydown.shared.model.Track): String? {
    if (!track.spotifyTrackId.isNullOrBlank()) return track.spotifyTrackId
    val externalUrl = track.externalUrl ?: return null
    val parsed = Uri.parse(externalUrl)
    val pathSegments = parsed.pathSegments
    val trackIndex = pathSegments.indexOf("track")
    if (trackIndex == -1 || trackIndex + 1 >= pathSegments.size) return null
    return pathSegments[trackIndex + 1]
}

private fun homeResolvedSpotifyArtistId(track: com.skydown.shared.model.Track): String? {
    if (!track.spotifyArtistId.isNullOrBlank()) return track.spotifyArtistId
    val externalUrl = track.externalUrl ?: return null
    val parsed = Uri.parse(externalUrl)
    val pathSegments = parsed.pathSegments
    val artistIndex = pathSegments.indexOf("artist")
    if (artistIndex == -1 || artistIndex + 1 >= pathSegments.size) return null
    return pathSegments[artistIndex + 1]
}

private enum class FounderBriefingMode(val wireValue: String) {
    Private("private"),
    Group("group"),
}

private data class FounderBriefingSheetState(
    val mode: FounderBriefingMode,
    val title: String,
    val body: String,
    val metaLine: String? = null,
    val isShareable: Boolean = true,
) {
    val shareText: String get() = listOfNotNull(title, metaLine, founderBriefingDisplayText(body),
        "Momentaufnahme, kein Livebericht. Quelldaten können älter sein; spätere Änderungen sind nicht enthalten.")
        .filter { it.isNotBlank() }.joinToString("\n\n")
}

@Composable
private fun FounderBriefingReadableBody(raw: String) {
    val lines = remember(raw) {
        raw.lineSequence()
            .map { it.trimEnd() }
            .toList()
    }
    val numberedLine = remember { Regex("^\\d+\\.\\s+.+") }

    Column(
        modifier = Modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(7.dp),
    ) {
        lines.forEach { line ->
            val trimmed = line.trim()
            when {
                trimmed.isBlank() -> Spacer(modifier = Modifier.height(2.dp))
                trimmed == "---" -> Spacer(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(1.dp)
                        .background(MaterialTheme.colorScheme.outline.copy(alpha = 0.18f)),
                )
                trimmed.startsWith("# ") -> Text(
                    text = cleanFounderBriefingInline(trimmed.removePrefix("# ")),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                trimmed.startsWith("## ") -> Text(
                    text = cleanFounderBriefingInline(trimmed.removePrefix("## ")),
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.padding(top = 6.dp),
                )
                trimmed.startsWith("- ") -> Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    Text(
                        text = "-",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.primary,
                    )
                    Text(
                        text = cleanFounderBriefingInline(trimmed.removePrefix("- ")),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.9f),
                        modifier = Modifier.weight(1f),
                    )
                }
                numberedLine.matches(trimmed) -> Text(
                    text = cleanFounderBriefingInline(trimmed),
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.onSurface,
                )
                else -> Text(
                    text = cleanFounderBriefingInline(trimmed),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.86f),
                )
            }
        }
    }
}

private fun cleanFounderBriefingInline(raw: String): String {
    return raw
        .replace("**", "")
        .replace("*", "")
        .replace("`", "")
        .trim()
}

private fun founderBriefingDisplayText(raw: String): String {
    return raw
        .lineSequence()
        .map { line ->
            val trimmed = line.trim()
            when {
                trimmed == "---" -> ""
                trimmed.startsWith("## ") -> "\n" + trimmed.removePrefix("## ").trim()
                trimmed.startsWith("# ") -> trimmed.removePrefix("# ").trim()
                else -> trimmed
            }
                .replace("**", "")
                .replace("*", "")
                .replace("`", "")
        }
        .joinToString("\n")
        .replace(Regex("\n{3,}"), "\n\n")
        .trim()
}

/**
 * Eine Zeile Status aus [briefingMeta] (Cloud Function), fuer Private + Group.
 */
private fun formatBriefingMetaLine(
    context: Context,
    raw: Any?,
): String? {
    val m = raw as? Map<*, *> ?: return null
    if (m.isEmpty()) return null
    val parts = ArrayList<String>(4)
    (m["generatedAt"] as? String)?.let { raw ->
        runCatching { java.time.Instant.parse(raw) }.getOrNull()?.let { timestamp ->
            val formatted = java.time.format.DateTimeFormatter.ofPattern("dd.MM.yyyy HH:mm 'UTC'")
                .withZone(java.time.ZoneOffset.UTC).format(timestamp)
            parts.add("Bericht erstellt $formatted")
        }
    }
    (m["businessDate"] as? String)?.trim()?.takeIf { it.isNotEmpty() }?.let {
        parts.add(context.getString(R.string.home_owner_briefing_meta_report_day, it))
    }
    when (val q = (m["dataQuality"] as? String)?.trim()?.lowercase().orEmpty()) {
        "complete" -> parts.add(context.getString(R.string.home_owner_briefing_meta_data_complete))
        "partial" -> parts.add(context.getString(R.string.home_owner_briefing_meta_data_partial))
        "no_kpi_doc" -> parts.add(context.getString(R.string.home_owner_briefing_meta_kpi_doc_missing))
        else -> if (q.isNotEmpty()) parts.add(q)
    }
    (m["kpiUpdatedAt"] as? String)?.trim()?.takeIf { it.isNotEmpty() }?.let { k ->
        val short = if (k.length > 36) k.take(36) + "…" else k
        parts.add(context.getString(R.string.home_owner_briefing_meta_kpi_label, short))
    }
    if (parts.isEmpty()) return null
    return parts.joinToString(" · ")
}

private fun jsonObjectToKotlinMap(json: JSONObject): Map<String, Any?> {
    val keys = json.keys().asSequence().toList()
    return buildMap {
        for (key in keys) {
            put(key, json.opt(key))
        }
    }
}

private fun parseJsonObject(raw: String?): JSONObject? {
    val trimmed = raw?.trim().orEmpty()
    if (trimmed.isBlank()) return null
    return runCatching { JSONObject(trimmed) }.getOrNull()
}

private fun coerceAnyToTrimmedString(value: Any?, maxChars: Int = 12000, depth: Int = 0): String {
    if (depth > 12 || maxChars < 1) return ""
    return when (value) {
        null -> ""
        is String -> value.trim().take(maxChars)
        is Map<*, *> -> coerceMapToBriefingString(value, maxChars, depth)
        is List<*> -> {
            for (item in value) {
                val piece = coerceAnyToTrimmedString(item, maxChars, depth + 1)
                if (piece.isNotBlank()) return piece
            }
            runCatching { JSONArray(value).toString() }.getOrNull()?.trim()?.take(maxChars).orEmpty()
        }
        else -> value.toString().trim().take(maxChars)
    }
}

/** Firebase Callable maps may nest briefing text; JSONObject.put often fails on mixed types → empty. */
private fun coerceMapToBriefingString(map: Map<*, *>, maxChars: Int, depth: Int): String {
    val textKeys = listOf(
        "founderBriefingMarkdown",
        "briefingPrivate", "briefingGroup", "briefingResults", "text", "content", "message", "summary",
        "description", "output", "body",
        "private", "group", "reply", "result", "markdown", "value",
    )
    for (key in textKeys) {
        val v = map[key] ?: continue
        when (v) {
            is String -> if (v.isNotBlank()) return v.trim().take(maxChars)
            is Map<*, *> -> {
                val nested = coerceAnyToTrimmedString(v, maxChars, depth + 1)
                if (nested.isNotBlank()) return nested
            }
            is List<*> -> {
                for (item in v) {
                    val nested = coerceAnyToTrimmedString(item, maxChars, depth + 1)
                    if (nested.isNotBlank()) return nested
                }
            }
            else -> {
                val s = v.toString().trim()
                if (s.isNotBlank() && s != "{}" && s != "[]" && s != "null") return s.take(maxChars)
            }
        }
    }
    for ((rawKey, rawVal) in map) {
        val key = rawKey as? String ?: continue
        if (key in textKeys) continue
        when (rawVal) {
            is Map<*, *>, is List<*> -> {
                val nested = coerceAnyToTrimmedString(rawVal, maxChars, depth + 1)
                if (nested.isNotBlank()) return nested
            }
            is String -> if (rawVal.isNotBlank()) return rawVal.trim().take(maxChars)
            else -> Unit
        }
    }
    return runCatching {
        val json = JSONObject()
        for ((rawKey, rawVal) in map) {
            val key = rawKey as? String ?: continue
            when (rawVal) {
                null -> json.put(key, JSONObject.NULL)
                is String, is Number, is Boolean -> json.put(key, rawVal)
                else -> json.put(key, rawVal.toString())
            }
        }
        json.toString().trim().take(maxChars)
    }.getOrElse {
        map.entries.joinToString(
            separator = "\n",
            limit = 40,
            truncated = "\n…",
        ) { entry ->
            val k = entry.key?.toString() ?: "?"
            val v = coerceAnyToTrimmedString(entry.value, minOf(800, maxChars), depth + 1)
            "$k=$v"
        }.trim().take(maxChars)
    }
}

private fun unwrapAutomationEnvelope(map: Map<*, *>?): Map<*, *>? {
    if (map == null) return null
    if (!map.containsKey("body")) return null
    // Only un-wrap { status, headers, body } / Activepieces-style envelopes, not any map
    // that also has a "body" key next to a top-level "private" or "message".
    if (!map.containsKey("status") && !map.containsKey("headers")) return null
    val statusRaw = map["status"]
    val status = when (statusRaw) {
        is Number -> statusRaw.toInt()
        is String -> statusRaw.trim().toIntOrNull()
        else -> null
    }
    val body = map["body"] ?: return null
    // Activepieces sometimes returns status as string ("200"). Treat unknown/missing as OK if body exists.
    if (status != null && status != 200) return null
    return when (body) {
        is Map<*, *> -> body
        is String -> parseJsonObject(body)?.let(::jsonObjectToKotlinMap)
        else -> null
    }
}

private fun bodyMapFrom(map: Map<*, *>?): Map<*, *>? {
    val direct = map?.get("body") ?: return null
    return when (direct) {
        is Map<*, *> -> direct
        is String -> parseJsonObject(direct)?.let(::jsonObjectToKotlinMap)
        else -> null
    }
}

private fun unwrapAutomationResponseMap(root: Map<*, *>): Map<*, *> {
    var m: Map<*, *> = root
    var guard = 0
    while (guard < 10) {
        guard++
        val e0 = unwrapAutomationEnvelope(m)
        if (e0 != null) {
            m = e0
            continue
        }
        val d = m["data"] as? Map<*, *>
        val e1 = d?.let { unwrapAutomationEnvelope(it) }
        if (e1 != null) {
            m = e1
            continue
        }
        // If data / root looks like the HTTP envelope, peel body even without unwrap (edge case).
        if (d != null && (d.containsKey("status") || d.containsKey("headers"))) {
            val b = bodyMapFrom(d)
            if (b != null) {
                m = b
                continue
            }
        }
        if (m.containsKey("status") || m.containsKey("headers")) {
            val b = bodyMapFrom(m)
            if (b != null) {
                m = b
                continue
            }
        }
        break
    }
    return m
}

/**
 * Callable often sets [message] to a human summary while [private] / [results] stay empty.
 * Filter out the short “Test an … gesendet” style status lines, and **empty JSON** like `"{}"` /
 * `"[]"` (Cloud Functions / Activepieces sometimes stringify an empty object as the message).
 */
private fun isGenericWorkflowStatusMessage(message: String): Boolean {
    val t = message.trim()
    if (t.isEmpty()) return true
    if (t.length <= 3 && t.equals("ok", true)) return true
    val lower = t.lowercase(Locale.ROOT)
    if (t.length < 200) {
        if (lower.startsWith("test an ") && (lower.contains("gesendet") || lower.contains("vollständig"))) {
            return true
        }
        if (lower.startsWith("test for ") && (lower.contains("sent") || lower.contains("submitted"))) {
            return true
        }
    }
    return false
}

/**
 * @return true if [message] must not be shown as the briefing body (placeholders, empty JSON, “null” string).
 */
private fun isUnusableAsCallableBriefingText(message: String): Boolean {
    if (isGenericWorkflowStatusMessage(message)) return true
    val t = message.trim()
    if (t == "{}" || t == "[]") return true
    if (t.equals("null", ignoreCase = true) && t.length == 4) return true
    if (t.startsWith("{") && t.endsWith("}")) {
        val keyCount = runCatching { JSONObject(t).length() }.getOrNull() ?: -1
        if (keyCount == 0) return true
    } else if (t.startsWith("[") && t.endsWith("]")) {
        val len = runCatching { JSONArray(t).length() }.getOrNull() ?: -1
        if (len == 0) return true
    }
    return false
}

private suspend fun requestFounderBriefingFromCallable(
    context: Context,
    uid: String,
    mode: FounderBriefingMode,
): FounderBriefingSheetState? {
    val functions = FirebaseFunctions.getInstance("us-central1")
    val formatter = SimpleDateFormat("yyyy-MM-dd", Locale.US)
    val requestId = "android-home-${mode.wireValue}-${System.currentTimeMillis()}"
    val payload = mapOf(
        "trigger" to "home_founder_briefing",
        "source" to "android_home_owner_buttons",
        "automationScope" to "owner",
        "data" to mapOf(
            "uid" to uid,
            "mode" to "briefing",
            "briefingTarget" to mode.wireValue,
            "date" to formatter.format(Date()),
            "requestId" to requestId,
            "isOwner" to true,
        ),
    )
    val callableResult = runCatching {
        functions.callWithAppCheckRetry(
            functionName = "triggerWorkflowAutomation",
            payload = payload,
        )
    }.getOrElse { error ->
        Log.e("FounderBriefing", "callWithAppCheckRetry threw", error)
        return null
    }

    val result = callableResult
    val rootData = result.data as? Map<*, *> ?: run {
        Log.e("FounderBriefing", "callableResult.data is not a map: ${result.data?.javaClass?.name}")
        return null
    }
    Log.e(
        "FounderBriefing",
        "triggerWorkflowAutomation raw keys=${rootData.keys.joinToString(",")}",
    )
    val resolvedRoot = unwrapAutomationResponseMap(rootData)
    val data = (resolvedRoot["data"] as? Map<*, *>) ?: resolvedRoot
    val bodyMap =
        bodyMapFrom(data) ?:
            bodyMapFrom(resolvedRoot) ?:
            (unwrapAutomationEnvelope(resolvedRoot) ?: unwrapAutomationEnvelope(data))

    val responseForWebhookJsonObj = run {
        val raw =
            (bodyMap?.get("responseForWebhookJson") as? String)?.trim().orEmpty().ifBlank { null }
                ?: (data["responseForWebhookJson"] as? String)?.trim().orEmpty().ifBlank { null }
                ?: (resolvedRoot["responseForWebhookJson"] as? String)?.trim().orEmpty().ifBlank { null }
        parseJsonObject(raw)
    }

    val nestedBodyJson = (data["body"] as? String)?.trim().takeUnless { it.isNullOrBlank() }?.let { raw ->
        runCatching { JSONObject(raw) }.getOrNull()
    } ?: (resolvedRoot["body"] as? String)?.trim().takeUnless { it.isNullOrBlank() }?.let { raw ->
        runCatching { JSONObject(raw) }.getOrNull()
    }

    val topLevelMessage = listOf(
        data["message"],
        resolvedRoot["message"],
        bodyMap?.get("message"),
        responseForWebhookJsonObj?.optString("message"),
        nestedBodyJson?.optString("message"),
    ).map { coerceAnyToTrimmedString(it) }.firstOrNull { it.isNotBlank() }.orEmpty()

    val rawResults = bodyMap?.get("briefingResults")
        ?: data["briefingResults"]
        ?: resolvedRoot["briefingResults"]
        ?: bodyMap?.get("results")
        ?: data["results"]
        ?: resolvedRoot["results"]
    val dataBodyMap = data["body"] as? Map<*, *>
    val rootBodyMap = resolvedRoot["body"] as? Map<*, *>
    val privatePreview = listOf(
        bodyMap?.get("founderBriefingMarkdown"),
        data["founderBriefingMarkdown"],
        resolvedRoot["founderBriefingMarkdown"],
        bodyMap?.get("briefingPrivate"),
        data["briefingPrivate"],
        resolvedRoot["briefingPrivate"],
        bodyMap?.get("private"),
        dataBodyMap?.get("briefingPrivate"),
        rootBodyMap?.get("briefingPrivate"),
        dataBodyMap?.get("founderBriefingMarkdown"),
        rootBodyMap?.get("founderBriefingMarkdown"),
        responseForWebhookJsonObj?.opt("private"),
        nestedBodyJson?.opt("private"),
        dataBodyMap?.get("private"),
        rootBodyMap?.get("private"),
        data["private"],
        resolvedRoot["private"],
    ).map { coerceAnyToTrimmedString(it) }.firstOrNull { it.isNotBlank() }.orEmpty()
    val resultCountForLog = when (rawResults) {
        is List<*> -> rawResults.size
        is Map<*, *> -> rawResults.size
        else -> 0
    }
    Log.d(
        "FounderBriefing",
        "resolved keys=${resolvedRoot.keys.joinToString(",")} | data keys=${data.keys.joinToString(",")} | body keys=${bodyMap?.keys?.joinToString(",")} | previewLen=${privatePreview.length} | messageLen=${topLevelMessage.length} msgUsable=${!isUnusableAsCallableBriefingText(topLevelMessage)} | resultsType=${rawResults?.javaClass?.simpleName} resultsN=$resultCountForLog",
    )
    val workflowStatus = (
        (data["workflowStatus"] as? String)
            ?: (bodyMap?.get("workflowStatus") as? String)
            ?: responseForWebhookJsonObj?.optString("workflowStatus")
            ?: (resolvedRoot["workflowStatus"] as? String)
    )?.trim()?.lowercase().orEmpty()
    if (workflowStatus == "failed") {
        val message = (
            (data["message"] as? String)
                ?: (bodyMap?.get("message") as? String)
                ?: responseForWebhookJsonObj?.optString("message")
                ?: (resolvedRoot["message"] as? String)
        )?.trim().orEmpty()
        throw IllegalStateException(
            if (message.isBlank()) "Workflow konnte nicht abgeschlossen werden."
            else message
        )
    }
    if (workflowStatus in setOf("queued", "running", "pending")) {
        throw IllegalStateException("Das Briefing wird noch verarbeitet. Bitte nicht sofort erneut starten.")
    }

    val resultEntries: List<*> = when (rawResults) {
        is List<*> -> rawResults
        is Map<*, *> -> rawResults.values.toList()
        else -> emptyList<Any>()
    }
    var privateText = ""
    var groupText = ""
    var fallbackText = ""

    val directPrivate = listOf(
        data["founderBriefingMarkdown"],
        resolvedRoot["founderBriefingMarkdown"],
        bodyMap?.get("founderBriefingMarkdown"),
        data["briefingPrivate"],
        resolvedRoot["briefingPrivate"],
        bodyMap?.get("briefingPrivate"),
        dataBodyMap?.get("briefingPrivate"),
        rootBodyMap?.get("briefingPrivate"),
        dataBodyMap?.get("founderBriefingMarkdown"),
        rootBodyMap?.get("founderBriefingMarkdown"),
        data["private"],
        resolvedRoot["private"],
        bodyMap?.get("private"),
        dataBodyMap?.get("private"),
        rootBodyMap?.get("private"),
        responseForWebhookJsonObj?.opt("private"),
        nestedBodyJson?.opt("private"),
    ).map { coerceAnyToTrimmedString(it) }.firstOrNull { it.isNotBlank() }.orEmpty()
    val directGroup = listOf(
        data["briefingGroup"],
        resolvedRoot["briefingGroup"],
        bodyMap?.get("briefingGroup"),
        data["group"],
        resolvedRoot["group"],
        bodyMap?.get("group"),
        responseForWebhookJsonObj?.opt("group"),
        nestedBodyJson?.opt("group"),
    ).map { coerceAnyToTrimmedString(it) }.firstOrNull { it.isNotBlank() }.orEmpty()
    if (directPrivate.isNotBlank()) {
        privateText = directPrivate
        fallbackText = directPrivate
    }
    if (directGroup.isNotBlank()) {
        groupText = directGroup
        if (fallbackText.isBlank()) fallbackText = directGroup
    }

    val responseForWebhook =
        (bodyMap?.get("responseForWebhook") as? Map<*, *>)
            ?: (data["responseForWebhook"] as? Map<*, *>)
            ?: (resolvedRoot["responseForWebhook"] as? Map<*, *>)
    if (privateText.isBlank()) {
        privateText = listOf(
            responseForWebhook?.get("private"),
            findFirstNonBlankStringByKeys(resolvedRoot, setOf("private")),
        ).map { coerceAnyToTrimmedString(it) }.firstOrNull { it.isNotBlank() }.orEmpty()
    }
    if (groupText.isBlank()) {
        groupText = listOf(
            responseForWebhook?.get("group"),
            findFirstNonBlankStringByKeys(resolvedRoot, setOf("group")),
        ).map { coerceAnyToTrimmedString(it) }.firstOrNull { it.isNotBlank() }.orEmpty()
    }
    if (fallbackText.isBlank()) {
        fallbackText = findFirstNonBlankStringByKeys(resolvedRoot, setOf("content", "text", "private", "group"))
    }

    for (rawEntry in resultEntries) {
        when (rawEntry) {
            is String -> {
                val t = rawEntry.trim()
                if (t.isNotBlank() && fallbackText.isBlank()) fallbackText = t
            }
            is Map<*, *> -> {
                val entry = rawEntry
                val entryType = (entry["type"] as? String)?.trim()?.lowercase().orEmpty()
                if (entryType == "workflow") continue
                val content = extractBriefingTextFromAutomationResultEntry(entry)
                if (content.isBlank()) continue
                if (fallbackText.isBlank()) fallbackText = content
                val title = (entry["title"] as? String)?.trim()?.lowercase().orEmpty()
                when {
                    title.contains("private") || title.contains("only me") || title.contains("nur") ->
                        privateText = content
                    title.contains("group") || title.contains("gruppe") || title.contains("team") ->
                        groupText = content
                    else -> {
                        if (privateText.isBlank() && mode == FounderBriefingMode.Private) {
                            privateText = content
                        }
                        // Unlabelled text is not a confirmed team-safe export.
                    }
                }
            }
            else -> Unit
        }
    }

    val messageFallback = topLevelMessage.takeUnless { isUnusableAsCallableBriefingText(it) }.orEmpty()
    val text = if (mode == FounderBriefingMode.Private) {
        privateText.ifBlank { fallbackText }.ifBlank { messageFallback }
    } else {
        groupText
    }
    if (text.isBlank()) {
        val errMessage = (data["message"] as? String)?.trim().orEmpty()
        val msgHint =
            "msgLen=${topLevelMessage.length} msgRejected=${topLevelMessage.isNotBlank() && isUnusableAsCallableBriefingText(topLevelMessage)}"
        val debugSummary =
            "DBG preview=${privatePreview.isNotBlank()} private=${privateText.isNotBlank()} group=${groupText.isNotBlank()} fallback=${fallbackText.isNotBlank()} $msgHint keys=${resolvedRoot.keys.joinToString(",")}"
        val userMessage = when {
            errMessage.isNotBlank() && !isUnusableAsCallableBriefingText(errMessage) -> errMessage
            else -> context.getString(R.string.home_owner_briefing_empty_body)
        }
        Log.e("FounderBriefing", "Briefing leer. $debugSummary | callableMessage=$errMessage")
        error(userMessage)
    }
    val rawBriefingMeta = data["briefingMeta"]
        ?: resolvedRoot["briefingMeta"]
        ?: bodyMap?.get("briefingMeta")
    return FounderBriefingSheetState(
        mode = mode,
        title = if (mode == FounderBriefingMode.Private) {
            context.getString(R.string.home_owner_briefing_title_private)
        } else {
            context.getString(R.string.home_owner_briefing_title_group)
        },
        body = text,
        metaLine = formatBriefingMetaLine(context, rawBriefingMeta),
    )
}

private fun findFirstNonBlankStringByKeys(
    value: Any?,
    keys: Set<String>,
): String {
    when (value) {
        is Map<*, *> -> {
            for ((rawKey, rawVal) in value) {
                val key = rawKey as? String ?: continue
                if (key in keys) {
                    val candidate = coerceAnyToTrimmedString(rawVal)
                    if (candidate.isNotBlank()) return candidate
                }
            }
            for ((_, nested) in value) {
                val nestedHit = findFirstNonBlankStringByKeys(nested, keys)
                if (nestedHit.isNotBlank()) return nestedHit
            }
        }
        is List<*> -> {
            for (entry in value) {
                val nestedHit = findFirstNonBlankStringByKeys(entry, keys)
                if (nestedHit.isNotBlank()) return nestedHit
            }
        }
    }
    return ""
}

/** Text fields returned by Firebase Functions / Activepieces agent result normalization. */
private fun extractBriefingTextFromAutomationResultEntry(entry: Map<*, *>): String {
    val kind = (entry["type"] as? String)?.trim()?.lowercase(Locale.ROOT).orEmpty()
    if (kind == "table") {
        val table = formatFounderAutomationTableResult(entry)
        if (table.isNotBlank()) return table
    }
    for (key in listOf("text", "content", "message", "summary", "description", "output", "body")) {
        val chunk = coerceAnyToTrimmedString(entry[key])
        if (chunk.isNotBlank()) return chunk
    }
    val html = coerceAnyToTrimmedString(entry["html"])
    if (html.isNotBlank()) {
        return html.replace(Regex("<[^>]+>"), " ").replace(Regex("\\s+"), " ").trim()
    }
    return ""
}

/** Renders Activepieces `type: "table"` blocks (columns + rows) as plain text for the briefing sheet. */
private fun formatFounderAutomationTableResult(entry: Map<*, *>): String {
    val columns = entry["columns"] as? List<*> ?: return ""
    val rows = entry["rows"] as? List<*> ?: return ""
    if (columns.isEmpty() || rows.isEmpty()) return ""
    val colLabels = columns.map { coerceAnyToTrimmedString(it) }
    val lines = ArrayList<String>(rows.size + 1)
    lines.add(colLabels.joinToString(" | "))
    for (row in rows) {
        val cells: List<String> = when (row) {
            is List<*> -> {
                val r = row.map { coerceAnyToTrimmedString(it) }
                if (r.size >= colLabels.size) {
                    r.take(colLabels.size)
                } else {
                    r + List(colLabels.size - r.size) { "" }
                }
            }
            is Map<*, *> -> colLabels.map { k -> coerceAnyToTrimmedString(row[k]) }
            else -> listOf(coerceAnyToTrimmedString(row))
        }
        lines.add(cells.joinToString(" | "))
    }
    return lines.joinToString("\n")
}

private fun shareFounderBriefingToWhatsApp(context: android.content.Context, text: String) {
    val intent = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_TEXT, text)
        setPackage("com.whatsapp")
    }
    if (runCatching { context.packageManager.resolveActivity(intent, 0) }.getOrNull() != null) {
        openExternalIntent(
            context = context,
            intent = intent,
            missingMessage = "WhatsApp konnte nicht geöffnet werden.",
        )
    } else {
        shareAiText(context, "Founder Briefing", text)
    }
}

private const val homeDestinationNicmaProducer = "home_nicma_producer"
private const val homeDestinationVideoHub = "home_video_hub"
/** LazyColumn index of [HomeMediaCluster]: entry, destinations, media, workspace/world, footer. */
private const val homeMediaClusterSectionIndex = 2
private const val homeSignalTotal = 2
