package com.nash.skyos.ui.screen

import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.unit.sp
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.unit.dp
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.automirrored.filled.Send
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.R
import com.nash.skyos.ui.component.SkydownCard
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.SkydownPanelAppearance
import com.nash.skyos.ui.component.SkydownPremiumSheetDragHandle
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownUiTokens
import com.nash.skyos.ui.component.skydownPremiumSheetContainerColor
import com.nash.skyos.ui.component.skydownPremiumSheetContentColor
import com.nash.skyos.ui.component.skydownPremiumSheetScrimColor
import com.nash.skyos.ui.component.skydownPremiumSheetShape
import com.nash.skyos.ui.theme.skydownSecondaryText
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
    fun reset() {
        selectedId = null
        fields = emptyMap()
        review = false
        savedReceipt = null
        savedReceiptUid = null
        pendingId = null
        pendingFields = emptyMap()
        pendingUid = null
        state.reset()
    }
    DisposableEffect(state) {
        val stop = state.observeAccounts { reset() }
        savedReceipt?.let { state.restoreReceipt(it, savedReceiptUid) }
        pendingId?.let { state.restorePending(it, pendingFields, pendingUid) }
        onDispose { stop() }
    }
    LaunchedEffect(state.sending) {
        if (state.sending) state.pendingRequest?.let { (id, sent) ->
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
    val values = fields.mapValues { it.value.trim() }
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        shape = skydownPremiumSheetShape(),
        containerColor = skydownPremiumSheetContainerColor(),
        contentColor = skydownPremiumSheetContentColor(),
        scrimColor = skydownPremiumSheetScrimColor(),
        dragHandle = { SkydownPremiumSheetDragHandle() },
    ) {
            // Registered inside the sheet window: system back goes one step back instead of discarding the draft.
            BackHandler(enabled = state.receipt == null && !state.sending && (review || selectedId != null)) {
                if (review) review = false else { selectedId = null; state.reset() }
            }
            LazyColumn(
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
                        BrandActionButton("Zur Paketübersicht", onClick = { reset() }, accent = MaterialTheme.colorScheme.primary, filled = false,
                            icon = Icons.AutoMirrored.Filled.ArrowBack, modifier = Modifier.fillMaxWidth())
                    }
                } else if (chosen != null) {
                    item { ProductionPackageCard(chosen) }
                    item {
                        Text(if (review) "Angaben prüfen" else "Unverbindliche Anfrage",
                            style = MaterialTheme.typography.titleLarge)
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
                                    onValueChange = { fields = fields + (key to it) },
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
                            BrandActionButton("Angaben prüfen", onClick = { review = true }, accent = MaterialTheme.colorScheme.primary,
                                enabled = keys.size == labels.size && keys.all {
                                    packageInquiryFieldError(it, values[it].orEmpty()) == null
                                }, modifier = Modifier.fillMaxWidth())
                            BrandActionButton("Zur Paketübersicht", onClick = { reset() }, accent = MaterialTheme.colorScheme.primary, filled = false,
                                icon = Icons.AutoMirrored.Filled.ArrowBack, modifier = Modifier.fillMaxWidth())
                        }
                    }
                } else {
                    item { ProductionPackageHero() }
                    if (initialPackageId != null && initialGroup == null) {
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
                    remote?.let { route ->
                        catalog.groups.filter { it.route == if (route) "Auf Distanz" else "Vor Ort" }.forEach { group ->
                            // SKYDOWN Deep: slate group label, numbered shots.
                            item {
                                Text(group.name.uppercase(), style = com.nash.skyos.ui.theme.SkydownHeroEyebrowTextStyle,
                                    letterSpacing = 3.sp, color = MaterialTheme.colorScheme.primary,
                                    modifier = Modifier.padding(top = 8.dp).semantics { heading() })
                            }
                            group.packages.forEachIndexed { index, pack ->
                                item(pack.id) {
                                    ProductionPackageCard(pack, shot = index + 1, onSelect = { state.reset(); selectedId = pack.id })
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
}

@Composable
private fun ProductionPackageCard(pack: ProductionPackage, shot: Int? = null, onSelect: (() -> Unit)? = null) {
    SkydownCard(appearance = SkydownPanelAppearance.Quiet) {
        Column(verticalArrangement = Arrangement.spacedBy(SkydownUiTokens.stackSpacingMicro)) {
            if (shot != null) Text("SH %02d".format(shot), style = com.nash.skyos.ui.theme.SkydownSectionEyebrowTextStyle,
                color = MaterialTheme.colorScheme.primary, modifier = Modifier.clearAndSetSemantics {})
            Text(pack.name, style = com.nash.skyos.ui.theme.SkydownCardTitleTextStyle, modifier = Modifier.semantics { heading() })
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                if (pack.ab) Text(stringResource(R.string.production_package_sheet_from), fontStyle = FontStyle.Italic)
                Text(pack.amount, style = com.nash.skyos.ui.theme.SkydownFigureTextStyle)
            }
            if (pack.steuer.isNotEmpty()) Text(pack.steuer, color = MaterialTheme.colorScheme.skydownSecondaryText())
            Text(stringResource(R.string.production_package_sheet_you_get), style = MaterialTheme.typography.labelLarge)
            Text(pack.lieferung)
            val corrections = if (pack.korrekturen == "–") "wird im konkreten Angebot festgelegt" else pack.korrekturen
            Text(stringResource(R.string.production_package_sheet_corrections, corrections))
            if (onSelect == null) {
                Text(stringResource(R.string.production_package_sheet_scope), style = MaterialTheme.typography.labelLarge, modifier = Modifier.padding(top = 6.dp))
                Text(pack.umfang)
                if (pack.hinweis.isNotEmpty()) Text(pack.hinweis, style = MaterialTheme.typography.bodySmall)
            }
            if (onSelect != null) {
                BrandActionButton("Anfragen", onClick = onSelect, accent = MaterialTheme.colorScheme.primary, modifier = Modifier.fillMaxWidth())
            }
        }
    }
}
