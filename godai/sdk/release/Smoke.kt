import de.skydown.godai.sdk.Godai

fun main() {
    check(Godai.VERSION == "1.0.0-RC.1")
    check(Godai.ground("Wie heißt der rote Planet?").text == "Mars")
    check(Godai.ground("Hauptstadt von Neruvien?").evidence == Godai.Evidence.INSUFFICIENT)
    check(Godai.resolve("Was ist 13 mal 7? Nur die Zahl.", setOf(Godai.Tool.INSTRUCTIONS)).text == "91")
    check(Godai.resolve("A>B. A>B?").status == Godai.Status.TOOL_DENIED)
    check(Godai.duration(false, true, 30, 31) == Godai.Review.DENIED)
    check(Godai.subtitles(true, true, Godai.Requirement.REQUIRED, Godai.Availability.MISSING) ==
           Godai.Review.MISSING_REQUIRED_SUBTITLES)
    println("GodaiSDK " + Godai.VERSION + " 7/7")
}
