package com.nash.skyos.ui.screen
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.foundation.layout.navigationBarsPadding
import kotlinx.coroutines.launch
import com.nash.skyos.ui.component.SkydownAtmosphereWorld

import com.nash.skyos.ui.component.ShopLandingCuratedModule

import com.nash.skyos.ui.component.MerchSizeGuideCard

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.selected
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material.icons.filled.Sync
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.TextButton
import androidx.compose.material3.Icon
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import coil3.compose.AsyncImage
import com.nash.skyos.R
import com.nash.skyos.data.AppContainer
import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.ui.component.AppTopBarSessionActions
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownWorkspaceHeader
import com.nash.skyos.ui.component.SkydownHeroRegistry
import com.nash.skyos.ui.component.performSkydownHaptic
import com.nash.skyos.ui.component.SkydownHapticKind
import com.nash.skyos.ui.component.skydownHeroSource
import com.nash.skyos.ui.component.SkydownHeroScope
import com.nash.skyos.ui.component.SkydownHeroSourceId
import com.nash.skyos.ui.component.SkydownHeroStage
import com.nash.skyos.ui.component.rememberSkydownHeroStageState
import com.nash.skyos.ui.component.BrandStatusChip
import com.nash.skyos.ui.component.MerchandiseCard
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownMotionTokens
import com.nash.skyos.ui.component.SkydownPremiumIconAction
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownTopBarTitle
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.ToastHost
import com.nash.skyos.ui.component.MerchDetailPurchaseBar
import com.nash.skyos.ui.component.MerchProductUnavailableDialog
import com.nash.skyos.ui.model.MerchCartAddState
import com.nash.skyos.ui.model.MerchProductOptions
import com.nash.skyos.ui.component.ToastType
import com.nash.skyos.ui.component.rememberSkydownReduceMotion
import com.nash.skyos.ui.component.rememberSkydownScreenSectionSpacing
import com.nash.skyos.ui.component.skydownContentPadding
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.skydownPanelSurface
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.theme.skydownAccentMystic
import com.nash.skyos.ui.model.ShopUiState
import com.nash.skyos.ui.viewmodel.ShopViewModel
import com.skydown.shared.model.MerchandiseItem
import com.skydown.shared.model.hasCuratedMerchCategory
import com.skydown.shared.model.merchCategoryKey
import com.skydown.shared.model.merchCategorySubtitle
import com.skydown.shared.model.merchCategoryTitle
import kotlinx.coroutines.delay

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ShopScreen(
    onOpenLogin: () -> Unit = {},
    onGuestSignIn: (() -> Unit)? = null,
    onOpenCart: () -> Unit = {},
    onOpenProfile: () -> Unit = {},
    onOpenSettings: () -> Unit = {},
    viewModel: ShopViewModel = viewModel(),
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val currentUser by AppContainer.currentUser.collectAsStateWithLifecycle()
    val sessionGeneration by AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()
    var hasCartAcknowledgement by remember(currentUser?.id, sessionGeneration) { mutableStateOf(false) }
    val mainSectionSpacing = rememberSkydownScreenSectionSpacing() + 3.dp
    val collabLanes = remember(uiState.items) { buildShopCollabLanes(uiState.items) }
    var selectedCollabLaneId by rememberSaveable { mutableStateOf(ShopCollabLane.ALL_ID) }
    var pieceSearch by rememberSaveable { mutableStateOf("") }
    var piecePage by rememberSaveable { mutableIntStateOf(0) }
    val productHeroRegistry = remember { SkydownHeroRegistry() }
    /** Quelle des Produkt-Heros; nur aus dem Plakat im Katalog gesetzt, sonst normale Präsentation. */
    var productHeroId by remember { mutableStateOf<String?>(null) }
    val filteredItems = remember(uiState.items, selectedCollabLaneId, pieceSearch) {
        val query = pieceSearch.trim()
        uiState.items.filter { item ->
            (selectedCollabLaneId == ShopCollabLane.ALL_ID || item.belongsToLane(selectedCollabLaneId)) &&
                (query.isEmpty() || listOf(item.name, item.description, item.category, item.sku.orEmpty())
                    .any { it.contains(query, ignoreCase = true) })
        }
    }
    val lastPiecePage = (filteredItems.size - 1).coerceAtLeast(0) / 6
    val currentPiecePage = piecePage.coerceIn(0, lastPiecePage)
    val visiblePieces = filteredItems.drop(currentPiecePage * 6).take(6)
    com.nash.skyos.ui.component.SkydownResetOnRealChange("$pieceSearch\u0001$selectedCollabLaneId") { piecePage = 0 }
    val selectedCollabLane = remember(collabLanes, selectedCollabLaneId, uiState.items) {
        collabLanes.firstOrNull { lane -> lane.id == selectedCollabLaneId }
            ?: collabLanes.firstOrNull()
            ?: ShopCollabLane(
                id = ShopCollabLane.ALL_ID,
                title = "",
                subtitle = "",
                itemCount = uiState.items.size,
                isCoreLane = false,
            )
    }
    val featuredDropItem = remember(filteredItems) {
        filteredItems.firstOrNull { it.featured && it.available }
            ?: filteredItems.firstOrNull { it.available }
            ?: filteredItems.firstOrNull()
    }
    val editorialPickItems = remember(filteredItems) {
        filteredItems
            .sortedWith(
                compareByDescending<MerchandiseItem> { it.featured }
                    .thenBy { it.sortOrder }
                    .thenBy { it.name.lowercase() },
            )
            .take(5)
    }

    LaunchedEffect(uiState.toastMessage) {
        if (!uiState.toastMessage.isNullOrBlank()) {
            delay(3000)
            viewModel.clearToast()
        }
    }

    LaunchedEffect(collabLanes.joinToString(separator = "|") { it.id }) {
        if (collabLanes.none { it.id == selectedCollabLaneId }) {
            selectedCollabLaneId = ShopCollabLane.ALL_ID
        }
    }

    Scaffold(
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
                TopAppBar(
                title = {
                    SkydownTopBarTitle(
                        stringResource(R.string.tabs_merch),
                        stringResource(R.string.shop_topbar_subtitle),
                        accent = MaterialTheme.colorScheme.tertiary,
                    )
                },
                actions = {
                    AppTopBarSessionActions(
                        onOpenCart = onOpenCart,
                        onOpenProfile = onOpenProfile,
                        onOpenSettings = onOpenSettings,
                        onGuestSignIn = onGuestSignIn,
                    ) {
                        SkydownPremiumIconAction(
                            icon = Icons.Default.Refresh,
                            contentDescription = stringResource(R.string.shop_cd_refresh),
                            onClick = viewModel::refresh,
                            enabled = !uiState.isCatalogLoading && !uiState.isSyncingCatalog,
                            accent = MaterialTheme.colorScheme.tertiary,
                            size = 40.dp,
                            iconSize = 19.dp,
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
                    world = com.nash.skyos.ui.component.SkydownAtmosphereWorld.Shop,
                    primaryColor = MaterialTheme.colorScheme.primary,
                    secondaryColor = MaterialTheme.colorScheme.skydownAccentMystic(),
                    primaryAlpha = 0.028f,
                    secondaryAlpha = 0.018f,
                ),
        ) {
            if (uiState.isCatalogLoading && uiState.items.isEmpty()) {
                Column(modifier = Modifier.fillMaxSize().padding(skydownContentPadding(innerPadding)),
                    verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    SkydownPremiumStatePanel(
                        title = "Shop wird geöffnet …",
                        body = "Kollektionen, Bilder und verfügbare Optionen werden geladen. Es wird noch nichts bestellt.",
                        loading = true,
                    )
                }
            } else {
                LazyColumn(
                    modifier = Modifier
                        .fillMaxSize()
                        .testTag("shop.root"),
                    contentPadding = skydownContentPadding(innerPadding),
                    verticalArrangement = Arrangement.spacedBy(mainSectionSpacing),
                ) {
                if (uiState.isCatalogLoading || uiState.isSyncingCatalog) item {
                    SkydownPremiumStatePanel(
                        title = "Kollektion wird aktualisiert",
                        body = "Du kannst die bereits geladenen Pieces weiter ansehen. Preise und Verfügbarkeit werden beim Kauf erneut geprüft.",
                        loading = true,
                    )
                }
                if (hasCartAcknowledgement) item {
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        SkydownPremiumStatePanel(
                            title = "Auswahl zum Warenkorb hinzugefügt",
                            body = "Das war noch keine Bestellung oder Zahlung. Prüfe deine Auswahl im Warenkorb, bevor du zur Kasse gehst.",
                            icon = Icons.Default.ShoppingBag,
                            actionLabel = "Warenkorb ansehen", onAction = onOpenCart,
                            tone = SkydownFeedbackTone.Success,
                        )
                        TextButton(onClick = { hasCartAcknowledgement = false }) { Text("Ausblenden") }
                    }
                }
                uiState.errorMessage?.let { errorMessage -> item {
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        SkydownPremiumStatePanel(
                            title = if (uiState.items.isEmpty()) "Shop konnte nicht geladen werden" else "Aktualisierung nicht möglich",
                            body = (if (uiState.items.isEmpty()) "Prüfe deine Verbindung und versuche es erneut." else "Die angezeigte Auswahl kann älter sein. Lade sie vor dem Kauf erneut.") + "\n\n" + errorMessage,
                            icon = Icons.Default.Refresh,
                            actionLabel = "Erneut laden", onAction = viewModel::refresh,
                            tone = SkydownFeedbackTone.Error,
                        )
                        if (!uiState.isLoggedIn) TextButton(onClick = onOpenLogin) { Text("Optional anmelden") }
                    }
                } }
                item {
                    ShopCollectionIntro()
                }

                if (filteredItems.isNotEmpty() && pieceSearch.isBlank()) item {
                    ShopMerchOpeningBlock(
                        showFeatured = featuredDropItem != null || editorialPickItems.isNotEmpty(),
                        featuredItem = featuredDropItem,
                        editorialPicks = editorialPickItems,
                        onOpenItem = { productHeroId = null; viewModel.selectItem(it) },
                    )
                }

                item {
                    ShopWelcomeQuickEntryCard(
                        lanes = collabLanes,
                        selectedLaneId = selectedCollabLaneId,
                        onOpenLane = { lane ->
                            selectedCollabLaneId = lane.id
                        },
                    )
                }

                item {
                    SkydownPremiumTextField(value = pieceSearch, onValueChange = { pieceSearch = it },
                        label = "Artikel suchen", modifier = Modifier.fillMaxWidth().testTag("shop.catalog.search"), singleLine = true)
                }

                if (filteredItems.isNotEmpty()) {
                    item {
                        Column(
                            modifier = Modifier.padding(top = 2.dp),
                            verticalArrangement = Arrangement.spacedBy(8.dp),
                        ) {
                            Text(
                                text = stringResource(R.string.shop_section_pieces),
                                style = MaterialTheme.typography.labelMedium,
                                fontWeight = FontWeight.SemiBold,
                                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.64f),
                            )
                        }
                    }
                    itemsIndexed(visiblePieces, key = { _, item -> item.id.orEmpty() }) { index, item ->
                        MerchandiseCard(
                            item = item,
                            onTap = { tapped ->
                                // Phase 4: das Plakat wird zur Quelle des Produkt-Heros.
                                productHeroId = tapped.id?.takeIf(String::isNotBlank)?.let(SkydownHeroSourceId::shopProduct)
                                viewModel.selectItem(tapped)
                            },
                            modifier = Modifier.padding(
                                // Ohne Box brauchen die Pieces Luft (wie iOS).
                                top = if (index > 0) 28.dp else 0.dp,
                            ).skydownHeroSource(SkydownHeroSourceId.shopProduct(item.id.orEmpty()), productHeroRegistry),
                            shelfHighlight = index < 2,
                            shelfSettled = index > 2,
                        )
                    }
                    if (lastPiecePage > 0) item {
                        com.nash.skyos.ui.component.ShopCatalogPageControls(currentPiecePage, lastPiecePage + 1,
                            onPrevious = { piecePage = currentPiecePage - 1 },
                            onNext = { piecePage = currentPiecePage + 1 })
                    }
                } else if (uiState.items.isNotEmpty()) {
                    item {
                        SkydownCard {
                            Text("Keine passenden Artikel.", style = MaterialTheme.typography.titleMedium)
                            Text("Versuche einen anderen Namen oder wähle eine andere Kollektion.")
                            BrandActionButton(text = "Suche zurücksetzen", onClick = { pieceSearch = ""; selectedCollabLaneId = ShopCollabLane.ALL_ID },
                                accent = MaterialTheme.colorScheme.primary)
                        }
                    }
                }

                if (uiState.isAdmin) {
                    item {
                        ShopAdminControlsCard(
                            uiState = uiState,
                            onToggleStore = viewModel::toggleStoreOpen,
                            onRefreshCatalog = viewModel::refresh,
                        )
                    }
                    item {
                        SkydownCard(contentPadding = PaddingValues(14.dp)) {
                            BrandActionButton(
                                text = stringResource(R.string.shop_owner_settings_open),
                                onClick = onOpenSettings,
                                accent = MaterialTheme.colorScheme.tertiary,
                                icon = Icons.Default.Person,
                                filled = false,
                                compact = false,
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                    }
                }

                if (!uiState.isStoreOpen && !uiState.isAdmin) {
                    item {
                        ShopMessageCard(
                            title = stringResource(R.string.shop_paused_title),
                            body = stringResource(R.string.shop_paused_body),
                            icon = Icons.Default.Close,
                            accent = MaterialTheme.colorScheme.secondary,
                            tag = stringResource(R.string.shop_tag_pause),
                        )
                    }
                }

                if (uiState.items.isEmpty() && uiState.errorMessage == null) {
                    item {
                        val isSyncing = uiState.isCatalogLoading || uiState.isSyncingCatalog
                        ShopMessageCard(
                            title = stringResource(
                                if (isSyncing) {
                                    R.string.shop_empty_title_loading
                                } else {
                                    R.string.shop_empty_title_idle
                                },
                            ),
                            body = if (uiState.isAdmin) {
                                if (isSyncing) {
                                    stringResource(R.string.shop_empty_body_loading_admin)
                                } else {
                                    stringResource(R.string.shop_empty_body_idle_guest)
                                }
                            } else {
                                if (isSyncing) {
                                    stringResource(R.string.shop_empty_body_loading_guest)
                                } else {
                                    stringResource(R.string.shop_empty_body_idle_guest)
                                }
                            },
                            icon = if (isSyncing) Icons.Default.Sync else Icons.Default.ShoppingBag,
                            accent = MaterialTheme.colorScheme.primary,
                            tag = if (isSyncing) {
                                stringResource(R.string.shop_empty_tag_sync)
                            } else {
                                stringResource(R.string.shop_empty_tag_merch)
                            },
                        )
                    }
                }
                }
            }

            uiState.selectedItem?.let { selected ->
                val item = selected.id?.takeIf(String::isNotBlank)?.let { id ->
                    uiState.items.singleOrNull { it.id == id }
                }
                if (item == null) {
                    MerchProductUnavailableDialog(onClose = viewModel::dismissSelectedItem)
                } else {
                val detailAccountID = currentUser?.id
                val detailSessionGeneration = sessionGeneration
                MerchandiseDetailSheet(
                    item = item,
                    isStoreOpen = uiState.isStoreOpen,
                    canCheckout = uiState.isStoreOpen && uiState.isLoggedIn,
                    accountID = detailAccountID,
                    sessionGeneration = detailSessionGeneration,
                    onDismiss = { productHeroId = null; viewModel.dismissSelectedItem() },
                    onOpenCart = onOpenCart,
                    heroId = productHeroId,
                    heroRegistry = productHeroRegistry,
                    onAddToCart = { size, color, quantity ->
                        val result = viewModel.addSelectionToCart(
                            item = item,
                            size = size,
                            color = color,
                            quantity = quantity,
                            expectedAccountID = detailAccountID,
                            expectedSessionGeneration = detailSessionGeneration,
                        )
                        if (result.isSuccess && AppSessionStore.currentUser.value?.id == detailAccountID &&
                            AppSessionStore.sessionGeneration.value == detailSessionGeneration) {
                            hasCartAcknowledgement = true
                        }
                        result
                    },
                )
                }
            }

            ToastHost(
                message = uiState.toastMessage,
                type = if (uiState.isErrorToast) ToastType.Error else ToastType.Success,
                modifier = Modifier.padding(bottom = 12.dp),
            )
        }
    }
}


@Composable
private fun ShopCollectionIntro() {
    val settings by AppContainer.screenHeaderSettingsRepository.settings.collectAsStateWithLifecycle()
    com.nash.skyos.ui.component.ShopCollectionOpeningHeader(
        eyebrow = settings.shopEyebrow.ifBlank { "SKYDOWN / PIECES" },
        title = settings.shopTitle.ifBlank { stringResource(R.string.shop_scene_title) },
        subtitle = settings.shopSubtitle.ifBlank { stringResource(R.string.shop_scene_subtitle) },
        detail = settings.shopDetail.takeIf { it.isNotBlank() },
        backgroundImageUrl = settings.shopImageUrl.takeIf { it.isNotBlank() },
    )
}


@Composable
private fun ShopMerchOpeningBlock(
    showFeatured: Boolean,
    featuredItem: MerchandiseItem?,
    editorialPicks: List<MerchandiseItem>,
    onOpenItem: (MerchandiseItem) -> Unit,
) {
    Column(
        modifier = Modifier.padding(vertical = 4.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingSection),
    ) {
        if (showFeatured) {
            ShopLandingCuratedModule(
                featuredItem = featuredItem,
                editorialPicks = editorialPicks,
                onOpenItem = onOpenItem,
            )
        }
    }
}

@Composable
private fun ShopAdminControlsCard(
    uiState: ShopUiState,
    onToggleStore: () -> Unit,
    onRefreshCatalog: () -> Unit,
) {
    var showsCatalogMaintenance by rememberSaveable { mutableStateOf(false) }
    if (showsCatalogMaintenance) MerchCatalogMaintenanceDialog(onClose = {
        showsCatalogMaintenance = false
        onRefreshCatalog()
    })
    var showsPaymentReview by rememberSaveable { mutableStateOf(false) }
    var showsNetReview by remember { mutableStateOf(false) }
    if (showsNetReview) OwnerNetReviewDialog(onDismiss = { showsNetReview = false })
    if (showsPaymentReview) SubscriptionReviewAdminDialog(onDismiss = { showsPaymentReview = false })
    var showsProjectOutbox by rememberSaveable { mutableStateOf(false) }
    if (showsProjectOutbox) SubscriptionReviewAdminDialog(onDismiss = { showsProjectOutbox = false }, projectOutbox = true)
    var pendingStoreState by remember { mutableStateOf<Boolean?>(null) }
    LaunchedEffect(uiState.isStoreOpen, uiState.isUpdatingStoreState) {
        pendingStoreState = null
    }
    pendingStoreState?.let { targetState ->
        AlertDialog(
            onDismissRequest = { pendingStoreState = null },
            title = { Text(stringResource(if (targetState) R.string.shop_admin_store_open else R.string.shop_admin_store_close)) },
            text = { Text(stringResource(if (targetState) R.string.shop_admin_confirm_open_body else R.string.shop_admin_confirm_close_body)) },
            confirmButton = {
                TextButton(
                    modifier = Modifier.testTag("shop.admin.confirm_store_status"),
                    enabled = !uiState.isUpdatingStoreState,
                    onClick = {
                        pendingStoreState = null
                        if (targetState != uiState.isStoreOpen && !uiState.isUpdatingStoreState) onToggleStore()
                    },
                ) { Text(stringResource(R.string.shop_admin_confirm_action)) }
            },
            dismissButton = {
                TextButton(onClick = { pendingStoreState = null }) {
                    Text(stringResource(R.string.shop_admin_cancel_action))
                }
            },
        )
    }
    val accent = MaterialTheme.colorScheme.primary
    Column(
        modifier = Modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
    ) {
        SkydownWorkspaceHeader(
            section = stringResource(R.string.shop_admin_tag),
            title = stringResource(R.string.shop_admin_store_control_title),
            message = stringResource(R.string.shop_admin_store_control_subtitle),
            world = com.nash.skyos.ui.component.SkydownAtmosphereWorld.Shop,
        )
        BrandActionButton(
            text = stringResource(R.string.shop_admin_catalog_manage),
            onClick = { showsCatalogMaintenance = true },
            accent = accent,
            modifier = Modifier.fillMaxWidth(),
        )
        BrandActionButton(
            text = stringResource(if (uiState.isStoreOpen) R.string.shop_admin_store_close else R.string.shop_admin_store_open),
            onClick = { pendingStoreState = !uiState.isStoreOpen },
            accent = accent,
            modifier = Modifier.fillMaxWidth(),
            icon = Icons.Default.CheckCircle,
            enabled = !uiState.isUpdatingStoreState,
            isLoading = uiState.isUpdatingStoreState,
            filled = false,
        )
        BrandActionButton(
            text = stringResource(R.string.shop_admin_store_refresh),
            onClick = onRefreshCatalog,
            accent = accent,
            modifier = Modifier.fillMaxWidth(),
            icon = Icons.Default.Sync,
            enabled = !uiState.isCatalogLoading,
            isLoading = uiState.isCatalogLoading,
            filled = false,
        )
        BrandActionButton(
            text = stringResource(R.string.billing_review_title),
            onClick = { showsPaymentReview = true },
            accent = MaterialTheme.colorScheme.primary,
            filled = false,
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("shop.admin.payment_review"),
        )
        BrandActionButton(text = stringResource(R.string.owner_net_title), onClick = { showsNetReview = true },
            accent = MaterialTheme.colorScheme.primary, filled = false, modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp))
        BrandActionButton(
            text = stringResource(R.string.project_outbox_title),
            onClick = { showsProjectOutbox = true },
            accent = MaterialTheme.colorScheme.primary,
            filled = false,
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("shop.admin.project_outbox"),
        )
    }
}

@Composable
private fun ShopWelcomeQuickEntryCard(
    lanes: List<ShopCollabLane>,
    selectedLaneId: String,
    onOpenLane: (ShopCollabLane) -> Unit,
) {
    if (lanes.size <= 1) return
    val selected = lanes.firstOrNull { it.id == selectedLaneId } ?: lanes.first()
    var expanded by rememberSaveable { mutableStateOf(false) }
    val scheme = MaterialTheme.colorScheme
    Box(Modifier.fillMaxWidth()) {
        androidx.compose.material3.Surface(onClick = { expanded = true }, color = Color.Transparent,
            modifier = Modifier.fillMaxWidth().heightIn(min = 48.dp).testTag("shop.collection.select")
                .semantics { role = Role.Button }) {
            Row(Modifier.padding(vertical = 6.dp), verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Column(Modifier.weight(1f)) {
                    Text(stringResource(R.string.shop_scene_collections), style = MaterialTheme.typography.bodySmall,
                        color = scheme.onSurfaceVariant)
                    Text(shopLaneTitle(selected), style = MaterialTheme.typography.titleMedium)
                }
                Icon(Icons.Default.ExpandMore, null, tint = scheme.tertiary)
            }
        }
        DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
            lanes.forEach { lane ->
                DropdownMenuItem(text = { Text(shopLaneTitle(lane)) }, onClick = {
                    expanded = false
                    onOpenLane(lane)
                }, trailingIcon = {
                    if (lane.id == selectedLaneId) Icon(Icons.Default.CheckCircle, null)
                })
            }
        }
    }
}


@Composable
private fun ShopMessageCard(
    title: String,
    body: String,
    icon: ImageVector = Icons.Default.ShoppingBag,
    accent: Color? = null,
    tag: String? = null,
    actionLabel: String? = null,
    onAction: (() -> Unit)? = null,
) {
    val bannerAccent = accent ?: MaterialTheme.colorScheme.primary
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .skydownPanelSurface(
                accent = bannerAccent,
                cornerRadius = SkydownUiTokens.denseRadius,
                shadowRadius = SkydownUiTokens.elevationRaised,
                shadowYOffset = SkydownUiTokens.stackSpacingTick,
            )
            .padding(
                horizontal = SkydownUiTokens.cardPadding,
                vertical = SkydownUiTokens.stackSpacingToast,
            ),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
    ) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = bannerAccent,
                modifier = Modifier.size(SkydownUiTokens.inlinePanelIconSize),
            )
            Text(
                text = title,
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Spacer(modifier = Modifier.weight(1f))
            tag?.takeIf { it.isNotBlank() }?.let { label ->
                BrandStatusChip(
                    text = label,
                    accent = bannerAccent,
                    isActive = true,
                )
            }
        }
        Text(
            text = body,
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
        )
        if (!actionLabel.isNullOrBlank() && onAction != null) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                BrandActionButton(
                    text = actionLabel,
                    onClick = onAction,
                    accent = bannerAccent,
                    filled = false,
                    compact = true,
                )
            }
        }
    }
}

private data class ShopCollabLane(
    val id: String,
    val title: String,
    val subtitle: String,
    val itemCount: Int,
    val isCoreLane: Boolean,
) {
    companion object {
        const val ALL_ID = "all-drops"
    }
}

@Composable
private fun shopLaneTitle(lane: ShopCollabLane): String = when (lane.id) {
    ShopCollabLane.ALL_ID -> stringResource(R.string.shop_lane_all_drops_title)
    else -> lane.title
}


private fun buildShopCollabLanes(items: List<MerchandiseItem>): List<ShopCollabLane> {
    if (items.isEmpty()) {
        return listOf(
            ShopCollabLane(
                id = ShopCollabLane.ALL_ID,
                title = "",
                subtitle = "",
                itemCount = 0,
                isCoreLane = false,
            ),
        )
    }

    val laneRows = mutableMapOf<String, Triple<String, String, Boolean>>()
    val laneItemIds = mutableMapOf<String, MutableSet<String>>()

    items.forEach { item ->
        val memberships = item.laneMemberships().distinctBy { it.first }
        memberships.forEach { (laneId, laneType) ->
            laneRows.putIfAbsent(
                laneId,
                Triple(
                    item.titleForLane(laneId, laneType),
                    item.subtitleForLane(laneId, laneType),
                    item.isCoreLane(laneType),
                ),
            )
            laneItemIds.getOrPut(laneId) { mutableSetOf() }
                .add(item.id ?: item.shopifyProductId ?: item.name)
        }
    }

    val lanes = laneRows.map { (laneId, laneMeta) ->
        ShopCollabLane(
            id = laneId,
            title = laneMeta.first,
            subtitle = laneMeta.second,
            itemCount = laneItemIds[laneId]?.size ?: 0,
            isCoreLane = laneMeta.third,
        )
    }.sortedWith(
        compareBy<ShopCollabLane> { it.isCoreLane }
            .thenByDescending { it.itemCount }
            .thenBy { it.title.lowercase() },
    )

    return listOf(
        ShopCollabLane(
            id = ShopCollabLane.ALL_ID,
            title = "",
            subtitle = "",
            itemCount = items.size,
            isCoreLane = false,
        ),
    ) + lanes
}

private fun MerchandiseItem.laneMemberships(): List<Pair<String, String>> {
    val normalizedHandles = shopifyCollectionHandles
        .mapNotNull { value ->
            value.trim().lowercase().takeIf { it.isNotEmpty() }
        }
        .distinct()
    if (normalizedHandles.isNotEmpty()) {
        return normalizedHandles.map { handle -> "collection:$handle" to "collection" }
    }
    return listOf(merchCategoryKey to "category")
}

private fun MerchandiseItem.belongsToLane(laneId: String): Boolean {
    return laneMemberships().any { it.first == laneId }
}

private fun MerchandiseItem.titleForLane(laneId: String, laneType: String): String {
    if (laneType == "collection") {
        return laneId.removePrefix("collection:").prettifiedCollectionHandle()
    }
    return merchCategoryTitle
}

private fun MerchandiseItem.subtitleForLane(laneId: String, laneType: String): String {
    if (laneType == "collection") {
        return "Collection"
    }
    return when (laneId) {
        else -> merchCategorySubtitle
    }
}

private fun MerchandiseItem.isCoreLane(laneType: String): Boolean {
    return laneType != "collection" && !hasCuratedMerchCategory
}

private fun String.prettifiedCollectionHandle(): String {
    return split("-")
        .filter { it.isNotBlank() }
        .joinToString(" ") { part ->
            part.replaceFirstChar { char ->
                if (char.isLowerCase()) char.titlecase() else char.toString()
            }
        }
}

@OptIn(ExperimentalMaterial3Api::class, ExperimentalFoundationApi::class)
@Composable
private fun MerchandiseDetailSheet(
    item: MerchandiseItem,
    isStoreOpen: Boolean,
    canCheckout: Boolean,
    accountID: String?,
    sessionGeneration: Long,
    onDismiss: () -> Unit,
    onOpenCart: () -> Unit,
    onAddToCart: (String, String?, Int) -> Result<Unit>,
    heroId: String? = null,
    heroRegistry: SkydownHeroRegistry? = null,
) {
    val detailScope = rememberCoroutineScope()
    val detailView = androidx.compose.ui.platform.LocalView.current
    // Phase 4: Detail wächst aus dem Produktplakat; Zurück, Wischen und „Weiter stöbern“ docken dort wieder an.
    val productHero = rememberSkydownHeroStageState(heroId, heroRegistry, onClosed = onDismiss)
    val scrollState = rememberScrollState()
    val galleryHeroRegistry = remember { SkydownHeroRegistry() }
    var fullscreenGalleryInitialPage by rememberSaveable { mutableStateOf<Int?>(null) }
    var selectedSize by rememberSaveable(item.id) { mutableStateOf("") }
    val colorOptions = remember(item.id, item.variants) {
        MerchProductOptions.colors(item)
    }
    var selectedColor by rememberSaveable(item.id) { mutableStateOf(colorOptions.firstOrNull().orEmpty()) }
    val sizeOptions = remember(item.id, item.variants, selectedColor) {
        MerchProductOptions.sizes(item, selectedColor)
    }
    LaunchedEffect(sizeOptions) {
        if (sizeOptions.none { it.equals(selectedSize, ignoreCase = true) }) selectedSize = ""
        else selectedSize = MerchProductOptions.retained(selectedSize, sizeOptions)
    }
    var quantity by rememberSaveable(item.id) { mutableIntStateOf(1) }
    var cartAddState by remember(item.id, accountID, sessionGeneration, selectedSize, selectedColor, quantity,
        canCheckout, item.available, item.availableForSale, item.isArchived, item.price, item.currency, item.variants) {
        mutableStateOf<MerchCartAddState>(MerchCartAddState.Idle)
    }
    var showsPurchaseInfo by rememberSaveable(item.id) { mutableStateOf(false) }
    val resolvedVariant = remember(item.id, item.variants, selectedSize, selectedColor) {
        MerchProductOptions.preview(item, selectedSize, selectedColor)
    }
    val selectedColorImages = remember(item, selectedColor, selectedSize) {
        MerchProductOptions.colorImages(item, selectedSize, selectedColor)
    }
    val heroImages = selectedColorImages.ifEmpty {
        MerchProductOptions.genericImages(item)
    }
    val pagerState = rememberPagerState(pageCount = { heroImages.size.coerceAtLeast(1) })
    var previousHeroImages by remember(item.id) { mutableStateOf(heroImages) }
    LaunchedEffect(heroImages) {
        val selectedImage = previousHeroImages.getOrNull(pagerState.currentPage)
        val page = heroImages.indexOf(selectedImage).coerceAtLeast(0)
        pagerState.scrollToPage(page)
        previousHeroImages = heroImages
        fullscreenGalleryInitialPage = null
    }
    val selectedUnitPrice = resolvedVariant?.price ?: item.price
    val selectedCurrency = (resolvedVariant?.currency ?: item.currency).trim().uppercase(java.util.Locale.ROOT)
    val validPriceSelection = quantity in 1..10 && selectedUnitPrice.isFinite() && selectedUnitPrice > 0 &&
        (selectedUnitPrice * quantity).isFinite() &&
        selectedCurrency == item.currency.trim().uppercase(java.util.Locale.ROOT) &&
        (item.variants.isEmpty() || resolvedVariant != null)
    val formattedPrices = remember(selectedUnitPrice, selectedCurrency, quantity) {
        runCatching {
            val formatter = java.text.NumberFormat.getCurrencyInstance().apply {
                currency = java.util.Currency.getInstance(selectedCurrency)
            }
            formatter.format(selectedUnitPrice) to formatter.format(selectedUnitPrice * quantity)
        }.getOrElse {
            "$selectedCurrency ${String.format(java.util.Locale.getDefault(), "%.2f", selectedUnitPrice)}" to
                "$selectedCurrency ${String.format(java.util.Locale.getDefault(), "%.2f", selectedUnitPrice * quantity)}"
        }
    }
    val formattedPrice = formattedPrices.first
    val hasResolvedPrice = validPriceSelection && selectedSize.isNotBlank() &&
        (colorOptions.isEmpty() || colorOptions.any { it.equals(selectedColor, ignoreCase = true) })
    val sizePrompt = stringResource(R.string.shop_selection_choose_size)
    val selectionSummary = remember(selectedSize, selectedColor, quantity, sizePrompt) {
        buildString {
            append(quantity)
            append("x")
            if (selectedSize.isNotBlank()) {
                append(" • ")
                append(selectedSize)
            } else {
                append(" • ")
                append(sizePrompt)
            }
            if (selectedColor.isNotBlank()) {
                append(" • ")
                append(selectedColor)
            }
        }
    }
    val optionSummary = remember(sizeOptions, colorOptions) {
        buildString {
            append(sizeOptions.size)
            append(" Groessen")
            if (colorOptions.isNotEmpty()) {
                append(" • ")
                append(colorOptions.size)
                append(" Farben")
            }
        }
    }
    val publishedForSale = item.available && item.availableForSale && !item.isArchived
    val quantityValid = quantity in 1..10
    val isCurrentSession = {
        accountID != null && AppSessionStore.currentUser.value?.id == accountID &&
            AppSessionStore.sessionGeneration.value == sessionGeneration
    }
    // Keep exact, nonsale colorways browsable without turning preview into purchase eligibility.
    val selectedVariantForSale = item.variants.isEmpty() || resolvedVariant?.availableForSale == true
    val canAddToCart = publishedForSale && selectedVariantForSale && canCheckout && isCurrentSession() && quantityValid &&
        selectedSize.isNotBlank() && sizeOptions.contains(selectedSize) && validPriceSelection &&
        (colorOptions.isEmpty() || colorOptions.any { it.equals(selectedColor, ignoreCase = true) })
    val readinessTitle = when {
        canAddToCart -> stringResource(R.string.shop_detail_readiness_ready)
        accountID == null -> stringResource(R.string.shop_detail_readiness_login)
        !isStoreOpen -> stringResource(R.string.shop_detail_readiness_store_paused)
        !publishedForSale -> stringResource(R.string.shop_detail_readiness_not_live)
        resolvedVariant != null && !selectedVariantForSale -> stringResource(R.string.shop_detail_readiness_variant_unavailable)
        else -> stringResource(R.string.shop_detail_readiness_check_selection)
    }
    val readinessDetail = when {
        canAddToCart -> stringResource(R.string.shop_detail_readiness_detail_ready)
        accountID == null -> stringResource(R.string.shop_detail_readiness_detail_login_required)
        !isStoreOpen -> stringResource(R.string.shop_detail_readiness_detail_store_paused)
        !publishedForSale -> stringResource(R.string.shop_detail_readiness_detail_not_live)
        resolvedVariant != null && !selectedVariantForSale -> stringResource(R.string.shop_detail_readiness_detail_variant_unavailable)
        else -> stringResource(R.string.shop_detail_readiness_detail_check_selection)
    }
    val addToCartLabel = stringResource(when {
        accountID == null -> R.string.auth_sign_in
        !isStoreOpen -> R.string.shop_detail_readiness_store_paused
        !publishedForSale || resolvedVariant != null && !selectedVariantForSale -> R.string.shop_detail_badge_not_available
        selectedSize.isBlank() -> R.string.shop_selection_choose_size
        else -> R.string.shop_cart_add_action_add_to_cart
    })
    val availabilityTrustLine = when {
        publishedForSale && isStoreOpen -> stringResource(R.string.shop_detail_trust_availability_on)
        !isStoreOpen -> stringResource(R.string.shop_detail_trust_availability_store_paused)
        else -> stringResource(R.string.shop_detail_trust_availability_off)
    }
    val shippingTrustLine = stringResource(R.string.shop_detail_trust_shipping)
    val supportTrustLine = stringResource(R.string.shop_detail_trust_support)
    val checkoutBlockerMessage = when {
        canAddToCart -> null
        accountID == null -> stringResource(R.string.shop_detail_readiness_detail_login_required)
        !isStoreOpen -> stringResource(R.string.shop_detail_store_closed_body)
        !canCheckout || !isCurrentSession() -> stringResource(R.string.shop_cart_add_state_changed)
        !publishedForSale -> stringResource(R.string.shop_detail_blocker_not_available)
        resolvedVariant != null && !selectedVariantForSale -> stringResource(R.string.shop_detail_blocker_not_available)
        !quantityValid -> stringResource(R.string.shop_cart_add_quantity_limit)
        selectedSize.isBlank() -> stringResource(R.string.shop_detail_blocker_select_size)
        !validPriceSelection -> stringResource(R.string.shop_detail_prebuy_check)
        else -> stringResource(R.string.shop_detail_prebuy_check)
    }

    LaunchedEffect(item.id, colorOptions) {
        // A catalog refresh must not silently substitute a different colorway.
        val retainedColor = MerchProductOptions.retained(selectedColor, colorOptions)
        if (selectedColor != retainedColor) {
            selectedColor = retainedColor
            if (retainedColor.isEmpty()) selectedSize = ""
        }
    }

    Dialog(
        onDismissRequest = productHero::close,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false),
    ) {
        SkydownHeroStage(productHero) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .testTag("shop.merch.detail.root")
                    .skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Shop, includeScreenGradient = false)
                    .statusBarsPadding(),
            ) {
                Column(Modifier.weight(1f).verticalScroll(scrollState),
                    verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingSection)) {
                    SkydownHeroScope(galleryHeroRegistry) {
                        com.nash.skyos.ui.component.MerchProductHero(
                            name = item.name, price = if (hasResolvedPrice) formattedPrice else stringResource(R.string.shop_detail_price_after_selection),
                            images = heroImages, pager = pagerState,
                            priceKnown = hasResolvedPrice,
                            onDismiss = onDismiss, onFullscreen = { fullscreenGalleryInitialPage = pagerState.currentPage },
                        )
                    }
                    if (selectedColor.isNotBlank() && selectedColorImages.isEmpty()) {
                        Text(stringResource(R.string.shop_gallery_generic_color_hint),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.padding(horizontal = 20.dp))
                    }

                    Column(
                        modifier = Modifier.padding(horizontal = 20.dp),
                        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
                    ) {
                        Column(
                            verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact),
                        ) {
                            Text(
                                text = stringResource(R.string.shop_selection_title),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.SemiBold,
                            )

                            com.nash.skyos.ui.component.MerchBuyerPickers(
                                colors = colorOptions, sizes = sizeOptions, color = selectedColor, size = selectedSize,
                                onColorChange = { if (selectedColor != it) selectedColor = it },
                                onSizeChange = { selectedSize = it },
                            )

                            com.nash.skyos.ui.component.MerchQuantityStepper(quantity = quantity, onChange = { quantity = it })
                        }

                        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                            Text(
                                text = stringResource(R.string.shop_detail_story_title),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.SemiBold,
                            )
                            Text(
                                text = item.description,
                                style = MaterialTheme.typography.bodyLarge,
                                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.76f),
                            )
                        }

                        item.sizeGuide?.let { MerchSizeGuideCard(it) }

                        BoxWithConstraints {
                            val wideCards = maxWidth >= 520.dp
                            if (wideCards) {
                                Row(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                                    MerchDetailSignalCard(
                                        title = readinessTitle,
                                        detail = readinessDetail,
                                        accent = MaterialTheme.colorScheme.primary,
                                        modifier = Modifier.weight(1f),
                                    )
                                    MerchDetailSignalCard(
                                        title = selectionSummary,
                                        detail = optionSummary,
                                        accent = MaterialTheme.colorScheme.tertiary,
                                        modifier = Modifier.weight(1f),
                                    )
                                    MerchDetailSignalCard(
                                        title = if (isStoreOpen) {
                                            stringResource(R.string.shop_detail_signal_checkout_in_app)
                                        } else {
                                            stringResource(R.string.shop_detail_signal_store_flow)
                                        },
                                        detail = if (isStoreOpen) {
                                            stringResource(R.string.shop_detail_signal_checkout_detail_open)
                                        } else {
                                            stringResource(R.string.shop_detail_signal_checkout_detail_paused)
                                        },
                                        accent = MaterialTheme.colorScheme.secondary,
                                        modifier = Modifier.weight(1f),
                                    )
                                }
                            } else {
                                Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingCompact)) {
                                    MerchDetailSignalCard(
                                        title = readinessTitle,
                                        detail = readinessDetail,
                                        accent = MaterialTheme.colorScheme.primary,
                                        modifier = Modifier.fillMaxWidth(),
                                    )
                                    MerchDetailSignalCard(
                                        title = selectionSummary,
                                        detail = optionSummary,
                                        accent = MaterialTheme.colorScheme.tertiary,
                                        modifier = Modifier.fillMaxWidth(),
                                    )
                                    MerchDetailSignalCard(
                                        title = if (isStoreOpen) {
                                            stringResource(R.string.shop_detail_signal_checkout_in_app)
                                        } else {
                                            stringResource(R.string.shop_detail_signal_store_flow)
                                        },
                                        detail = if (isStoreOpen) {
                                            stringResource(R.string.shop_detail_signal_checkout_detail_open)
                                        } else {
                                            stringResource(R.string.shop_detail_signal_checkout_detail_paused)
                                        },
                                        accent = MaterialTheme.colorScheme.secondary,
                                        modifier = Modifier.fillMaxWidth(),
                                    )
                                }
                            }
                        }

                        Row(
                            modifier = Modifier.horizontalScroll(rememberScrollState()),
                            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
                        ) {
                            if (item.hasCuratedMerchCategory) {
                                ShopBadge(
                                    text = item.merchCategoryTitle,
                                    icon = Icons.Default.Person,
                                    isActive = false,
                                )
                            }
                            item.customBadge.takeIf { it.isNotBlank() }?.let { badge ->
                                ShopBadge(
                                    text = badge,
                                    icon = Icons.Default.Sync,
                                    isActive = true,
                                )
                            }
                            ShopBadge(
                                text = if (publishedForSale) {
                                    stringResource(R.string.shop_detail_badge_available)
                                } else {
                                    stringResource(R.string.shop_detail_badge_pause)
                                },
                                icon = if (publishedForSale) Icons.Default.CheckCircle else Icons.Default.Sync,
                                isActive = publishedForSale,
                            )
                            ShopBadge(
                                text = stringResource(R.string.shop_detail_badge_product_view),
                                icon = Icons.Default.ShoppingBag,
                                isActive = false,
                            )
                        }

                        BrandActionButton(
                            text = stringResource(if (showsPurchaseInfo) R.string.shop_detail_info_hide else R.string.shop_detail_info_show),
                            onClick = { showsPurchaseInfo = !showsPurchaseInfo },
                            accent = MaterialTheme.colorScheme.primary,
                            filled = false,
                            modifier = Modifier.fillMaxWidth().testTag("shop.detail.purchase_info.expand"),
                        )
                        if (showsPurchaseInfo) {
                        MerchDetailTrustModule(
                            availability = availabilityTrustLine,
                            shipping = shippingTrustLine,
                            support = supportTrustLine,
                        )
                        }

                        if (!isStoreOpen) {
                            Text(
                                text = stringResource(R.string.shop_detail_store_closed_body),
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                            )
                        }


                    }

                    Box(modifier = Modifier.height(2.dp))
                }
                MerchDetailPurchaseBar(
                    selection = selectionSummary, unitPrice = formattedPrice, totalPrice = formattedPrices.second,
                    priceKnown = hasResolvedPrice && quantityValid, quantity = quantity, state = cartAddState,
                    canAdd = canAddToCart, actionTitle = addToCartLabel, holdMessage = checkoutBlockerMessage,
                    onAdd = {
                        if (canAddToCart && isCurrentSession() && cartAddState != MerchCartAddState.Adding && cartAddState != MerchCartAddState.Added) {
                            cartAddState = MerchCartAddState.Adding
                            val result = onAddToCart(selectedSize, selectedColor.takeIf { it.isNotBlank() }, quantity)
                            if (isCurrentSession()) cartAddState = MerchCartAddState.completed(result)
                            // Phase 4: echter Erfolg ist spürbar; Fehler bleiben beim bestehenden Hinweis.
                            if (cartAddState == MerchCartAddState.Added) detailView.performSkydownHaptic(SkydownHapticKind.Success)
                        }
                    },
                    onContinueShopping = productHero::close, onGoToCart = {
                        if (isCurrentSession()) { onDismiss(); onOpenCart() }
                    },
                )
            }
        }
    }

    fullscreenGalleryInitialPage?.let { page ->
        MerchandiseImageViewerDialog(
            itemName = item.name,
            imageUrls = heroImages,
            initialPage = page,
            heroRegistry = galleryHeroRegistry,
            onDismiss = { inspectedPage ->
                fullscreenGalleryInitialPage = null
                detailScope.launch {
                    if (inspectedPage in heroImages.indices && inspectedPage < pagerState.pageCount) pagerState.scrollToPage(inspectedPage)
                }
            },
        )
    }
}

@Composable
private fun MerchDetailSignalCard(
    title: String,
    detail: String,
    accent: Color,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .clip(RoundedCornerShape(SkydownUiTokens.cardCornerRadius))
            .background(
                Brush.linearGradient(
                    colors = listOf(
                        accent.copy(alpha = 0.14f),
                        MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.58f),
                    ),
                ),
            )
            .padding(horizontal = 16.dp, vertical = 14.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
    ) {
        Text(
            text = title,
            style = MaterialTheme.typography.titleMedium,
            color = MaterialTheme.colorScheme.onSurface,
            fontWeight = FontWeight.Bold,
            maxLines = 2,
            overflow = TextOverflow.Ellipsis,
        )
        Text(
            text = detail,
            style = MaterialTheme.typography.bodySmall,
            color = accent.copy(alpha = 0.90f),
            maxLines = 3,
            overflow = TextOverflow.Ellipsis,
        )
    }
}

@Composable
private fun MerchDetailTrustModule(
    availability: String,
    shipping: String,
    support: String,
) {
    val shape = RoundedCornerShape(SkydownUiTokens.denseRadius)
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(shape)
            .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.56f))
            .border(
                width = 1.dp,
                color = MaterialTheme.colorScheme.tertiary.copy(alpha = 0.14f),
                shape = shape,
            )
            .padding(horizontal = 12.dp, vertical = 10.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
    ) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            ShopBadge(
                text = stringResource(R.string.shop_detail_trust_badge),
                icon = Icons.Default.CheckCircle,
                isActive = true,
            )
            Text(
                text = stringResource(R.string.shop_detail_trust_title),
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.SemiBold,
            )
        }
        TrustRow(availability)
        TrustRow(shipping)
        TrustRow(support)
    }
}

@Composable
private fun TrustRow(text: String) {
    Row(
        horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro),
        verticalAlignment = Alignment.Top,
    ) {
        Icon(
            imageVector = Icons.Default.CheckCircle,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.tertiary,
            modifier = Modifier
                .size(14.dp)
                .padding(top = 1.dp),
        )
        Text(
            text = text,
            style = MaterialTheme.typography.labelMedium,
            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.74f),
        )
    }
}


@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun MerchandiseImageViewerDialog(
    itemName: String,
    imageUrls: List<String>,
    initialPage: Int,
    heroRegistry: SkydownHeroRegistry,
    onDismiss: (Int) -> Unit,
) {
    val safeInitialPage = initialPage.coerceIn(0, imageUrls.lastIndex.coerceAtLeast(0))
    val pagerState = rememberPagerState(initialPage = safeInitialPage, pageCount = { imageUrls.size.coerceAtLeast(1) })
    val galleryScope = rememberCoroutineScope()
    val galleryReduceMotion = com.nash.skyos.ui.component.rememberSkydownReduceMotion()
    val galleryHero = rememberSkydownHeroStageState(SkydownHeroSourceId.merchGallery, heroRegistry) {
        onDismiss(pagerState.currentPage)
    }
    Dialog(onDismissRequest = galleryHero::close,
        properties = DialogProperties(usePlatformDefaultWidth = false)) {
        SkydownHeroStage(galleryHero) {
            Column(Modifier.fillMaxSize().testTag("shop.merch.fullscreen.root").background(Color.Black)) {
                Row(Modifier.fillMaxWidth().statusBarsPadding().padding(horizontal = 18.dp, vertical = 12.dp),
                    horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
                    Text(itemName, Modifier.weight(1f), style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold, color = Color.White)
                    BrandActionButton(text = stringResource(R.string.common_close), onClick = galleryHero::close,
                        accent = Color.White, modifier = Modifier.testTag("shop.merch.fullscreen.close"),
                        icon = Icons.Default.Close, filled = false, compact = true)
                }
                HorizontalPager(state = pagerState, modifier = Modifier.weight(1f).fillMaxWidth()) { page ->
                    val imageKey = imageUrls.getOrNull(page)
                    var imageReady by remember(imageKey) { mutableStateOf(false) }
                    var imageFailed by remember(imageKey) { mutableStateOf(imageKey.isNullOrBlank()) }
                    com.nash.skyos.ui.component.MerchImageInspector(imageKey, pagerState.currentPage == page, ready = imageReady) { imageModifier ->
                        Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                            AsyncImage(model = imageKey, contentDescription = itemName,
                                modifier = imageModifier.padding(horizontal = 16.dp, vertical = 8.dp), contentScale = ContentScale.Fit,
                                onSuccess = { imageReady = true; imageFailed = false },
                                onError = { imageReady = false; imageFailed = true })
                            if (!imageReady) {
                                if (imageFailed) Text(stringResource(R.string.shop_image_unavailable), color = Color.White.copy(alpha = 0.75f),
                                    modifier = Modifier.padding(24.dp), textAlign = androidx.compose.ui.text.style.TextAlign.Center)
                                else com.nash.skyos.ui.component.SkydownPremiumCircularProgress(accent = Color.White)
                            }
                        }
                    }
                }
                Box(Modifier.fillMaxWidth().navigationBarsPadding().padding(bottom = 4.dp), contentAlignment = Alignment.Center) {
                    if (imageUrls.size > 1) {
                    com.nash.skyos.ui.component.MerchGalleryNavigation(pagerState.currentPage, imageUrls.size) { target ->
                        if (target in imageUrls.indices) galleryScope.launch {
                            if (galleryReduceMotion) pagerState.scrollToPage(target)
                            else pagerState.animateScrollToPage(target, animationSpec = androidx.compose.animation.core.tween(200))
                        }
                    }
                    }
                }
            }
        }
    }
}

@Composable
private fun ShopBadge(
    text: String,
    icon: ImageVector,
    isActive: Boolean,
) {
    BrandStatusChip(
        text = text,
        accent = MaterialTheme.colorScheme.primary,
        icon = icon,
        isActive = isActive,
    )
}
