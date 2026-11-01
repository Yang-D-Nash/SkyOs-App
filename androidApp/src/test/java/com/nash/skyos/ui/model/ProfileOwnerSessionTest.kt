package com.nash.skyos.ui.model

import com.nash.skyos.data.AppSessionStore
import com.nash.skyos.ui.viewmodel.ProfileUiState
import com.nash.skyos.ui.viewmodel.forSession
import com.skydown.shared.model.User
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ProfileOwnerSessionTest {
    @Test fun permissionTransitionInvalidatesOldOwnerLease() {
        val owner = user("A").copy(role = "owner")
        AppSessionStore.update(owner)
        val old = requireNotNull(AppSessionStore.captureSession("A"))
        AppSessionStore.update(owner.copy(role = "user"))
        AppSessionStore.update(owner)
        assertFalse(AppSessionStore.isCurrent(old))
    }
    private fun user(id: String) = User(id = id, email = "$id@example.invalid", username = id, registrationDateEpochMillis = 0)
    @After fun clearSession() { AppSessionStore.update(null) }
    @Test fun oldALeaseCannotAuthorizeNewASession() {
        AppSessionStore.update(user("A"))
        val old = requireNotNull(AppSessionStore.captureSession("A"))
        AppSessionStore.update(user("B")); AppSessionStore.update(user("A"))
        assertFalse(AppSessionStore.isCurrent(old))
        assertTrue(AppSessionStore.isCurrent(requireNotNull(AppSessionStore.captureSession("A"))))
        assertNull(AppSessionStore.captureSession("B"))
    }
    @Test fun metadataRefreshDoesNotInvalidateSameSession() {
        val a = user("A")
        AppSessionStore.update(a)
        val lease = requireNotNull(AppSessionStore.captureSession("A"))
        AppSessionStore.update(a.copy(username = "Updated"))
        assertTrue(AppSessionStore.isCurrent(lease))
        AppSessionStore.update(null)
        assertFalse(AppSessionStore.isCurrent(lease))
    }
    @Test fun profileResetDropsEditingAndOldBusyFeedback() {
        val old = ProfileUiState(currentUser = user("A"), username = "Unsent private draft", isEditing = true,
            isSavingProfile = true, isUploadingAvatar = true, isUploadingMedia = true, toastMessage = "Old result")
        val fresh = old.forSession(user("B"), changed = true)
        assertEquals("B", fresh.username)
        assertFalse(fresh.isEditing || fresh.isSavingProfile || fresh.isUploadingAvatar || fresh.isUploadingMedia)
        assertNull(fresh.toastMessage)
        assertEquals(1L, fresh.accountRevision)
        assertEquals("Unsent private draft", old.username)
    }
    @Test fun sameAccountRefreshKeepsUnsentEdit() {
        val a = user("A")
        val old = ProfileUiState(currentUser = a, username = "Unsent edit", isEditing = true)
        assertEquals("Unsent edit", old.forSession(a.copy(username = "Server name"), false).username)
        assertEquals("A", old.forSession(a, true).username)
        assertEquals("", old.forSession(null, true).username)
    }
}
