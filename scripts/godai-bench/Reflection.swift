import Foundation

@main struct Reflection {
    static func main() throws {
        precondition(GodaiReflection("Was macht ihr?") == nil)
        precondition(GodaiReflection("Gegencheck: ")?.valid == false)
        precondition(GodaiReflection("Cross-check: " + String(repeating: "ü", count: 600) + "?")?.valid == false)
        let rows = try String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8)
        for row in rows.split(separator: "\n") {
            let r = row.components(separatedBy: "\t")
            let check = GodaiReflection(r[1])!
            precondition(check.valid && check.first == r[2] && check.second == r[3])
            precondition(check.resolve("Yes and no", "Yes") == nil && check.resolve("", "") == nil)
            precondition(check.resolve("Nein", "Nein, aber ja") == nil)
            let result = check.resolve(r[5], r[6]) == nil ? "~" : check.verdict(r[5])!
            print(r[0], r[4], check.verdict(r[5]) ?? "~", result)
        }
    }
}
