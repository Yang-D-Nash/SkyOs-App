import Foundation

/// Same range/precision contract as the manual fulfillment editor; no currency conversion.
enum ManualFulfillmentCostInput {
    static func minorUnits(_ raw: String) throws -> Int? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return nil }
        guard let value = Double(text.replacingOccurrences(of: ",", with: ".")),
              value.isFinite, value >= 0, value <= 1_000_000,
              abs(value * 100 - (value * 100).rounded()) < 0.00001 else {
            throw InvalidCost()
        }
        return Int((value * 100).rounded())
    }

    static func errorMessage(for raw: String) -> String? {
        do { _ = try minorUnits(raw); return nil }
        catch { return error.localizedDescription }
    }

    private struct InvalidCost: LocalizedError {
        var errorDescription: String? {
            AppLocalized.text("shop.fulfillment.input.cost_error", fallback: "Enter an amount from 0 to 1,000,000 with at most two decimal places.")
        }
    }
}
