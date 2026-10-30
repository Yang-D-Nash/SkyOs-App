package com.nash.skyos.model.chat

import java.util.Locale

/** Input convenience only; never an account lookup or replacement for server validation. */
object DirectChatRecipient {
    fun normalized(input: String): String = input.trim().lowercase(Locale.ROOT).removePrefix("@")
    fun issue(input: String, ownHandle: String?): String? {
        val value = normalized(input)
        if (!Regex("[a-z0-9][a-z0-9_]{3,23}").matches(value))
            return "4–24 Zeichen: a–z, 0–9 und Unterstrich. Beginne mit einem Buchstaben oder einer Zahl."
        if (ownHandle != null && value == normalized(ownHandle))
            return "Das ist dein eigener Chatname. Gib den Chatnamen deines Kontakts ein."
        return null
    }
}
