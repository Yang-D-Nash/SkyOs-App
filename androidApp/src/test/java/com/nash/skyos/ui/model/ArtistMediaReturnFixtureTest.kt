package com.nash.skyos.ui.model

import com.nash.skyos.data.ArtistPageBrand
import com.nash.skyos.data.ArtistPageUi
import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Test

/** Shared policy vectors, not a native scroll/back-gesture/player claim. Source state is external and read-only. */
class ArtistMediaReturnFixtureTest {
    @Test fun commonHandoffsTargetsAndPreviewGatesUseTheProductionPolicies() {
        val path = "scripts/tests/fixtures/artist-media-return-flow.json"
        val file = listOf(File(path), File("../$path")).firstOrNull(File::isFile) ?: error("Shared fixture missing")
        val fixture = Json.parseToJsonElement(file.readText()).jsonObject
        val source = fixture.getValue("sourceState").toString()
        assertEquals(9, fixture.getValue("scenarios").jsonArray.size)
        for (rawScenario in fixture.getValue("scenarios").jsonArray) {
            val scenario = rawScenario.jsonObject
            var pages = pages(scenario)
            val state = ArtistMediaHandoffState()
            for (rawAction in scenario.getValue("actions").jsonArray) {
                val action = rawAction.jsonObject
                val accepted = when (action.string("kind")) {
                    "open" -> state.open(action.string("requestID"), action.string("sourceVideoID"), action.string("credit"), action.string("pageID"), pages)
                    "close" -> state.close(action.string("requestID"))
                    "pages" -> { pages = pages(action); null }
                    "reset" -> { state.reset(); null }
                    else -> error("Unknown fixture action")
                }
                val context = "${scenario.string("id")}/${action.string("kind")}/${action.string("requestID")}"
                action["expectedAccepted"]?.let { assertEquals(context, it.jsonPrimitive.boolean, accepted) }
                assertEquals(context, action.nullable("expectedActiveID"), state.active?.id)
                assertEquals(context, action.nullable("expectedTargetID"), state.target(pages)?.slug)
                assertEquals(context, action.nullable("expectedTargetName"), state.target(pages)?.artistName)
                assertEquals(source, fixture.getValue("sourceState").toString())
            }
        }
        assertEquals(5, fixture.getValue("previewGateCases").jsonArray.size)
        for (rawCase in fixture.getValue("previewGateCases").jsonArray) {
            val case = rawCase.jsonObject
            val gate = ArtistMediaPreviewGate()
            for (rawAction in case.getValue("actions").jsonArray) {
                val action = rawAction.jsonObject
                when (action.string("kind")) {
                    "begin" -> gate.begin(action.string("requestID"))
                    "end" -> gate.end(action.string("requestID"))
                    "reset" -> gate.reset()
                    else -> error("Unknown gate action")
                }
            }
            assertEquals(case.string("id"), case.nullable("expectedActiveID"), gate.activeID)
            assertEquals(case.string("id"), case.getValue("expectedAllows").jsonPrimitive.boolean,
                gate.allows(case.getValue("rootVisible").jsonPrimitive.boolean))
        }
    }

    private fun pages(data: JsonObject): List<ArtistPageUi> = data.getValue("pages").jsonArray.map { raw ->
        val page = raw.jsonObject
        ArtistPageUi(page.string("id"), ArtistPageBrand.Zweizwei, page.string("name"),
            catalogArtistNames = page.getValue("aliases").jsonArray.map { it.jsonPrimitive.content },
            isPlaceholder = page["placeholder"]?.jsonPrimitive?.boolean ?: false)
    }
    private fun JsonObject.string(key: String): String = this[key]?.jsonPrimitive?.content.orEmpty()
    private fun JsonObject.nullable(key: String): String? = this[key]?.takeUnless { it == JsonNull }?.jsonPrimitive?.content
}
