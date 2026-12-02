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
    var adminNonNegativeAmount: Double? { adminDouble.flatMap { $0.isFinite && $0 >= 0 ? $0 : nil } }
    /// Mirrors existing editor guards; empty optional values remain unknown, not zero.
    var adminMoneyInputError: String? {
        guard !trimmedAdmin.isEmpty else { return nil }
        guard let value = adminDouble, value.isFinite, value >= 0 else {
            return AppLocalized.text("shop.admin.input.money_error", fallback: "Enter a non-negative amount, for example 19.99.")
        }
        return nil
    }
    var adminStockInputError: String? {
        guard !trimmedAdmin.isEmpty else { return nil }
        guard let value = Int(trimmedAdmin), value >= 0 else {
            return AppLocalized.text("shop.admin.input.stock_error", fallback: "Enter a non-negative whole number.")
        }
        return nil
    }
}

extension Double {
    var adminDecimal: String { String(format: "%.2f", self) }
}
