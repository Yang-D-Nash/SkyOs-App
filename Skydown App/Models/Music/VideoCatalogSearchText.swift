import Foundation

/// Global catalogue text semantics, not provider identity or fuzzy credit matching.
enum VideoCatalogSearchText {
    private static let textLocale = Locale(identifier: "en_US_POSIX")
    static func fold(_ value: String) -> String {
        let scalars = value.decomposedStringWithCanonicalMapping.unicodeScalars.filter {
            ![.nonspacingMark, .spacingMark, .enclosingMark].contains($0.properties.generalCategory)
        }
        return String(String.UnicodeScalarView(scalars)).lowercased(with: textLocale)
    }

    static func matches(query: String, text: String) -> Bool {
        let haystack = fold(text)
        return query.unicodeScalars.split(whereSeparator: separator).allSatisfy {
            haystack.contains(fold(String(String.UnicodeScalarView($0))))
        }
    }

    /// Explicit shared delimiter set avoids native Char/Character whitespace disagreements.
    private static func separator(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0x9...0xD, 0x20, 0x85, 0xA0, 0x1680, 0x2000...0x200A, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000: return true
        default: return false
        }
    }
}
