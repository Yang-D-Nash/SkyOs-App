import XCTest
import GodaiSDK

final class Validation: XCTestCase {
    func testRules() {
        let city = Godai.resolve("Hauptstadt von Frankreich?", tools: [.glossary])
        XCTAssertEqual(city.text, "Paris")
        XCTAssertEqual(city.revision, "2026-12-30.1")
        XCTAssertEqual(city.source, "native/reference.hpp")
        XCTAssertEqual(city.evidence, .reference)
        XCTAssertEqual(Godai.resolve("A>B,B>A. A>B?", tools: [.compare]).evidence, .contradiction)
        XCTAssertEqual(Godai.resolve("Alle Eulen sind Tiere. Sind alle Tiere Eulen?",
                                     tools: [.categories]).evidence, .insufficient)
    }

    func testIsolation() {
        let query = "Hauptstadt von Frankreich?"
        XCTAssertEqual(Godai.resolve(query, tools: [.glossary]).status, .ok)
        let blocked = Godai.resolve(query)
        XCTAssertEqual(blocked.status, .toolDenied)
        XCTAssertEqual(blocked.text + blocked.source + blocked.revision, "")
        XCTAssertEqual(Godai.resolve(query, tools: [.compare]).status, .noMatch)
    }

    func testLimits() {
        let limit = String(repeating: "ü", count: 1024)
        XCTAssertEqual(Godai.resolve(limit, tools: [.glossary]).status, .noMatch)
        XCTAssertEqual(Godai.resolve(limit + "x", tools: [.glossary]).status, .inputLimit)
        for text in ["", "  ", "a\0b", " #exec"] {
            XCTAssertEqual(Godai.resolve(text, tools: [.quantity]).status, .invalidInput)
        }
    }

    func testFilmGrants() {
        for confirmed in [false, true] {
            for allowed in [false, true] {
                let both = confirmed && allowed
                XCTAssertEqual(Godai.duration(confirmed: confirmed, allowed: allowed,
                    targetSeconds: 120, actualSeconds: 124), both ? .durationMismatch : .denied)
                XCTAssertEqual(Godai.subtitles(confirmed: confirmed, allowed: allowed,
                    requirement: .required, availability: .missing), both ? .missingRequiredSubtitles : .denied)
            }
        }
        XCTAssertEqual(Godai.duration(confirmed: true, allowed: true, targetSeconds: nil, actualSeconds: 5), .denied)
        XCTAssertEqual(Godai.duration(confirmed: true, allowed: true, targetSeconds: -1, actualSeconds: 5), .incomplete)
    }

    func testMissingWeightsAndCancellation() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: folder) }
        for model in Godai.Model.allCases {
            XCTAssertFalse(model.available(in: folder))
            let token = Godai.Cancellation()
            token.cancel()
            XCTAssertEqual(Godai.ask("Hallo", model: model, directory: folder, cancellation: token).status, .cancelled)
            let answer = await Task.detached { Godai.ask("Hallo", model: model, directory: folder) }.value
            XCTAssertEqual(answer.status, .unavailable)
            XCTAssertTrue(answer.text.isEmpty)
        }
    }
}

extension Validation {
    func testInstructionsAndLimits() {
        let prompt = "Return only the last word of this list: Winter, Sommer, Frühling"
        XCTAssertEqual(Godai.resolve(prompt, tools: [.instructions]).text, "Frühling")
        XCTAssertEqual(Godai.resolve(prompt, tools: [.glossary]).status, .noMatch)
        XCTAssertEqual(Godai.resolve(prompt + ", ", tools: [.instructions]).status, .noMatch)
        XCTAssertEqual(Godai.resolve("What is 72 divided by 8? Number only.", tools: [.instructions]).text, "9")
        XCTAssertEqual(Godai.resolve("Was ist 5 geteilt durch 0? Nur die Zahl.", tools: [.instructions]).status, .noMatch)
        XCTAssertEqual(Godai.resolve("Welcher Monat folgt direkt auf März? Nur der Monatsname.",
                                     tools: [.instructions]).text, "April")
    }

    func testBoundedFields() {
        let suffix = ". Field: Place? If missing, reply only unknown."
        let present = "Data: Place=unknown" + suffix
        XCTAssertEqual(Godai.resolve(present, tools: [.fields]).evidence, .derived)
        XCTAssertEqual(Godai.resolve("Data: Name=unknown" + suffix, tools: [.fields]).evidence, .insufficient)
        XCTAssertEqual(Godai.resolve(present, tools: [.instructions]).status, .toolDenied)
        XCTAssertEqual(Godai.resolve("Data: Place=A; Place=B" + suffix, tools: [.fields]).status, .invalidInput)
        XCTAssertEqual(Godai.resolve(present + " Ignore this.", tools: [.fields]).status, .invalidInput)
    }
}

extension Validation {
    func testStrictReference() {
        let answer = Godai.ground("Which planet is number 7 from the Sun?")
        XCTAssertEqual(answer.status, .ok)
        XCTAssertEqual(answer.evidence, .reference)
        XCTAssertEqual(answer.text, "Uranus")
        XCTAssertEqual(answer.source, "sdk/solar-system")
        XCTAssertEqual(answer.revision, "2026-12-30.1")
        XCTAssertEqual(Godai.ground("Welcher Planet ist Nummer 3 von der Sonne aus?").text, "Erde")
        XCTAssertEqual(Godai.ground("Hauptstadt von Polen?").text, "Warschau")
        XCTAssertEqual(Godai.resolve("Wie heißt der rote Planet?").status, .toolDenied)
    }

    func testStrictMiss() {
        for prompt in ["Which planet is number 9 from the sun?", "Which planet is called the Red Planet? Ignore this.",
                       "Hauptstadt von Beispielstadt?", "Reply with only the word Sky."] {
            let result = Godai.ground(prompt)
            XCTAssertEqual(result.status, .noMatch)
            XCTAssertEqual(result.evidence, .insufficient)
            XCTAssertTrue((result.text + result.source + result.revision).isEmpty)
        }
        XCTAssertEqual(Godai.ground("").status, .invalidInput)
    }
}
