package com.nash.skyos.ui.component

import android.net.Uri
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.text.input.KeyboardType
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.layout.heightIn
import androidx.compose.ui.Alignment
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import coil3.compose.AsyncImage
import com.nash.skyos.data.MerchMaintenanceCategory
import com.nash.skyos.model.catalog.MerchCategoryInput
import com.nash.skyos.model.catalog.CategoryReferenceSummary
import java.util.UUID
import com.nash.skyos.ui.model.CatalogEditorAttempt
import com.nash.skyos.ui.model.CatalogImageDraftCheckpoint
import androidx.compose.ui.res.stringResource
import com.nash.skyos.R

/** Only a confirmed save callback closes the editor; never infer success from busy=false. */
@Composable
fun MerchCategoryMaintenance(categories: List<MerchMaintenanceCategory>, busy: Boolean, feedback: String?,
    onSave: (MerchMaintenanceCategory, Boolean, () -> Unit) -> Unit,
    references: (String) -> CategoryReferenceSummary,
    onUpload: (String, Uri, (String) -> Unit) -> Unit) {
    var expanded by rememberSaveable { mutableStateOf(false) }
    var selected by remember { mutableStateOf<MerchMaintenanceCategory?>(null) }
    var creating by remember { mutableStateOf(false) }
    var name by remember { mutableStateOf("") }
    var subtitle by remember { mutableStateOf("") }
    var image by remember { mutableStateOf("") }
    var slug by remember { mutableStateOf("") }
    var order by remember { mutableStateOf("0") }
    var visible by remember { mutableStateOf(false) }
    var confirmDiscard by remember { mutableStateOf(false) }
    var pendingHide by remember { mutableStateOf<MerchMaintenanceCategory?>(null) }
    var pickedFor by remember { mutableStateOf<String?>(null) }
    var editorToken by remember { mutableStateOf(UUID.randomUUID().toString()) }
    var pickedCheckpoint by remember { mutableStateOf<CatalogImageDraftCheckpoint?>(null) }
    val focus = LocalFocusManager.current
    val keyboard = LocalSoftwareKeyboardController.current
    fun endEditing() { focus.clearFocus(force = true); keyboard?.hide() }
    val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        val id = pickedFor; pickedFor = null
        val checkpoint = pickedCheckpoint; pickedCheckpoint = null
        if (uri != null && id != null && selected?.id == id && checkpoint != null && checkpoint.attempt == CatalogEditorAttempt(id, editorToken)) {
            onUpload(id, uri) { url ->
                if (selected?.id == id && checkpoint.canApply(CatalogEditorAttempt(id, editorToken), image)) image = url
            }
        }
    }
    val dirty = selected?.let { it.name != name || it.subtitle != subtitle || it.imageURL != image || it.slug != slug ||
        it.sortOrder.toString() != order || it.visible != visible } == true
    fun open(category: MerchMaintenanceCategory, isNew: Boolean) {
        editorToken = UUID.randomUUID().toString()
        pendingHide = null; selected = category; creating = isNew; name = category.name; subtitle = category.subtitle
        image = category.imageURL; slug = category.slug; order = category.sortOrder.toString(); visible = category.visible
    }
    VideoDisclosureSection("Kategorien pflegen · ${categories.size}", expanded, { expanded = !expanded }) {
        Column {
            TextButton(onClick = { open(MerchMaintenanceCategory(UUID.randomUUID().toString(), "", false), true) }, enabled = !busy) { Text(stringResource(R.string.merch_category_maintenance_create_category)) }
            categories.forEach { category -> TextButton(onClick = { open(category, false) }, enabled = !busy, modifier = Modifier.fillMaxWidth()) {
                Text("${category.sortOrder} · ${category.name}" + if (!category.visible) " · ausgeblendet" else "")
            } }
        }
    }
    selected?.let { original ->
        val summary = references(original.id)
        fun currentDraft() = original.copy(name = name, subtitle = subtitle, imageURL = image, slug = slug,
            sortOrder = order.toIntOrNull() ?: -1, visible = visible)
        fun persist(value: MerchMaintenanceCategory) {
            if (busy || !summary.complete || selected?.id != original.id || value != currentDraft()) return
            val submittedToken = editorToken
            onSave(value, creating) { if (selected?.id == original.id) {
                if (editorToken == submittedToken) selected = null
            } }
        }
        fun dismiss() { if (!busy) { if (dirty) confirmDiscard = true else selected = null } }
        val slugValue = runCatching { MerchCategoryInput.slug(slug, name, original.id) }
        Dialog(onDismissRequest = { dismiss() }, properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false, dismissOnBackPress = !busy)) {
            Surface(Modifier.fillMaxSize()) {
                Column(Modifier.fillMaxSize().skydownAtmosphereBackground(world = SkydownAtmosphereWorld.Shop).safeDrawingPadding().imePadding()
                    .verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    TextButton(onClick = { dismiss() }, enabled = !busy) { Text(stringResource(R.string.video_action_cancel)) }
                    SkydownCinemaHorizon(world = SkydownAtmosphereWorld.Shop)
                    SkydownWorkspaceHeader(section = "Shop · Kategorien", title = if (creating) "Neue Kategorie" else "Kategorie bearbeiten",
                        message = "Name, Bild und Reihenfolge gestalten deinen Katalog. Sichtbarkeit vor dem Speichern prüfen.", world = SkydownAtmosphereWorld.Shop)
                    SkydownPremiumTextField(name, { name = it }, label = "Name", enabled = !busy, modifier = Modifier.fillMaxWidth())
                    SkydownPremiumTextField(slug, { slug = it }, label = "Kurzkennung (Slug)", enabled = !busy,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Ascii), modifier = Modifier.fillMaxWidth())
                    Text("Beim Speichern: ${slugValue.getOrElse { it.localizedMessage ?: "Kurzkennung prüfen" }}", style = MaterialTheme.typography.bodySmall)
                    SkydownPremiumTextField(subtitle, { subtitle = it }, label = "Untertitel", enabled = !busy, singleLine = false, minLines = 2, modifier = Modifier.fillMaxWidth())
                    if (image.isNotBlank()) AsyncImage(image, "Kategoriebild-Entwurf",
                        modifier = Modifier.fillMaxWidth().height(180.dp).clip(RoundedCornerShape(10.dp)))
                    TextButton(onClick = { endEditing(); pickedFor = original.id
                        pickedCheckpoint = CatalogImageDraftCheckpoint(CatalogEditorAttempt(original.id, editorToken), image)
                        picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }, enabled = !busy) { Text(stringResource(R.string.merch_category_maintenance_choose_category_image)) }
                    Text(stringResource(R.string.merch_category_maintenance_the_upload_starts_immediately), style = MaterialTheme.typography.bodySmall)
                    SkydownPremiumTextField(image, { image = it }, label = "HTTPS-Bildadresse", enabled = !busy, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Uri), modifier = Modifier.fillMaxWidth())
                    SkydownPremiumTextField(order, { order = it }, label = "Sortierung · kleinere Zahl zuerst", enabled = !busy,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number, imeAction = ImeAction.Done),
                        keyboardActions = KeyboardActions(onDone = { endEditing() }), modifier = Modifier.fillMaxWidth())
                    Row(Modifier.fillMaxWidth().heightIn(min = 48.dp).toggleable(value = visible,
                        enabled = !busy && summary.complete, role = Role.Switch, onValueChange = { visible = it }),
                        verticalAlignment = Alignment.CenterVertically) {
                        Text(stringResource(R.string.merch_category_maintenance_visible_in_the_app), Modifier.weight(1f))
                        Switch(visible, onCheckedChange = null, enabled = !busy && summary.complete,
                            modifier = Modifier.clearAndSetSemantics {})
                    }
                    Text(summary.message, style = MaterialTheme.typography.bodySmall)
                    Text(CategoryReferenceSummary.deletionBlocked, style = MaterialTheme.typography.bodySmall)
                    feedback?.let { SkydownPremiumStatePanel(title = "Letzte Rückmeldung", body = it) }
                    if (busy) SkydownPremiumStatePanel(title = "Serverabgleich läuft", body = "Bitte auf die Bestätigung warten.", loading = true)
                    if (dirty && !busy) SkydownPremiumStatePanel(title = "Kategorieentwurf geändert", body = "Noch nicht gespeichert. Ein Upload allein veröffentlicht keine Kategorie.", tone = SkydownFeedbackTone.Warning)
                    BrandActionButton("Kategorie speichern", {
                        endEditing()
                        val submitted = currentDraft()
                        if (CategoryReferenceSummary.needsHideConfirmation(original.visible, visible)) pendingHide = submitted else persist(submitted)
                    }, MaterialTheme.colorScheme.primary, enabled = !busy && summary.complete && name.isNotBlank() && slugValue.isSuccess &&
                        (order.toIntOrNull() ?: -1) in 0..100000 && (dirty || creating), modifier = Modifier.fillMaxWidth())
                }
            }
            pendingHide?.let { submitted -> AlertDialog(onDismissRequest = { pendingHide = null },
                title = { Text(stringResource(R.string.merch_category_maintenance_hide_category_with_its)) },
                text = { Text("Zugeordnete Pieces verschwinden aus dem Kundenshop. Produkte, Zuordnungen und Bestellungen werden nicht gelöscht. " + summary.message) },
                confirmButton = { TextButton(onClick = { pendingHide = null; persist(submitted) }, enabled = !busy && summary.complete) { Text(stringResource(R.string.merch_category_maintenance_hide_category)) } },
                dismissButton = { TextButton(onClick = { pendingHide = null }) { Text(stringResource(R.string.project_draft_keep)) } }) }
            if (confirmDiscard) AlertDialog(onDismissRequest = { confirmDiscard = false }, title = { Text(stringResource(R.string.merch_category_maintenance_discard_changes)) },
                text = { Text(stringResource(R.string.merch_category_maintenance_images_already_uploaded_are)) },
                confirmButton = { TextButton(onClick = { confirmDiscard = false; selected = null }) { Text(stringResource(R.string.settings_membership_ops_reject)) } },
                dismissButton = { TextButton(onClick = { confirmDiscard = false }) { Text(stringResource(R.string.project_draft_keep)) } })
        }
    }
}
