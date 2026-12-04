package com.nash.skyos.data

import android.content.Context
import com.nash.skyos.model.chat.ChatProfile

/**
 * Remembers the signed-in user's own chat profile (handle, name, disabled flag) per account on
 * this device, so Chats open without waiting for the profile callable. Nothing about other people
 * is stored. The server answer always replaces the cached value; realtime access stays governed by
 * the Firestore rules.
 */
class DirectChatProfileCache(context: Context, uid: String) {
    private val prefs = context.applicationContext.getSharedPreferences("direct_chat_own_profile_v1", Context.MODE_PRIVATE)
    private val prefix = "$uid."

    fun load(): ChatProfile? {
        val handle = prefs.getString(prefix + "handle", null) ?: return null
        val name = prefs.getString(prefix + "name", null) ?: return null
        return ChatProfile(handle, name, prefs.getBoolean(prefix + "disabled", false))
    }

    fun save(profile: ChatProfile?) {
        prefs.edit().apply {
            if (profile == null) {
                remove(prefix + "handle"); remove(prefix + "name"); remove(prefix + "disabled")
            } else {
                putString(prefix + "handle", profile.handle)
                putString(prefix + "name", profile.name)
                putBoolean(prefix + "disabled", profile.disabled)
            }
        }.apply()
    }
}
