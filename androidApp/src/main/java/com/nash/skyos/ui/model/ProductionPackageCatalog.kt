package com.nash.skyos.ui.model

import org.json.JSONObject
import java.text.NumberFormat
import java.util.Locale

internal data class ProductionPackage(
    val id: String,
    val name: String,
    val ab: Boolean,
    val preis: Int?,
    val steuer: String,
    val umfang: String,
    val lieferung: String,
    val korrekturen: String,
    val hinweis: String,
) {
    val amount: String get() = preis?.let { NumberFormat.getIntegerInstance(Locale.GERMANY).format(it) + " €" }
        ?: "Preis auf Anfrage"
}

internal data class ProductionPackageGroup(val route: String, val name: String, val packages: List<ProductionPackage>)

private val inquiryLimits = mapOf(
    "project" to 1200, "deliverables" to 600, "date" to 120, "location" to 200,
    "participants" to 300, "rawMinutes" to 5, "cameraCount" to 2,
)
private val positiveCount = Regex("[1-9][0-9]*")

internal fun packageInquiryFieldError(key: String, value: String): String? = when {
    value.isEmpty() -> "Bitte ausfüllen."
    value.length > (inquiryLimits[key] ?: 0) || '\u0000' in value ->
        "Bitte kürzer eingeben und Sondersteuerzeichen entfernen."
    key in setOf("rawMinutes", "cameraCount") && !positiveCount.matches(value) ->
        "Bitte eine ganze Zahl größer als null eingeben."
    else -> null
}

internal class ProductionPackageCatalog(json: JSONObject) {
    val version: String = json.getString("stand")
    val notice: String = json.getString("hinweis")
    private val request = json.getJSONObject("anfrage")
    val groups = json.getJSONArray("bereiche").let { groups ->
        List(groups.length()) {
            val group = groups.getJSONObject(it)
            val items = group.getJSONArray("pakete")
            ProductionPackageGroup(group.getString("bereich"), group.getString("gruppe"), List(items.length()) { index ->
                val item = items.getJSONObject(index)
                ProductionPackage(
                    item.getString("id"), item.getString("name"), item.getBoolean("ab"),
                    if (item.isNull("preis")) null else item.getInt("preis"), item.getString("steuer"),
                    item.getString("umfang"), item.getString("lieferung"), item.getString("korrekturen"),
                    item.getString("hinweis"),
                )
            })
        }
    }
    val conditions = json.getJSONArray("inJedemPaket").let { items ->
        List(items.length()) { items.getJSONObject(it).let { item -> item.getString("titel") to item.getString("text") } }
    }
    fun labels(remote: Boolean): List<String> = listOf("immer", if (remote) "aufDistanz" else "vorOrt").flatMap {
        request.getJSONArray(it).let { items -> List(items.length()) { index -> items.getString(index) } }
    }
}
