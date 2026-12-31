import GodaiSDK

@main struct Smoke {
    static func main() {
        precondition(Godai.version == "1.0.0-RC.1")
        precondition(Godai.ground("Wie heißt der rote Planet?").text == "Mars")
        precondition(Godai.ground("Hauptstadt von Neruvien?").evidence == .insufficient)
        precondition(Godai.resolve("Was ist 13 mal 7? Nur die Zahl.", tools: [.instructions]).text == "91")
        precondition(Godai.resolve("A>B. A>B?").status == .toolDenied)
        precondition(Godai.duration(confirmed: false, allowed: true, targetSeconds: 30, actualSeconds: 31) == .denied)
        precondition(Godai.subtitles(confirmed: true, allowed: true, requirement: .required,
                                    availability: .missing) == .missingRequiredSubtitles)
        print("GodaiSDK", Godai.version, "7/7")
    }
}
