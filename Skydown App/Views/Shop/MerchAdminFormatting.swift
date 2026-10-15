import Foundation

extension String {
    var trimmedAdmin: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var adminSlug: String {
        folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
    var adminDouble: Double? { Double(replacingOccurrences(of: ",", with: ".").trimmedAdmin) }
}

extension Double {
    var adminDecimal: String { String(format: "%.2f", self) }
}
