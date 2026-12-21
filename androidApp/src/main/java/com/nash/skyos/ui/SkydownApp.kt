package com.nash.skyos.ui

import com.nash.skyos.ui.component.rememberSkydownSheetState
import androidx.compose.foundation.layout.consumeWindowInsets

import android.content.Context
import android.content.ContextWrapper
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.SizeTransform
import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.ui.semantics.Role
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.togetherWith
import androidx.compose.animation.core.AnimationSpec
import androidx.compose.animation.core.FiniteAnimationSpec
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.isImeVisible
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.ArrowOutward
import androidx.compose.material.icons.filled.GraphicEq
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.PlayCircleFilled
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SheetValue
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.media3.common.util.UnstableApi
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.Alignment
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.foundation.shape.RoundedCornerShape
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.google.firebase.firestore.FirebaseFirestore
import androidx.navigation.NavDestination.Companion.hierarchy
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppCartStore
import com.nash.skyos.data.AppFeatureFlagsStore
import com.nash.skyos.data.AppNetworkMonitor
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import com.nash.skyos.data.ArtistPagesStore
import com.nash.skyos.data.MembershipAnalyticsTracker
import com.nash.skyos.ui.component.BrandArtwork
import com.nash.skyos.ui.component.BrandHeroCard
import com.nash.skyos.ui.component.BrandPill
import com.nash.skyos.ui.component.ConnectivityStatusBanner
import com.nash.skyos.ui.component.AppTopBarSessionActions
import com.nash.skyos.ui.component.dismissKeyboardOnTap
import com.nash.skyos.ui.component.LocalSessionUser
import com.nash.skyos.ui.component.SkydownExitEasing
import com.nash.skyos.ui.component.SkydownMotionTokens
import com.nash.skyos.ui.component.SkydownStandardEasing
import com.nash.skyos.ui.component.SkydownPremiumSheetDragHandle
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownTopBarTitle
import com.nash.skyos.ui.component.rememberIsCompactAppLayout
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.model.canonicalSpotifyArtistUrlForMusicArtist
import com.nash.skyos.ui.model.canonicalZweizweiArtistName
import com.nash.skyos.ui.model.musicArtistKey
import com.nash.skyos.ui.component.rememberUsesCompactVisualDensity
import com.nash.skyos.ui.component.skydownLuminousSweep
import com.nash.skyos.ui.component.skydownPanelSurface
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.component.skydownSelectionFeedback
import com.nash.skyos.ui.component.skydownCapsuleSurface
import com.nash.skyos.ui.component.skydownExitTween
import com.nash.skyos.ui.component.skydownEnterTransition
import com.nash.skyos.ui.component.skydownExitTransition
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.skydownPremiumSheetContainerColor
import com.nash.skyos.ui.component.skydownPremiumSheetContentColor
import com.nash.skyos.ui.component.skydownPremiumSheetScrimColor
import com.nash.skyos.ui.component.skydownPremiumSheetShape
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.component.skydownTween
import com.nash.skyos.ui.screen.AiHubScreen
import com.nash.skyos.ui.screen.ArtistPageScreen
import com.nash.skyos.ui.screen.CartScreen
import com.nash.skyos.ui.screen.HomeScreen
import com.nash.skyos.ui.screen.LoginScreen
import com.nash.skyos.ui.screen.MusicScreen
import com.nash.skyos.ui.screen.NicmaProducerScreen
import com.nash.skyos.ui.screen.OwnerHubScreen
import com.nash.skyos.ui.screen.OrderScreen
import com.nash.skyos.ui.screen.ProfileScreen
import com.nash.skyos.ui.screen.RegistrationScreen
import com.nash.skyos.ui.screen.SettingsScreen
import com.nash.skyos.ui.screen.ShopScreen
import com.nash.skyos.ui.screen.VideoHubScreen
import com.nash.skyos.ui.screen.openExternalLink
import com.nash.skyos.ui.auth.AuthEntryContext
import com.skydown.shared.model.isPlatformOwner
import com.skydown.shared.model.hasAiDataSharingConsent
import com.skydown.shared.model.hasStaffAccess
import com.nash.skyos.ui.theme.BackgroundDark
import com.nash.skyos.ui.theme.SkydownBodyCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownCardTitleTextStyle
import com.nash.skyos.ui.theme.SkydownEditorialCaptionTextStyle
import com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle
import com.nash.skyos.ui.theme.SpotifyGreen
import com.nash.skyos.ui.theme.skydownAccent
import com.nash.skyos.ui.theme.skydownAccentHighlight
import com.nash.skyos.ui.theme.skydownAccentMystic
import com.nash.skyos.ui.theme.skydownCardBackground
import com.nash.skyos.ui.theme.skydownCinematicShadow
import com.nash.skyos.ui.theme.skydownIsDarkPalette
import com.nash.skyos.ui.theme.skydownLuminanceLift
import com.nash.skyos.ui.theme.skydownSecondaryBackground
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.skydownText
import com.nash.skyos.ui.theme.skydownYoutube
import com.google.firebase.auth.FirebaseAuth
import java.net.URL
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.tasks.await
import kotlinx.coroutines.withContext

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@UnstableApi
@Composable
fun SkydownApp() {
    SkydownApp(startRouteOverride = null)
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalLayoutApi::class)
@UnstableApi
@Composable
fun SkydownApp(
    startRouteOverride: String?,
) {
    val context = LocalContext.current
    val focusManager = LocalFocusManager.current
    val keyboardController = LocalSoftwareKeyboardController.current
    val navController = rememberNavController()
    val musicPreviewSession = com.nash.skyos.ui.component.rememberAppMusicPreviewSession()
    val youTubePlaybackSession = com.nash.skyos.ui.component.rememberAppYouTubePlaybackSession()
    val directChatWorkspace = com.nash.skyos.ui.component.rememberAppDirectChatWorkspace()
    val isCompactLayout = rememberIsCompactAppLayout()
    val currentUser by AppContainer.currentUser.collectAsStateWithLifecycle()
    val aiAccessMode by AppFeatureFlagsStore.aiAccessMode.collectAsStateWithLifecycle()
    val isOnline by AppNetworkMonitor.isOnline.collectAsStateWithLifecycle()
    var selectedEntryRoute by rememberSaveable(startRouteOverride) { mutableStateOf(startRouteOverride) }
    var arrivalHandoffActive by remember { mutableStateOf(false) }
    val reduceArrivalMotion = rememberSkydownReduceMotion()
    com.nash.skyos.ui.component.MusicPreviewNavigationGate(musicPreviewSession, navController,
        shellVisible = selectedEntryRoute != null)
    var showsWorkflowWorkspace by rememberSaveable { mutableStateOf(false) }
    // Einstieg über die Home-Karte: die KI öffnet den Co-Writer, sobald der Wechsel sitzt (iOS: pendingCoWriterOpen).
    var pendingCoWriterOpen by rememberSaveable { mutableStateOf(false) }
    var pendingAgentPrefillPrompt by rememberSaveable { mutableStateOf<String?>(null) }
    var pendingMusicArtistPageRequest by rememberSaveable { mutableStateOf<String?>(null) }
    var pendingMusicCatalogArtistRequest by rememberSaveable { mutableStateOf<String?>(null) }
    var authSheet by rememberSaveable { mutableStateOf<AuthSheet?>(null) }
    var authSheetLocked by rememberSaveable { mutableStateOf(false) }
    var showOrders by rememberSaveable { mutableStateOf(false) }
    var notificationOrderID by remember { mutableStateOf<String?>(null) }
    var authEntryContext by remember { mutableStateOf(AuthEntryContext.DEFAULT) }
    var hasTrackedFirstValueMoment by rememberSaveable { mutableStateOf(false) }
    var observedAuthUid by rememberSaveable { mutableStateOf<String?>(null) }
    var initialSettingsWorkspaceKey by rememberSaveable { mutableStateOf<String?>(null) }
    val auth = remember { FirebaseAuth.getInstance() }
    val growthTracker = remember(context) { MembershipAnalyticsTracker(context) }
    val coroutineScope = rememberCoroutineScope()
    val currentAuthSheetLocked by rememberUpdatedState(authSheetLocked)
    val currentSessionUserId = rememberUpdatedState(currentUser?.id)
    val authSheetState = rememberSkydownSheetState(
        skipPartiallyExpanded = true,
        confirmValueChange = { targetValue ->
            !currentAuthSheetLocked || targetValue != SheetValue.Hidden
        },
    )
    val ordersSheetState = rememberSkydownSheetState(skipPartiallyExpanded = true)
    val openSettings = remember(navController) {
        {
            initialSettingsWorkspaceKey = null
            navController.navigate("settings") {
                launchSingleTop = true
            }
        }
    }
    val openAutomationSettings = remember(navController) {
        {
            initialSettingsWorkspaceKey = "Automation"
            navController.navigate("settings") {
                launchSingleTop = true
            }
        }
    }
    val openProfile = remember(navController) {
        {
            navController.navigate("profile") {
                launchSingleTop = true
            }
        }
    }
    val openCart = remember(navController) {
        {
            navController.navigate("cart") {
                launchSingleTop = true
            }
        }
    }

    fun dismissAuthSheet() {
        if (!authSheetLocked) {
            authEntryContext = AuthEntryContext.DEFAULT
            authSheet = null
        }
    }

    fun openAuthLogin(context: AuthEntryContext) {
        authEntryContext = context
        authSheet = AuthSheet.Login
    }
    val hasAiAccess = AppFeatureFlagsStore.allowsAiAccess(
        user = currentUser,
        accessMode = aiAccessMode,
    )
    val isOwner = currentUser?.isPlatformOwner == true
    val isAiEnabled by AppFeatureFlagsStore.isAiEnabled.collectAsStateWithLifecycle()
    val coWriterEntry = com.nash.skyos.ui.model.CoWriterHomeEntry.resolve(
        aiEnabled = isAiEnabled,
        accessOff = aiAccessMode == com.nash.skyos.data.AiAccessMode.Off,
        adminOnly = aiAccessMode == com.nash.skyos.data.AiAccessMode.AdminOnly,
        signedIn = currentUser != null,
        hasConsent = currentUser?.hasAiDataSharingConsent == true,
        isStaff = currentUser?.hasStaffAccess == true,
    )

    LaunchedEffect(currentUser?.id) {
        if (currentUser != null && authSheet != null) {
            authSheetLocked = false
            authEntryContext = AuthEntryContext.DEFAULT
            authSheet = null
        }
    }

    LaunchedEffect(authSheet) {
        if (authSheet == null && authSheetLocked) {
            authSheetLocked = false
        }
    }

    // After leaving the main shell for the launch landing, drain the NavController so the next entry is clean.
    LaunchedEffect(selectedEntryRoute) {
        if (selectedEntryRoute == null) {
            while (navController.popBackStack()) {
                // Drain stack while the main shell is not composed.
            }
        }
    }

    fun trackFirstValueMoment(surface: String) {
        if (hasTrackedFirstValueMoment) return
        hasTrackedFirstValueMoment = true
        growthTracker.track("first_value_moment", surface = surface)
    }

    if (!AppContainer.isUiTestCurrentUserOverrideActive) {
        DisposableAuthSync(
            auth = auth,
            observedAuthUid = observedAuthUid,
            currentSessionUserId = currentSessionUserId.value,
            onObservedAuthUidChanged = { observedAuthUid = it },
            onSignedOut = {
                AppSessionStore.update(null)
                authSheetLocked = false
            },
            onRefreshCurrentUser = {
                coroutineScope.launch {
                    AppContainer.refreshCurrentUser()
                }
            },
        )
        DisposableSessionPrivilegeSync(
            auth = auth,
            currentSessionUser = currentUser,
            onRefreshCurrentUser = {
                coroutineScope.launch {
                    val currentAuthUser = auth.currentUser ?: return@launch
                    runCatching { currentAuthUser.getIdToken(true).await() }
                    AppContainer.refreshCurrentUser()
                }
            },
        )
    }

    CompositionLocalProvider(LocalSessionUser provides currentUser,
        com.nash.skyos.ui.component.LocalYouTubePlaybackSession provides youTubePlaybackSession,
        com.nash.skyos.ui.component.LocalMusicPreviewSession provides musicPreviewSession) {
        val cartItems by AppCartStore.items.collectAsState()
        val cartCount = cartItems.size
        val destinations = buildList {
            add(BottomDestination("shop", stringResource(R.string.tabs_merch), MaterialTheme.colorScheme.skydownAccentHighlight()) { _ ->
                BadgedBox(
                    badge = {
                        com.nash.skyos.ui.component.SkydownCartCountBadge(cartCount)
                    },
                ) {
                    Icon(Icons.Default.ShoppingBag, contentDescription = null)
                }
            })
            add(BottomDestination("music", stringResource(R.string.tabs_music), SpotifyGreen) { _ ->
                Icon(Icons.Default.GraphicEq, contentDescription = null)
            })
            add(BottomDestination("home", stringResource(R.string.tabs_home), MaterialTheme.colorScheme.skydownAccent()) { _ ->
                Icon(Icons.Default.Home, contentDescription = null)
            })
            add(BottomDestination("video", stringResource(R.string.tabs_videos), MaterialTheme.colorScheme.skydownYoutube()) { _ ->
                Icon(Icons.Default.PlayCircleFilled, contentDescription = null)
            })
            add(BottomDestination("ai", stringResource(R.string.tabs_tools), MaterialTheme.colorScheme.skydownAccentMystic()) { _ ->
                Icon(Icons.Default.AutoAwesome, contentDescription = null)
            })
        }

        if (selectedEntryRoute == null) {
            Box(Modifier.fillMaxSize()) {
                val landingContext = LocalContext.current
                val pressBackAgainToExit = stringResource(R.string.launch_press_back_again_to_exit)
                var lastBackPressForExitMs by rememberSaveable { mutableLongStateOf(0L) }
                BackHandler {
                    val now = System.currentTimeMillis()
                    if (lastBackPressForExitMs != 0L && now - lastBackPressForExitMs <= 2_000L) {
                        landingContext.findComponentActivity()?.finish()
                    } else {
                        lastBackPressForExitMs = now
                        Toast.makeText(
                            landingContext,
                            pressBackAgainToExit,
                            Toast.LENGTH_SHORT,
                        ).show()
                    }
                }
                fun openArrivalRoute(route: String, surface: String) {
                    trackFirstValueMoment(surface)
                    arrivalHandoffActive = !reduceArrivalMotion
                    selectedEntryRoute = route
                }
                com.nash.skyos.ui.component.LaunchArrivalScreen(
                    onOpenHome = { openArrivalRoute("home", "launch_entry_home") },
                    onOpenMusic = { openArrivalRoute("music", "launch_entry_music") },
                    onOpenVideography = { openArrivalRoute("video", "launch_entry_video") },
                    onOpenShop = { openArrivalRoute("shop", "launch_entry_shop") },
                )
            }
        } else {
            val startRoute = selectedEntryRoute ?: "home"
            val navBackStackEntry by navController.currentBackStackEntryAsState()
            val currentDestination = navBackStackEntry?.destination
            val topLevelRoutes = remember(destinations) { destinations.map { it.route }.toSet() }
            var topLevelRouteHistory by rememberSaveable(startRoute) { mutableStateOf(listOf(startRoute)) }
            val showFloatingDock = skydownShouldShowDock(currentDestination?.route)
            val reelNavigationInset = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
            // Platz für die Leiste trägt jedes Ziel selbst (nicht der NavHost): beim Wechsel in die KI behält Home
            // seinen Platz, nur die KI nutzt die volle Höhe. Vorher sprang der Inhalt beider Seiten um die Leistenhöhe.
            val reelContentPadding = if (WindowInsets.isImeVisible) {
                0.dp
            } else {
                com.nash.skyos.ui.component.SkydownReelContentHeight + reelNavigationInset
            }
            val reduceMotion = rememberSkydownReduceMotion()

            fun navigateToTopLevel(route: String, recordHistory: Boolean = true) {
                if (recordHistory && topLevelRouteHistory.lastOrNull() != route) {
                    topLevelRouteHistory = (topLevelRouteHistory + route).takeLast(12)
                }
                if (navController.currentDestination?.route != route) {
                    navController.navigate(route) {
                        popUpTo(navController.graph.findStartDestination().id) {
                            saveState = true
                        }
                        launchSingleTop = true
                        restoreState = true
                    }
                }
            }

            fun navigateBackWithinTopLevel(): Boolean {
                if (topLevelRouteHistory.size <= 1) {
                    return false
                }
                val previousRoute = topLevelRouteHistory[topLevelRouteHistory.lastIndex - 1]
                topLevelRouteHistory = topLevelRouteHistory.dropLast(1)
                navigateToTopLevel(previousRoute, recordHistory = false)
                return true
            }

            LaunchedEffect(com.nash.skyos.ui.help.GuidedToolsTour.request) {
                if (com.nash.skyos.ui.help.GuidedToolsTour.step >= 0) {
                    showsWorkflowWorkspace = false
                    navigateToTopLevel("ai")
                }
            }
            val hasBlockingAuthSheet = authSheet != null
            val hasActiveGuidedTour = com.nash.skyos.ui.help.GuidedToolsTour.step >= 0
            val hasOrdersSheet = showOrders
            val canCloseWorkflowWorkspace = currentDestination?.route == "ai" && showsWorkflowWorkspace
            val canPopNestedRoute = navController.previousBackStackEntry != null &&
                !topLevelRoutes.contains(currentDestination?.route)
            val canPopTopLevelRoute = topLevelRoutes.contains(currentDestination?.route) &&
                topLevelRouteHistory.size > 1
            val onMainShellAtRoot = topLevelRoutes.contains(currentDestination?.route) &&
                topLevelRouteHistory.size == 1

            BackHandler(
                enabled = hasBlockingAuthSheet ||
                    hasActiveGuidedTour ||
                    hasOrdersSheet ||
                    canCloseWorkflowWorkspace ||
                    canPopNestedRoute ||
                    canPopTopLevelRoute ||
                    onMainShellAtRoot,
            ) {
                when {
                    authSheet != null -> {
                        dismissAuthSheet()
                    }
                    showOrders -> showOrders = false
                    hasActiveGuidedTour -> com.nash.skyos.ui.help.GuidedToolsTour.step = -1
                    currentDestination?.route == "ai" && showsWorkflowWorkspace -> showsWorkflowWorkspace = false
                    navController.previousBackStackEntry != null && !topLevelRoutes.contains(currentDestination?.route) -> {
                        navController.popBackStack()
                    }
                    canPopTopLevelRoute -> {
                        navigateBackWithinTopLevel()
                    }
                    onMainShellAtRoot -> {
                        arrivalHandoffActive = false
                        selectedEntryRoute = null
                    }
                    else -> { }
                }
            }

            LaunchedEffect(hasAiAccess, currentDestination?.route) {
                if (currentDestination?.route == "ai") {
                    AppFeatureFlagsStore.refresh()
                    AppContainer.refreshCurrentUser(maxAgeMillis = 120_000L)
                }
                if (!hasAiAccess) {
                    showsWorkflowWorkspace = false
                    pendingCoWriterOpen = false
                }
                if (currentDestination?.route != "ai") {
                    showsWorkflowWorkspace = false
                }
            }

            Scaffold(
                modifier = Modifier.skydownSelectionFeedback(
                    trigger = currentDestination?.route ?: startRoute,
                ),
                contentWindowInsets = WindowInsets(0.dp),
            ) { innerPadding ->
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(innerPadding)
                        .consumeWindowInsets(innerPadding)
                        .dismissKeyboardOnTap {
                            focusManager.clearFocus(force = true)
                            keyboardController?.hide()
                        }
                        .skydownAtmosphereBackground(),
                ) {
                    NavHost(
                        navController = navController,
                        startDestination = startRoute,
                        modifier = Modifier.fillMaxSize(),
                        enterTransition = { skydownEnterTransition(reduceMotion) },
                        exitTransition = { skydownExitTransition(reduceMotion) },
                        popEnterTransition = { skydownEnterTransition(reduceMotion, popping = true) },
                        popExitTransition = { skydownExitTransition(reduceMotion, popping = true) },
                    ) {
                        composable("home") {
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                HomeScreen(
                                    deferHeroPhoto = arrivalHandoffActive,
                                    onOpenMusic = { navigateToTopLevel("music") },
                                    onOpenVideos = { navigateToTopLevel("video") },
                                    onOpenCart = openCart,
                                    onOpenShop = { navigateToTopLevel("shop") },
                                    onOpenProfile = openProfile,
                                    onOpenSettings = openSettings,
                                    onOpenChats = if (currentUser != null) ({ navController.navigate("chats") { launchSingleTop = true } }) else null,
                                    onGuestSignIn = { openAuthLogin(AuthEntryContext.DEFAULT) },
                                    onOpenWorkflow = if (hasAiAccess) {
                                        {
                                            showsWorkflowWorkspace = true
                                            navigateToTopLevel("ai")
                                        }
                                    } else {
                                        null
                                    },
                                    onOpenWorkflowWithPrompt = if (hasAiAccess && isOwner) {
                                        { prompt ->
                                            pendingAgentPrefillPrompt = prompt
                                            // Keep the workflow / automation side panel open next to the Agent; owners need the same context as other AI users.
                                            showsWorkflowWorkspace = true
                                            navigateToTopLevel("ai")
                                        }
                                    } else {
                                        null
                                    },
                                    onOpenArtistPage = { artistName ->
                                        pendingMusicCatalogArtistRequest = null
                                        pendingMusicArtistPageRequest = artistName
                                        navigateToTopLevel("music")
                                    },
                                    onOpenMusicForArtist = { artistName ->
                                        pendingMusicArtistPageRequest = null
                                        pendingMusicCatalogArtistRequest = artistName
                                        navigateToTopLevel("music")
                                    },
                                    coWriterEntry = coWriterEntry,
                                    onOpenCoWriter = {
                                        when (coWriterEntry) {
                                            com.nash.skyos.ui.model.CoWriterHomeEntry.Open -> {
                                                showsWorkflowWorkspace = false
                                                pendingCoWriterOpen = true
                                                navigateToTopLevel("ai")
                                            }
                                            com.nash.skyos.ui.model.CoWriterHomeEntry.SignIn -> openAuthLogin(AuthEntryContext.AI)
                                            com.nash.skyos.ui.model.CoWriterHomeEntry.Unlock -> {
                                                showsWorkflowWorkspace = false
                                                navigateToTopLevel("ai")
                                            }
                                            com.nash.skyos.ui.model.CoWriterHomeEntry.Hidden -> Unit
                                        }
                                    },
                                )
                            }
                        }
                        composable("shop") {
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                ShopScreen(
                                    onOpenLogin = { openAuthLogin(AuthEntryContext.MERCH_SHOP) },
                                    onGuestSignIn = { openAuthLogin(AuthEntryContext.DEFAULT) },
                                    onOpenCart = openCart,
                                    onOpenProfile = openProfile,
                                    onOpenSettings = openSettings,
                                )
                            }
                        }
                        composable("music") {
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                ZweizweiMusicLaneScreen(
                                    onOpenCart = openCart,
                                    onOpenProfile = openProfile,
                                    onOpenSettings = openSettings,
                                    onGuestSignIn = { openAuthLogin(AuthEntryContext.MUSIC) },
                                    artistPageRequest = pendingMusicArtistPageRequest,
                                    onConsumeArtistPageRequest = { pendingMusicArtistPageRequest = null },
                                    catalogArtistRequest = pendingMusicCatalogArtistRequest,
                                    onConsumeCatalogArtistRequest = { consumed ->
                                        if (pendingMusicCatalogArtistRequest == consumed) pendingMusicCatalogArtistRequest = null
                                    },
                                )
                            }
                        }
                        composable("video") {
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                VideoHubScreen(
                                    onOpenCart = openCart,
                                    onOpenProfile = openProfile,
                                    onOpenSettings = openSettings,
                                    onGuestSignIn = { openAuthLogin(AuthEntryContext.DEFAULT) },
                                )
                            }
                        }
                        composable("cart") {
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                CartScreen(
                                    onBack = { navController.popBackStack() },
                                    onOpenLogin = { openAuthLogin(AuthEntryContext.CART) },
                                    onGuestSignIn = { openAuthLogin(AuthEntryContext.DEFAULT) },
                                    onOpenProfile = openProfile,
                                    onOpenSettings = openSettings,
                                    onOpenOrders = { notificationOrderID = null; showOrders = true },
                                )
                            }
                        }
                        composable("ai") {
                            AiHubScreen(
                                immersiveMode = true,
                                showsWorkflowWorkspace = showsWorkflowWorkspace,
                                pendingAgentPrefillPrompt = pendingAgentPrefillPrompt,
                                onConsumePendingAgentPrefillPrompt = { pendingAgentPrefillPrompt = null },
                                openCoWriterRequest = pendingCoWriterOpen,
                                onConsumeCoWriterRequest = { pendingCoWriterOpen = false },
                                onToggleWorkflow = { showsWorkflowWorkspace = !showsWorkflowWorkspace },
                                onHideWorkflow = { showsWorkflowWorkspace = false },
                                onExitImmersive = {
                                    if (!navigateBackWithinTopLevel()) {
                                        navigateToTopLevel(
                                            route = if (startRoute == "ai") "home" else startRoute,
                                            recordHistory = false,
                                        )
                                    }
                                },
                                onOpenLogin = { openAuthLogin(AuthEntryContext.AI) },
                                onGuestSignIn = { openAuthLogin(AuthEntryContext.DEFAULT) },
                                onOpenCart = openCart,
                                onOpenProfile = openProfile,
                                onOpenSettings = openSettings,
                                onOpenAutomationSettings = openAutomationSettings,
                                onOpenHomeProductivityFromAgent = { sheet ->
                                    AppContainer.openHomeProductivitySheet(sheet)
                                    navigateToTopLevel("home")
                                },
                            )
                        }
                        composable("settings") {
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                SettingsScreen(
                                    initialAdminWorkspaceKey = initialSettingsWorkspaceKey,
                                    onClose = { navController.popBackStack() },
                                    onOpenLogin = { openAuthLogin(AuthEntryContext.SETTINGS) },
                                    onOpenRegistration = { authSheet = AuthSheet.Registration },
                                    onOpenProfile = openProfile,
                                    onOpenOrders = { notificationOrderID = null; showOrders = true },
                                    onOpenChats = { navController.navigate("chats") { launchSingleTop = true } },
                                    onOpenOwnerHub = {
                                        navController.navigate("ownerHub") {
                                            launchSingleTop = true
                                        }
                                    },
                                )
                            }
                        }
                        composable("chats") {
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                val uid = currentUser?.id
                                if (uid.isNullOrBlank()) {
                                    androidx.compose.material3.TextButton(onClick = { openAuthLogin(AuthEntryContext.SETTINGS) }) {
                                        androidx.compose.material3.Text("Zum Chat anmelden")
                                    }
                                } else {
                                    val chatModel = directChatWorkspace.model(uid)
                                    if (chatModel != null) androidx.compose.runtime.key(chatModel) {
                                        com.nash.skyos.ui.screen.DirectChatScreen(chatModel,
                                            onOpenSupport = { mode -> navController.navigate("support/$mode") },
                                            canSupport = isOwner || currentUser?.role?.lowercase() == "admin", isOwner = isOwner,
                                            onModeration = { navController.navigate("chatAdmin/reports") },
                                        ) { navController.popBackStack() }
                                    }
                                }
                            }
                        }
                        composable("support/{mode}") { entry ->
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                val uid = currentUser?.id
                                val mode = entry.arguments?.getString("mode")
                                if (!uid.isNullOrBlank() && mode in listOf("listMine", "assigned", "queue")) {
                                    com.nash.skyos.ui.screen.SupportChatDestination(uid, requireNotNull(mode)) { navController.popBackStack() }
                                } else {
                                    androidx.compose.material3.Text("Bitte mit deinem Konto anmelden.")
                                }
                            }
                        }
                        composable("chatAdmin/{mode}") { entry ->
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                val uid = currentUser?.id
                                if (!uid.isNullOrBlank() && isOwner) {
                                    com.nash.skyos.ui.screen.ChatAdministrationDestination(uid,
                                        operations = entry.arguments?.getString("mode") == "operations",
                                        onOperations = { navController.navigate("chatAdmin/operations") },
                                        onSupport = { navController.navigate("support/queue") },
                                        onClose = { navController.popBackStack() })
                                } else androidx.compose.material3.Text("Bestätigte Owner-Berechtigung erforderlich.")
                            }
                        }
                        composable("ownerHub") {
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                OwnerHubScreen(
                                    onBack = { navController.popBackStack() },
                                    hasAiAccess = hasAiAccess,
                                    onOpenAgentWithPrompt = { prompt ->
                                        if (hasAiAccess) {
                                            pendingAgentPrefillPrompt = prompt
                                            showsWorkflowWorkspace = false
                                            navigateToTopLevel("ai")
                                        }
                                    },
                                )
                            }
                        }
                        composable("profile") {
                            Box(Modifier.fillMaxSize().padding(bottom = reelContentPadding)) {
                                ProfileScreen(
                                    onBack = { navController.popBackStack() },
                                    onOpenSettings = openSettings,
                                )
                            }
                        }
                    }

                    ConnectivityStatusBanner(
                        visible = !isOnline,
                        modifier = Modifier
                            .align(Alignment.TopCenter)
                            .statusBarsPadding()
                            .padding(top = 10.dp),
                    )

                    // Tab switches cut directly; no letterbox sweep over the new world (speed, owner feedback 03.12.).

                    // Die Leiste gleitet beim Wechsel in die KI ruhig nach unten statt zu verschwinden (iOS gleich).
                    androidx.compose.animation.AnimatedVisibility(
                        visible = showFloatingDock,
                        modifier = Modifier.align(Alignment.BottomCenter),
                        enter = if (reduceMotion) fadeIn(androidx.compose.animation.core.snap()) else
                            androidx.compose.animation.slideInVertically(tween(SkydownMotionTokens.primaryEnterDurationMillis)) { it } +
                                fadeIn(tween(SkydownMotionTokens.primaryEnterDurationMillis)),
                        exit = if (reduceMotion) fadeOut(androidx.compose.animation.core.snap()) else
                            androidx.compose.animation.slideOutVertically(tween(SkydownMotionTokens.primaryExitDurationMillis)) { it } +
                                fadeOut(tween(SkydownMotionTokens.primaryExitDurationMillis)),
                    ) {
                        // SKYDOWN Deep reel: timeline + playhead replaces the floating dock.
                        com.nash.skyos.ui.component.SkydownReelNavigation(
                            items = destinations.map { com.nash.skyos.ui.component.SkydownReelItem(it.route, it.label) },
                            selectedKey = destinations.firstOrNull { destination ->
                                currentDestination?.hierarchy?.any { it.route == destination.route } == true
                            }?.route,
                            onSelect = { item ->
                                val destination = destinations.first { it.route == item.key }
                                if (currentDestination?.route == "settings" ||
                                    currentDestination?.route == "ownerHub"
                                ) {
                                    navController.popBackStack()
                                }

                                navigateToTopLevel(destination.route)
                            },
                        )
                    }
                }
            }
        }
        if (selectedEntryRoute != null && arrivalHandoffActive) {
            com.nash.skyos.ui.component.SkydownArrivalHandoffDissolve { arrivalHandoffActive = false }
        }

        authSheet?.let { sheet ->
            val reduceAuthMotion = rememberSkydownReduceMotion()
            ModalBottomSheet(
                onDismissRequest = {
                    dismissAuthSheet()
                },
                sheetState = authSheetState,
                shape = skydownPremiumSheetShape(),
                containerColor = skydownPremiumSheetContainerColor(),
                contentColor = skydownPremiumSheetContentColor(),
                scrimColor = skydownPremiumSheetScrimColor(),
                tonalElevation = 0.dp,
                dragHandle = { SkydownPremiumSheetDragHandle() },
            ) {
                AnimatedContent(
                    targetState = sheet,
                    label = "authSheetContent",
                    transitionSpec = {
                        if (reduceAuthMotion) {
                            fadeIn(animationSpec = snap()) togetherWith fadeOut(animationSpec = snap())
                        } else {
                            fadeIn(
                                animationSpec = skydownTween(
                                    durationMillis = SkydownMotionTokens.statusEnterDurationMillis,
                                    delayMillis = SkydownMotionTokens.navFadeLeadMillis,
                                ),
                            ) togetherWith fadeOut(
                                animationSpec = skydownExitTween(SkydownMotionTokens.statusExitDurationMillis),
                            ) using SizeTransform(
                                clip = false,
                                sizeAnimationSpec = { _, _ ->
                                    skydownTween(SkydownMotionTokens.contentRevealEnterMillis)
                                },
                            )
                        }
                    },
                ) { targetSheet ->
                    when (targetSheet) {
                        AuthSheet.Login -> LoginScreen(
                            onClose = { dismissAuthSheet() },
                            onOpenRegistration = { authSheet = AuthSheet.Registration },
                            onBusyStateChanged = { authSheetLocked = it },
                            entryContext = authEntryContext,
                        )
                        AuthSheet.Registration -> RegistrationScreen(
                            growthTracker = growthTracker,
                            onClose = { dismissAuthSheet() },
                            onBusyStateChanged = { authSheetLocked = it },
                        )
                    }
                }
            }
        }

        com.nash.skyos.ui.screen.AppNotificationFeature(currentUser?.id, directChatModel = directChatWorkspace::model,
            onOpenOrders = { id -> notificationOrderID = id; showOrders = true }, onOpenSupport = { navController.navigate("support/listMine") })
        if (showOrders) {
            ModalBottomSheet(
                onDismissRequest = { showOrders = false; notificationOrderID = null },
                sheetState = ordersSheetState,
                shape = skydownPremiumSheetShape(),
                containerColor = skydownPremiumSheetContainerColor(),
                contentColor = skydownPremiumSheetContentColor(),
                scrimColor = skydownPremiumSheetScrimColor(),
                tonalElevation = 0.dp,
                dragHandle = { SkydownPremiumSheetDragHandle() },
            ) {
                OrderScreen(
                    onClose = { showOrders = false; notificationOrderID = null },
                    initialOrderID = notificationOrderID,
                )
            }
        }
    }
}

@Composable
private fun SkydownFloatingBottomDock(
    destinations: List<BottomDestination>,
    isCompactLayout: Boolean,
    isSelected: (BottomDestination) -> Boolean,
    onDestinationClick: (BottomDestination) -> Unit,
    modifier: Modifier = Modifier,
) {
    val colorScheme = MaterialTheme.colorScheme
    val reduceMotion = rememberSkydownReduceMotion()
    val isDarkPalette = colorScheme.skydownIsDarkPalette()
    val selectedAccentTarget = destinations.firstOrNull { isSelected(it) }?.accent
        ?: colorScheme.skydownAccent()
    val dockColorCrossfade: AnimationSpec<Color> = if (reduceMotion) {
        snap()
    } else {
        tween(
            durationMillis = SkydownMotionTokens.premiumAccentTransitionMillis,
            easing = SkydownStandardEasing,
        )
    }
    val selectedAccent by animateColorAsState(
        targetValue = selectedAccentTarget,
        animationSpec = dockColorCrossfade,
        label = "bottomDockAccent",
    )
    val dockBorder by animateColorAsState(
        targetValue = lerp(
            Color.White.copy(alpha = if (isDarkPalette) 0.09f else 0.18f),
            selectedAccent.copy(alpha = if (isDarkPalette) 0.14f else 0.11f),
            0.28f,
        ),
        animationSpec = dockColorCrossfade,
        label = "bottomDockBorder",
    )
    val dockGlow by animateColorAsState(
        targetValue = selectedAccent.copy(alpha = if (isDarkPalette) 0.075f else 0.055f),
        animationSpec = dockColorCrossfade,
        label = "bottomDockGlow",
    )
    val dockShape = RoundedCornerShape(
        if (isCompactLayout) SkydownUiTokens.spotlightRadius else SkydownUiTokens.heroCornerRadius,
    )

    Box(
        modifier = modifier
            .fillMaxWidth()
            .navigationBarsPadding()
            .padding(
                horizontal = if (isCompactLayout) SkydownUiTokens.cardPadding else SkydownUiTokens.cardCornerRadius,
            )
            .padding(top = SkydownUiTokens.nanoCorner, bottom = skydownDockBottomSpacing()),
        contentAlignment = Alignment.Center,
    ) {
        Surface(
            modifier = Modifier
                .widthIn(max = if (isCompactLayout) 420.dp else 540.dp)
                .fillMaxWidth(if (isCompactLayout) 0.88f else 0.74f),
            shape = dockShape,
            color = colorScheme.skydownCardBackground().copy(alpha = if (isDarkPalette) 0.40f else 0.68f),
            tonalElevation = 0.dp,
            shadowElevation = if (isCompactLayout) SkydownUiTokens.stackSpacingMicro else SkydownUiTokens.stackSpacingPill,
            border = BorderStroke(
                width = 0.6.dp,
                color = dockBorder,
            ),
        ) {
            Box(
                modifier = Modifier
                    .clip(dockShape)
                    .background(
                        Brush.radialGradient(
                            colors = listOf(
                                Color.White.copy(alpha = if (isDarkPalette) 0.12f else 0.20f),
                                Color.Transparent,
                            ),
                            center = Offset.Zero,
                            radius = 900f,
                        ),
                    )
                    .background(
                        Brush.verticalGradient(
                            colors = listOf(
                                Color.White.copy(alpha = if (isDarkPalette) 0.16f else 0.24f),
                                Color.Transparent,
                                Color.Transparent,
                            ),
                        ),
                    )
                    .background(
                        Brush.linearGradient(
                            colors = listOf(
                                colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.11f else 0.24f),
                                colorScheme.skydownCardBackground().copy(alpha = if (isDarkPalette) 0.76f else 0.78f),
                                colorScheme.skydownSecondaryBackground().copy(alpha = if (isDarkPalette) 0.22f else 0.24f),
                                selectedAccent.copy(alpha = if (isDarkPalette) 0.06f else 0.045f),
                                dockGlow.copy(alpha = if (isDarkPalette) 0.16f else 0.11f),
                            ),
                        ),
                    )
                    .border(
                        width = 0.8.dp,
                        brush = Brush.linearGradient(
                            colors = listOf(
                                Color.White.copy(alpha = if (isDarkPalette) 0.22f else 0.30f),
                                selectedAccent.copy(alpha = if (isDarkPalette) 0.16f else 0.12f),
                                Color.White.copy(alpha = if (isDarkPalette) 0.10f else 0.16f),
                            ),
                        ),
                        shape = dockShape,
                    )
                    .skydownLuminousSweep(
                        shape = dockShape,
                        accent = selectedAccent,
                        alpha = if (isDarkPalette) 0.09f else 0.07f,
                    ),
            ) {
                Row(
                    modifier = Modifier
                        .height(if (isCompactLayout) 62.dp else 66.dp)
                        .fillMaxWidth()
                        .selectableGroup()
                        .padding(
                            horizontal = if (isCompactLayout) 5.dp else 8.dp,
                            vertical = 4.dp,
                        ),
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingNano),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    val dockIconMotion: FiniteAnimationSpec<Float> = if (reduceMotion) {
                        snap()
                    } else {
                        tween(
                            durationMillis = SkydownMotionTokens.dockSelectionDurationMillis,
                            easing = SkydownStandardEasing,
                        )
                    }
                    val dockLabelMotion: FiniteAnimationSpec<Float> = if (reduceMotion) {
                        snap()
                    } else {
                        tween(
                            durationMillis = SkydownMotionTokens.premiumLabelTransitionMillis,
                            easing = SkydownStandardEasing,
                        )
                    }
                    destinations.forEach { destination ->
                        val selected = isSelected(destination)
                        val itemShape = RoundedCornerShape(SkydownUiTokens.cardCornerRadius)
                        val itemInteractionSource = remember(destination.route) { MutableInteractionSource() }
                        val iconScale by animateFloatAsState(
                            targetValue = if (selected) 1f else 0.94f,
                            animationSpec = dockIconMotion,
                            label = "bottomNavIconScale_${destination.route}",
                        )
                        val iconLift by animateFloatAsState(
                            targetValue = if (selected) -1f else 0f,
                            animationSpec = dockIconMotion,
                            label = "bottomNavIconLift_${destination.route}",
                        )
                        val labelAlpha by animateFloatAsState(
                            targetValue = if (selected) 0.98f else 0.72f,
                            animationSpec = dockLabelMotion,
                            label = "bottomNavLabelAlpha_${destination.route}",
                        )
                        val selectedBorderAlpha by animateFloatAsState(
                            targetValue = if (selected) {
                                if (isDarkPalette) 0.22f else 0.20f
                            } else {
                                0f
                            },
                            animationSpec = dockLabelMotion,
                            label = "bottomNavBorderAlpha_${destination.route}",
                        )
                        val selectionStrength by animateFloatAsState(
                            targetValue = if (selected) 1f else 0f,
                            animationSpec = dockIconMotion,
                            label = "bottomNavSelection_${destination.route}",
                        )

                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .fillMaxHeight()
                                .padding(horizontal = 1.dp, vertical = 4.dp)
                                .testTag("bottomDock.${destination.route}")
                                .clip(itemShape)
                                .background(
                                    Brush.linearGradient(
                                        colors = listOf(
                                            colorScheme.skydownLuminanceLift().copy(alpha = selectionStrength * (if (isDarkPalette) 0.11f else 0.18f)),
                                            selectedAccent.copy(alpha = selectionStrength * (if (isDarkPalette) 0.18f else 0.12f)),
                                            colorScheme.skydownAccentHighlight().copy(alpha = selectionStrength * (if (isDarkPalette) 0.08f else 0.06f)),
                                        ),
                                    ),
                                )
                                .border(
                                    width = 1.dp,
                                    color = Color.White.copy(alpha = selectedBorderAlpha),
                                    shape = itemShape,
                                )
                                .skydownPressable(
                                    interactionSource = itemInteractionSource,
                                    pressedScale = 0.988f,
                                )
                                .selectable(
                                    selected = selected,
                                    role = Role.Tab,
                                    interactionSource = itemInteractionSource,
                                    indication = null,
                                    onClick = { onDestinationClick(destination) },
                                ),
                            contentAlignment = Alignment.Center,
                        ) {
                            Column(
                                horizontalAlignment = Alignment.CenterHorizontally,
                                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline),
                            ) {
                                Box(
                                    modifier = Modifier
                                        .padding(horizontal = 8.dp, vertical = 2.dp)
                                        .graphicsLayer {
                                            scaleX = iconScale
                                            scaleY = iconScale
                                            translationY = iconLift
                                        },
                                ) {
                                    destination.icon(selected)
                                }
                                Text(
                                    modifier = Modifier.alpha(labelAlpha),
                                    text = destination.label,
                                    style = MaterialTheme.typography.labelMedium,
                                    fontWeight = if (selected) FontWeight.SemiBold else FontWeight.Medium,
                                    color = if (selected) {
                                        selectedAccent.copy(alpha = if (isDarkPalette) 0.98f else 0.90f)
                                    } else {
                                        MaterialTheme.colorScheme.onSurface.copy(alpha = 0.68f)
                                    },
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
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
private fun DisposableAuthSync(
    auth: FirebaseAuth,
    observedAuthUid: String?,
    currentSessionUserId: String?,
    onObservedAuthUidChanged: (String?) -> Unit,
    onSignedOut: () -> Unit,
    onRefreshCurrentUser: () -> Unit,
) {
    DisposableEffect(auth, observedAuthUid, currentSessionUserId) {
        val listener = FirebaseAuth.AuthStateListener { firebaseAuth ->
            val authUid = firebaseAuth.currentUser?.uid
            when {
                authUid == null -> {
                    if (observedAuthUid != null || currentSessionUserId != null) {
                        onObservedAuthUidChanged(null)
                        onSignedOut()
                    }
                }

                authUid != observedAuthUid || currentSessionUserId != authUid -> {
                    onObservedAuthUidChanged(authUid)
                    onRefreshCurrentUser()
                }
            }
        }

        auth.addAuthStateListener(listener)

        onDispose {
            auth.removeAuthStateListener(listener)
        }
    }
}

@Composable
private fun DisposableSessionPrivilegeSync(
    auth: FirebaseAuth,
    currentSessionUser: com.skydown.shared.model.User?,
    onRefreshCurrentUser: () -> Unit,
) {
    val currentSessionSnapshot by rememberUpdatedState(currentSessionUser)
    val firestore = remember { FirebaseFirestore.getInstance() }

    DisposableEffect(auth, firestore, currentSessionUser?.id) {
        val authUid = auth.currentUser?.uid ?: currentSessionUser?.id
        if (authUid.isNullOrBlank()) {
            return@DisposableEffect onDispose {}
        }

        var lastObservedFingerprint = currentSessionSnapshot.sessionPrivilegeFingerprint()
        val listener = firestore.collection("users").document(authUid).addSnapshotListener { snapshot, error ->
            if (error != null) {
                return@addSnapshotListener
            }

            val nextFingerprint = snapshot.sessionPrivilegeFingerprint()
                ?: return@addSnapshotListener
            if (nextFingerprint == lastObservedFingerprint) {
                return@addSnapshotListener
            }

            lastObservedFingerprint = nextFingerprint
            onRefreshCurrentUser()
        }

        onDispose {
            listener.remove()
        }
    }
}

private fun com.skydown.shared.model.User?.sessionPrivilegeFingerprint(): String? {
    val user = this ?: return null
    val userId = user.id?.trim()?.takeIf { it.isNotEmpty() } ?: return null
    return listOf(
        userId,
        user.role.trim().lowercase(),
        user.isAdmin.toString(),
        user.canManageMusicCatalog.toString(),
        user.canManageVideoCatalog.toString(),
        user.canModerateProfiles.toString(),
    ).joinToString("|")
}

private fun com.google.firebase.firestore.DocumentSnapshot?.sessionPrivilegeFingerprint(): String? {
    val snapshot = this ?: return null
    if (!snapshot.exists()) {
        return null
    }

    val data = snapshot.data.orEmpty()
    return listOf(
        snapshot.id,
        (data["role"] as? String)?.trim()?.lowercase().orEmpty(),
        ((data["isAdmin"] as? Boolean) == true).toString(),
        ((data["canManageMusicCatalog"] as? Boolean) == true).toString(),
        ((data["canManageVideoCatalog"] as? Boolean) == true).toString(),
        ((data["canModerateProfiles"] as? Boolean) == true).toString(),
    ).joinToString("|")
}

private data class BottomDestination(
    val route: String,
    val label: String,
    val accent: Color,
    val icon: @Composable (Boolean) -> Unit,
)


@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun skydownShouldShowDock(currentRoute: String?): Boolean {
    return !WindowInsets.isImeVisible && currentRoute != "ai"
}

private fun skydownDockOverlayPadding(isCompactLayout: Boolean) =
    if (isCompactLayout) SkydownUiTokens.spotlightRadius else SkydownUiTokens.heroCornerRadius

private fun skydownDockBottomSpacing() = SkydownUiTokens.stackSpacingMicro


private enum class AuthSheet {
    Login,
    Registration,
}

private enum class LaunchLandingPathTier {
    /** Hauptpfad — groesseres Panel, volle Informationsdichte. */
    Primary,

    /** Alternativen — klar kleiner, weniger visuelles Gewicht. */
    Secondary,
}


@Composable
private fun LaunchLandingChoiceCard(
    eyebrow: String,
    title: String,
    subtitle: String,
    detail: String,
    chips: List<String>,
    accentColor: androidx.compose.ui.graphics.Color,
    icon: ImageVector,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    compactVisualDensity: Boolean = true,
    emphasized: Boolean = false,
    pathTier: LaunchLandingPathTier = LaunchLandingPathTier.Primary,
    backgroundImageUrl: String? = null,
) {
    HubEntryCard(
        eyebrow = eyebrow,
        title = title,
        subtitle = subtitle,
        detail = detail,
        chips = chips,
        accentColor = accentColor,
        icon = icon,
        artwork = null,
        onClick = onClick,
        compactVisualDensity = compactVisualDensity,
        emphasized = emphasized && pathTier == LaunchLandingPathTier.Primary,
        pathTier = pathTier,
        backgroundImageUrl = backgroundImageUrl,
        modifier = modifier,
    )
}

@Composable
private fun LaunchLandingActionButton(
    title: String,
    icon: ImageVector,
    primary: Boolean,
    modifier: Modifier = Modifier,
    minHeight: Dp = 52.dp,
    onClick: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val bg = if (primary) {
        colorScheme.primary.copy(alpha = 0.56f)
    } else {
        colorScheme.surface.copy(alpha = 0.20f)
    }
    val border = if (primary) {
        colorScheme.primary.copy(alpha = 0.70f)
    } else {
        colorScheme.outline.copy(alpha = 0.32f)
    }
    val textColor = colorScheme.onSurface
    val interaction = remember { MutableInteractionSource() }

    Surface(
        modifier = modifier
            .fillMaxWidth()
            .heightIn(min = minHeight)
            .clip(RoundedCornerShape(SkydownUiTokens.compactRadius))
            .skydownPressable(interaction)
            .clickable(interactionSource = interaction, indication = null, onClick = onClick),
        shape = RoundedCornerShape(SkydownUiTokens.compactRadius),
        color = bg,
        border = BorderStroke(1.dp, border),
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 14.dp, vertical = 12.dp),
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = textColor,
                modifier = Modifier.size(16.dp),
            )
            Text(
                text = title,
                color = textColor,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.SemiBold,
                maxLines = 1,
            )
        }
    }
}

@Composable
private fun MusicHubQuickActions(
    onOpenCatalog: () -> Unit,
    onOpenStudio: () -> Unit,
    activeSocialTitle: String,
    links: List<MusicHubSocialLink>,
    onOpenArtistPage: (String) -> Unit,
    onOpenSpotify: (String) -> Unit,
    onOpenSocialLink: (String) -> Unit,
) {
    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
        Text(
            text = stringResource(R.string.music_hub_quick_access_title),
            style = MaterialTheme.typography.labelMedium,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
            fontWeight = FontWeight.SemiBold,
        )
        LaunchLandingActionButton(
            title = stringResource(R.string.music_hub_catalog_title),
            icon = Icons.Default.GraphicEq,
            primary = true,
            modifier = Modifier.testTag("music.hub.songs.open"),
            onClick = onOpenCatalog,
        )
        Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            LaunchLandingActionButton(
                title = stringResource(R.string.music_hub_studio_title),
                icon = Icons.Default.AutoAwesome,
                primary = false,
                modifier = Modifier.fillMaxWidth(),
                onClick = onOpenStudio,
            )
        }
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
            Text(
                text = stringResource(R.string.music_hub_artist_links_title),
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.66f),
                fontWeight = FontWeight.SemiBold,
            )
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
                links.forEach { link ->
                    MusicHubSocialLinkButton(
                        link = link,
                        secondaryAction = MusicHubSecondaryArtistAction.Instagram,
                        isActive = link.title == activeSocialTitle,
                        modifier = Modifier.fillMaxWidth(),
                        onOpenArtistPage = { onOpenArtistPage(link.artistPageName) },
                        onOpenSpotify = { onOpenSpotify(link.spotifyUrl) },
                        onClick = { onOpenSocialLink(link.url) },
                    )
                }
            }
        }
    }
}

private enum class MusicHubSecondaryArtistAction {
    Instagram,
    Spotify,
}

private enum class ZweizweiMusicDestination {
    Hub,
    Catalog,
    ArtistPage,
    NicmaProducer,
}

private data class MusicHubSocialLink(
    val title: String,
    val subtitle: String,
    val url: String,
    val artistPageName: String,
    val spotifyUrl: String,
)

private val musicHubFallbackInstagramQuickLinks = listOf(
    MusicHubSocialLink(
        "JANNO",
        "@janno_official_",
        "https://www.instagram.com/janno_official_/",
        "JANNO",
        "https://open.spotify.com/artist/7hpiHzP9aLLb5liDLxtwhM",
    ),
    MusicHubSocialLink(
        "MAVE040",
        "@mave040_official",
        "https://www.instagram.com/mave040_official/",
        "MAVE040",
        "https://open.spotify.com/artist/063fLJsBxNLbnInxl0BnDg",
    ),
    MusicHubSocialLink(
        "Tangajoe007",
        "@tangajoe007",
        "https://www.instagram.com/tangajoe007/",
        "Tangajoe007",
        "https://open.spotify.com/artist/0OA5dgpVdwzI8K82m8FPxN",
    ),
    MusicHubSocialLink(
        "Dangu",
        "@danguofficial",
        "https://www.instagram.com/danguofficial/",
        "Dangu",
        "https://open.spotify.com/artist/08rIanUNO6en6coKEafyPO?si=iDnJKScMQYGZEB_ZHArkNQ",
    ),
    MusicHubSocialLink(
        "Yang D. Nash",
        "@y.d.nash",
        "https://www.instagram.com/y.d.nash/",
        "Yang D. Nash",
        "https://open.spotify.com/artist/63Sh0kQAWW3ZWn2aKDksbo",
    ),
    MusicHubSocialLink(
        "ThaDude",
        "@thadude_offizielle",
        "https://www.instagram.com/thadude_offizielle/",
        "ThaDude",
        "https://open.spotify.com/artist/0Jmb7DXFkKxxRjqD70vi0e",
    ),
)

private fun resolvedMusicHubSocialLinks(): List<MusicHubSocialLink> {
    val pages = ArtistPagesStore.pages.value.filter { it.brand == ArtistPageBrand.Zweizwei || it.slug == "nicma-nicma-music" }
    val preferredArtistOrder = com.nash.skyos.data.ArtistPageCatalog.options(pages, com.nash.skyos.ui.model.defaultZweizweiMusicArtists)
    val fallbackByArtistPageName = musicHubFallbackInstagramQuickLinks.associateBy { musicArtistKey(it.artistPageName) }
    val dynamicArtists = preferredArtistOrder.map { artistName ->
        val page = com.nash.skyos.data.ArtistPageCatalog.resolve(pages, artistName)
        val lookup = page?.let(com.nash.skyos.data.ArtistPageCatalog::lookupName) ?: artistName
        val fallback = fallbackByArtistPageName[musicArtistKey(canonicalZweizweiArtistName(lookup))]
        val instagramUrl = page?.instagramURL?.trim().takeUnless { it.isNullOrEmpty() }
            ?: fallback?.url
            ?: instagramSearchUrlForArtist(artistName)
        val dynamicHandle = instagramHandleFromUrl(instagramUrl)
        MusicHubSocialLink(
            title = artistName,
            subtitle = dynamicHandle ?: fallback?.subtitle ?: artistName,
            url = instagramUrl,
            artistPageName = artistName,
            spotifyUrl = page?.spotifyURL?.trim().takeUnless { it.isNullOrEmpty() }
                ?: fallback?.spotifyUrl
                ?: musicSpotifyUrlForArtist(lookup),
        )
    }

    return dynamicArtists
}

private fun instagramSearchUrlForArtist(artistName: String): String {
    val encoded = Uri.encode(artistName)
    return "https://www.instagram.com/explore/search/keyword/?q=$encoded"
}

private fun musicSpotifyUrlForArtist(artistName: String): String {
    canonicalSpotifyArtistUrlForMusicArtist(artistName)?.let { return it }
    val encoded = Uri.encode(artistName)
    return "https://open.spotify.com/search/$encoded"
}

private fun instagramHandleFromUrl(url: String): String? {
    val normalized = url.trim()
    if (normalized.isBlank()) return null
    if (normalized.contains("/explore/search", ignoreCase = true)) return null
    val noQuery = normalized.substringBefore("?").substringBefore("#")
    val parts = noQuery.split("/").filter { it.isNotBlank() }
    val handle = parts.lastOrNull()?.trim().orEmpty()
    if (handle.isBlank()) return null
    return if (handle.startsWith("@")) handle else "@$handle"
}

@Composable
private fun MusicHubSocialLinkButton(
    link: MusicHubSocialLink,
    secondaryAction: MusicHubSecondaryArtistAction,
    isActive: Boolean,
    modifier: Modifier = Modifier,
    onOpenArtistPage: () -> Unit,
    onOpenSpotify: () -> Unit,
    onClick: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val accent = when (musicArtistKey(link.title)) {
        "janno" -> colorScheme.secondary
        "yangdnash" -> colorScheme.tertiary
        "mave040" -> colorScheme.tertiary
        "dangu", "dangu61" -> colorScheme.secondary
        "thadude" -> colorScheme.primary
        else -> colorScheme.skydownAccent()
    }
    val instagramGradientColors = listOf(
        Color(0xFFFDB347),
        Color(0xFFF56040),
        Color(0xFFC13584),
        Color(0xFF5851DB),
    )
    val interactionSource = remember { MutableInteractionSource() }

    Row(
        modifier = modifier
            .clip(RoundedCornerShape(SkydownUiTokens.tightRadius))
            .background(
                Brush.linearGradient(
                    colors = listOf(
                        colorScheme.skydownSecondaryBackground(),
                        accent.copy(alpha = 0.10f),
                        instagramGradientColors[1].copy(alpha = if (isActive) 0.18f else 0.10f),
                        instagramGradientColors[2].copy(alpha = if (isActive) 0.18f else 0.10f),
                    ),
                    start = Offset.Zero,
                    end = Offset.Infinite,
                ),
            )
            .border(
                width = 1.dp,
                color = accent.copy(alpha = 0.30f),
                shape = RoundedCornerShape(SkydownUiTokens.tightRadius),
            )
            .border(
                width = if (isActive) 1.6.dp else 1.dp,
                brush = Brush.linearGradient(
                    colors = instagramGradientColors.map { color ->
                        color.copy(alpha = if (isActive) 0.55f else 0.28f)
                    },
                    start = Offset.Zero,
                    end = Offset.Infinite,
                ),
                shape = RoundedCornerShape(SkydownUiTokens.tightRadius),
            )
            .skydownPressable(interactionSource)
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = onClick,
            )
            .padding(horizontal = 12.dp, vertical = 10.dp),
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            modifier = Modifier
                .size(24.dp)
                .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
                .background(accent.copy(alpha = if (isActive) 0.34f else 0.20f)),
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                imageVector = Icons.Default.ArrowOutward,
                contentDescription = null,
                tint = if (isActive) Color.White else accent,
                modifier = Modifier.size(13.dp),
            )
        }
        Column(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingSingle),
        ) {
            Text(
                text = link.title,
                style = MaterialTheme.typography.labelLarge,
                color = colorScheme.skydownText(),
                fontWeight = FontWeight.SemiBold,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Text(
                text = link.subtitle,
                style = MaterialTheme.typography.labelSmall,
                color = colorScheme.skydownSecondaryText(),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        }

        Row(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
            MusicHubGlassActionButton(
                label = "Artist Page",
                icon = Icons.Default.Person,
                tint = accent,
                onClick = onOpenArtistPage,
            )
            MusicHubGlassActionButton(
                label = if (secondaryAction == MusicHubSecondaryArtistAction.Instagram) "Insta" else "Spotify",
                icon = if (secondaryAction == MusicHubSecondaryArtistAction.Instagram) Icons.Default.ArrowOutward else Icons.Default.MusicNote,
                tint = if (secondaryAction == MusicHubSecondaryArtistAction.Instagram) accent else SpotifyGreen,
                onClick = if (secondaryAction == MusicHubSecondaryArtistAction.Instagram) onClick else onOpenSpotify,
            )
        }
    }
}

@Composable
private fun MusicHubGlassActionButton(
    label: String,
    icon: ImageVector,
    tint: Color,
    onClick: () -> Unit,
) {
    val colorScheme = MaterialTheme.colorScheme
    val interactionSource = remember { MutableInteractionSource() }
    Surface(
        shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
        color = Color.Transparent,
        modifier = Modifier
            .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
            .background(
                Brush.linearGradient(
                    colors = listOf(
                        colorScheme.surface.copy(alpha = 0.42f),
                        tint.copy(alpha = 0.20f),
                        tint.copy(alpha = 0.10f),
                    ),
                    start = Offset.Zero,
                    end = Offset.Infinite,
                ),
            )
            .border(
                width = 1.dp,
                brush = Brush.linearGradient(
                    colors = listOf(
                        tint.copy(alpha = 0.52f),
                        colorScheme.outline.copy(alpha = 0.32f),
                    ),
                    start = Offset.Zero,
                    end = Offset.Infinite,
                ),
                shape = RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
            )
            .skydownPressable(interactionSource)
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = onClick,
            ),
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 7.dp),
            horizontalArrangement = Arrangement.spacedBy(5.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = tint,
                modifier = Modifier.size(12.dp),
            )
            Text(
                text = label,
                style = MaterialTheme.typography.labelSmall,
                color = tint,
                fontWeight = FontWeight.Bold,
                maxLines = 1,
            )
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun ZweizweiMusicLaneScreen(
    onOpenCart: () -> Unit = {},
    onOpenProfile: () -> Unit = {},
    onOpenSettings: () -> Unit = {},
    onGuestSignIn: (() -> Unit)? = null,
    onBackToLanding: (() -> Unit)? = null,
    artistPageRequest: String? = null,
    onConsumeArtistPageRequest: () -> Unit = {},
    catalogArtistRequest: String? = null,
    onConsumeCatalogArtistRequest: (String) -> Unit = {},
) {
    val context = LocalContext.current
    val compactLayout = rememberIsCompactAppLayout()
    val compactVisualDensity = rememberUsesCompactVisualDensity()
    val useCompactHubVisuals = compactLayout || compactVisualDensity
    val artistPages by ArtistPagesStore.pages.collectAsState()
    val musicHubSocialLinks = remember(artistPages) { resolvedMusicHubSocialLinks() }
    var destination by rememberSaveable { mutableStateOf(ZweizweiMusicDestination.Catalog) }
    var catalogInitialArtist by rememberSaveable { mutableStateOf<String?>(null) }
    var catalogArtistRequestRevision by rememberSaveable { mutableLongStateOf(0L) }
    var selectedArtistPage by rememberSaveable { mutableStateOf<String?>(null) }
    var artistPageReturnDestination by rememberSaveable { mutableStateOf(ZweizweiMusicDestination.Catalog) }
    var highlightedSocialArtist by rememberSaveable { mutableStateOf("JANNO") }
    val catalogStateHolder = androidx.compose.runtime.saveable.rememberSaveableStateHolder()
    val hubListState = rememberLazyListState()
    val hubHorizontalPadding = if (useCompactHubVisuals) 15.dp else 16.dp
    val hubTopPadding = if (useCompactHubVisuals) 12.dp else 18.dp
    val hubBottomPadding = if (useCompactHubVisuals) 18.dp else 24.dp
    val hubSectionSpacing = if (useCompactHubVisuals) 9.dp else 11.dp
    val useCompactHubHero = useCompactHubVisuals

    LaunchedEffect(artistPageRequest) {
        val requestedArtist = artistPageRequest?.trim().orEmpty()
        if (requestedArtist.isBlank()) return@LaunchedEffect
        selectedArtistPage = requestedArtist
        artistPageReturnDestination = ZweizweiMusicDestination.Catalog
        if (requestedArtist.equals("NICMA STUDIO", ignoreCase = true)) {
            destination = ZweizweiMusicDestination.NicmaProducer
        } else {
            catalogInitialArtist = requestedArtist
            highlightedSocialArtist = requestedArtist
            destination = ZweizweiMusicDestination.ArtistPage
        }
        onConsumeArtistPageRequest()
    }
    LaunchedEffect(catalogArtistRequest) {
        val requested = catalogArtistRequest?.trim().orEmpty()
        if (requested.isBlank()) return@LaunchedEffect
        catalogInitialArtist = requested
        catalogArtistRequestRevision += 1
        highlightedSocialArtist = requested
        destination = ZweizweiMusicDestination.Catalog
        catalogArtistRequest?.let(onConsumeCatalogArtistRequest)
    }

    // Phase 5: Registry für die Künstlerseiten-Quelle (Bühne bzw. Suchkarte); nur verdrahtet, Logik im Hero-Baustein.
    val artistHeroRegistry = remember { com.nash.skyos.ui.component.SkydownHeroRegistry() }
    Box(
        modifier = Modifier
            .fillMaxSize()
            .skydownSelectionFeedback(trigger = destination),
    ) {
        when (destination) {
        ZweizweiMusicDestination.Hub, ZweizweiMusicDestination.Catalog -> catalogStateHolder.SaveableStateProvider("music.catalog") {
            com.nash.skyos.ui.component.SkydownHeroScope(artistHeroRegistry) {
            MusicScreen(
                initialArtist = catalogInitialArtist,
                initialArtistRequestRevision = catalogArtistRequestRevision,
                onArtistContextChange = { highlightedSocialArtist = it },
                onBack = onBackToLanding,
                onOpenStudio = {
                    catalogInitialArtist = highlightedSocialArtist
                    destination = ZweizweiMusicDestination.NicmaProducer
                },
                onOpenCart = onOpenCart,
                onOpenProfile = onOpenProfile,
                onOpenSettings = onOpenSettings,
                onGuestSignIn = onGuestSignIn,
                onOpenArtistPage = { artistName ->
                    // The profile is a temporary destination, not a new listening selection.
                    catalogInitialArtist = highlightedSocialArtist
                    selectedArtistPage = artistName
                    artistPageReturnDestination = ZweizweiMusicDestination.Catalog
                    destination = ZweizweiMusicDestination.ArtistPage
                },
            )
            }
        }

        ZweizweiMusicDestination.ArtistPage -> {
            val artistHero = com.nash.skyos.ui.component.rememberSkydownHeroStageState(
                selectedArtistPage?.let(com.nash.skyos.ui.component.SkydownHeroSourceId::artistPortrait), artistHeroRegistry,
            ) { destination = artistPageReturnDestination }
            com.nash.skyos.ui.component.SkydownHeroStage(artistHero, dragToDismiss = false) {
                ArtistPageScreen(
                    artistName = selectedArtistPage ?: "Artist",
                    brand = com.nash.skyos.ui.model.musicCatalogArtistPageBrand(selectedArtistPage ?: "Artist", artistPages),
                    onBack = artistHero::close,
                )
            }
        }

        ZweizweiMusicDestination.NicmaProducer -> NicmaProducerScreen(
            onBack = { destination = ZweizweiMusicDestination.Catalog },
        )
        }
    }
}

@Composable
private fun LaunchLandingButton(
    title: String,
    subtitle: String,
    detail: String,
    chips: List<String>,
    accentColor: androidx.compose.ui.graphics.Color,
    icon: ImageVector,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    compactVisualDensity: Boolean = false,
    backgroundImageUrl: String? = null,
) {
    HubEntryCard(
        title = title,
        subtitle = subtitle,
        detail = detail,
        chips = chips,
        accentColor = accentColor,
        icon = icon,
        onClick = onClick,
        compactVisualDensity = compactVisualDensity,
        backgroundImageUrl = backgroundImageUrl,
        modifier = modifier,
    )
}

@Composable
private fun HubEntryCard(
    title: String,
    subtitle: String,
    accentColor: androidx.compose.ui.graphics.Color,
    icon: ImageVector,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    compactVisualDensity: Boolean = false,
    detail: String? = null,
    chips: List<String> = emptyList(),
    eyebrow: String? = null,
    artwork: BrandArtwork? = null,
    emphasized: Boolean = false,
    pathTier: LaunchLandingPathTier = LaunchLandingPathTier.Primary,
    backgroundImageUrl: String? = null,
) {
    val interactionSource = remember { MutableInteractionSource() }
    val colorScheme = MaterialTheme.colorScheme
    val isDarkPalette = colorScheme.skydownIsDarkPalette()
    val isSecondary = pathTier == LaunchLandingPathTier.Secondary
    val cardShape = RoundedCornerShape(
        if (isSecondary) {
            if (compactVisualDensity) SkydownUiTokens.heroPadding else SkydownUiTokens.cardCornerRadius
        } else if (compactVisualDensity) {
            SkydownUiTokens.sheetHeroRadius
        } else {
            SkydownUiTokens.spotlightRadius
        },
    )
    val panelShadowRadius = if (isSecondary) {
        2.dp
    } else {
        when {
            emphasized && compactVisualDensity -> SkydownUiTokens.denseRadius
            emphasized -> SkydownUiTokens.layoutProminentInset
            compactVisualDensity -> SkydownUiTokens.stackSpacingDockRow
            else -> SkydownUiTokens.denseRadius
        }
    }
    val panelShadowYOffset = if (isSecondary) {
        1.dp
    } else {
        when {
            emphasized && compactVisualDensity -> SkydownUiTokens.stackSpacingSnug
            emphasized -> SkydownUiTokens.stackSpacingToast
            compactVisualDensity -> SkydownUiTokens.stackSpacingChrome
            else -> SkydownUiTokens.stackSpacingSnug
        }
    }
    val iconTileSize = when {
        isSecondary -> if (compactVisualDensity) 48.dp else 52.dp
        emphasized && compactVisualDensity -> 60.dp
        emphasized -> 62.dp
        compactVisualDensity -> 56.dp
        else -> 60.dp
    }
    val minCardHeight = when {
        isSecondary -> if (compactVisualDensity) 128.dp else 138.dp
        emphasized && compactVisualDensity -> 210.dp
        emphasized -> 222.dp
        compactVisualDensity -> 194.dp
        else -> 204.dp
    }
    val titleTextStyle = if (isSecondary) {
        MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold)
    } else {
        SkydownCardTitleTextStyle
    }
    val hasBackgroundImage = !backgroundImageUrl.isNullOrBlank()
    var backgroundLuminance by remember(backgroundImageUrl) { mutableStateOf<Float?>(null) }
    LaunchedEffect(backgroundImageUrl) {
        backgroundLuminance = loadRemoteImageLuminance(backgroundImageUrl)
    }
    val readabilityFloor = if (hasBackgroundImage) {
        when (val luminance = backgroundLuminance) {
            null -> 0.34f
            else -> {
                val curve = luminance * luminance
                (0.24f + (curve * 0.40f)).coerceIn(0.24f, 0.64f)
            }
        }
    } else {
        0f
    }
    val chipsToShow = if (isSecondary) emptyList() else chips.take(3)
    val primaryContentColor = when {
        hasBackgroundImage -> Color.White.copy(alpha = if (isSecondary) 0.98f else 1.0f)
        isDarkPalette -> Color.White.copy(alpha = if (isSecondary) 0.82f else 0.94f)
        else -> colorScheme.skydownText().copy(alpha = if (isSecondary) 0.82f else 0.94f)
    }
    val secondaryContentColor = when {
        hasBackgroundImage -> Color.White.copy(alpha = if (isSecondary) 0.90f else 0.94f)
        isDarkPalette -> Color.White.copy(alpha = if (isSecondary) 0.56f else 0.78f)
        else -> colorScheme.skydownSecondaryText().copy(alpha = if (isSecondary) 0.78f else 0.92f)
    }
    val subtleContentColor = when {
        hasBackgroundImage -> Color.White.copy(alpha = if (isSecondary) 0.82f else 0.86f)
        isDarkPalette -> Color.White.copy(alpha = if (isSecondary) 0.48f else 0.68f)
        else -> colorScheme.skydownSecondaryText().copy(alpha = if (isSecondary) 0.70f else 0.82f)
    }
    val shouldShowEyebrow = !eyebrow.isNullOrBlank() &&
        !title.startsWith(eyebrow, ignoreCase = true)
    val normalizedSubtitle = subtitle.normalizedUiComparisonText()
    val normalizedDetail = detail?.normalizedUiComparisonText().orEmpty()
    val shouldShowDetail = !detail.isNullOrBlank() &&
        normalizedDetail.isNotEmpty() &&
        normalizedDetail != normalizedSubtitle

    Surface(
        shape = cardShape,
        color = Color.Transparent,
        tonalElevation = 0.dp,
        shadowElevation = 0.dp,
        border = null,
        onClick = onClick,
        interactionSource = interactionSource,
        modifier = modifier
            .skydownPressable(interactionSource)
            .skydownPanelSurface(
                accent = accentColor,
                cornerRadius = if (isSecondary) {
                    if (compactVisualDensity) 20.dp else 22.dp
                } else if (compactVisualDensity) {
                    26.dp
                } else {
                    28.dp
                },
                shadowRadius = panelShadowRadius,
                shadowYOffset = panelShadowYOffset,
            ),
    ) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = minCardHeight)
                .background(Color.Transparent),
        ) {
            if (!backgroundImageUrl.isNullOrBlank()) {
                AsyncImage(
                    model = backgroundImageUrl,
                    contentDescription = null,
                    contentScale = ContentScale.Crop,
                    modifier = Modifier
                        .matchParentSize()
                        .alpha(if (isSecondary) 0.44f else 0.52f),
                )
            }
            if (hasBackgroundImage) {
                Box(
                    modifier = Modifier
                        .matchParentSize()
                        .background(Color.Black.copy(alpha = if (isSecondary) 0.18f else 0.14f)),
                )
            }
            Box(
                modifier = Modifier
                    .matchParentSize()
                    .background(
                        if (isSecondary) {
                            Brush.linearGradient(
                                colors = listOf(
                                    colorScheme.surface.copy(alpha = if (isDarkPalette) 0.06f else 0.12f),
                                    colorScheme.surfaceVariant.copy(alpha = if (isDarkPalette) if (hasBackgroundImage) 0.14f else 0.18f else if (hasBackgroundImage) 0.18f else 0.24f),
                                    accentColor.copy(alpha = if (isDarkPalette) 0.035f else 0.03f),
                                    colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) if (hasBackgroundImage) 0.12f else 0.12f else if (hasBackgroundImage) 0.08f else 0.06f),
                                ),
                                start = Offset.Zero,
                                end = Offset.Infinite,
                            )
                        } else {
                            Brush.linearGradient(
                                colors = listOf(
                                    colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.06f else 0.12f),
                                    accentColor.copy(alpha = if (isDarkPalette) 0.07f else 0.04f),
                                    colorScheme.skydownCardBackground().copy(alpha = if (isDarkPalette) if (hasBackgroundImage) 0.14f else 0.16f else if (hasBackgroundImage) 0.22f else 0.30f),
                                    colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) if (hasBackgroundImage) 0.18f else 0.21f else if (hasBackgroundImage) 0.08f else 0.04f),
                                ),
                                start = Offset.Zero,
                                end = Offset.Infinite,
                            )
                        },
                    ),
            )
            if (hasBackgroundImage) {
                Box(
                    modifier = Modifier
                        .matchParentSize()
                        .background(
                            Brush.verticalGradient(
                                colors = listOf(
                                    Color.Black.copy(alpha = (readabilityFloor * 0.24f).coerceIn(0.08f, 0.22f)),
                                    Color.Black.copy(alpha = (readabilityFloor * 0.54f).coerceIn(0.16f, 0.36f)),
                                    Color.Black.copy(alpha = (readabilityFloor + 0.10f).coerceIn(0.28f, 0.56f)),
                                ),
                            ),
                        ),
                )
            }
            if (!isSecondary) {
                Box(
                    modifier = Modifier
                        .align(Alignment.TopEnd)
                        .size(if (compactVisualDensity) 116.dp else 132.dp)
                        .offset(x = 24.dp, y = (-24).dp)
                        .background(accentColor.copy(alpha = if (isDarkPalette) 0.16f else 0.10f), RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
                        .blur(34.dp),
                )
            }

            Box(
                modifier = Modifier
                    .align(Alignment.TopStart)
                    .padding(
                        start = if (isSecondary) SkydownUiTokens.cardPadding else SkydownUiTokens.cardCornerRadius,
                        top = if (isSecondary) SkydownUiTokens.compactRadius else SkydownUiTokens.heroPadding,
                    )
                    .width(if (isSecondary) 40.dp else 74.dp)
                    .height(if (isSecondary) 2.dp else 3.dp)
                    .background(
                        Brush.horizontalGradient(
                            colors = listOf(
                                colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.26f else 0.34f),
                                accentColor.copy(alpha = if (isSecondary) 0.28f else 0.70f),
                                accentColor.copy(alpha = 0.06f),
                            ),
                        ),
                        RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                    ),
            )

            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(
                        horizontal = if (isSecondary) {
                            if (compactVisualDensity) SkydownUiTokens.compactRadius else SkydownUiTokens.cardPadding
                        } else if (compactVisualDensity) {
                            SkydownUiTokens.stackSpacingSection
                        } else {
                            SkydownUiTokens.cardCornerRadius
                        },
                        vertical = if (isSecondary) {
                            if (compactVisualDensity) SkydownUiTokens.compactRadius else SkydownUiTokens.cardPadding
                        } else if (compactVisualDensity) {
                            SkydownUiTokens.layoutProminentInset
                        } else {
                            SkydownUiTokens.cardCornerRadius
                        },
                    ),
                verticalArrangement = Arrangement.spacedBy(
                    when {
                        isSecondary ->
                            if (compactVisualDensity) {
                                SkydownUiTokens.stackSpacingPill
                            } else {
                                SkydownUiTokens.stackSpacingCompact
                            }
                        compactVisualDensity -> SkydownUiTokens.stackSpacingRelaxed
                        else -> SkydownUiTokens.stackSpacingComfortable
                    },
                ),
            ) {
                Row(
                    horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDockRow),
                    verticalAlignment = Alignment.Top,
                ) {
                    Box(
                        modifier = Modifier
                            .size(iconTileSize)
                            .then(
                                if (isSecondary) {
                                    Modifier
                                        .clip(RoundedCornerShape(SkydownUiTokens.compactRadius))
                                        .background(colorScheme.surface.copy(alpha = if (isDarkPalette) 0.14f else 0.20f))
                                        .border(
                                            width = 0.5.dp,
                                            color = accentColor.copy(alpha = 0.12f),
                                            shape = RoundedCornerShape(SkydownUiTokens.compactRadius),
                                        )
                                } else {
                                    Modifier.skydownPanelSurface(
                                        accent = accentColor,
                                        cornerRadius = 18.dp,
                                        shadowRadius = 7.dp,
                                        shadowYOffset = 3.dp,
                                    )
                                },
                            ),
                        contentAlignment = Alignment.Center,
                    ) {
                        if (artwork != null) {
                            Image(
                                painter = painterResource(id = artwork.drawableRes),
                                contentDescription = null,
                                modifier = Modifier
                                    .size(iconTileSize)
                                    .padding(if (isSecondary) 7.dp else 9.dp),
                                contentScale = ContentScale.Fit,
                            )
                        } else {
                            Icon(
                                imageVector = icon,
                                contentDescription = null,
                                tint = accentColor.copy(alpha = if (isSecondary) 0.55f else 1f),
                                modifier = Modifier.size(if (isSecondary) 22.dp else 26.dp),
                            )
                        }
                    }

                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                    ) {
                        if (shouldShowEyebrow) {
                            if (isSecondary) {
                                Text(
                                    text = eyebrow,
                                    style = MaterialTheme.typography.labelMedium,
                                    color = accentColor.copy(alpha = 0.58f),
                                    fontWeight = FontWeight.Medium,
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
                                )
                            } else {
                                Text(
                                    text = eyebrow.uppercase(),
                                    style = SkydownHeroEyebrowTextStyle,
                                    color = accentColor.copy(alpha = 0.92f),
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
                                )
                            }
                        }
                        Text(
                            text = title,
                            style = titleTextStyle,
                            color = primaryContentColor,
                            maxLines = 2,
                            overflow = TextOverflow.Ellipsis,
                        )
                        Text(
                            text = subtitle,
                            style = SkydownEditorialCaptionTextStyle,
                            color = secondaryContentColor,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                    }

                    if (isSecondary) {
                        Icon(
                            imageVector = Icons.Default.ArrowOutward,
                            contentDescription = null,
                            tint = primaryContentColor.copy(alpha = 0.38f),
                            modifier = Modifier
                                .padding(top = 2.dp)
                                .size(16.dp),
                        )
                    } else {
                        Box(
                            modifier = Modifier
                                .size(if (compactVisualDensity) 38.dp else 40.dp)
                                .skydownCapsuleSurface(accent = accentColor),
                            contentAlignment = Alignment.Center,
                        ) {
                            Icon(
                                imageVector = Icons.Default.ArrowOutward,
                                contentDescription = null,
                                tint = primaryContentColor.copy(alpha = 0.84f),
                                modifier = Modifier
                                    .alpha(0.92f)
                                    .size(if (compactVisualDensity) 17.dp else 18.dp),
                            )
                        }
                    }
                }

                if (shouldShowDetail) {
                    Text(
                        text = detail,
                        style = SkydownEditorialCaptionTextStyle,
                        color = subtleContentColor.copy(alpha = if (isSecondary) 0.92f else 1f),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                }

                if (chipsToShow.isNotEmpty()) {
                    Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense)) {
                        chipsToShow.forEach { chip ->
                            Text(
                                text = chip,
                                style = if (isSecondary) MaterialTheme.typography.labelSmall else SkydownBodyCaptionTextStyle,
                                color = accentColor.copy(alpha = if (isSecondary) 0.42f else 0.78f),
                                fontWeight = FontWeight.SemiBold,
                                modifier = Modifier
                                    .clip(RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius))
                                    .background(colorScheme.onSurface.copy(alpha = if (isSecondary) 0.06f else 0.04f))
                                    .padding(
                                        horizontal = if (isSecondary) SkydownUiTokens.stackSpacingMicro else SkydownUiTokens.stackSpacingPill,
                                        vertical = if (isSecondary) SkydownUiTokens.stackSpacingNano else SkydownUiTokens.stackSpacingDense,
                                    ),
                            )
                        }
                    }
                }

                if (!isSecondary) {
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Text(
                            text = stringResource(R.string.skydown_launch_direct_in, title),
                            style = SkydownBodyCaptionTextStyle,
                            color = primaryContentColor,
                            fontWeight = FontWeight.SemiBold,
                            modifier = Modifier.weight(1f),
                        )
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingDense),
                            verticalAlignment = Alignment.CenterVertically,
                        )
                        {
                            Text(
                                text = stringResource(R.string.skydown_launch_start),
                                style = SkydownBodyCaptionTextStyle,
                                color = primaryContentColor.copy(alpha = 0.78f),
                                fontWeight = FontWeight.SemiBold,
                            )
                            Icon(
                                imageVector = Icons.Default.ArrowOutward,
                                contentDescription = null,
                                tint = primaryContentColor.copy(alpha = 0.72f),
                                modifier = Modifier.size(14.dp),
                            )
                        }
                    }
                }
            }
        }
    }
}

private suspend fun loadRemoteImageLuminance(url: String?): Float? {
    val normalizedUrl = url?.trim()?.takeIf { it.isNotEmpty() } ?: return null
    return withContext(Dispatchers.IO) {
        runCatching {
            URL(normalizedUrl).openStream().use { stream ->
                val bitmap = BitmapFactory.decodeStream(stream) ?: return@runCatching null
                bitmap.useAverageLuminance()
            }
        }.getOrNull()
    }
}

private fun Bitmap.useAverageLuminance(): Float {
    return try {
        averageLuminance()
    } finally {
        if (!isRecycled) recycle()
    }
}

private fun Bitmap.averageLuminance(): Float {
    if (width <= 0 || height <= 0) return 0.5f
    val stepX = (width / 24).coerceAtLeast(1)
    val stepY = (height / 24).coerceAtLeast(1)
    var samples = 0
    var luminanceSum = 0.0
    var y = 0
    while (y < height) {
        var x = 0
        while (x < width) {
            val pixel = getPixel(x, y)
            val red = android.graphics.Color.red(pixel) / 255.0
            val green = android.graphics.Color.green(pixel) / 255.0
            val blue = android.graphics.Color.blue(pixel) / 255.0
            luminanceSum += (0.2126 * red) + (0.7152 * green) + (0.0722 * blue)
            samples += 1
            x += stepX
        }
        y += stepY
    }
    return if (samples == 0) 0.5f else (luminanceSum / samples).toFloat().coerceIn(0f, 1f)
}

private fun String.normalizedUiComparisonText(): String {
    return lowercase()
        .replace(Regex("[^\\p{L}\\p{N}]+"), " ")
        .trim()
}

@Composable
private fun HubSignalCard(
    title: String,
    value: String,
    accentColor: androidx.compose.ui.graphics.Color,
    modifier: Modifier = Modifier,
    onClick: () -> Unit = {},
) {
    val colorScheme = MaterialTheme.colorScheme
    val isDarkPalette = colorScheme.skydownIsDarkPalette()
    val interactionSource = remember { MutableInteractionSource() }
    val signalModifier = modifier
        .skydownPanelSurface(
            accent = accentColor,
            cornerRadius = 22.dp,
            shadowRadius = 10.dp,
            shadowYOffset = 5.dp,
        )
        .then(
            Modifier
                .skydownPressable(interactionSource)
                .clickable(
                    interactionSource = interactionSource,
                    indication = null,
                    onClick = onClick,
                ),
        )

    Box(
        modifier = signalModifier.background(
            Brush.linearGradient(
                colors = listOf(
                    colorScheme.skydownLuminanceLift().copy(alpha = if (isDarkPalette) 0.06f else 0.15f),
                    accentColor.copy(alpha = if (isDarkPalette) 0.08f else 0.055f),
                    colorScheme.skydownCinematicShadow().copy(alpha = if (isDarkPalette) 0.12f else 0.02f),
                ),
            ),
        ),
    ) {
        Column(
            modifier = Modifier.padding(SkydownUiTokens.cardPadding),
            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
        ) {
            Text(
                text = title.uppercase(),
                style = SkydownHeroEyebrowTextStyle,
                color = accentColor,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )

            Text(
                text = value,
                style = SkydownEditorialCaptionTextStyle,
                color = colorScheme.skydownText().copy(alpha = 0.86f),
            )
        }
        Box(
            modifier = Modifier
                .align(Alignment.TopStart)
                .padding(top = 12.dp, start = 16.dp)
                .width(52.dp)
                .height(3.dp)
                .background(
                    Brush.horizontalGradient(
                        colors = listOf(
                            accentColor.copy(alpha = 0.90f),
                            accentColor.copy(alpha = 0.08f),
                        ),
                    ),
                    RoundedCornerShape(SkydownUiTokens.fullCapsuleRadius),
                ),
        )
    }
}

@Composable
private fun LaunchLandingMetaPill(
    text: String,
    accent: Color,
    modifier: Modifier = Modifier,
    onClick: () -> Unit = {},
) {
    val colorScheme = MaterialTheme.colorScheme
    val isDarkPalette = colorScheme.skydownIsDarkPalette()
    val contentColor = if (isDarkPalette) {
        Color.White.copy(alpha = 0.90f)
    } else {
        colorScheme.skydownText().copy(alpha = 0.88f)
    }

    val interactionSource = remember { MutableInteractionSource() }
    Text(
        text = text,
        style = SkydownEditorialCaptionTextStyle,
        color = contentColor,
        fontWeight = FontWeight.SemiBold,
        modifier = modifier
            .skydownCapsuleSurface(accent = accent)
            .skydownPressable(interactionSource)
            .clickable(
                interactionSource = interactionSource,
                indication = null,
                onClick = onClick,
            )
            .heightIn(min = 44.dp)
            .padding(horizontal = 14.dp, vertical = 10.dp),
    )
}

private tailrec fun Context.findComponentActivity(): ComponentActivity? = when (this) {
    is ComponentActivity -> this
    is ContextWrapper -> baseContext.findComponentActivity()
    else -> null
}
