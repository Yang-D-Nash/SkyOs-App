package com.nash.skyos.catalog

import com.nash.skyos.model.MembershipFlowPolicy
import com.nash.skyos.model.StoreProductConfiguration
import com.nash.skyos.model.StoreProductConfigurationMutation
import com.nash.skyos.model.StoreProductConfigurationServing
import com.nash.skyos.model.StoreProductConfigurationSnapshot
import com.nash.skyos.model.StoreProductEditor
import com.nash.skyos.model.catalog.CategoryReferenceSummary
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.async
import kotlinx.coroutines.cancel
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test

class StoreProductCategoryTest {
    private class Memory : StoreProductConfigurationServing {
        var raw: Map<String, Any?>? = mapOf("enabled" to false, "androidCreatorYearlyProductId" to "keep-yearly", "future" to mapOf("keep" to true))
        var expected: Map<String, Any?>? = null
        var loads = 0; var saves = 0; var fail = false; var gate: CompletableDeferred<Unit>? = null; var loadGate: CompletableDeferred<Unit>? = null
        var ignoresCancellation = false
        override suspend fun load(): StoreProductConfigurationSnapshot {
            loads++; expected = raw
            val value = StoreProductConfiguration.decode(raw.orEmpty()); loadGate?.await()
            return StoreProductConfigurationSnapshot(value, "loaded")
        }
        override suspend fun save(draft: StoreProductConfiguration, expectedToken: String) {
            saves++
            if (ignoresCancellation) withContext(NonCancellable) { gate?.await() } else gate?.await()
            check(!fail) { "fake failure" }; check(expectedToken == "loaded")
            raw = StoreProductConfigurationMutation.prepare(raw, expected, draft)
        }
    }
    @Test fun referencesAreNotADeletionProof() {
        for (old in listOf(true, false)) for (new in listOf(true, false)) assertEquals(old && !new, CategoryReferenceSummary.needsHideConfirmation(old, new))
        assertTrue(CategoryReferenceSummary(emptyList(), false).message.contains("gesperrt"))
        val summary = CategoryReferenceSummary(listOf("A", "B", "C", "archived"), true).message
        assertTrue(summary.contains("4 zugeordnete")); assertFalse(summary.contains("C, archived"))
        assertTrue(CategoryReferenceSummary.matchesLoadedRevision("opening", "opening"))
        assertFalse(CategoryReferenceSummary.matchesLoadedRevision("opening", "reloaded"))
        assertFalse(CategoryReferenceSummary.matchesLoadedRevision("", ""))
        assertFalse(CategoryReferenceSummary.matchesLoadedRevision("opening", null))
    }
    @Test fun decodingRejectsUnknownFormatsRatherThanOverwritingThem() {
        for (data in listOf(mapOf("enabled" to 1), mapOf("enabled" to null), mapOf("iosCreatorProductId" to 12), mapOf("iosAppAppleId" to true)))
            assertThrows(IllegalStateException::class.java) { StoreProductConfiguration.decode(data) }
        assertEquals("12345", StoreProductConfiguration.decode(mapOf("iosAppAppleId" to 12345L)).values["iosAppAppleId"])
    }
    @Test fun lateLoadCannotRestoreAnInvalidatedOwnerScope() = runBlocking {
        val service = Memory(); service.loadGate = CompletableDeferred(); var active = true
        val editor = StoreProductEditor(service) { active }; val load = async(start = CoroutineStart.UNDISPATCHED) { editor.load() }
        active = false; editor.invalidate(); active = true; service.loadGate?.complete(Unit); load.await()
        assertTrue(editor.state.value.invalidated); assertNull(editor.state.value.loaded)
    }
    @Test fun invalidIdentifiersAndDuplicatePlansAreBlocked() {
        for (value in listOf("https://store/item", "white space", "ä", "x".repeat(201))) assertNotNull(StoreProductConfiguration(values = mapOf("iosCreatorProductId" to value)).issue)
        assertNull(StoreProductConfiguration().issue); assertNotNull(StoreProductConfiguration(enabled = true).issue)
        for (value in listOf("0", "000", "12.3", "-1", "١٢")) assertNotNull(StoreProductConfiguration(values = mapOf("iosAppAppleId" to value)).issue)
        assertNull(StoreProductConfiguration(values = mapOf("iosAppAppleId" to " 12345 ")).issue)
        assertNotNull(StoreProductConfiguration(values = mapOf("creatorPriceId" to "wrong")).issue)
        assertNotNull(StoreProductConfiguration(values = mapOf("iosCreatorProductId" to "same", "iosStudioProductId" to "same")).issue)
        assertNotNull(StoreProductConfiguration(values = mapOf("iosCreatorProductId" to "same", "iosCreatorYearlyProductId" to "same")).issue)
        assertNotNull(StoreProductConfiguration(values = mapOf("androidCreatorYearlyProductId" to "same", "androidStudioYearlyProductId" to "same")).issue)
        assertNull(StoreProductConfiguration(values = mapOf("androidCreatorProductId" to "same", "androidCreatorYearlyProductId" to "same")).issue)
        assertNotNull(StoreProductConfiguration(values = mapOf("androidCreatorYearlyProductId" to "same", "androidStudioProductId" to "same")).issue)
        assertFalse(MembershipFlowPolicy.separatePlans(listOf("month", "same"), listOf("same")))
        assertTrue(MembershipFlowPolicy.separatePlans(listOf("creator", "creator"), listOf("studio")))
    }
    @Test fun snapshotComparisonIsTypeSensitiveAndPreservesUnknownFields() {
        assertThrows(IllegalStateException::class.java) { StoreProductConfigurationMutation.prepare(mapOf("enabled" to 1), mapOf("enabled" to true), StoreProductConfiguration()) }
        assertThrows(IllegalStateException::class.java) { StoreProductConfigurationMutation.prepare(emptyMap(), null, StoreProductConfiguration()) }
        val original = mapOf("yearly" to "keep", "future" to listOf("unknown"))
        assertEquals("keep", StoreProductConfigurationMutation.prepare(original, original, StoreProductConfiguration())["yearly"])
    }
    @Test fun failureAndStaleSnapshotRetainDraftUntilExplicitReload() = runBlocking {
        val service = Memory(); val editor = StoreProductEditor(service) { true }; editor.load()
        val draft = editor.state.value.draft.copy(values = mapOf("iosCreatorProductId" to " com.sky.creator "))
        editor.edit(draft); editor.load(); assertEquals(1, service.loads)
        service.fail = true; editor.save(); assertEquals(draft, editor.state.value.draft); assertTrue(editor.state.value.dirty)
        service.fail = false; service.raw = service.raw.orEmpty() + ("future" to "changed"); editor.save()
        assertTrue(editor.state.value.dirty); editor.load(true); assertFalse(editor.state.value.dirty)
    }
    @Test fun duplicateSaveAndEditsAreBlockedAndSuccessRequiresNewSnapshot() = runBlocking {
        val service = Memory(); val editor = StoreProductEditor(service) { true }; editor.load()
        val draft = editor.state.value.draft.copy(values = editor.state.value.draft.values + ("androidCreatorProductId" to "creator")); editor.edit(draft)
        service.gate = CompletableDeferred(); val save = async(start = CoroutineStart.UNDISPATCHED) { editor.save() }
        editor.save(); editor.edit(draft.copy(enabled = true)); assertEquals(1, service.saves); assertEquals(draft, editor.state.value.draft)
        service.gate?.complete(Unit); save.await()
        assertNull(editor.state.value.loaded); assertFalse(editor.state.value.canSave)
        assertEquals("keep-yearly", service.raw?.get("androidCreatorYearlyProductId")); assertEquals(mapOf("keep" to true), service.raw?.get("future"))
    }
    @Test fun accountRoundTripCannotPublishAnOldSave() = runBlocking {
        val service = Memory(); var epoch = 0; val editor = StoreProductEditor(service) { epoch == 0 }; editor.load()
        editor.edit(editor.state.value.draft.copy(values = mapOf("iosCreatorProductId" to "next")))
        service.gate = CompletableDeferred(); val pending = async(start = CoroutineStart.UNDISPATCHED) { editor.save() }
        epoch = 1; editor.invalidate(); epoch = 0; service.gate?.complete(Unit); pending.await()
        assertTrue(editor.state.value.invalidated); assertNull(editor.state.value.loaded); assertTrue(editor.state.value.draft.values.isEmpty())
    }
    @Test fun cancellationClearsBusyAndRetainsDraft() = runBlocking {
        val service = Memory(); val editor = StoreProductEditor(service) { true }; editor.load()
        editor.edit(editor.state.value.draft.copy(values = mapOf("iosCreatorProductId" to "next")))
        service.gate = CompletableDeferred(); val pending = async(start = CoroutineStart.UNDISPATCHED) { editor.save() }; pending.cancelAndJoin()
        assertFalse(editor.state.value.busy); assertTrue(editor.state.value.dirty); assertNotNull(editor.state.value.message)
    }
    @Test fun cancelledTransportReturningSuccessStillCannotPublishIt() = runBlocking {
        val service = Memory(); val editor = StoreProductEditor(service) { true }; editor.load()
        editor.edit(editor.state.value.draft.copy(values = mapOf("iosCreatorProductId" to "cancelled")))
        service.ignoresCancellation = true; service.gate = CompletableDeferred()
        val pending = async(start = CoroutineStart.UNDISPATCHED) { editor.save() }
        pending.cancel(); service.gate?.complete(Unit); pending.join()
        assertFalse(editor.state.value.busy); assertTrue(editor.state.value.dirty); assertNotNull(editor.state.value.loaded)
    }
}
