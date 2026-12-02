package com.nash.skyos.ui.model

import java.io.File
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.intOrNull
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.Assert.assertEquals
import org.junit.Test

class CatalogAccountEditorsTest {
    @Test fun staleProfileRevisionsCannotBeReattachedToAnOlderDraft() {
        val revisions = listOf(null, -1L, 0L, 1L, 2L)
        for (opening in revisions) for (current in revisions)
            assertEquals((opening ?: 0) >= 0 && (opening ?: 0) == (current ?: 0), ManagedAccountEditorInput.revisionMatches(opening, current))
    }
    private fun fixture(): JsonObject = Json.parseToJsonElement(sequenceOf(File("scripts/tests/fixtures/catalog-account-editors.json"),
        File("../scripts/tests/fixtures/catalog-account-editors.json")).first(File::exists).readText()).jsonObject
    @Test fun limitsNeverSilentlyReplaceInvalidInputWithDefaults() {
        fixture().getValue("limits").jsonArray.forEach { value ->
            val row = value.jsonObject; val raw = row.getValue("raw").jsonPrimitive.content
            val expected = row["value"]?.jsonPrimitive?.intOrNull
            assertEquals(expected, ManagedAccountEditorInput.limit(raw))
            val issue = when (ManagedAccountEditorInput.issue(raw)) {
                ManagedAccountEditorInput.Issue.Required -> "required"
                ManagedAccountEditorInput.Issue.WholeNumber -> "wholeNumber"
                ManagedAccountEditorInput.Issue.Range -> "range"
                null -> null
            }
            assertEquals(row["issue"]?.jsonPrimitive?.contentOrNull, issue)
            assertEquals(expected != null, ManagedAccountEditorInput.valid(raw, "1", "2"))
            assertEquals(expected != null, ManagedAccountEditorInput.valid("1", raw, "2"))
            assertEquals(expected != null, ManagedAccountEditorInput.valid("1", "2", raw))
        }
    }
    @Test fun validExistingPlansStayWhileIncompatiblePlansUseTheRoleDefault() {
        fixture().getValue("plans").jsonObject.forEach { (role, array) ->
            val choices = array.jsonArray.map { it.jsonPrimitive.content }
            assertEquals(choices, ManagedAccountEditorInput.planChoices(role))
            for (selected in listOf("owner_unlimited", "internal_team", "free", "creator", "studio", "", "future"))
                assertEquals(if (selected in choices) selected else choices.first(), ManagedAccountEditorInput.plan(role, selected))
        }
    }
    @Test fun imageResponsesCannotReplaceReopenedOrEditedDraftsEvenForTheSameCategory() {
        fixture().getValue("images").jsonArray.forEach { value ->
            val row = value.jsonObject
            fun text(key: String) = row.getValue(key).jsonPrimitive.content
            val checkpoint = CatalogImageDraftCheckpoint(CatalogEditorAttempt(text("id"), text("token")), text("url"))
            assertEquals(row.getValue("accepted").jsonPrimitive.boolean,
                checkpoint.canApply(CatalogEditorAttempt(text("currentId"), text("currentToken")), text("currentURL")))
        }
    }
}
