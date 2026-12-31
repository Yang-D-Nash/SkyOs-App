package com.nash.skyos.data

import android.content.Context
import com.nash.skyos.ui.model.ProductionPackage
import com.nash.skyos.ui.model.ProductionPackageCatalog
import com.nash.skyos.ui.model.ProductionPackageCopy
import godai.core.GuideIndex
import godai.core.GuideIndex.Fact
import org.json.JSONArray
import org.json.JSONObject
import java.text.Normalizer
import java.text.NumberFormat
import java.util.Locale

/** Bundled facts only. Cache per display language, never keep Context, account, prompts, or replies. */
internal object GodaiPublicGuide {
    private var cache: Pair<Locale, GuideIndex>? = null

    fun answer(context: Context, question: String, unavailable: String): String? {
        val locale = context.resources.configuration.locales[0]
        val guide = synchronized(this) {
            cache?.takeIf { it.first == locale }?.second ?: runCatching { load(context, locale, unavailable) }.getOrNull()
                ?.also { cache = locale to it }
        } ?: return unavailable
        return guide.answer(Normalizer.normalize(question, Normalizer.Form.NFKC))
    }

    private fun load(context: Context, locale: Locale, unavailable: String): GuideIndex {
        fun read(file: String) = context.assets.open(file).bufferedReader().use { JSONObject(it.readText()) }
        val works = read("godai-public-works.json")
        val films = works.getJSONArray("films").entries { film ->
            val title = film.getString("title")
            Fact(listOf(title) + film.getJSONArray("aliases").words(), title + " · " + film.getString("credits"))
        }
        val brand = works.getString("brand")
        val topics = works.getJSONArray("topics").entries { entry ->
            val label = entry.getString("label")
            val aliases = entry.getJSONArray("aliases").words()
            label to Fact(if (label == brand) aliases else listOf(label) + aliases, entry.getString("facts"))
        }.toMap()
        val shortcuts = mutableMapOf(
            "#skydown" to topics.getValue(brand).answer,
            "#films" to films.joinToString("\n\n") { it.answer },
            "#music_video" to unavailable, "#services" to unavailable, "#prices" to unavailable,
        )
        val sections = works.getJSONObject("sectionAliases").let { source ->
            source.keys().asSequence().associateWith { source.getJSONArray(it).words() }
        }
        val groups = mutableListOf<Fact>()
        val packages = mutableListOf<Fact>()
        val copy = runCatching { ProductionPackageCopy(read("production-package-copy.json"), locale) }.getOrNull()
        val catalog = runCatching { ProductionPackageCatalog(read("production-packages.json")) }.getOrNull()
        if (copy != null && catalog != null && copy.version == catalog.version) {
            val footer = "\n\n" + copy["notice"] + " · " + catalog.version
            val prices = mutableListOf<String>()
            val services = mutableListOf<String>()
            for (group in catalog.groups) {
                val id = group.packages.firstOrNull()?.id ?: continue
                val title = copy["group.$id"]
                services += "• $title"
                val details = group.packages.map { item ->
                    val key = "package.${item.id}"
                    val name = copy["$key.name"]
                    val headline = "$name · ${price(item, copy)}"
                    prices += headline
                    val text = listOf(headline, copy["$key.delivery"], copy["$key.scope"], copy["$key.note"])
                        .filter { it.isNotEmpty() }.joinToString("\n")
                    packages += Fact(listOf(name, item.name, item.id), text + footer)
                    text
                }
                val result = "$title\n\n" + details.joinToString("\n\n") + footer
                if (id == "mv-essentials") shortcuts["#music_video"] = result
                val aliases = works.getJSONObject("groupAliases").optJSONArray(id)?.words().orEmpty()
                groups += Fact(listOf(title, group.name) + aliases, result)
            }
            shortcuts["#prices"] = prices.joinToString("\n") + footer
            shortcuts["#services"] = copy["heroBody"] + "\n\n" + services.joinToString("\n")
        }
        return GuideIndex(shortcuts, sections, packages, groups, films, topics.values.toList(), unavailable)
    }

    private fun price(item: ProductionPackage, copy: ProductionPackageCopy): String {
        val amount = item.preis ?: return copy["onRequest"]
        val value = NumberFormat.getIntegerInstance(copy.locale).format(amount) + "\u00a0€"
        return (if (item.ab) copy["from"] + " " else "") + value + " " + copy[if (item.steuer == "brutto") "gross" else "net"]
    }

    private fun JSONArray.words() = List(length()) { getString(it) }
    private fun <T> JSONArray.entries(map: (JSONObject) -> T) = List(length()) { map(getJSONObject(it)) }
}
