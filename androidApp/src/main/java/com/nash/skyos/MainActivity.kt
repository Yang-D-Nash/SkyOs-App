package com.nash.skyos

import android.content.pm.ApplicationInfo
import android.media.AudioManager
import android.graphics.Color as AndroidColor
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.enableEdgeToEdge
import androidx.activity.compose.setContent
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.lifecycle.lifecycleScope
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Surface
import androidx.compose.runtime.SideEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.media3.common.util.UnstableApi
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.core.content.pm.PackageInfoCompat
import com.nash.skyos.data.AppearancePreferences
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppFeatureFlagsStore
import com.nash.skyos.data.AiAccessMode
import com.nash.skyos.data.AiConversationHistoryStore
import com.nash.skyos.data.AiVisualReferenceLibraryPreferences
import com.nash.skyos.data.CheckoutRedirectStore
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.data.MembershipAnalyticsTracker
import com.nash.skyos.data.SpotifyAuthManager
import com.nash.skyos.ui.SkydownApp
import com.nash.skyos.ui.component.AppUpdateGate
import com.nash.skyos.ui.model.ProductionPackageLink
import com.nash.skyos.ui.screen.ProductionPackageSheet
import com.nash.skyos.ui.theme.AppearanceMode
import com.nash.skyos.ui.theme.SkydownTheme
import com.skydown.shared.model.User
import com.skydown.shared.model.UserQuotaPlan
import com.skydown.shared.model.UserRole
import kotlinx.coroutines.launch

class MainActivity : ComponentActivity() {
    private val linkedPackage = mutableStateOf<String?>(null)

    override fun onResume() {
        super.onResume()
        com.nash.skyos.data.AiSubscriptionRecovery.get(applicationContext).setForeground(true)
        lifecycleScope.launch { AppFeatureFlagsStore.refresh() }
    }
    override fun onPause() {
        com.nash.skyos.data.AiSubscriptionRecovery.get(applicationContext).setForeground(false)
        super.onPause()
    }
    companion object {
        /** Kennzeichnet einen UI-Test-Start; das Intro-Video gibt es nicht mehr (04.12.). */
        const val EXTRA_UI_TEST_SKIP_INTRO = "ui_test_skip_intro"
        const val EXTRA_UI_TEST_START_ROUTE = "ui_test_start_route"
        const val EXTRA_UI_TEST_USE_MOCK_MERCH = "ui_test_use_mock_merch"
        const val EXTRA_UI_TEST_USE_MOCK_MUSIC = "ui_test_use_mock_music"
        const val EXTRA_UI_TEST_USE_MOCK_VIDEO_HUB = "ui_test_use_mock_video_hub"
        const val EXTRA_UI_TEST_USE_MOCK_AI_VISUAL = "ui_test_use_mock_ai_visual"
        const val EXTRA_UI_TEST_SIGNED_IN_USER = "ui_test_signed_in_user"
        /** When used with [EXTRA_UI_TEST_SIGNED_IN_USER], session resolves as platform owner (Owner hub). */
        const val EXTRA_UI_TEST_PLATFORM_OWNER = "ui_test_platform_owner"
    }

    @OptIn(ExperimentalLayoutApi::class)
    @UnstableApi
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        com.nash.skyos.data.AppNotificationCoordinator.start(application)
        com.nash.skyos.data.AppNotificationCoordinator.handleIntent(intent)
        val uiTestLaunchOptionsEnabled =
            (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        val skipIntroForUiTest = uiTestLaunchOptionsEnabled &&
            intent?.getBooleanExtra(EXTRA_UI_TEST_SKIP_INTRO, false) == true
        val startRouteForUiTest = if (uiTestLaunchOptionsEnabled) {
            intent?.getStringExtra(EXTRA_UI_TEST_START_ROUTE)
        } else {
            null
        }
        val useMockMerchForUiTest = uiTestLaunchOptionsEnabled &&
            intent?.getBooleanExtra(EXTRA_UI_TEST_USE_MOCK_MERCH, false) == true
        val useMockMusicForUiTest = uiTestLaunchOptionsEnabled &&
            intent?.getBooleanExtra(EXTRA_UI_TEST_USE_MOCK_MUSIC, false) == true
        val useMockVideoHubForUiTest = uiTestLaunchOptionsEnabled &&
            intent?.getBooleanExtra(EXTRA_UI_TEST_USE_MOCK_VIDEO_HUB, false) == true
        val useMockAiVisualForUiTest = uiTestLaunchOptionsEnabled &&
            intent?.getBooleanExtra(EXTRA_UI_TEST_USE_MOCK_AI_VISUAL, false) == true
        val useSignedInUserForUiTest = uiTestLaunchOptionsEnabled &&
            intent?.getBooleanExtra(EXTRA_UI_TEST_SIGNED_IN_USER, false) == true
        val usePlatformOwnerForUiTest = uiTestLaunchOptionsEnabled &&
            intent?.getBooleanExtra(EXTRA_UI_TEST_PLATFORM_OWNER, false) == true
        val uiTestUser = if (useSignedInUserForUiTest) {
            createUiTestSignedInUser(platformOwner = usePlatformOwnerForUiTest)
        } else {
            null
        }
        val isUiTestLaunch =
            skipIntroForUiTest ||
                startRouteForUiTest != null ||
                useMockMerchForUiTest ||
                useMockMusicForUiTest ||
                useMockVideoHubForUiTest ||
                useMockAiVisualForUiTest ||
                uiTestUser != null
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(AndroidColor.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.dark(AndroidColor.TRANSPARENT),
        )
        AppearancePreferences.initialize(applicationContext)
        AppFeatureFlagsStore.configureUiTestOverrides(
            aiEnabled = if (useMockAiVisualForUiTest || uiTestUser != null) true else null,
            aiAccessMode = if (useMockAiVisualForUiTest || uiTestUser != null) AiAccessMode.SignedIn else null,
        )
        AppFeatureFlagsStore.initialize(runCatching {
            PackageInfoCompat.getLongVersionCode(packageManager.getPackageInfo(packageName, 0))
        }.getOrNull(), updateBuildFixture = if (uiTestLaunchOptionsEnabled) {
            intent?.getStringExtra("ui_test_update_builds")
        } else null)
        MembershipAnalyticsTracker(this).track("app_open", surface = "app_start")
        AiConversationHistoryStore.initialize(applicationContext)
        AiVisualReferenceLibraryPreferences.initialize(applicationContext)
        SpotifyAuthManager.initialize(applicationContext)
        if (isUiTestLaunch) {
            AppSessionStore.update(uiTestUser)
        }
        AppContainer.configureUiTestMode(
            useMockMerchandise = useMockMerchForUiTest,
            useMockMusic = useMockMusicForUiTest,
            useMockVideoHub = useMockVideoHubForUiTest,
            useMockAiVisual = useMockAiVisualForUiTest,
            currentUserOverride = uiTestUser,
        )
        linkedPackage.value = savedInstanceState?.getString("skydown.linkedProductionPackage")
        handleIncomingLink(intent?.data, routeProduction = savedInstanceState == null)
        volumeControlStream = AudioManager.STREAM_MUSIC
        setContent {
            val appearanceMode by AppearancePreferences.appearanceMode.collectAsStateWithLifecycle()
            val darkTheme = when (appearanceMode) {
                AppearanceMode.Light -> false
                AppearanceMode.Dark -> true
                AppearanceMode.System -> isSystemInDarkTheme()
            }
            SideEffect {
                val transparentSystemBarStyle = if (darkTheme) {
                    SystemBarStyle.dark(AndroidColor.TRANSPARENT)
                } else {
                    SystemBarStyle.light(
                        AndroidColor.TRANSPARENT,
                        AndroidColor.TRANSPARENT,
                    )
                }
                enableEdgeToEdge(
                    statusBarStyle = transparentSystemBarStyle,
                    navigationBarStyle = transparentSystemBarStyle,
                )
            }

            SkydownTheme(darkTheme = darkTheme) {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = Color.Transparent,
                ) {
                    AppUpdateGate {
                        SkydownApp(startRouteOverride = startRouteForUiTest)
                        linkedPackage.value?.let { id ->
                            ProductionPackageSheet(initialPackageId = id, onDismiss = { linkedPackage.value = null })
                        }
                    }
                }
            }
        }
    }

    override fun onNewIntent(intent: android.content.Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        com.nash.skyos.data.AppNotificationCoordinator.handleIntent(intent)
        handleIncomingLink(intent.data)
    }

    override fun onSaveInstanceState(outState: Bundle) {
        outState.putString("skydown.linkedProductionPackage", linkedPackage.value)
        super.onSaveInstanceState(outState)
    }

    private fun handleIncomingLink(uri: android.net.Uri?, routeProduction: Boolean = true) {
        if (CheckoutRedirectStore.handle(uri)) {
            return
        }
        ProductionPackageLink.packageId(uri?.toString().orEmpty())?.let { id ->
            if (routeProduction && linkedPackage.value == null) linkedPackage.value = id
            return
        }

        if (uri?.scheme == "com.nash.skyos" && uri.host == "spotify-auth") {
            lifecycleScope.launch {
                SpotifyAuthManager.handleRedirect(uri)
            }
        }
    }

    private fun createUiTestSignedInUser(platformOwner: Boolean): User {
        val email = if (platformOwner) UserRole.OWNER_EMAIL else "creator@skydown.app"
        val username = if (platformOwner) "Skydown Owner" else "Skydown Creator"
        val quotaPlan = if (platformOwner) UserQuotaPlan.OwnerUnlimited else UserQuotaPlan.Free
        return User(
            id = if (platformOwner) "ui-test-owner" else "ui-test-user",
            email = email,
            username = username,
            registrationDateEpochMillis = 1_710_000_000_000,
            isAdmin = platformOwner,
            role = if (platformOwner) UserRole.Owner.rawValue else UserRole.User.rawValue,
            quotaPlan = quotaPlan.rawValue,
            aiAccessEnabled = true,
            aiConsentGiven = true,
            aiTextRequestsPerDay = quotaPlan.aiTextRequestsPerDay,
            aiVisualRequestsPerDay = quotaPlan.aiVisualRequestsPerDay,
            aiAgentRequestsPerDay = quotaPlan.aiAgentRequestsPerDay,
            aiHistoryRetentionDays = quotaPlan.aiHistoryRetentionDays,
        )
    }
}
