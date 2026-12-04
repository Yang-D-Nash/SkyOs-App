package com.nash.skyos.data

/**
 * Erkennt im Entwurf grob Bank-/Kartendaten oder ein Passwort im KI-Chat (Owner 04.12.2026).
 * Nur ein Hinweis im Gerät, kein Blockieren und kein Versand. Gleiche Regeln wie iOS `AISensitiveDataHint`.
 */
enum class AiSensitiveDataHint {
    Bank,
    Secret;

    companion object {
        private val iban = Regex("""\b[A-Z]{2}\d{2}(?:[ ]?[A-Z0-9]{4}){3,7}(?:[ ]?[A-Z0-9]{1,3})?\b""", RegexOption.IGNORE_CASE)
        private val cardCandidate = Regex("""(?<!\d)(?:\d[ -]?){12,18}\d(?!\d)""")
        private val secret = Regex(
            """\b(passwort|password|kennwort|pin|tan|api[- ]?key|zugangscode)\b\s*(?::|=|ist|is)\s*\S{3,}""",
            RegexOption.IGNORE_CASE,
        )

        fun detect(text: String): AiSensitiveDataHint? {
            if (text.length < 6) return null
            if (secret.containsMatchIn(text)) return Secret
            if (iban.containsMatchIn(text)) return Bank
            for (match in cardCandidate.findAll(text)) {
                val digits = match.value.filter { it.isDigit() }.map { it - '0' }
                if (digits.size in 13..19 && luhnValid(digits)) return Bank
            }
            return null
        }

        fun luhnValid(digits: List<Int>): Boolean {
            var sum = 0
            digits.reversed().forEachIndexed { index, digit ->
                sum += if (index % 2 == 1) (digit * 2).let { if (it > 9) it - 9 else it } else digit
            }
            return sum % 10 == 0
        }
    }
}
