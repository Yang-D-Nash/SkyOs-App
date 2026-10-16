import Foundation

struct MerchSizeGuide: Codable, Hashable, Sendable {
    struct Row: Codable, Hashable, Sendable {
        var label: String
        var values: [String]
    }
    var unit: String
    var sizes: [String]
    var rows: [Row]
    var note: String
    var verifiedOn: String

    var isValid: Bool {
        unit == "cm" && (1...10).contains(sizes.count) && (1...12).contains(rows.count)
            && Set(sizes).count == sizes.count && sizes.allSatisfy { !$0.isEmpty && $0.count <= 40 }
            && Set(rows.map(\.label)).count == rows.count
            && !note.isEmpty && note.count <= 1200 && verifiedOn.count <= 20
            && rows.allSatisfy { row in
                !row.label.isEmpty && row.label.count <= 80 && row.values.count == sizes.count
                    && row.values.allSatisfy {
                        $0.range(of: #"^[0-9]{1,3}([.,][0-9]{1,2})?(\s*[-–]\s*[0-9]{1,3}([.,][0-9]{1,2})?)?$"#,
                                 options: .regularExpression) != nil
                    }
            }
    }
}
