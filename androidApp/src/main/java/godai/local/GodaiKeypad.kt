package godai.local

/** Local key pages for both Android UIs. No platform input method or language pack required. */
internal class GodaiKeypad(private val language: String) {
    class Page(val label: String, private val keys: String) {
        /** Keep keys at least 36 dp wide on phones and distribute the last row evenly. */
        fun rows(widthDp: Float): List<String> {
            val columns = ((widthDp + 4f) / 40f).toInt().coerceIn(6, 10)
            val count = (keys.length + columns - 1) / columns
            return List(count) { index ->
                val start = (index * keys.length + count - 1) / count
                val end = ((index + 1) * keys.length + count - 1) / count
                keys.substring(start, end)
            }
        }
    }

    val letters = Page("ABC", "qwertyuiopasdfghjkl⇧zxcvbnm?↵")
    val numbers = Page("123", "1234567890+-*/()=.,#:;!?&%'@€↵")
    private val accents = Page("äéñ", "äöüßáéíóúñâêîôûçãõøæàèìòùëïÿœ⇧")
    private val central = when (language) {
        "tr" -> Page("ğış", "çğıİöşüâîûąęćłńśźżóå⇧")
        else -> Page("ąłż", "ąćęłńóśźżçğıİöşüâîûå⇧")
    }
    private val extras = when (language) {
        "ja" -> listOf(
            Page("あい", "あいうえおかきくけこさしすせそたちつてとなにぬねの"),
            Page("はま", "はひふへほまみむめもやゆよらりるれろわをん、。？"),
            Page("がざ", "がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽ"),
            Page("ゃっ", "ゃゅょっぁぃぅぇぉーゔ、。？！↵"),
            accents, central,
        )
        "pl", "tr" -> listOf(central, accents)
        else -> listOf(accents, central)
    }
    val initial = if (language == "ja") extras.first() else letters

    fun toggle(page: Page): Page = if (page == letters) numbers else letters

    fun more(page: Page): Page = extras[(extras.indexOf(page) + 1) % extras.size]

    fun label(key: Char, shifted: Boolean): String = when {
        !shifted -> key.toString()
        language == "tr" && key == 'i' -> "İ"
        else -> key.uppercaseChar().toString()
    }
}
