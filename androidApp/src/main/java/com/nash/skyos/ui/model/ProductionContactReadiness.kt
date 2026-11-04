package com.nash.skyos.ui.model

/** Contact guidance only, never a server receipt or a booking. */
internal enum class ProductionContactReadiness {
    Name, Email, Consent, Ready;

    companion object {
        // Explicit ECMAScript whitespace, not Java's different Unicode \s class.
        private const val serverWhitespace = "\u0009\u000A\u000B\u000C\u000D\u0020\u00A0\u1680" +
            "\u2000\u2001\u2002\u2003\u2004\u2005\u2006\u2007\u2008\u2009\u200A" +
            "\u2028\u2029\u202F\u205F\u3000\uFEFF"
        private const val atom = """[^\u0009-\u000D\u0020\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000\uFEFF@]"""
        private val emailShape = Regex("^$atom+@$atom+\\.$atom+$")
        fun isEmailValid(email: String): Boolean = emailShape.matches(email.trim { it in serverWhitespace })
        fun evaluate(name: String, email: String, acceptsContact: Boolean): ProductionContactReadiness = when {
            name.isBlank() -> Name
            !isEmailValid(email) -> Email
            !acceptsContact -> Consent
            else -> Ready
        }
    }
}
