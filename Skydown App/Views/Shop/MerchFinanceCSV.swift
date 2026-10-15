import SwiftUI
import UniformTypeIdentifiers

struct MerchFinanceCSV: FileDocument {
    static var readableContentTypes: [UTType] { [.commaSeparatedText] }
    let contents: String

    init(rows: [MerchCatalogAdminStore.OrderFinancialSummary]) {
        let formatter = ISO8601DateFormatter()
        let headers = ["Bestell-ID", "Datum UTC", "Währung", "Zahlungsstatus", "Kalkulationsstatus",
                       "Umsatz brutto", "Enthaltene Umsatzsteuer", "Umsatz netto",
                       "Stückkosten gesamt", "Zahlungsgebühren geschätzt", "Lieferantenversand geschätzt",
                       "Deckungsbeitrag geschätzt", "Hinweis"]
        var lines = [headers.map(Self.cell).joined(separator: ";")]
        for row in rows {
            let complete = row.status == "calculated"
            func amount(_ value: Double) -> String {
                complete && value.isFinite ? String(format: "%.2f", locale: Locale(identifier: "de_DE"), value) : ""
            }
            let fields = [row.id,
                          row.createdAt == .distantPast ? "" : formatter.string(from: row.createdAt),
                          row.currency, row.paymentStatus, row.status,
                          amount(row.grossRevenue), amount(row.includedTax), amount(row.grossRevenue - row.includedTax),
                          amount(row.productCost), amount(row.paymentFee), amount(row.fulfillmentShippingCost),
                          amount(row.contributionMargin),
                          complete ? "Planungssnapshot; Beleg- und Erstattungsabgleich offen; kein endgültiger Gewinn" : "Unvollständige Kalkulation; Beträge bewusst leer"]
            lines.append(fields.map(Self.cell).joined(separator: ";"))
        }
        contents = "\u{FEFF}" + lines.joined(separator: "\r\n") + "\r\n"
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let string = String(data: data, encoding: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        contents = string
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(contents.utf8))
    }

    private static func cell(_ value: String) -> String {
        // Quoting alone does not prevent spreadsheets from evaluating formulas.
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let safe = trimmed.first.map { "=+-@".contains($0) } == true ? "'" + value : value
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
