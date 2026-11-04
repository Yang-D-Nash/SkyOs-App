package com.nash.skyos.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

/** Executes the production driver with staged in-memory writes only, not Firebase transactions. */
class ArtistPageMutationDriverTest {
    private val source = ArtistPageExpectedDocument("zweizwei-old", true, "baseline")
    private val mirror = ArtistPageExpectedDocument("nicma-nicma-studio", true, "mirror-baseline")
    private fun present(fingerprint: String, desired: Boolean = false) = ArtistPageMutationDocument(true, fingerprint, desired)

    @Test fun atomicRenameKeepsActualSourceIdAndReadsCollisionBeforeStaging() {
        val port = MemoryArtistMutationPort(mutableMapOf(source.id to present("baseline"), mirror.id to present("mirror-baseline")))
        val request = ArtistPageMutationRequest.preservingIdentity(source, "zweizwei-new", true, mirror)
        assertEquals(source.id, request.destinationID)
        ArtistPageMutationDriver.save(request, port)
        assertEquals(listOf("read:${source.id}", "read:${mirror.id}", "read:zweizwei-new",
            "destination:${source.id}", "mirror:${mirror.id}"), port.events)
        port.commit()
        assertTrue(port.documents.getValue(source.id).matchesDesired)
        assertFalse(port.documents.containsKey("zweizwei-new"))
        assertTrue(port.documents.getValue(mirror.id).matchesDesired)
        val retry = MemoryArtistMutationPort(port.documents)
        ArtistPageMutationDriver.save(request, retry)
        assertTrue(retry.staged.isEmpty())
    }

    @Test fun existingDestinationNeverDeletesOrOverwritesItsSourceEvenWhenDesired() {
        val port = MemoryArtistMutationPort(mutableMapOf(source.id to present("baseline", true), "zweizwei-new" to present("occupied", true)))
        rejected { ArtistPageMutationDriver.save(ArtistPageMutationRequest.preservingIdentity(source, "zweizwei-new", true, null), port) }
        assertTrue(port.staged.isEmpty())
        assertTrue(port.documents.getValue(source.id).exists)
    }

    @Test fun repeatedRenameAndOrdinarySaveNeverMoveTheDocumentOrAddACollisionReadWithoutRename() {
        val renamed = ArtistPageMutationRequest.preservingIdentity(source, "zweizwei-later", true, null)
        assertEquals(source.id, renamed.destinationID)
        assertEquals("zweizwei-later", renamed.collisionID)
        val regular = ArtistPageMutationRequest.preservingIdentity(source, "zweizwei-later", false, null)
        assertEquals(source.id, regular.destinationID)
        assertNull(regular.collisionID)
        val stale = MemoryArtistMutationPort(mutableMapOf(source.id to present("changed")))
        rejected { ArtistPageMutationDriver.save(renamed, stale) }
        assertTrue(stale.staged.isEmpty())
    }

    @Test fun creationRequiresAbsentSourceOrReadOnlyConvergence() {
        val absent = ArtistPageExpectedDocument("zweizwei-new", false, null)
        val empty = MemoryArtistMutationPort()
        ArtistPageMutationDriver.save(ArtistPageMutationRequest(absent, absent.id, null), empty)
        assertEquals(listOf("destination:${absent.id}"), empty.staged)
        val occupied = MemoryArtistMutationPort(mutableMapOf(absent.id to present("other")))
        rejected { ArtistPageMutationDriver.save(ArtistPageMutationRequest(absent, absent.id, null), occupied) }
        assertTrue(occupied.staged.isEmpty())
        val convergent = MemoryArtistMutationPort(mutableMapOf(absent.id to present("confirmed", true)))
        ArtistPageMutationDriver.save(ArtistPageMutationRequest(absent, absent.id, null), convergent)
        assertTrue(convergent.staged.isEmpty())
    }

    @Test fun staleSourceOrMirrorStagesNothing() {
        val changedSource = MemoryArtistMutationPort(mutableMapOf(source.id to present("changed")))
        rejected { ArtistPageMutationDriver.save(ArtistPageMutationRequest(source, source.id, null), changedSource) }
        assertTrue(changedSource.staged.isEmpty())
        val changedMirror = MemoryArtistMutationPort(mutableMapOf(source.id to present("baseline"), mirror.id to present("changed")))
        rejected { ArtistPageMutationDriver.save(ArtistPageMutationRequest(source, source.id, mirror), changedMirror) }
        assertTrue(changedMirror.staged.isEmpty())
        val newlyAppearedMirror = MemoryArtistMutationPort(mutableMapOf(source.id to present("baseline"), mirror.id to present("new")))
        rejected { ArtistPageMutationDriver.save(ArtistPageMutationRequest(source, source.id,
            mirror.copy(exists = false, fingerprint = null)), newlyAppearedMirror) }
        assertTrue(newlyAppearedMirror.staged.isEmpty())
    }

    @Test fun missingRawBaselineAndAliasedMirrorFailClosed() {
        val port = MemoryArtistMutationPort(mutableMapOf(source.id to present("baseline")))
        rejected { ArtistPageMutationDriver.save(ArtistPageMutationRequest(source.copy(fingerprint = null), source.id, null), port) }
        assertTrue(port.staged.isEmpty())
        rejected { ArtistPageMutationDriver.save(ArtistPageMutationRequest(source, source.id, source), port) }
        assertTrue(port.staged.isEmpty())
    }

    @Test fun alreadyDesiredMirrorIsNotRewrittenAndDeleteIsCasOrAlreadyGone() {
        val port = MemoryArtistMutationPort(mutableMapOf(source.id to present("baseline"), mirror.id to present("mirror-baseline", true)))
        ArtistPageMutationDriver.save(ArtistPageMutationRequest(source, source.id, mirror), port)
        assertEquals(listOf("destination:${source.id}"), port.staged)
        val gone = MemoryArtistMutationPort()
        ArtistPageMutationDriver.delete(source, gone)
        assertTrue(gone.staged.isEmpty())
        val changed = MemoryArtistMutationPort(mutableMapOf(source.id to present("changed")))
        rejected { ArtistPageMutationDriver.delete(source, changed) }
        assertTrue(changed.staged.isEmpty())
        val exact = MemoryArtistMutationPort(mutableMapOf(source.id to present("baseline")))
        ArtistPageMutationDriver.delete(source, exact)
        assertEquals(listOf("delete:${source.id}"), exact.staged)
    }

    private fun rejected(block: () -> Unit) {
        try { block(); fail("Expected stale/collision rejection") } catch (_: ArtistPageMutationFailure) { }
    }
}

private class MemoryArtistMutationPort(
    val documents: MutableMap<String, ArtistPageMutationDocument> = mutableMapOf(),
) : ArtistPageMutationPort {
    val events = mutableListOf<String>()
    val staged = mutableListOf<String>()
    override fun read(id: String): ArtistPageMutationDocument {
        check(staged.isEmpty()) { "Read after write staging" }
        events += "read:$id"
        return documents[id] ?: ArtistPageMutationDocument(false, null, false)
    }
    override fun writeDestination(id: String) { stage("destination:$id") }
    override fun writeMirror(id: String) { stage("mirror:$id") }
    override fun remove(id: String) { stage("delete:$id") }
    private fun stage(action: String) { events += action; staged += action }
    fun commit() {
        staged.forEach { action ->
            val id = action.substringAfter(':')
            documents[id] = if (action.startsWith("delete:")) ArtistPageMutationDocument(false, null, false)
                else ArtistPageMutationDocument(true, "confirmed", true)
        }
    }
}
