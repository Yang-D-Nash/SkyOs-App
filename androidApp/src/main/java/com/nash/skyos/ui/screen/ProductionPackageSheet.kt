package com.nash.skyos.ui.screen

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.unit.dp
import com.google.firebase.auth.FirebaseAuth
import com.nash.skyos.R
import com.nash.skyos.ui.model.ProductionPackage
import com.nash.skyos.ui.model.ProductionPackageCatalog
import com.nash.skyos.ui.viewmodel.ProductionPackageRequestState
import kotlinx.coroutines.launch
import org.json.JSONObject

private val packageNavy = Color(0xFF07131F)
private val packageSteel = Color(0xFF102332)
private val packageIce = Color(0xFFE8F2FC)
private val packageAccent = Color(0xFF8CB5D4)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ProductionPackageSheet(onDismiss: () -> Unit) {
    val context = LocalContext.current
    val catalog = remember(context) {
        runCatching {
            context.assets.open("production-packages.json").bufferedReader().use {
                ProductionPackageCatalog(JSONObject(it.readText()))
            }
        }.getOrNull()
    }
    val auth = remember { FirebaseAuth.getInstance() }
    val state = remember { ProductionPackageRequestState() }
    val scope = rememberCoroutineScope()
    var account by remember { mutableStateOf(auth.currentUser?.uid) }
    var remote by remember { mutableStateOf<Boolean?>(null) }
    var selected by remember { mutableStateOf<ProductionPackage?>(null) }
    var fields by remember { mutableStateOf(mapOf<String, String>()) }
    var review by remember { mutableStateOf(false) }
    var conditions by remember { mutableStateOf(false) }
    fun reset() {
        selected = null
        fields = emptyMap()
        review = false
        state.reset()
    }
    DisposableEffect(auth) {
        val observer = FirebaseAuth.AuthStateListener {
            val uid = it.currentUser?.uid
            if (account != uid) {
                account = uid
                reset()
            }
        }
        auth.addAuthStateListener(observer)
        onDispose { auth.removeAuthStateListener(observer); state.reset() }
    }
    val keys = listOf("project", "deliverables", "date") +
        if (remote == true) listOf("rawMinutes", "cameraCount") else listOf("location", "participants")
    val labels = catalog?.labels(remote == true).orEmpty()
    val chosen = selected
    val values = fields.mapValues { it.value.trim() }
    ModalBottomSheet(onDismissRequest = onDismiss, containerColor = packageNavy, contentColor = packageIce) {
        MaterialTheme(colorScheme = darkColorScheme(primary = packageAccent, surface = packageNavy, onSurface = packageIce)) {
            LazyColumn(
                modifier = Modifier.fillMaxWidth().background(packageNavy).imePadding(),
                contentPadding = PaddingValues(20.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp),
            ) {
                item { Text("Filmproduktion", style = MaterialTheme.typography.headlineLarge, fontFamily = FontFamily.Serif) }
                if (catalog == null) {
                    item { Text("Paketkatalog konnte nicht geladen werden.") }
                } else if (state.receipt != null) {
                    item {
                        Text("Anfrage gesendet", style = MaterialTheme.typography.titleLarge)
                        Text("SKYDOWN bestätigt Umfang, Termin und Endpreis, bevor du verbindlich annimmst.")
                        Text(state.receipt.orEmpty(), style = MaterialTheme.typography.labelSmall)
                        TextButton(onClick = { reset() }) { Text("Zur Paketübersicht") }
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
                                OutlinedTextField(
                                    value = fields[key].orEmpty(),
                                    onValueChange = { fields = fields + (key to it) },
                                    label = { Text(label) },
                                    keyboardOptions = KeyboardOptions(keyboardType =
                                        if (key in listOf("rawMinutes", "cameraCount")) KeyboardType.Number else KeyboardType.Text),
                                    modifier = Modifier.fillMaxWidth(),
                                )
                            }
                        }
                    }
                    item {
                        if (review) {
                            Text(catalog.notice, style = MaterialTheme.typography.bodySmall)
                            Button(
                                enabled = !state.sending,
                                onClick = { scope.launch { state.send(chosen.id, catalog.version, values, account) } },
                            ) { Text("Unverbindlich anfragen") }
                            if (state.sending) Text("Anfrage wird gesendet")
                            state.error?.let { Text(it) }
                            TextButton(enabled = !state.sending, onClick = { review = false }) { Text("Angaben ändern") }
                        } else {
                            Button(
                                enabled = keys.size == labels.size && keys.all { !values[it].isNullOrEmpty() },
                                onClick = { review = true },
                            ) { Text("Angaben prüfen") }
                            TextButton(onClick = { reset() }) { Text("Zur Paketübersicht") }
                        }
                    }
                } else {
                    item {
                        listOf(false, true).forEach { value ->
                            FilterChip(
                                selected = remote == value,
                                onClick = { remote = value; conditions = false },
                                label = { Text(if (value) "Schnitt & Grading auf Distanz" else "Dreh vor Ort") },
                            )
                            Text(if (value) "Ich habe schon Material." else "Ich brauche jemanden, der filmt.")
                        }
                        Text(catalog.notice, modifier = Modifier.padding(top = 12.dp))
                    }
                    remote?.let { route ->
                        catalog.groups.filter { it.route == if (route) "Auf Distanz" else "Vor Ort" }.forEach { group ->
                            item { Text(group.name, style = MaterialTheme.typography.titleLarge) }
                            group.packages.forEach { pack ->
                                item(pack.id) {
                                    ProductionPackageCard(pack)
                                    OutlinedButton(onClick = { state.reset(); selected = pack }) { Text("Paket auswählen") }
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
}

@Composable
private fun ProductionPackageCard(pack: ProductionPackage) {
    Card(colors = CardDefaults.cardColors(containerColor = packageSteel, contentColor = packageIce)) {
        Column(Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(7.dp)) {
            Text(pack.name, style = MaterialTheme.typography.titleLarge, fontFamily = FontFamily.Serif)
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                if (pack.ab) Text("ab", fontStyle = FontStyle.Italic)
                Text(pack.amount, style = MaterialTheme.typography.titleMedium, fontFamily = FontFamily.Serif)
            }
            if (pack.steuer.isNotEmpty()) Text(pack.steuer, color = packageAccent)
            Text("Du bekommst", style = MaterialTheme.typography.labelLarge)
            Text(pack.lieferung)
            Text("Umfang", style = MaterialTheme.typography.labelLarge)
            Text(pack.umfang)
            val corrections = if (pack.korrekturen == "–") "wird im konkreten Angebot festgelegt" else pack.korrekturen
            Text("Korrekturen: $corrections")
            if (pack.hinweis.isNotEmpty()) Text(pack.hinweis, style = MaterialTheme.typography.bodySmall)
        }
    }
}
