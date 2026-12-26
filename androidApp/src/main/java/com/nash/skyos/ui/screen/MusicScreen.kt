package com.nash.skyos.ui.screen
import com.nash.skyos.ui.component.skydownHeroSource
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import androidx.compose.material3.TextButton
import androidx.compose.runtime.saveable.rememberSaveable
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.data.MusicArtistSearch

import android.net.Uri
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.spring
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.Logout
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.Person
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.R
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.ArtistPagesStore
import coil3.compose.AsyncImage
import com.nash.skyos.ui.component.AppTopBarSessionActions
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownTopBarTitle
import com.nash.skyos.ui.component.SkydownMotionTokens
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownTween
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.rememberUsesCompactVisualDensity
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.skydownPanelSurface
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.model.canonicalSpotifyArtistUrlForMusicArtist
import com.nash.skyos.ui.model.musicArtistKey
import com.nash.skyos.ui.model.canonicalZweizweiArtistName
import com.nash.skyos.ui.model.MusicCatalogEntryDecision
import com.nash.skyos.ui.theme.SkydownMusicArtistNameTextStyle
import com.nash.skyos.ui.theme.SpotifyGreen
import com.nash.skyos.ui.theme.skydownAccent
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownSpotify
import com.nash.skyos.ui.viewmodel.MusicViewModel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
@Suppress("UNUSED_PARAMETER")
fun MusicScreen(
    onBack: (() -> Unit)? = null,
    onOpenStudio: (() -> Unit)? = null,
    initialArtist: String? = null,
    initialArtistRequestRevision: Long = 0L,
    initialTrackId: Int? = null,
    autoOpenSelectedTrackInSpotify: Boolean = false,
    onOpenCart: (() -> Unit)? = null,
    onOpenProfile: (() -> Unit)? = null,
    onOpenSettings: (() -> Unit)? = null,
    onGuestSignIn: (() -> Unit)? = null,
    onOpenArtistPage: ((String) -> Unit)? = null,
    onArtistContextChange: ((String) -> Unit)? = null,
    viewModel: MusicViewModel = viewModel(),
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val screenHeader by AppContainer.screenHeaderSettingsRepository.settings.collectAsStateWithLifecycle()
    val artistPages by ArtistPagesStore.pages.collectAsStateWithLifecycle()
    val selectedCatalogPage = com.nash.skyos.data.ArtistPageCatalog.resolve(artistPages, uiState.selectedArtist)
    val compactVisualDensity = rememberUsesCompactVisualDensity()
    val scroll = rememberScrollState()
    val reduceMotion = rememberSkydownReduceMotion()
    val viewportScope = rememberCoroutineScope()
    var artistSearch by rememberSaveable { mutableStateOf("") }
    var handledArtistRequestRevision by rememberSaveable { mutableLongStateOf(0L) }

    LaunchedEffect(uiState.selectedArtist) {
        onArtistContextChange?.invoke(uiState.selectedArtist)
    }

    LaunchedEffect(initialArtist, initialArtistRequestRevision) {
        val decision = MusicCatalogEntryDecision.resolve(
            requestedArtist = initialArtist,
            selectedArtist = viewModel.uiState.value.selectedArtist,
            requestRevision = initialArtistRequestRevision,
            handledRevision = handledArtistRequestRevision,
            identity = { musicArtistKey(canonicalZweizweiArtistName(it)) },
        ) ?: return@LaunchedEffect
        handledArtistRequestRevision = decision.handledRevision
        if (decision.shouldSelectArtist) {
            viewModel.selectArtist(canonicalZweizweiArtistName(decision.requestedArtist))
        }
        if (decision.shouldResetContext) {
            artistSearch = ""
            scroll.scrollTo(0)
        }
    }

    Scaffold(
        containerColor = MaterialTheme.colorScheme.background,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            TopAppBar(
                title = {
                    SkydownTopBarTitle(
                        title = stringResource(R.string.tabs_music),
                        subtitle = null,
                        accent = SpotifyGreen,
                    )
                },
                actions = {
                    if (onOpenSettings != null) {
                        AppTopBarSessionActions(
                            onOpenCart = onOpenCart,
                            onOpenProfile = onOpenProfile,
                            onOpenSettings = onOpenSettings,
                            onGuestSignIn = onGuestSignIn,
                            dense = compactVisualDensity,
                        ) {
                            if (uiState.isSpotifyConnected) {
                                SkydownPremiumIconAction(
                                    icon = Icons.AutoMirrored.Filled.Logout,
                                    contentDescription = stringResource(R.string.music_disconnect_spotify_cd),
                                    onClick = { viewModel.disconnectSpotify() },
                                    accent = MaterialTheme.colorScheme.error,
                                    size = 40.dp,
                                    iconSize = 19.dp,
                                )
                            }
                        }
                    } else if (uiState.isSpotifyConnected) {
                        SkydownPremiumIconAction(
                            icon = Icons.AutoMirrored.Filled.Logout,
                            contentDescription = stringResource(R.string.music_disconnect_spotify_cd),
                            onClick = { viewModel.disconnectSpotify() },
                            accent = MaterialTheme.colorScheme.error,
                            size = 40.dp,
                            iconSize = 19.dp,
                        )
                    }
                },
                navigationIcon = if (onBack != null) {
                    {
                        SkydownPremiumIconAction(
                            icon = Icons.AutoMirrored.Filled.ArrowBack,
                            contentDescription = stringResource(R.string.common_back),
                            onClick = onBack,
                            modifier = Modifier.padding(start = 4.dp),
                            accent = MaterialTheme.colorScheme.primary,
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
    ) { innerPadding ->
        val colorScheme = MaterialTheme.colorScheme
        Box(
            modifier = Modifier
                .fillMaxSize()
                .skydownAtmosphereBackground(
                    world = com.nash.skyos.ui.component.SkydownAtmosphereWorld.Music,
                    primaryColor = colorScheme.skydownAccent(),
                    secondaryColor = colorScheme.skydownSpotify(),
                    primaryAlpha = 0.022f,
                    secondaryAlpha = 0.016f,
                ),
        ) {
            MusicStageBackdrop(Modifier.fillMaxSize())
            Box(
                modifier = Modifier.fillMaxSize(),
                contentAlignment = Alignment.TopCenter,
            ) {
                val contentMaxWidth = if (compactVisualDensity) 620.dp else 1080.dp
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .widthIn(max = contentMaxWidth)
                        .imePadding()
                        .verticalScroll(scroll)
                        .testTag("music.catalog.root")
                        .padding(
                            start = SkydownUiTokens.screenHorizontalPadding,
                            end = SkydownUiTokens.screenHorizontalPadding,
                            top = innerPadding.calculateTopPadding() + 8.dp,
                            bottom = innerPadding.calculateBottomPadding() +
                                WindowInsets.navigationBars.asPaddingValues()
                                    .calculateBottomPadding() +
                                SkydownUiTokens.screenBottomPadding + 32.dp,
                        ),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingSection),
                ) {
                    onOpenStudio?.let { open -> StudioCatalogEntry(onClick = open) }
                    if (artistSearch.isBlank()) {
                        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                            Text(screenHeader.musicHubEyebrow.ifBlank { "22 / SKYDOWN SOUND" },
                                style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                            if (screenHeader.musicHubTitle.isNotBlank()) Text(screenHeader.musicHubTitle,
                                style = com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle)
                            if (screenHeader.musicHubSubtitle.isNotBlank()) Text(screenHeader.musicHubSubtitle,
                                style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
                            if (screenHeader.musicHubDetail.isNotBlank()) Text(screenHeader.musicHubDetail,
                                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                    val discoveryContent: @Composable () -> Unit = { ArtistPagerCard(
                        artists = MusicArtistSearch.filter(uiState.availableArtists, artistSearch),
                        selectedArtist = uiState.selectedArtist,
                        onOpenArtist = { name ->
                            if (musicArtistKey(name) != musicArtistKey(viewModel.uiState.value.selectedArtist)) {
                                viewModel.selectArtist(name)
                            }
                            viewportScope.launch {
                                if (reduceMotion) scroll.scrollTo(0) else scroll.animateScrollTo(0)
                            }
                        },
                        onOpenSearchArtist = onOpenArtistPage,
                        listStaggerKey = true,
                        reduceMotion = reduceMotion,
                        search = artistSearch,
                        onSearchChange = { artistSearch = it },
                    ) }
                    com.nash.skyos.ui.component.ArtistMusicVideoCatalog(
                        artist = uiState.selectedArtist,
                        catalogContextID = selectedCatalogPage?.slug ?: uiState.selectedArtist,
                        artistPageID = selectedCatalogPage?.slug,
                        tracks = uiState.tracks,
                        tracksLoading = uiState.isLoading,
                        tracksError = uiState.errorMessage,
                        onRetryTracks = { viewModel.selectArtist(uiState.selectedArtist) },
                        showsCatalog = artistSearch.isBlank(),
                        afterListeningStage = discoveryContent,
                        listeningStage = { listening ->
                            if (artistSearch.isBlank()) {
                                // Phase 5: die Bühne ist Quelle des Künstlerseiten-Heros.
                                androidx.compose.foundation.layout.Box(Modifier.skydownHeroSource(
                                    com.nash.skyos.ui.component.SkydownHeroSourceId.artistPortrait(uiState.selectedArtist))) {
                                com.nash.skyos.ui.component.MusicListeningStage(
                                    artist = uiState.selectedArtist,
                                    spotifyUrl = musicSpotifyUrlForArtist(uiState.selectedArtist),
                                    onOpenArtist = onOpenArtistPage?.let { open -> { open(uiState.selectedArtist) } },
                                    fallbackImageUrl = screenHeader.musicHubImageUrl,
                                    listening = listening,
                                )
                                }
                            } else if (listening.requested || listening.paused || listening.failed) listening.track?.let { track ->
                                com.nash.skyos.ui.component.MusicPreviewSongRow(track = track,
                                    artist = uiState.selectedArtist, requested = listening.requested,
                                    playing = listening.playing,
                                    failed = listening.failed, onActivate = listening.onActivate,
                                    paused = listening.paused,
                                    onOpenOriginal = listening.onOpenOriginal)
                            }
                        },
                    )
                }
            }
        }
    }
}


@Composable
private fun MusicStageBackdrop(
    modifier: Modifier = Modifier,
) {
    val colorScheme = MaterialTheme.colorScheme
    val isDarkPalette = colorScheme.skydownIsDarkPalette()
    Box(
        modifier = modifier.drawWithContent {
            drawRect(
                brush = Brush.radialGradient(
                    colors = listOf(
                        colorScheme.skydownSpotify().copy(alpha = if (isDarkPalette) 0.14f else 0.06f),
                        Color.Transparent,
                    ),
                    center = Offset(size.width, 0f),
                    radius = 320.dp.toPx(),
                ),
            )
            drawRect(
                brush = Brush.radialGradient(
                    colors = listOf(
                        colorScheme.skydownAccentHighlight().copy(alpha = if (isDarkPalette) 0.10f else 0.05f),
                        Color.Transparent,
                    ),
                    center = Offset(0f, size.height),
                    radius = 300.dp.toPx(),
                ),
            )
            drawRect(
                brush = Brush.verticalGradient(
                    colors = listOf(
                        Color.White.copy(alpha = if (isDarkPalette) 0.05f else 0.10f),
                        Color.Transparent,
                        Color.Black.copy(alpha = if (isDarkPalette) 0.05f else 0.02f),
                    ),
                    startY = 0f,
                    endY = size.height,
                ),
            )
            drawContent()
        },
    )
}

@Composable
private fun ArtistPagerCard(
    artists: List<String>,
    selectedArtist: String,
    onOpenArtist: (String) -> Unit,
    onOpenSearchArtist: ((String) -> Unit)?,
    listStaggerKey: Boolean,
    reduceMotion: Boolean,
    search: String,
    onSearchChange: (String) -> Unit,
) {
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
    Box(Modifier.size(width = 32.dp, height = 3.dp).background(MaterialTheme.colorScheme.primary))
    Text(stringResource(R.string.music_scene_choose_artist), style = com.nash.skyos.ui.theme.SkydownSectionTitleTextStyle)
    if (search.isBlank()) Text(stringResource(R.string.music_scene_choose_artist_detail),
        style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
    SkydownPremiumTextField(value = search, onValueChange = onSearchChange,
        label = stringResource(R.string.music_search_artists), singleLine = true,
        modifier = Modifier.fillMaxWidth().testTag("music.artist.search"))
    val safeArtists = if (search.isBlank()) artists.ifEmpty { listOf(selectedArtist) } else artists
    var artistPage by rememberSaveable { mutableIntStateOf(0) }
    com.nash.skyos.ui.component.SkydownResetOnRealChange(search) { artistPage = 0 }
    val lastArtistPage = (safeArtists.size - 1).coerceAtLeast(0) / 6
    val currentArtistPage = artistPage.coerceIn(0, lastArtistPage)
    val visibleArtists = safeArtists.drop(currentArtistPage * 6).take(6)
    if (safeArtists.isEmpty()) {
        com.nash.skyos.ui.component.SkydownPremiumStatePanel(title = stringResource(R.string.music_search_empty_title),
            body = stringResource(R.string.music_search_empty),
            actionLabel = stringResource(R.string.common_clear_search), onAction = { onSearchChange("") },
            modifier = Modifier.testTag("music.search.empty"))
    }
    if (search.isBlank()) {
        com.nash.skyos.ui.component.MusicArtistRail(safeArtists, selectedArtist, onOpenArtist)
    } else ArtistButtonHub(
        artists = visibleArtists,
        selectedArtist = selectedArtist,
        onOpenArtist = onOpenSearchArtist ?: onOpenArtist,
        listStaggerKey = listStaggerKey,
        reduceMotion = reduceMotion,
    )
    if (search.isNotBlank() && lastArtistPage > 0) Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically) {
        TextButton(onClick = { artistPage = currentArtistPage - 1 }, enabled = currentArtistPage > 0) {
            Text(stringResource(R.string.profile_gallery_page_previous))
        }
        Text("${currentArtistPage + 1} / ${lastArtistPage + 1}", style = MaterialTheme.typography.bodySmall)
        TextButton(onClick = { artistPage = currentArtistPage + 1 }, enabled = currentArtistPage < lastArtistPage) {
            Text(stringResource(R.string.profile_gallery_page_next))
        }
    }
    }
}

@Composable
private fun ArtistButtonHub(
    artists: List<String>,
    selectedArtist: String,
    onOpenArtist: (String) -> Unit,
    listStaggerKey: Boolean,
    reduceMotion: Boolean,
) {
    val colorScheme = MaterialTheme.colorScheme
    val artistPages by ArtistPagesStore.pages.collectAsStateWithLifecycle()
    val labelLiftPx = with(LocalDensity.current) { 6.dp.toPx() }
    val headerAlpha by animateFloatAsState(
        targetValue = if (listStaggerKey) 1f else 0.35f,
        animationSpec = if (reduceMotion) {
            snap()
        } else {
            skydownTween(SkydownMotionTokens.premiumAccentTransitionMillis)
        },
        label = "dirEinstiegHeader",
    )
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Text(
            text = stringResource(R.string.music_hub_quick_access_title),
            style = MaterialTheme.typography.labelMedium,
            color = colorScheme.onSurface.copy(alpha = 0.72f),
            fontWeight = FontWeight.SemiBold,
            modifier = Modifier
                .alpha(headerAlpha)
                .graphicsLayer { translationY = (1f - headerAlpha) * labelLiftPx },
        )
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            artists.forEachIndexed { index, artist ->
                key(artist) {
                    androidx.compose.foundation.layout.Box(Modifier.skydownHeroSource(
                        com.nash.skyos.ui.component.SkydownHeroSourceId.artistPortrait(artist))) {
                    StaggeredArtistEinstiegRow(
                        index = index,
                        artist = artist,
                        imageUrl = com.nash.skyos.data.ArtistPageCatalog.resolve(artistPages, artist)
                            ?.let { page ->
                                page.profileImageURL?.takeIf { it.isNotBlank() }
                                    ?: page.heroImageURL?.takeIf { it.isNotBlank() }
                            },
                        listStaggerKey = listStaggerKey,
                        reduceMotion = reduceMotion,
                        selected = artist == selectedArtist,
                        onOpen = { onOpenArtist(artist) },
                    )
                    }
                }
            }
        }
    }
}

@Composable
private fun StaggeredArtistEinstiegRow(
    index: Int,
    artist: String,
    imageUrl: String?,
    listStaggerKey: Boolean,
    reduceMotion: Boolean,
    selected: Boolean,
    onOpen: () -> Unit,
) {
    val context = LocalContext.current
    var rowShown by remember(artist) { mutableStateOf(false) }
    LaunchedEffect(listStaggerKey, reduceMotion) {
        if (listStaggerKey) {
            if (!reduceMotion) {
                delay(32L * index.coerceAtMost(6))
            }
            rowShown = true
        } else {
            rowShown = false
        }
    }
    val appear by animateFloatAsState(
        targetValue = if (rowShown) 1f else 0f,
        animationSpec = if (reduceMotion) {
            snap()
        } else {
            spring(
                dampingRatio = 0.86f,
                stiffness = 420f,
            )
        },
        label = "artistRow$index",
    )
    val colorScheme = MaterialTheme.colorScheme
    val liftPx = with(LocalDensity.current) { 10.dp.toPx() }
    val accent = colorScheme.skydownAccent()
    val spotifyUrl = musicSpotifyUrlForArtist(artist)
    val largeText = LocalDensity.current.fontScale >= 1.5f
    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .alpha(0.18f + 0.82f * appear)
            .graphicsLayer {
                translationY = (1f - appear) * liftPx
            }
            .skydownPanelSurface(
                accent = accent,
                cornerRadius = SkydownUiTokens.cardCornerRadius,
                shadowRadius = SkydownUiTokens.elevationRaised,
                shadowYOffset = SkydownUiTokens.stackSpacingTick,
            ),
        shape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius),
        color = Color.Transparent,
        border = BorderStroke(1.dp, if (selected) accent.copy(alpha = 0.32f) else colorScheme.onSurface.copy(alpha = 0.10f)),
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(SkydownUiTokens.cardPadding),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
        ) {
            Row(
                horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Box(
                    modifier = Modifier
                        .size(if (largeText) 56.dp else 64.dp)
                        .clip(RoundedCornerShape(SkydownUiTokens.tightRadius))
                        .background(colorScheme.skydownSecondaryBackground()),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(
                        imageVector = Icons.Default.Person,
                        contentDescription = null,
                        modifier = Modifier.size(26.dp),
                        tint = colorScheme.onSurfaceVariant,
                    )
                    if (!imageUrl.isNullOrBlank()) {
                        AsyncImage(
                            model = imageUrl,
                            contentDescription = null,
                            modifier = Modifier.fillMaxSize(),
                            contentScale = ContentScale.Crop,
                        )
                    }
                }
                Text(
                    text = artist,
                    modifier = Modifier.weight(1f),
                    color = colorScheme.onSurface,
                    style = SkydownMusicArtistNameTextStyle,
                )
            }
            MusicArtistActions(
                artist = artist,
                accent = accent,
                largeText = largeText,
                onOpenArtist = onOpen,
                onOpenSpotify = { openExternalLink(context, spotifyUrl) },
            )
        }
    }
}

@Composable
private fun MusicArtistActions(
    artist: String,
    accent: Color,
    largeText: Boolean,
    onOpenArtist: () -> Unit,
    onOpenSpotify: () -> Unit,
) {
    BoxWithConstraints(Modifier.fillMaxWidth()) {
        val artistAction: @Composable (Modifier) -> Unit = { actionModifier ->
            MusicEinstiegActionButton(
                label = stringResource(R.string.music_card_artist_page),
                icon = Icons.Default.Person,
                tint = accent,
                modifier = actionModifier.testTag("music.artist.open_page.$artist"),
                primary = true,
                onClick = onOpenArtist,
            )
        }
        val spotifyAction: @Composable (Modifier) -> Unit = { actionModifier ->
            MusicEinstiegActionButton(
                label = stringResource(R.string.music_card_spotify),
                icon = Icons.Default.MusicNote,
                tint = MaterialTheme.colorScheme.skydownSpotify(),
                modifier = actionModifier.testTag("music.artist.open_spotify.$artist"),
                primary = false,
                onClick = onOpenSpotify,
            )
        }
        if (largeText || maxWidth < 300.dp) {
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                artistAction(Modifier.fillMaxWidth())
                spotifyAction(Modifier.fillMaxWidth())
            }
        } else {
            Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill)) {
                artistAction(Modifier.weight(1f))
                spotifyAction(Modifier.weight(1f))
            }
        }
    }
}

@Composable
private fun MusicEinstiegActionButton(
    label: String,
    icon: ImageVector,
    tint: Color,
    modifier: Modifier = Modifier,
    primary: Boolean,
    onClick: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    Surface(
        onClick = onClick,
        modifier = modifier.heightIn(min = 48.dp),
        shape = RoundedCornerShape(SkydownUiTokens.buttonCornerRadius),
        color = if (primary) colorScheme.primary else colorScheme.surface,
        border = if (primary) null else BorderStroke(1.dp, colorScheme.onSurface.copy(alpha = 0.10f)),
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = SkydownUiTokens.buttonCompactHorizontalPadding, vertical = 12.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.buttonIconLabelSpacing),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                icon,
                contentDescription = null,
                modifier = Modifier.size(SkydownUiTokens.buttonStandardIconSize),
                tint = if (primary) colorScheme.onPrimary else tint,
            )
            Text(
                text = label,
                modifier = Modifier.weight(1f),
                style = MaterialTheme.typography.labelLarge,
                color = if (primary) colorScheme.onPrimary else colorScheme.onSurface,
                fontWeight = if (primary) FontWeight.SemiBold else FontWeight.Medium,
            )
        }
    }
}

private fun musicSpotifyUrlForArtist(artist: String): String {
    val page = com.nash.skyos.data.ArtistPageCatalog.resolve(ArtistPagesStore.pages.value, artist)
    page?.spotifyURL?.takeIf { it.isNotBlank() }?.let { return it }
    val lookup = page?.let(com.nash.skyos.data.ArtistPageCatalog::lookupName) ?: artist
    canonicalSpotifyArtistUrlForMusicArtist(canonicalZweizweiArtistName(lookup))?.let { return it }
    val encoded = Uri.encode(lookup)
    return "https://open.spotify.com/search/$encoded"
}

