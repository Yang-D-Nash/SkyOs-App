import Foundation

enum MerchandiseVariantResolver {
    static func availableSizes(for item: MerchandiseItem, color: String? = nil, includeUnavailable: Bool = false) -> [String] {
        let normalizedColor = color?.normalizedVariantValue
        return deduplicated(item.variants.compactMap { variant in
            guard includeUnavailable || variant.availableForSale,
                  !variant.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  normalizedColor == nil || variant.color?.normalizedVariantValue == normalizedColor else { return nil }
            return variant.size?.trimmedNonEmpty
        })
    }

    static func availableColors(for item: MerchandiseItem, size: String?, includeUnavailable: Bool = false) -> [String] {
        let normalizedSize = size?.normalizedVariantValue
        return deduplicated(
            item.variants.compactMap { variant in
                guard includeUnavailable || variant.availableForSale else { return nil }
                guard !variant.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
                guard normalizedSize == nil || variant.size?.normalizedVariantValue == normalizedSize else {
                    return nil
                }
                return variant.color?.trimmedNonEmpty
            }
        )
    }

    static func resolveVariant(
        for item: MerchandiseItem,
        size: String,
        color: String?,
        requiresAvailability: Bool = true
    ) throws -> MerchandiseVariant {
        guard !item.variants.isEmpty else {
            throw NSError(
                domain: "MerchandiseVariantResolver",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "Für \(item.name) sind keine Katalogvarianten hinterlegt."]
            )
        }

        let ids = item.variants.map { $0.id.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard !ids.contains(""), Set(ids).count == ids.count else {
            throw NSError(domain: "MerchandiseVariantResolver", code: 409,
                userInfo: [NSLocalizedDescriptionKey: "Varianten sind nicht eindeutig konfiguriert. Bitte Katalog aktualisieren."])
        }

        guard let normalizedSize = size.normalizedVariantValue else {
            throw NSError(
                domain: "MerchandiseVariantResolver",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "Bitte wähle eine Größe."]
            )
        }

        let normalizedColor = color?.normalizedVariantValue
        let matches = item.variants.filter { variant in
            variant.size?.normalizedVariantValue == normalizedSize &&
            variant.color?.normalizedVariantValue == normalizedColor
        }

        if let exactMatch = matches.only {
            guard !requiresAvailability || exactMatch.availableForSale else {
                throw NSError(domain: "MerchandiseVariantResolver", code: 409,
                    userInfo: [NSLocalizedDescriptionKey: "Diese Variante ist aktuell nicht verfügbar."])
            }
            return exactMatch
        }

        if matches.isEmpty {
            let detail = color?.trimmedNonEmpty.map { " / \($0)" } ?? ""
            throw NSError(
                domain: "MerchandiseVariantResolver",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "Keine passende Variante für \(size)\(detail) gefunden."]
            )
        }

        throw NSError(
            domain: "MerchandiseVariantResolver",
            code: 409,
            userInfo: [NSLocalizedDescriptionKey: "Mehrere Varianten für diese Auswahl gefunden."]
        )
    }

    private static func deduplicated(_ values: [String]) -> [String] {
        var seen: Set<String> = []
        return values.filter {
            let normalized = $0.lowercased()
            return seen.insert(normalized).inserted
        }
    }
}

private extension String {
    var trimmedNonEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    var normalizedVariantValue: String? {
        trimmedNonEmpty?.lowercased()
    }
}

private extension Array {
    var only: Element? {
        count == 1 ? first : nil
    }
}
