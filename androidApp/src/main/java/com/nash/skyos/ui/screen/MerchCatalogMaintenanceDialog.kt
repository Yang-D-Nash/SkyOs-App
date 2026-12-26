package com.nash.skyos.ui.screen
import com.nash.skyos.ui.component.SkydownWorkspaceHeader
import com.nash.skyos.ui.component.SkydownCinemaHorizon
import com.nash.skyos.ui.component.BrandActionButton
import com.nash.skyos.ui.component.SkydownPremiumTextField
import com.nash.skyos.ui.component.SkydownPremiumStatePanel
import com.nash.skyos.ui.component.SkydownFeedbackTone
import com.nash.skyos.ui.component.skydownAtmosphereBackground
import com.nash.skyos.ui.component.skydownPressable
import com.nash.skyos.ui.component.SkydownAtmosphereWorld

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.ui.platform.LocalContext

import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedCard
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.ViewModelStore
import androidx.lifecycle.ViewModelStoreOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.nash.skyos.ui.viewmodel.MerchCatalogMaintenanceViewModel
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

@Composable
fun MerchCatalogMaintenanceDialog(onClose: () -> Unit) {
    val owner = remember { object : ViewModelStoreOwner { override val viewModelStore = ViewModelStore() } }
    DisposableEffect(owner) { onDispose { owner.viewModelStore.clear() } }
    val model: MerchCatalogMaintenanceViewModel = viewModel(viewModelStoreOwner = owner)
    val state by model.state.collectAsStateWithLifecycle()
    val resolver = LocalContext.current.applicationContext.contentResolver
    var pendingImageOption by rememberSaveable { mutableStateOf<String?>(null) }
    var pendingImageProduct by rememberSaveable { mutableStateOf<String?>(null) }
    val imagePicker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        val target = pendingImageOption
        val product = pendingImageProduct
        pendingImageOption = null
        pendingImageProduct = null
        if (uri != null && product != null) {
            if (target != null) model.uploadVariantImage(product, target, uri, resolver)
            else model.uploadProductImage(product, uri, resolver)
        }
    }
    var query by rememberSaveable { mutableStateOf("") }
    var page by rememberSaveable { mutableIntStateOf(0) }
    var confirmClose by remember { mutableStateOf(false) }
    var returnsToCatalog by remember { mutableStateOf(false) }
    var confirmArchive by remember { mutableStateOf(false) }
    var pricingProduct by remember { mutableStateOf<String?>(null) }
    val dirty = state.editing?.let { it.name != state.name || it.description != state.description ||
        it.options != state.options || it.categoryId != state.categoryId || it.productImages != state.productImages ||
            it.coverImage != state.coverImage || it.sizeGuide != state.sizeGuide } == true
    val close = { returnsToCatalog = false; if (dirty) confirmClose = true else onClose() }
    if (confirmArchive && !state.invalidated) AlertDialog(onDismissRequest = { if (!state.busy) confirmArchive = false },
        title = { Text(stringResource(R.string.merch_catalog_maintenance_dialog_archive_piece)) },
        text = { Text(stringResource(R.string.merch_catalog_maintenance_dialog_the_piece_is_hidden)) },
        confirmButton = { TextButton(onClick = { confirmArchive = false; model.archive() }, enabled = !state.busy) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_archive)) } },
        dismissButton = { TextButton(onClick = { confirmArchive = false }, enabled = !state.busy) { Text(stringResource(R.string.video_action_cancel)) } })
    if (confirmClose) AlertDialog(onDismissRequest = { confirmClose = false },
        title = { Text(stringResource(R.string.merch_category_maintenance_discard_changes)) }, text = { Text(stringResource(R.string.merch_catalog_maintenance_dialog_unsaved_texts_will_be)) },
        confirmButton = { TextButton(onClick = {
            confirmClose = false
            if (returnsToCatalog) model.edit(null) else onClose()
        }) { Text(stringResource(R.string.settings_membership_ops_reject)) } },
        dismissButton = { TextButton(onClick = { confirmClose = false }) { Text(stringResource(R.string.project_draft_keep)) } })
    Dialog(onDismissRequest = { if (!state.busy) close() }, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(Modifier.fillMaxSize()) {
            LazyColumn(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Shop).safeDrawingPadding().padding(20.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                item {
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                        TextButton(onClick = close, enabled = !state.busy) { Text(stringResource(R.string.auth_close)) }
                    }
                    SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)
                    SkydownWorkspaceHeader(section = "Shop · Verwaltung",
                        title = if (state.editing == null) "Katalogpflege" else "Piece bearbeiten",
                        message = if (state.editing == null) "Pieces, Bilder und Zuordnungen gezielt bearbeiten. Prüfe deinen Entwurf vor dem Speichern."
                            else "Texte, Bilder und Varianten vorbereiten. Prüfe Preise und Verkaufsfreigaben bewusst vor dem Speichern.",
                        world = SkydownAtmosphereWorld.Shop)
                    if (state.busy) LinearProgressIndicator(Modifier.fillMaxWidth())
                    state.message?.let { SkydownPremiumStatePanel(title = "Letzte Rückmeldung zur Katalogpflege", body = it) }
                    if (dirty && !state.busy) SkydownPremiumStatePanel(title = "Entwurf geändert",
                        body = "Deine Änderungen sind noch nicht gespeichert. Bereits gestartete Bilduploads sind davon getrennt.", tone = SkydownFeedbackTone.Warning)
                }
                if (!state.invalidated && state.editing != null) {
                    item {
                        BrandActionButton("Preise & private Kosten bearbeiten", { pricingProduct = state.editing?.id }, MaterialTheme.colorScheme.primary,
                            enabled = !state.busy && !dirty, filled = false, maxLines = 1, modifier = Modifier.fillMaxWidth())
                        if (dirty) Text(stringResource(R.string.merch_catalog_maintenance_dialog_save_or_discard_the), style = MaterialTheme.typography.bodySmall)
                        SkydownPremiumTextField(state.name, { model.text(it, state.description) }, label = "Name",
                            enabled = !state.busy, modifier = Modifier.fillMaxWidth())
                        SkydownPremiumTextField(state.description, { model.text(state.name, it) }, label = stringResource(R.string.merch_draft_creation_description),
                            enabled = !state.busy, singleLine = false, minLines = 3, modifier = Modifier.fillMaxWidth())
                        // Gleiche Regel wie vorher: ausgeblendete Kategorien nicht für ein sichtbares Piece (nur die aktuelle bleibt sichtbar).
                        com.nash.skyos.ui.component.SkydownEditorChoiceField("Kategorie", state.categoryId,
                            listOf("" to "Keine Zuordnung") + state.categories
                                .filter { it.visible || state.editing?.visible != true || it.id == state.categoryId }
                                .map { it.id to (it.name + if (!it.visible) " · ausgeblendet" else "") },
                            enabled = !state.busy && !state.invalidated, onChange = model::category)
                        BrandActionButton("Änderungen speichern", model::save, MaterialTheme.colorScheme.primary,
                            enabled = !state.busy && dirty && state.name.isNotBlank() && state.sizeGuide?.isValid != false, modifier = Modifier.fillMaxWidth())
                        if (state.editing?.archived == false) BrandActionButton("Piece archivieren", { confirmArchive = true },
                            MaterialTheme.colorScheme.error, enabled = !state.busy && !dirty, filled = false, maxLines = 1, modifier = Modifier.fillMaxWidth())
                        TextButton(onClick = {
                            returnsToCatalog = true
                            if (dirty) confirmClose = true else model.edit(null)
                        }, enabled = !state.busy) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_back_to_inventory)) }
                    }
                    item {
                        com.nash.skyos.ui.component.MerchSizeGuideMaintenance(state.sizeGuide, state.busy, model::sizeGuide,
                            onReset = if (state.sizeGuide != state.editing?.sizeGuide) model::resetSizeGuide else null)
                    }
                    item {
                        Text(stringResource(R.string.merch_catalog_maintenance_dialog_product_gallery), style = MaterialTheme.typography.titleLarge)
                        Text(stringResource(R.string.merch_catalog_maintenance_dialog_the_first_image_leads))
                        if (state.coverImage.isNotBlank()) {
                            Text(stringResource(R.string.merch_catalog_maintenance_dialog_separate_cover_image_active))
                            coil3.compose.AsyncImage(model = state.coverImage, contentDescription = stringResource(R.string.shop_admin_cover_image),
                                modifier = Modifier.fillMaxWidth().height(160.dp))
                            TextButton(onClick = { model.cover("") }, enabled = !state.busy) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_use_first_gallery_image)) }
                        }
                        TextButton(onClick = {
                            pendingImageProduct = state.editing?.id
                            pendingImageOption = null
                            imagePicker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                        }, enabled = !state.busy && state.productImages.size < 8) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_add_product_image)) }
                    }
                    items(state.productImages.indices.toList(), key = { "product-image-$it" }) { index ->
                            coil3.compose.AsyncImage(model = state.productImages[index], contentDescription = stringResource(R.string.shop_admin_product_image, index + 1),
                            modifier = Modifier.fillMaxWidth().height(160.dp), contentScale = androidx.compose.ui.layout.ContentScale.Fit)
                        Column {
                            TextButton(onClick = { model.cover(state.productImages[index]) }, enabled = !state.busy) {
                                Text(if (state.coverImage == state.productImages[index]) "Titelbild aktiv" else "Als Titelbild")
                            }
                            TextButton(onClick = {
                                val images = state.productImages.toMutableList()
                                val previous = images[index - 1]; images[index - 1] = images[index]; images[index] = previous
                                model.images(images)
                            }, enabled = !state.busy && index > 0) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_move_to_front)) }
                            TextButton(onClick = { model.images(state.productImages.filterIndexed { position, _ -> position != index }) },
                                enabled = !state.busy) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_remove_assignment)) }
                        }
                    }
                    item {
                        Text(stringResource(R.string.merch_catalog_maintenance_dialog_variants), style = MaterialTheme.typography.titleLarge)
                        Text(stringResource(R.string.merch_catalog_maintenance_dialog_expand_a_variant_to))
                        var newColor by rememberSaveable(state.editing?.id) { mutableStateOf("") }
                        var newSize by rememberSaveable(state.editing?.id) { mutableStateOf("") }
                        var showVariantCreation by rememberSaveable(state.editing?.id) { mutableStateOf(false) }
                        TextButton(onClick = { showVariantCreation = !showVariantCreation }) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_prepare_another_variant)) }
                        if (showVariantCreation) {
                            OutlinedTextField(newColor, { newColor = it }, label = { Text(stringResource(R.string.shop_selection_color)) },
                                enabled = !state.busy, modifier = Modifier.fillMaxWidth())
                            OutlinedTextField(newSize, { newSize = it }, label = { Text(stringResource(R.string.shop_selection_size)) },
                                enabled = !state.busy, modifier = Modifier.fillMaxWidth())
                            Text(stringResource(R.string.merch_catalog_maintenance_dialog_only_the_entered_combination))
                            TextButton(onClick = { model.addOption(newColor, newSize) },
                                enabled = !state.busy && newSize.isNotBlank() && state.options.size < 200) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_add_to_draft)) }
                        }
                    }
                    items(state.options, key = { it.id }) { option ->
                        var expanded by rememberSaveable(state.editing?.id, option.id) { mutableStateOf(false) }
                        OutlinedCard(Modifier.fillMaxWidth()) {
                            Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                                TextButton(onClick = { expanded = !expanded }) {
                                    Text("${option.color} · ${option.size} · ${option.images.size} Bilder ${if (expanded) "−" else "+"}")
                                }
                                if (expanded) {
                                    if (state.editing?.options?.none { it.id == option.id } == true) {
                                        Text(stringResource(R.string.merch_catalog_maintenance_dialog_new_variant_price_missing))
                                        TextButton(onClick = { model.removeUnsavedOption(option.id) }, enabled = !state.busy) {
                                            Text(stringResource(R.string.merch_catalog_maintenance_dialog_remove_unsaved_variant))
                                        }
                                    }
                                    OutlinedTextField(option.color, { model.option(option.copy(color = it)) },
                                        label = { Text(stringResource(R.string.shop_selection_color)) }, enabled = !state.busy, modifier = Modifier.fillMaxWidth())
                                    OutlinedTextField(option.size, { model.option(option.copy(size = it)) },
                                        label = { Text(stringResource(R.string.shop_selection_size)) }, enabled = !state.busy, modifier = Modifier.fillMaxWidth())
                                    OutlinedTextField(option.sku, { model.option(option.copy(sku = it)) },
                                        label = { Text("SKU") }, enabled = !state.busy, modifier = Modifier.fillMaxWidth())
                                    OutlinedTextField(option.images.joinToString("\n"), { value ->
                                        model.option(option.copy(images = value.split('\n').map(String::trim)))
                                    }, label = { Text(stringResource(R.string.merch_catalog_maintenance_dialog_https_image_addresses_one)) },
                                        enabled = !state.busy, minLines = 2, modifier = Modifier.fillMaxWidth())
                                    TextButton(onClick = {
                                        pendingImageOption = option.id
                                        pendingImageProduct = state.editing?.id
                                        imagePicker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                                    }, enabled = !state.busy && option.images.filter(String::isNotBlank).size < 8) {
                                        Text(stringResource(R.string.merch_catalog_maintenance_dialog_add_image_from_library))
                                    }
                                    option.images.filter(String::isNotBlank).forEachIndexed { index, image ->
                                        coil3.compose.AsyncImage(model = image, contentDescription = stringResource(R.string.shop_admin_variant_image, index + 1),
                                            modifier = Modifier.fillMaxWidth().height(160.dp),
                                            contentScale = androidx.compose.ui.layout.ContentScale.Fit)
                                        Row {
                                            TextButton(onClick = {
                                                val images = option.images.filter(String::isNotBlank).toMutableList()
                                                val previous = images[index - 1]; images[index - 1] = images[index]; images[index] = previous
                                                model.option(option.copy(images = images))
                                            }, enabled = !state.busy && index > 0) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_move_to_front)) }
                                            TextButton(onClick = {
                                                model.option(option.copy(images = option.images.filter(String::isNotBlank)
                                                    .filterIndexed { position, _ -> position != index }))
                                            }, enabled = !state.busy) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_remove_assignment)) }
                                        }
                                    }
                                }
                            }
                        }
                    }
                } else if (!state.invalidated) {
                    item {
                        com.nash.skyos.ui.component.MerchDraftCreation(state.categories, state.busy,
                            state.message, model::createDraft)
                    }
                    item {
                        com.nash.skyos.ui.component.MerchCategoryMaintenance(state.categories, state.busy,
                            state.message, model::saveCategory, references = { id ->
                                com.nash.skyos.model.catalog.CategoryReferenceSummary(state.records.filter { it.categoryId == id }.map { it.name }, state.referencesReady)
                            }, onUpload = { id, uri, completed -> model.uploadCategoryImage(id, uri, resolver, completed) })
                    }
                    item {
                        OutlinedTextField(query, { query = it; page = 0 }, label = { Text(stringResource(R.string.merch_catalog_maintenance_dialog_search_piece_or_collection)) }, modifier = Modifier.fillMaxWidth())
                        TextButton(onClick = model::reload, enabled = !state.busy) { Text(stringResource(R.string.merch_catalog_maintenance_dialog_reload_server_inventory)) }
                    }
                    val results = state.records.filter { "${it.name} ${it.category}".contains(query, ignoreCase = true) }
                    val last = (results.size - 1).coerceAtLeast(0) / 6
                    val current = page.coerceIn(0, last)
                    items(results.drop(current * 6).take(6), key = { it.id }) { record ->
                        val interaction = remember { MutableInteractionSource() }
                        Column(
                            modifier = Modifier.fillMaxWidth()
                                .skydownPressable(interaction, enabled = !state.busy)
                                .clickable(
                                    interactionSource = interaction,
                                    indication = null,
                                    enabled = !state.busy,
                                    role = Role.Button,
                                    onClick = { model.edit(record) },
                                )
                                .padding(vertical = 12.dp),
                            verticalArrangement = Arrangement.spacedBy(6.dp),
                        ) {
                            Text(record.name, style = MaterialTheme.typography.titleMedium)
                            Text(stringResource(R.string.merch_catalog_maintenance_dialog_colors_variants_variant_images, record.colors, record.variants, record.images))
                            Text(
                                if (record.archived) "Archiviert" else if (record.visible) "Sichtbar" else "Entwurf",
                                style = MaterialTheme.typography.labelMedium,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                            )
                        }
                        HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                    }
                    item {
                        if (!state.busy && results.isEmpty()) Text(stringResource(R.string.merch_catalog_maintenance_dialog_no_pieces_found))
                        Row {
                            TextButton(onClick = { page = current - 1 }, enabled = current > 0) { Text(stringResource(R.string.video_cd_back)) }
                            Text("${current + 1} / ${last + 1}")
                            TextButton(onClick = { page = current + 1 }, enabled = current < last) { Text(stringResource(R.string.production_calculator_next)) }
                        }
                    }
                }
            }
        }
    }
    pricingProduct?.let { id -> MerchPriceEditorDialog(id) { saved -> pricingProduct = null; if (saved) model.reload() } }
}
