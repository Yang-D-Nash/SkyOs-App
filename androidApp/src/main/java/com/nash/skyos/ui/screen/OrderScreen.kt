package com.nash.skyos.ui.screen

import androidx.compose.animation.Crossfade
import androidx.compose.animation.animateContentSize
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.ShoppingBag
import androidx.compose.material3.ExperimentalMaterial3Api
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.OrdersOverviewCard
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.SkydownAtmosphereWorld
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.input.nestedscroll.nestedScroll
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.nash.skyos.R
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownContentSizeRevealSpec
import com.nash.skyos.ui.component.skydownCrossfadeSpec
import com.nash.skyos.ui.component.ToastHost
import com.nash.skyos.ui.component.ToastType
import com.nash.skyos.ui.component.rememberSkydownScreenSectionSpacing
import com.nash.skyos.ui.component.skydownContentPadding
import com.nash.skyos.ui.component.skydownTopBarColors
import com.nash.skyos.ui.viewmodel.OrderViewModel
import com.nash.skyos.ui.model.OrdersPresentationState
import kotlinx.coroutines.delay

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun OrderScreen(
    onClose: () -> Unit,
    viewModel: OrderViewModel = viewModel(),
    initialOrderID: String? = null,
) {
    val uiState by viewModel.uiState.collectAsStateWithLifecycle()
    val appContext = androidx.compose.ui.platform.LocalContext.current
    val accountEpoch by com.nash.skyos.data.AppSessionStore.sessionGeneration.collectAsStateWithLifecycle()
    val notificationListState = androidx.compose.runtime.key(accountEpoch) { androidx.compose.foundation.lazy.rememberLazyListState() }
    var presentation by remember(accountEpoch) { mutableStateOf(OrdersPresentationState()) }
    val orderKeys = OrdersPresentationState.entryKeys(uiState.orders.map { it.id })
    LaunchedEffect(uiState.orders.map { it.id }, uiState.isLoading, uiState.errorMessage, initialOrderID, accountEpoch) {
        if (!uiState.isLoading && uiState.errorMessage == null) {
            val ids = uiState.orders.map { it.id }
            val (next, index) = presentation.reconcile(ids).focus(initialOrderID, ids)
            presentation = next
            if (index != null) notificationListState.requestScrollToItem(index % OrdersPresentationState.pageSize + 1)
        }
    }
    var fulfillmentOrderID by remember(accountEpoch) { mutableStateOf<String?>(null) }
    LaunchedEffect(uiState.canManageOrders) { if (!uiState.canManageOrders) fulfillmentOrderID = null }
    fulfillmentOrderID?.let { id -> ManualFulfillmentDialog(id) { fulfillmentOrderID = null } }
    val scrollBehavior = TopAppBarDefaults.exitUntilCollapsedScrollBehavior()
    val completedOrders = uiState.orders.count { it.isCompleted }
    val sectionSpacing = rememberSkydownScreenSectionSpacing()

    LaunchedEffect(uiState.successMessage) {
        val expected = uiState.successMessage
        if (expected != null) {
            delay(3_000)
            if (viewModel.uiState.value.successMessage == expected && viewModel.uiState.value.errorMessage == null) viewModel.clearMessages()
        }
    }

    Scaffold(
        modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection),
        containerColor = MaterialTheme.colorScheme.background,
        topBar = {
            TopAppBar(
                title = {
                    Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingHairline)) {
                        Text(
                            text = stringResource(R.string.order_topbar_title),
                            fontWeight = FontWeight.Bold,
                        )
                        Text(
                            text = stringResource(R.string.order_topbar_subtitle),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                    }
                },
                actions = {
                    androidx.compose.material3.IconButton(onClick = onClose,
                        modifier = Modifier.size(com.nash.skyos.ui.component.SkydownActionTokens.minimumTarget)) {
                        androidx.compose.material3.Icon(Icons.Default.Close, stringResource(R.string.common_close))
                    }
                },
                colors = skydownTopBarColors(),
                scrollBehavior = scrollBehavior,
            )
        },
    ) { innerPadding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Shop, includeScreenGradient = false),
        ) {
            LazyColumn(
                state = notificationListState,
                modifier = Modifier.fillMaxSize(),
                contentPadding = skydownContentPadding(innerPadding),
                verticalArrangement = Arrangement.spacedBy(sectionSpacing),
            ) {
                item {
                    if (uiState.orders.isNotEmpty() || (!uiState.isLoading && uiState.errorMessage == null)) {
                        OrdersOverviewCard(orderCount = uiState.orders.size, completedOrders = completedOrders)
                    }
                }

                if (uiState.orders.isNotEmpty() && (uiState.isLoading || uiState.errorMessage != null)) item(key = "orders_refresh_state") {
                    com.nash.skyos.ui.component.SkydownPremiumStatePanel(
                        title = stringResource(if (uiState.isLoading) R.string.orders_scene_loading else R.string.orders_scene_failed_refresh),
                        body = uiState.errorMessage ?: stringResource(R.string.orders_scene_loading_hint),
                        loading = uiState.isLoading,
                        actionLabel = if (uiState.isLoading) null else stringResource(R.string.orders_scene_retry), onAction = viewModel::refreshOrders,
                        tone = if (uiState.isLoading) com.nash.skyos.ui.component.SkydownFeedbackTone.Neutral else com.nash.skyos.ui.component.SkydownFeedbackTone.Error,
                    )
                }

                if (uiState.orders.isEmpty()) {
                    item(key = "orders_empty_state") {
                        val emptyPhase = when {
                            uiState.isLoading -> OrdersEmptyPhase.Loading
                            uiState.errorMessage != null -> OrdersEmptyPhase.Error
                            else -> OrdersEmptyPhase.Empty
                        }
                        Crossfade(
                            targetState = emptyPhase,
                            modifier = Modifier.fillMaxWidth(),
                            animationSpec = skydownCrossfadeSpec(),
                            label = "orders_empty_crossfade",
                        ) { phase ->
                            when (phase) {
                                OrdersEmptyPhase.Loading -> com.nash.skyos.ui.component.SkydownPremiumStatePanel(
                                    title = stringResource(R.string.order_syncing_title),
                                    body = stringResource(R.string.orders_scene_loading_hint), loading = true,
                                )

                                OrdersEmptyPhase.Error -> com.nash.skyos.ui.component.SkydownPremiumStatePanel(
                                    title = stringResource(R.string.order_unavailable_title),
                                    body = (uiState.errorMessage ?: stringResource(R.string.order_error_generic)) + "\n\n" + stringResource(R.string.orders_scene_no_repeat),
                                    actionLabel = stringResource(R.string.order_action_reload), onAction = viewModel::refreshOrders,
                                    tone = com.nash.skyos.ui.component.SkydownFeedbackTone.Error,
                                )

                                OrdersEmptyPhase.Empty -> OrdersInlineStatusStrip(
                                    icon = Icons.Default.ShoppingBag,
                                    title = stringResource(R.string.order_empty_title),
                                ) {
                                    Text(
                                        text = stringResource(R.string.order_empty_title),
                                        style = MaterialTheme.typography.titleMedium,
                                        fontWeight = FontWeight.SemiBold,
                                    )
                                    Text(
                                        text = stringResource(R.string.order_empty_subtitle),
                                        modifier = Modifier.padding(top = 8.dp),
                                        color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.72f),
                                    )
                                }
                            }
                        }
                    }
                } else {
                    itemsIndexed(
                        items = presentation.visibleRange(uiState.orders.size).map { uiState.orders[it] },
                        key = { index, _ -> orderKeys[presentation.currentPage(uiState.orders.size) * OrdersPresentationState.pageSize + index] },
                    ) { index, order ->
                        val entryKey = orderKeys[presentation.currentPage(uiState.orders.size) * OrdersPresentationState.pageSize + index]
                        androidx.compose.runtime.key(accountEpoch, entryKey) {
                            com.nash.skyos.ui.component.OrdersOrderCard(
                                order = order,
                                canManageOrders = uiState.canManageOrders,
                                expanded = entryKey in presentation.expanded,
                                onToggle = { presentation = presentation.toggle(entryKey) },
                                onTrackShipment = { openExternalLink(appContext, it) },
                                onManageFulfillment = if (uiState.canManageOrders && order.fulfillmentProvider == "manual" &&
                                    order.paymentStatus == "confirmed" && !order.id.isNullOrBlank()) {
                                    { fulfillmentOrderID = order.id }
                                } else null,
                            )
                        }
                    }
                    if (presentation.pageCount(uiState.orders.size) > 1) item {
                        com.nash.skyos.ui.component.SkydownPageControls(presentation.currentPage(uiState.orders.size),
                            presentation.pageCount(uiState.orders.size), onPageChange = {
                                presentation = presentation.move(it, uiState.orders.size)
                                notificationListState.requestScrollToItem(0)
                            })
                    }
                }
            }

            ToastHost(
                message = uiState.successMessage?.takeIf { uiState.errorMessage == null },
                type = ToastType.Success,
                modifier = Modifier
                    .align(Alignment.TopCenter)
                    .padding(
                        top = innerPadding.calculateTopPadding() + com.nash.skyos.ui.component.SkydownUiTokens.screenTopPadding,
                    ),
            )
        }
    }
}

private enum class OrdersEmptyPhase {
    Loading,
    Error,
    Empty,
}

@Composable
private fun OrdersInlineStatusStrip(
    icon: ImageVector,
    title: String,
    content: @Composable ColumnScope.() -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(
                MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.42f),
                RoundedCornerShape(SkydownUiTokens.cardCornerRadius),
            )
            .animateContentSize(animationSpec = skydownContentSizeRevealSpec())
            .padding(horizontal = 16.dp, vertical = 14.dp),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
    ) {
        Row(
            horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingPill),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            androidx.compose.material3.Icon(
                imageVector = icon,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.primary,
            )
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.SemiBold,
            )
        }
        content()
    }
}
