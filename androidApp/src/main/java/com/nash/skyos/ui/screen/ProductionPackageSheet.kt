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
import com.nash.skyos.ui.model.packageInquiryFieldError
import com.nash.skyos.ui.viewmodel.ProductionPackageRequestState
import kotlinx.coroutines.launch
import org.json.JSONObject
import androidx.compose.ui.res.stringResource

@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ProductionPackageSheet(initialPackageId: String? = null, onDismiss: () -> Unit) {
    val context = LocalContext.current
    val catalog = remember(context) {
        runCatching {
            context.assets.open("production-packages.json").bufferedReader().use {
                ProductionPackageCatalog(JSONObject(it.readText()))
            }
        }.getOrNull()
    }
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
    val labels = catalog?.labels(remote == true).orEmpty()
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
                            Text(stringResource(if (review) R.string.production_package_sheet_edit_details
                                else R.string.production_package_sheet_packages))
                        }
                    }
                },
                actions = {
                    if (!editing) {
                        TextButton(onClick = ::requestClose, enabled = !state.sending) {
                            Text(stringResource(R.string.common_close))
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
                            title = "Paketkatalog konnte nicht geladen werden",
                            body = "Es wurde nichts gesendet. Schließe das Blatt und öffne es erneut.",
                            tone = SkydownFeedbackTone.Error,
                        )
                    }
                } else if (state.receipt != null) {
                    item {
                        SkydownPremiumStatePanel(
                            title = stringResource(R.string.production_calculator_success_title),
                            body = "SKYDOWN bestätigt Umfang, Termin und Endpreis, bevor du verbindlich annimmst.",
                            tone = SkydownFeedbackTone.Success,
                        )
                        Text(state.receipt.orEmpty(), style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.skydownSecondaryText())
                        BrandActionButton("Zur Paketübersicht", onClick = { returnToOverview(); reset() }, accent = MaterialTheme.colorScheme.primary, filled = false,
                            icon = Icons.AutoMirrored.Filled.ArrowBack, modifier = Modifier.fillMaxWidth())
                    }
                } else if (chosen != null) {
                    item { ProductionPackageCard(chosen) }
                    item {
                        Text(if (review) "Angaben prüfen" else "Unverbindliche Anfrage",
                            style = SkydownContentTitleTextStyle, modifier = Modifier.semantics { heading() })
                        if (!review) Text(catalog.notice, style = MaterialTheme.typography.bodySmall)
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
                                    supportingText = fieldError,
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
                            Text(catalog.notice, style = MaterialTheme.typography.bodySmall)
                            BrandActionButton("Unverbindlich anfragen",
                                onClick = { scope.launch { state.send(chosen.id, catalog.version, values) } },
                                accent = MaterialTheme.colorScheme.primary, enabled = !state.sending, isLoading = state.sending,
                                icon = Icons.AutoMirrored.Filled.Send, modifier = Modifier.fillMaxWidth())
                            if (state.sending) SkydownPremiumStatePanel(
                                title = "Anfrage wird gesendet", body = "", loading = true,
                            )
                            state.error?.let {
                                SkydownPremiumStatePanel(
                                    title = "Anfrage nicht bestätigt", body = it, tone = SkydownFeedbackTone.Error,
                                )
                            }
                            if (state.error == null && !state.sending && pendingId != null &&
                                state.pendingRequest?.first == pendingId) {
                                SkydownPremiumStatePanel(
                                    title = "Senden unterbrochen",
                                    body = "Ob die Anfrage angekommen ist, ist noch nicht bestätigt. Sendest du dieselben " +
                                        "Angaben erneut, entsteht keine doppelte Anfrage.",
                                    tone = SkydownFeedbackTone.Warning,
                                )
                            }
                            BrandActionButton("Angaben ändern", onClick = { review = false }, accent = MaterialTheme.colorScheme.primary,
                                enabled = !state.sending, filled = false, modifier = Modifier.fillMaxWidth())
                        } else {
                            BrandActionButton("Angaben prüfen", onClick = {
                                reviewScroll.requestScrollToItem(1); review = true
                            }, accent = MaterialTheme.colorScheme.primary,
                                enabled = keys.size == labels.size && keys.all {
                                    packageInquiryFieldError(it, values[it].orEmpty()) == null
                                }, modifier = Modifier.fillMaxWidth())
                            BrandActionButton("Zur Paketübersicht", onClick = ::returnToOverview, accent = MaterialTheme.colorScheme.primary, filled = false,
                                icon = Icons.AutoMirrored.Filled.ArrowBack, modifier = Modifier.fillMaxWidth())
                        }
                    }
                } else {
                    item { ProductionPackageHero() }
                    if (unavailableInitialPackage) {
                        item { Text("Dieses Paket ist nicht im aktuellen Katalog. Wähle eine verfügbare Leistung.") }
                    }
                    item {
                        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            listOf(false, true).forEach { value ->
                                com.nash.skyos.ui.component.SkydownChoiceRow(
                                    title = if (value) "Schnitt & Grading" else "Dreh vor Ort",
                                    subtitle = if (value) "Ich habe schon Material." else "Ich brauche jemanden, der filmt.",
                                    selected = remote == value,
                                    onSelect = { remote = value; conditions = false },
                                )
                            }
                        }
                        Text(catalog.notice, modifier = Modifier.padding(top = 12.dp))
                    }
                    if (remote != null) {
                        visibleGroups.forEach { group ->
                            // SKYDOWN Deep: slate group label, numbered shots.
                            item {
                                Text(group.name.uppercase(), style = com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle,
                                    letterSpacing = 3.sp, color = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.padding(top = 8.dp).semantics { heading() })
                            }
                            group.packages.forEachIndexed { index, pack ->
                                item(pack.id) {
                                    ProductionPackageCard(pack, shot = index + 1, onSelect = { choosePackage(pack) })
                                }
                            }
                        }
                        item {
                            TextButton(onClick = { conditions = !conditions }) {
                                Text(if (conditions) "Hinweise schließen" else "Was im Paket nicht enthalten ist")
                            }
                            if (conditions) catalog.conditions.forEach { (title, body) ->
                                Text(title, style = MaterialTheme.typography.titleSmall)
                                Text(body, modifier = Modifier.padding(bottom = 8.dp))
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
            title = { Text(if (switching) "Paket wechseln?" else "Anfrage verlassen?") },
            text = { Text(if (hasAttempt)
                "Der Versand ist noch nicht bestätigt. Verwirfst du den Entwurf, kannst du diesen Versuch hier nicht erneut prüfen."
                else "Deine bisherigen Angaben werden verworfen.") },
            confirmButton = {
                TextButton(onClick = {
                    val next = replacement
                    keep()
                    if (next != null) choosePackage(next, discard = true) else { reset(); onDismiss() }
                }) { Text(if (switching) "Verwerfen und wechseln" else "Verwerfen und schließen") }
            },
            dismissButton = { TextButton(onClick = keep) { Text("Behalten") } },
        )
    }
}

@Composable
private fun ProductionPackageCard(pack: ProductionPackage, shot: Int? = null, onSelect: (() -> Unit)? = null) {
    Column(
        modifier = Modifier.fillMaxWidth()
            .skydownPanelSurface(cornerRadius = SkydownUiTokens.elevatedPanelRadius, appearance = SkydownPanelAppearance.Quiet)
            .padding(SkydownUiTokens.panelPadding),
        verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingRelaxed),
    ) {
            if (shot != null) Text("SH %02d".format(shot), style = com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle,
                color = MaterialTheme.colorScheme.primary, modifier = Modifier.clearAndSetSemantics {})
            Text(pack.name, style = com.nash.skyos.ui.theme.SkydownCardTitleTextStyle, modifier = Modifier.semantics { heading() })
            FlowRow(horizontalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                if (pack.ab && pack.preis != null) {
                    Text(stringResource(R.string.production_package_sheet_from),
                        style = MaterialTheme.typography.labelSmall,
                        fontStyle = androidx.compose.ui.text.font.FontStyle.Italic,
                        modifier = Modifier.alignByBaseline())
                }
                Text(pack.amount, style = com.nash.skyos.ui.theme.SkydownFigureTextStyle,
                    modifier = Modifier.alignByBaseline())
            }
            if (pack.preis != null && pack.steuer.isNotEmpty()) {
                Text(pack.steuer, color = MaterialTheme.colorScheme.skydownSecondaryText())
            }
            Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
                Text(stringResource(R.string.production_package_sheet_you_get), style = MaterialTheme.typography.labelLarge)
                Text(pack.lieferung)
            }
            val corrections = if (pack.korrekturen == "–") "wird im konkreten Angebot festgelegt" else pack.korrekturen
            Text(stringResource(R.string.production_package_sheet_corrections, corrections))
            if (onSelect == null) {
                Text(stringResource(R.string.production_package_sheet_scope), style = MaterialTheme.typography.labelLarge, modifier = Modifier.padding(top = 6.dp))
                Text(pack.umfang)
                if (pack.hinweis.isNotEmpty()) Text(pack.hinweis, style = MaterialTheme.typography.bodySmall)
            }
            if (onSelect != null) {
                val actionLabel = stringResource(R.string.production_package_sheet_request_named, pack.name)
                BrandActionButton(stringResource(R.string.production_package_sheet_request), onClick = onSelect,
                    accent = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.fillMaxWidth().semantics { contentDescription = actionLabel })
            }
    }
}
