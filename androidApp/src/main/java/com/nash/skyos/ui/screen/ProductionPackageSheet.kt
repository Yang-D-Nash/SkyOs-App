package com.nash.skyos.ui.screen

import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.unit.sp
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.unit.dp
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.Send
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.SkydownPanelAppearance
import com.nash.skyos.ui.component.SkydownPremiumSheetDragHandle
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.rememberSkydownSheetState
import com.nash.skyos.ui.component.skydownPremiumSheetContainerColor
import com.nash.skyos.ui.component.skydownPremiumSheetContentColor
import com.nash.skyos.ui.component.skydownPremiumSheetScrimColor
import com.nash.skyos.ui.component.skydownPremiumSheetShape
import com.nash.skyos.ui.component.skydownPanelSurface
import com.nash.skyos.ui.theme.skydownSecondaryText
import com.nash.skyos.ui.theme.SkydownContentTitleTextStyle
import com.nash.skyos.ui.model.ProductionPackage
import com.nash.skyos.ui.model.ProductionPackageCatalog
import com.nash.skyos.ui.model.ProductionPackageCopy
import com.nash.skyos.ui.model.packageInquiryFieldError
import com.nash.skyos.ui.viewmodel.ProductionPackageRequestState
import kotlinx.coroutines.launch
import org.json.JSONObject
import java.text.NumberFormat

@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ProductionPackageSheet(initialPackageId: String? = null, onDismiss: () -> Unit) {
    val context = LocalContext.current
    val locale = LocalConfiguration.current.locales[0]
    val copy = remember(context, locale) {
        val resource = runCatching {
            context.assets.open("production-package-copy.json").bufferedReader().use { JSONObject(it.readText()) }
        }.getOrNull()
        ProductionPackageCopy(resource, locale)
    }
    val catalog = remember(context) {
        runCatching {
            context.assets.open("production-packages.json").bufferedReader().use {
                ProductionPackageCatalog(JSONObject(it.readText()))
            }
        }.getOrNull()
    }?.takeIf { it.version == copy.version }
    val state = remember { ProductionPackageRequestState() }
    val scope = rememberCoroutineScope()
    // Draft, step and confirmed receipt survive rotation; an account switch still clears them.
    val initialGroup = catalog?.groups?.firstOrNull { group -> group.packages.any { it.id == initialPackageId } }
    var remote by rememberSaveable { mutableStateOf(initialGroup?.let { it.route == "Auf Distanz" }) }
    var selectedId by rememberSaveable { mutableStateOf(initialPackageId?.takeIf { initialGroup != null }) }
    val selected = selectedId?.let { id -> catalog?.groups?.flatMap { it.packages }?.firstOrNull { it.id == id } }
    val fieldsSaver = remember { listSaver<Map<String, String>, String>(
        save = { map -> map.flatMap { listOf(it.key, it.value) } },
        restore = { list -> list.chunked(2).filter { it.size == 2 }.associate { it[0] to it[1] } }) }
    var fields by rememberSaveable(stateSaver = fieldsSaver) { mutableStateOf(mapOf<String, String>()) }
    var review by rememberSaveable { mutableStateOf(false) }
    var conditions by rememberSaveable { mutableStateOf(false) }
    var savedReceipt by rememberSaveable { mutableStateOf<String?>(null) }
    var savedReceiptUid by rememberSaveable { mutableStateOf<String?>(null) }
    var pendingId by rememberSaveable { mutableStateOf<String?>(null) }
    var pendingFields by rememberSaveable(stateSaver = fieldsSaver) { mutableStateOf(mapOf<String, String>()) }
    var pendingUid by rememberSaveable { mutableStateOf<String?>(null) }
    var draftPackageId by rememberSaveable { mutableStateOf(selectedId) }
    var draftUid by rememberSaveable { mutableStateOf<String?>(null) }
    var replacement by remember { mutableStateOf<ProductionPackage?>(null) }
    var confirmExit by remember { mutableStateOf(false) }
    val overviewScroll = rememberLazyListState()
    val formScroll = rememberLazyListState()
    val reviewScroll = rememberLazyListState()
    val receiptScroll = rememberLazyListState()
    val hasDraft = fields.values.any { it.isNotBlank() }
    val hasAttempt = (state.pendingRequest != null || pendingId != null) && state.receipt == null
    fun reset() {
        selectedId = null
        draftPackageId = null
        draftUid = null
        fields = emptyMap()
        review = false
        savedReceipt = null
        savedReceiptUid = null
        pendingId = null
        pendingFields = emptyMap()
        pendingUid = null
        replacement = null
        confirmExit = false
        state.reset()
    }
    DisposableEffect(state) {
        val stop = state.observeAccounts { reset() }
        if (fields.isNotEmpty() && draftUid != state.accountUid) reset()
        savedReceipt?.let { state.restoreReceipt(it, savedReceiptUid) }
        pendingId?.let { state.restorePending(it, pendingFields, pendingUid) }
        onDispose { stop() }
    }
    LaunchedEffect(state.sending, state.error) {
        state.pendingRequest?.let { (id, sent) ->
            pendingId = id; pendingFields = sent; pendingUid = state.accountUid
        }
    }
    LaunchedEffect(state.receipt) {
        state.receipt?.let { savedReceipt = it; savedReceiptUid = state.accountUid }
    }
    val keys = listOf("project", "deliverables", "date") +
        if (remote == true) listOf("rawMinutes", "cameraCount") else listOf("location", "participants")
    val labels = keys.map { copy["field.$it"] }
    val chosen = selected
    val unavailableInitialPackage = initialPackageId != null && initialGroup == null
    val visibleGroups = remote?.let { route ->
        catalog?.groups?.filter { it.route == if (route) "Auf Distanz" else "Vor Ort" }
    }.orEmpty()
    val values = fields.mapValues { it.value.trim() }
    fun returnToOverview() {
        // The linked entry doesn't compose the overview first. Anchor its exact package when returning.
        val packageId = selectedId
        if (packageId != null) {
            var groupHeaderIndex = if (unavailableInitialPackage) 3 else 2
            for (group in visibleGroups) {
                val index = group.packages.indexOfFirst { it.id == packageId }
                if (index >= 0) {
                    overviewScroll.requestScrollToItem(groupHeaderIndex + 1 + index)
                    break
                }
                groupHeaderIndex += 1 + group.packages.size
            }
        }
        selectedId = null
        review = false
    }
    fun choosePackage(pack: ProductionPackage, discard: Boolean = false) {
        if (draftPackageId != null && draftPackageId != pack.id && !discard && (hasDraft || hasAttempt)) {
            replacement = pack
            return
        }
        if (draftPackageId != pack.id) {
            reset()
            formScroll.requestScrollToItem(0)
            reviewScroll.requestScrollToItem(0)
        }
        draftPackageId = pack.id
        selectedId = pack.id
    }
    fun requestClose() {
        if (state.sending) return
        if (state.receipt == null && (hasDraft || hasAttempt)) confirmExit = true else onDismiss()
    }
    val protectsDismissal by rememberUpdatedState(state.sending ||
        (state.receipt == null && (chosen != null || hasDraft || hasAttempt)))
    val sheetState = rememberSkydownSheetState(skipPartiallyExpanded = true, confirmValueChange = { target ->
        target != SheetValue.Hidden || !protectsDismissal
    })
    ModalBottomSheet(
        onDismissRequest = ::requestClose,
        sheetState = sheetState,
        sheetMaxWidth = 700.dp,
        sheetGesturesEnabled = !protectsDismissal,
        shape = skydownPremiumSheetShape(),
        containerColor = skydownPremiumSheetContainerColor(),
        contentColor = skydownPremiumSheetContentColor(),
        scrimColor = skydownPremiumSheetScrimColor(),
        dragHandle = { SkydownPremiumSheetDragHandle() },
    ) {
            // Registered inside the sheet window: system back goes one step back instead of discarding the draft.
            BackHandler {
                if (!state.sending) when {
                    state.receipt != null -> requestClose()
                    review -> review = false
                    selectedId != null -> returnToOverview()
                    else -> requestClose()
                }
            }
            val editing = chosen != null && state.receipt == null
            TopAppBar(
                title = { Text("SKYDOWN", style = MaterialTheme.typography.titleMedium) },
                navigationIcon = {
                    if (editing) {
                        TextButton(
                            onClick = { if (review) review = false else returnToOverview() },
                            enabled = !state.sending,
                        ) {
                            Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = null)
                            Spacer(Modifier.width(SkydownUiTokens.stackSpacingMicro))
                            Text(copy[if (review) "edit" else "packages"])
                        }
                    }
                },
                actions = {
                    if (!editing) {
                        TextButton(onClick = ::requestClose, enabled = !state.sending) {
                            Text(copy["close"])
                        }
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = skydownPremiumSheetContainerColor()),
                windowInsets = WindowInsets(0, 0, 0, 0),
            )
            LazyColumn(
                state = when {
                    state.receipt != null -> receiptScroll
                    review -> reviewScroll
                    chosen != null -> formScroll
                    else -> overviewScroll
                },
                modifier = Modifier.fillMaxWidth().imePadding(),
                contentPadding = PaddingValues(SkydownUiTokens.screenHorizontalPadding),
                verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingComfortable),
            ) {
                if (catalog == null) {
                    item {
                        SkydownPremiumStatePanel(
                            title = copy["loadError"],
                            body = copy["loadBody"],
                            tone = SkydownFeedbackTone.Error,
                        )
                    }
                } else if (state.receipt != null) {
                    item {
                        SkydownPremiumStatePanel(
                            title = copy["sent"],
                            body = copy["receiptBody"],
                            tone = SkydownFeedbackTone.Success,
                        )
                        Text(copy.format("reference", state.receipt.orEmpty()), style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.skydownSecondaryText())
                        BrandActionButton(copy["overview"], onClick = { returnToOverview(); reset() }, accent = MaterialTheme.colorScheme.primary, filled = false,
                            icon = Icons.AutoMirrored.Filled.ArrowBack, modifier = Modifier.fillMaxWidth())
                    }
                } else if (chosen != null) {
                    item { ProductionPackageCard(chosen, copy) }
                    item {
                        Text(copy[if (review) "review" else "form"],
                            style = SkydownContentTitleTextStyle, modifier = Modifier.semantics { heading() })
                        if (!review) Text(copy["notice"], style = MaterialTheme.typography.bodySmall)
                    }
                    keys.zip(labels).forEach { (key, label) ->
                        item(key) {
                            if (review) {
                                Text(label, style = MaterialTheme.typography.labelLarge)
                                Text(values[key].orEmpty())
                            } else {
                                val value = values[key].orEmpty()
                                val fieldError = value.takeIf { it.isNotEmpty() }?.let { packageInquiryFieldError(key, it) }
                                val number = key in listOf("rawMinutes", "cameraCount")
                                SkydownPremiumTextField(
                                    value = fields[key].orEmpty(),
                                    onValueChange = { draftUid = state.accountUid; fields = fields + (key to it) },
                                    label = label,
                                    isError = fieldError != null,
                                    supportingText = fieldError?.let { copy[it] },
                                    singleLine = number,
                                    maxLines = if (number) 1 else 4,
                                    keyboardOptions = KeyboardOptions(keyboardType =
                                        if (number) KeyboardType.Number else KeyboardType.Text),
                                    modifier = Modifier.fillMaxWidth(),
                                )
                            }
                        }
                    }
                    item {
                        if (review) {
                            Text(copy["notice"], style = MaterialTheme.typography.bodySmall)
                            BrandActionButton(copy["send"],
                                onClick = { scope.launch { state.send(chosen.id, catalog.version, values) } },
                                accent = MaterialTheme.colorScheme.primary, enabled = !state.sending, isLoading = state.sending,
                                icon = Icons.AutoMirrored.Filled.Send, modifier = Modifier.fillMaxWidth())
                            if (state.sending) SkydownPremiumStatePanel(
                                title = copy["sending"], body = "", loading = true,
                            )
                            state.error?.let {
                                SkydownPremiumStatePanel(
                                    title = copy["notConfirmed"], body = copy[it], tone = SkydownFeedbackTone.Error,
                                )
                            }
                            if (state.error == null && !state.sending && pendingId != null &&
                                state.pendingRequest?.first == pendingId) {
                                SkydownPremiumStatePanel(
                                    title = copy["interrupted"],
                                    body = copy["interruptedBody"],
                                    tone = SkydownFeedbackTone.Warning,
                                )
                            }
                            BrandActionButton(copy["edit"], onClick = { review = false }, accent = MaterialTheme.colorScheme.primary,
                                enabled = !state.sending, filled = false, modifier = Modifier.fillMaxWidth())
                        } else {
                            BrandActionButton(copy["review"], onClick = {
                                reviewScroll.requestScrollToItem(1); review = true
                            }, accent = MaterialTheme.colorScheme.primary,
                                enabled = labels.all { it.isNotBlank() } && keys.all {
                                    packageInquiryFieldError(it, values[it].orEmpty()) == null
                                }, modifier = Modifier.fillMaxWidth())
                            BrandActionButton(copy["overview"], onClick = ::returnToOverview, accent = MaterialTheme.colorScheme.primary, filled = false,
                                icon = Icons.AutoMirrored.Filled.ArrowBack, modifier = Modifier.fillMaxWidth())
                        }
                    }
                } else {
                    item { ProductionPackageHero(copy) }
                    if (unavailableInitialPackage) {
                        item { Text(copy["unavailable"]) }
                    }
                    item {
                        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            listOf(false, true).forEach { value ->
                                com.nash.skyos.ui.component.SkydownChoiceRow(
                                    title = copy[if (value) "remote" else "onsite"],
                                    subtitle = copy[if (value) "remoteHint" else "onsiteHint"],
                                    selected = remote == value,
                                    onSelect = { remote = value; conditions = false },
                                )
                            }
                        }
                        Text(copy["notice"], modifier = Modifier.padding(top = 12.dp))
                    }
                    if (remote != null) {
                        visibleGroups.forEach { group ->
                            // SKYDOWN Deep: slate group label, numbered shots.
                            item {
                                Text(copy["group." + group.packages.firstOrNull()?.id.orEmpty()].uppercase(locale),
                                    style = com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle,
                                    letterSpacing = 3.sp, color = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.padding(top = 8.dp).semantics { heading() })
                            }
                            group.packages.forEachIndexed { index, pack ->
                                item(pack.id) {
                                    ProductionPackageCard(pack, copy, shot = index + 1, onSelect = { choosePackage(pack) })
                                }
                            }
                        }
                        item {
                            TextButton(onClick = { conditions = !conditions }) {
                                Text(copy[if (conditions) "hideConditions" else "conditions"])
                            }
                            if (conditions) catalog.conditions.indices.forEach { index ->
                                Text(copy["condition.$index.title"], style = MaterialTheme.typography.titleSmall)
                                Text(copy["condition.$index.body"], modifier = Modifier.padding(bottom = 8.dp))
                            }
                        }
                    }
                }
                item {
                    Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.CenterEnd) {
                        Image(painterResource(R.drawable.skydown_brand_logo), "SKYDOWN", Modifier.size(92.dp, 35.dp))
                    }
                }
            }
    }
    if (confirmExit || replacement != null) {
        val switching = replacement != null
        val keep = { confirmExit = false; replacement = null }
        AlertDialog(
            onDismissRequest = keep,
            title = { Text(copy[if (switching) "switchTitle" else "exitTitle"]) },
            text = { Text(copy[if (hasAttempt) "discardPending" else "discardDraft"]) },
            confirmButton = {
                TextButton(onClick = {
                    val next = replacement
                    keep()
                    if (next != null) choosePackage(next, discard = true) else { reset(); onDismiss() }
                }) { Text(copy[if (switching) "switchAction" else "exitAction"]) }
            },
            dismissButton = { TextButton(onClick = keep) { Text(copy["keep"]) } },
        )
    }
}

@Composable
private fun ProductionPackageCard(pack: ProductionPackage, copy: ProductionPackageCopy, shot: Int? = null, onSelect: (() -> Unit)? = null) {
    val label = copy["package.${pack.id}.name"]
    Column(
        modifier = Modifier.fillMaxWidth()
            .skydownPanelSurface(cornerRadius = SkydownUiTokens.elevatedPanelRadius, appearance = SkydownPanelAppearance.Quiet)
            .padding(SkydownUiTokens.panelPadding),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed),
    ) {
            if (shot != null) Text("SH %02d".format(shot), style = com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle,
                color = MaterialTheme.colorScheme.primary, modifier = Modifier.clearAndSetSemantics {})
            Text(label, style = com.nash.skyos.ui.theme.SkydownCardTitleTextStyle, modifier = Modifier.semantics { heading() })
            FlowRow(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                if (pack.ab && pack.preis != null) {
                    Text(copy["from"],
                        style = MaterialTheme.typography.labelSmall,
                        fontStyle = androidx.compose.ui.text.font.FontStyle.Italic,
                        modifier = Modifier.alignByBaseline())
                }
                val amount = pack.preis?.let { NumberFormat.getIntegerInstance(copy.locale).format(it) + "\u00a0€" }
                    ?: copy["onRequest"]
                Text(amount, style = com.nash.skyos.ui.theme.SkydownFigureTextStyle,
                    modifier = Modifier.alignByBaseline())
            }
            if (pack.preis != null && pack.steuer.isNotEmpty()) {
                Text(copy[if (pack.steuer == "brutto") "gross" else "net"],
                    color = MaterialTheme.colorScheme.skydownSecondaryText())
            }
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                Text(copy["youGet"], style = MaterialTheme.typography.labelLarge)
                Text(copy["package.${pack.id}.delivery"])
            }
            val corrections = when (pack.korrekturen) {
                "–" -> copy["correctionsPending"]
                "1 gebündelte Runde" -> copy["correctionsGrouped"]
                else -> pack.korrekturen
            }
            Text(copy.format("corrections", corrections))
            if (onSelect == null) {
                Text(copy["scope"], style = MaterialTheme.typography.labelLarge, modifier = Modifier.padding(top = 6.dp))
                Text(copy["package.${pack.id}.scope"])
                if (pack.hinweis.isNotEmpty()) Text(copy["package.${pack.id}.note"], style = MaterialTheme.typography.bodySmall)
            }
            if (onSelect != null) {
                val actionLabel = copy.format("requestNamed", label)
                BrandActionButton(copy["request"], onClick = onSelect,
                    accent = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxWidth().semantics { contentDescription = actionLabel })
            }
    }
}
