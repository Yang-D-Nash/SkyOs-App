package com.nash.skyos.ui.model

import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Test

/** The same UTF-8 vectors are consumed by the Swift runner. No native media or backend access. */
class VideoCatalogAliasFixtureTest {
    @Test fun commonQueriesAndStableOptionsExecuteTheActualProductionPolicies() {
        val relative = "scripts/tests/fixtures/video-catalog-alias-search.json"
        val file = listOf(File(relative), File("../$relative")).firstOrNull(File::isFile)
            ?: error("Shared video-catalog fixtures missing")
        val fixture = Json.parseToJsonElement(file.readText()).jsonObject
        assertEquals("1", fixture.getValue("schemaVersion").jsonPrimitive.content)
        assertEquals(9, fixture.getValue("scenarios").jsonArray.size)
        for (rawScenario in fixture.getValue("scenarios").jsonArray) {
            val scenario = rawScenario.jsonObject
            val scenarioID = scenario.string("id")
            val pages = scenario.getValue("pages").jsonArray.map { rawPage ->
                val page = rawPage.jsonObject
                ArtistPageUi(page.string("id"), ArtistPageBrand.Zweizwei, page.string("name"),
                    catalogArtistNames = page.strings("aliases"))
            }
            val index = VideoCatalogArtistIndex(pages)
            val videos = scenario.getValue("videos").jsonArray.map { video(it.jsonObject) }
            val beforeVideos = videos.toList()
            val beforePages = pages.toList()
            for (rawCase in scenario.getValue("cases").jsonArray) {
                val case = rawCase.jsonObject
                val query = case.getValue("query").jsonObject
                val actual = VideoCatalogQuery(query.string("text"), query.string("channel"), query.string("format"),
                    query.string("category"), query.string("artist"), query.string("songID"), query.string("artistPageID"))
                    .results(videos, index).map { it.id }
                assertEquals("$scenarioID/${case.string("id")}", case.strings("expected"), actual)
            }
            for (rawSelection in scenario["selections"]?.jsonArray.orEmpty()) {
                val selection = rawSelection.jsonObject
                val context = "$scenarioID/${selection.string("id")}"
                val selectedID = index.selectionID(selection.string("artist"), selection.string("pageID"))
                val choices = index.options(videos.flatMap { VideoCatalogQuery.labels(it) }, selection.string("artist"), selection.string("pageID"))
                assertEquals(context, selection.string("expectedID"), selectedID)
                assertEquals(context, selection.string("expectedTitle"), choices.single { it.id == selectedID }.title)
                selection["expectedOptions"]?.jsonArray?.let { expected ->
                    assertEquals(context, expected.map { it.jsonObject.string("id") to it.jsonObject.string("title") }.toSet(),
                        choices.map { it.id to it.title }.toSet())
                }
            }
            assertEquals(scenarioID, beforeVideos, videos)
            assertEquals(scenarioID, beforePages, pages)
        }
    }

    private fun video(data: JsonObject) = VideoHubItem(data.string("id"), data.string("title"), data.string("project"),
        "", "", data.string("notes"), "", "", "", "", "", true, false, createdAtMillis = 1,
        catalogSongTitle = data.string("songTitle"), catalogSongId = data.string("songID"), catalogArtists = data.strings("credits"),
        catalogFormat = data.string("format"), catalogChannel = data.string("channel"), catalogCategory = data.string("category"))

    private fun JsonObject.string(key: String): String = this[key]?.jsonPrimitive?.content.orEmpty()
    private fun JsonObject.strings(key: String): List<String> = this[key]?.jsonArray?.map { it.jsonPrimitive.content }.orEmpty()
}
