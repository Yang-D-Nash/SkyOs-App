import Foundation

enum ProductionClientSegment: String, CaseIterable, Identifiable {
    case business
    case privateClient = "private"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .business:
            return "Business / Marke"
        case .privateClient:
            return "Privat / Moment"
        }
    }

    var badge: String {
        switch self {
        case .business:
            return "Business"
        case .privateClient:
            return "Privat"
        }
    }

    var subtitle: String {
        switch self {
        case .business:
            return "Recruiting, Imagefilm, Ads oder Eventkommunikation mit klarer Conversion."
        case .privateClient:
            return "Hochzeit, Feier, Family Story oder persoenliches Content-Paket."
        }
    }

    var detail: String {
        switch self {
        case .business:
            return "Fokus auf Ziel, Plattform, Nutzungsrechte und eine professionelle Budgetbasis."
        case .privateClient:
            return "Fokus auf Moment, Ablauf, Location und eine transparente private Budgetspanne."
        }
    }

    var systemImage: String {
        switch self {
        case .business:
            return "briefcase.fill"
        case .privateClient:
            return "heart.fill"
        }
    }

    var dayRate: Int {
        switch self {
        case .business:
            return 850
        case .privateClient:
            return 490
        }
    }

    var contactContextLabel: String {
        switch self {
        case .business:
            return "Firma"
        case .privateClient:
            return "Anlass / Ort"
        }
    }
}

enum ProductionProjectKind: String, CaseIterable, Identifiable {
    case recruitingVideo = "recruiting_video"
    case imageFilm = "imagefilm"
    case socialMediaAds = "social_media_ads"
    case eventFilm = "eventfilm"
    case weddingFilm = "wedding_film"
    case privateEventFilm = "private_event_film"
    case familyStory = "family_story"
    case creatorPackage = "creator_package"

    var id: String { rawValue }

    var segment: ProductionClientSegment {
        switch self {
        case .recruitingVideo, .imageFilm, .socialMediaAds, .eventFilm:
            return .business
        case .weddingFilm, .privateEventFilm, .familyStory, .creatorPackage:
            return .privateClient
        }
    }

    var title: String {
        switch self {
        case .recruitingVideo:
            return "Recruiting Video"
        case .imageFilm:
            return "Imagefilm"
        case .socialMediaAds:
            return "Social Media Ads"
        case .eventFilm:
            return "Eventfilm"
        case .weddingFilm:
            return "Hochzeitsfilm"
        case .privateEventFilm:
            return "Private Feier"
        case .familyStory:
            return "Family Story"
        case .creatorPackage:
            return "Creator Paket"
        }
    }

    var subtitle: String {
        switch self {
        case .recruitingVideo:
            return "Employer Story, Team-Atmosphaere und klare Bewerber-Conversion."
        case .imageFilm:
            return "Markenfilm mit Premium-Look fuer Website, Pitch und Kampagne."
        case .socialMediaAds:
            return "Performance Clips fuer schnelle Iteration auf Social Channels."
        case .eventFilm:
            return "Highlights, Stimmung und Recap fuer Live-Momente."
        case .weddingFilm:
            return "Cinematic Highlightfilm fuer Trauung, Feier und die wichtigsten Stimmen."
        case .privateEventFilm:
            return "Premium Recap fuer Geburtstag, Taufe, Jubilaeum oder private Veranstaltung."
        case .familyStory:
            return "Persoenlicher Mini-Film fuer Familie, Zuhause, Reise oder Erinnerungen."
        case .creatorPackage:
            return "Kompaktes Shooting fuer Reels, Portrait-Clips und Social Content."
        }
    }

    var basePrice: Int {
        switch self {
        case .recruitingVideo:
            return 1_450
        case .imageFilm:
            return 2_400
        case .socialMediaAds:
            return 950
        case .eventFilm:
            return 1_650
        case .weddingFilm:
            return 1_450
        case .privateEventFilm:
            return 890
        case .familyStory:
            return 590
        case .creatorPackage:
            return 390
        }
    }

    var systemImage: String {
        switch self {
        case .recruitingVideo:
            return "person.2.crop.square.stack"
        case .imageFilm:
            return "sparkles.tv"
        case .socialMediaAds:
            return "megaphone"
        case .eventFilm:
            return "calendar.badge.play"
        case .weddingFilm:
            return "heart.circle.fill"
        case .privateEventFilm:
            return "gift.fill"
        case .familyStory:
            return "person.3.fill"
        case .creatorPackage:
            return "camera.fill"
        }
    }
}

struct ProductionExtraOption: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let price: Int
    let systemImage: String
}

enum ProductionCalculatorCatalog {
    static let dayRate = 850
    static let privateDayRate = 490
    static let clientSegments = ProductionClientSegment.allCases
    static let projectTypes = ProductionProjectKind.allCases
    static let minimumEstimatedTotal = projectTypes
        .map { $0.basePrice + $0.segment.dayRate }
        .min() ?? 0

    static func projectTypes(for segment: ProductionClientSegment) -> [ProductionProjectKind] {
        projectTypes.filter { $0.segment == segment }
    }

    static let extras: [ProductionExtraOption] = [
        ProductionExtraOption(
            id: "drone",
            title: "Drohnenaufnahmen",
            detail: "Luftbilder fuer Establishing Shots und starke Uebergaenge.",
            price: 290,
            systemImage: "camera.aperture"
        ),
        ProductionExtraOption(
            id: "voiceover",
            title: "Sprecher/Voiceover",
            detail: "Gefuehrte Erzaehlspur fuer Story, Recruiting oder Erklaerung.",
            price: 190,
            systemImage: "waveform"
        ),
        ProductionExtraOption(
            id: "photography",
            title: "Fotografie",
            detail: "Begleitende Still Assets fuer Website und Social Media.",
            price: 260,
            systemImage: "camera"
        ),
        ProductionExtraOption(
            id: "subtitles",
            title: "Untertitel",
            detail: "Optimiert fuer mobile Nutzung, Ads und barrierearme Ausspielung.",
            price: 90,
            systemImage: "captions.bubble"
        ),
        ProductionExtraOption(
            id: "social_cuts",
            title: "Social Media Cuts",
            detail: "Zusatzformate fuer Reels, Shorts, Stories und Paid Social.",
            price: 350,
            systemImage: "rectangle.stack.badge.play"
        )
    ]
}

enum ProductionPricingDisclosure {
    static let vatRatePercent = 19
    static let vatIncludedShort = "inkl. 19 % MwSt."
    static let grossEstimateLabel = "Unverbindlicher Brutto-Richtwert"
    static let grossEstimateDetail = "Alle Werte sind Brutto-Richtwerte inkl. 19 % MwSt. und kein verbindliches Angebot."
    static let scopeCaveat = "Finale Preise koennen je nach Location, Fahrt, Nutzungsrechten, Timing, Kuenstler-/Sprecherhonoraren und konkretem Leistungsumfang abweichen."
}

enum ProductionCalculatorStep: Int, CaseIterable, Identifiable {
    case clientSegment
    case projectType
    case shootDays
    case extras
    case result

    var id: Int { rawValue }

    var eyebrow: String {
        switch self {
        case .clientSegment:
            return "Kunde"
        case .projectType:
            return "Projekt"
        case .shootDays:
            return "Dreh"
        case .extras:
            return "Scope"
        case .result:
            return "Budget"
        }
    }

    var question: String {
        switch self {
        case .clientSegment:
            return "Fuer wen ist die Produktion gedacht?"
        case .projectType:
            return "Welcher Produktionsrahmen passt zu deinem Ziel?"
        case .shootDays:
            return "Wie viele Drehtage brauchst du?"
        case .extras:
            return "Welche Zusatzleistungen sollen in die Schaetzung?"
        case .result:
            return "Deine unverbindliche Budgeteinschaetzung"
        }
    }

    var primaryActionTitle: String {
        switch self {
        case .clientSegment, .projectType, .shootDays:
            return "Weiter"
        case .extras:
            return "Ergebnis anzeigen"
        case .result:
            return "Kostenlose Beratung anfragen"
        }
    }
}

struct ProductionQuoteLine: Identifiable, Equatable {
    enum Kind: Equatable {
        case base
        case shootDays
        case extra
    }

    let id: String
    let title: String
    let detail: String
    let amount: Int
    let kind: Kind
}

struct ProductionCalculatorLeadDraft: Equatable {
    let clientSegment: ProductionClientSegment
    let projectType: ProductionProjectKind
    let shootDays: Int
    let dayRate: Int
    let selectedExtras: [ProductionExtraOption]
    let totalPrice: Int
    let breakdown: [ProductionQuoteLine]

    var subject: String {
        "Kostenlose Beratung fuer \(clientSegment.badge): \(projectType.title)"
    }

    var body: String {
        var lines: [String] = [
            "Hallo Skydown Team,",
            "",
            "ich moechte eine kostenlose Beratung fuer eine Videoproduktion anfragen.",
            "",
            "Kundentyp: \(clientSegment.title)",
            "Projektart: \(projectType.title)",
            "Drehtage: \(shootDays)",
            "Tagessatz: \(ProductionPriceFormatter.euro(dayRate))",
            "Zusatzleistungen: \(selectedExtras.isEmpty ? "Keine" : selectedExtras.map(\.title).joined(separator: ", "))",
            "Budget-Richtwert: \(ProductionPriceFormatter.euro(totalPrice))",
            "Preis-Hinweis: \(ProductionPricingDisclosure.grossEstimateDetail) \(ProductionPricingDisclosure.scopeCaveat)",
            "",
            "Preisaufschluesselung:"
        ]

        lines.append(contentsOf: breakdown.map { "- \($0.title): \(ProductionPriceFormatter.euro($0.amount))" })
        lines.append(contentsOf: ["", "Viele Gruesse"])
        return lines.joined(separator: "\n")
    }
}

struct ProductionLeadContactDraft: Equatable {
    var name = ""
    var email = ""
    var company = ""
    var phone = ""
    var message = ""
    var acceptsContact = false

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedCompany: String {
        company.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedPhone: String {
        phone.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedMessage: String {
        message.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isEmailValid: Bool {
        let parts = trimmedEmail.split(separator: "@")
        guard parts.count == 2,
              let domain = parts.last,
              domain.contains(".") else {
            return false
        }
        return trimmedEmail.count >= 6
    }

    var canSubmit: Bool {
        !trimmedName.isEmpty && isEmailValid && acceptsContact
    }
}

struct ProductionConsultationRequest: Equatable {
    let quote: ProductionCalculatorLeadDraft
    let contact: ProductionLeadContactDraft

    var subject: String {
        quote.subject
    }

    var body: String {
        var lines: [String] = [
            "Neue Beratungsanfrage ueber den Produktionskalkulator",
            "",
            "Kontakt:",
            "Name: \(contact.trimmedName)",
            "E-Mail: \(contact.trimmedEmail)",
            "\(quote.clientSegment.contactContextLabel): \(contact.trimmedCompany.isEmpty ? "Nicht angegeben" : contact.trimmedCompany)",
            "Telefon/WhatsApp: \(contact.trimmedPhone.isEmpty ? "Nicht angegeben" : contact.trimmedPhone)",
            "",
            "Projekt:",
            "Kundentyp: \(quote.clientSegment.title)",
            "Projektart: \(quote.projectType.title)",
            "Drehtage: \(quote.shootDays)",
            "Tagessatz: \(ProductionPriceFormatter.euro(quote.dayRate))",
            "Zusatzleistungen: \(quote.selectedExtras.isEmpty ? "Keine" : quote.selectedExtras.map(\.title).joined(separator: ", "))",
            "Budget-Richtwert: \(ProductionPriceFormatter.euro(quote.totalPrice))",
            "Preis-Hinweis: \(ProductionPricingDisclosure.grossEstimateDetail) \(ProductionPricingDisclosure.scopeCaveat)",
            "",
            "Preisaufschluesselung:"
        ]

        lines.append(contentsOf: quote.breakdown.map { "- \($0.title): \(ProductionPriceFormatter.euro($0.amount))" })

        if !contact.trimmedMessage.isEmpty {
            lines.append(contentsOf: ["", "Nachricht:", contact.trimmedMessage])
        }

        return lines.joined(separator: "\n")
    }
}

enum ProductionPriceFormatter {
    static func euro(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        formatter.locale = Locale(identifier: "de_DE")

        return formatter.string(from: NSNumber(value: amount)) ?? "\(amount) EUR"
    }
}
