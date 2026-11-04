package com.nash.skyos.ui.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ArtistPageEditorDraftTest {
    @Test fun cleanRefreshUpdatesBothFields() {
        val refreshed = ArtistPageEditorDraft("Artist", setOf("a")).refreshed("Updated", setOf("b"))
        assertEquals("Updated", refreshed.name)
        assertEquals(setOf("b"), refreshed.editorUids)
        assertFalse(refreshed.isDirty)
    }

    @Test fun refreshPreservesOnlyDirtyFields() {
        val name = ArtistPageEditorDraft("Artist", setOf("a")).editName("My draft")
            .refreshed("Remote name", setOf("b"))
        assertEquals("My draft", name.name)
        assertEquals(setOf("b"), name.editorUids)
        assertTrue(name.isDirty)
        val editors = ArtistPageEditorDraft("Artist", setOf("a")).editEditors(setOf("local"))
            .refreshed("Remote name", setOf("remote"))
        assertEquals("Remote name", editors.name)
        assertEquals(setOf("local"), editors.editorUids)
    }

    @Test fun pendingRefreshAndFailurePreserveSubmittedDraft() {
        val pending = ArtistPageEditorDraft("My draft", setOf("b")).startingSave()
        assertFalse(pending.canSave)
        assertEquals(pending, pending.startingSave())
        val refreshed = pending.refreshed("Later remote", setOf("later"))
        assertEquals("My draft", refreshed.name)
        assertEquals(setOf("b"), refreshed.editorUids)
        val failed = refreshed.finished(pending.pending!!, false)
        assertNull(failed.pending)
        assertTrue(failed.saveFailed)
        assertEquals("My draft", failed.name)
    }

    @Test fun oldCompletionCannotClearRetryBusyState() {
        val pending = ArtistPageEditorDraft("Artist", emptySet()).startingSave()
        val first = pending.pending!!
        val retry = pending.finished(first, false).startingSave()
        val retryAttempt = requireNotNull(retry.pending)
        assertNotEquals(first.token, retryAttempt.token)
        assertEquals(retry, retry.finished(first, true))
        val saved = retry.finished(retryAttempt, true)
        assertNull(saved.pending)
        assertFalse(saved.isDirty)
    }

    @Test fun successNeverOverwritesNewerDraft() {
        val pending = ArtistPageEditorDraft("  Submitted  ", emptySet()).startingSave()
        val newer = pending.editName("Typed later").editEditors(setOf("later"))
            .finished(pending.pending!!, true)
        assertEquals("Typed later", newer.name)
        assertEquals(setOf("later"), newer.editorUids)
        assertTrue(newer.isDirty)
    }

    @Test fun cancellationRejectsLateCompletion() {
        val pending = ArtistPageEditorDraft("Artist", emptySet()).startingSave()
        val current = pending.cancelling().startingSave()
        assertEquals(current, current.finished(pending.pending!!, true))
    }

    @Test fun normalizationAndBlankNameMatchFormContract() {
        val pending = ArtistPageEditorDraft("  Normalized  ", emptySet()).startingSave()
        val saved = pending.finished(pending.pending!!, true)
        assertEquals("Normalized", saved.name)
        assertFalse(saved.isDirty)
        assertNull(ArtistPageEditorDraft(" \n ", emptySet()).startingSave().pending)
        assertEquals(64, ArtistPageEditorDraft("a".repeat(100), emptySet()).startingSave().pending!!.name.length)
    }
}
