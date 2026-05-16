import Foundation

enum ProductionProjectKind: String, CaseIterable, Identifiable {
    case recruitingVideo = "recruiting_video"
    case imageFilm = "imagefilm"
    case socialMediaAds = "social_media_ads"
    case eventFilm = "eventfilm"

    var id: String { rawValue }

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
        }
    }

    var basePrice: Int {
        switch self {
        case .recruitingVideo:
            return 2_500
        case .imageFilm:
            return 4_000
        case .socialMediaAds:
            return 1_800
        case .eventFilm:
            return 3_000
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
    static let dayRate = 1_200
    static let projectTypes = ProductionProjectKind.allCases

    static let extras: [ProductionExtraOption] = [
        ProductionExtraOption(
            id: "drone",
            title: "Drohnenaufnahmen",
            detail: "Luftbilder fuer Establishing Shots und starke Uebergaenge.",
            price: 500,
            systemImage: "camera.aperture"
        ),
        ProductionExtraOption(
            id: "voiceover",
            title: "Sprecher/Voiceover",
            detail: "Gefuehrte Erzaehlspur fuer Story, Recruiting oder Erklaerung.",
            price: 300,
            systemImage: "waveform"
        ),
        ProductionExtraOption(
            id: "photography",
            title: "Fotografie",
            detail: "Begleitende Still Assets fuer Website und Social Media.",
            price: 400,
            systemImage: "camera"
        ),
        ProductionExtraOption(
            id: "subtitles",
            title: "Untertitel",
            detail: "Optimiert fuer mobile Nutzung, Ads und barrierearme Ausspielung.",
            price: 150,
            systemImage: "captions.bubble"
        ),
        ProductionExtraOption(
            id: "social_cuts",
            title: "Social Media Cuts",
            detail: "Zusatzformate fuer Reels, Shorts, Stories und Paid Social.",
            price: 600,
            systemImage: "rectangle.stack.badge.play"
        )
    ]
}

enum ProductionCalculatorStep: Int, CaseIterable, Identifiable {
    case projectType
    case shootDays
    case extras
    case result

    var id: Int { rawValue }

    var eyebrow: String {
        switch self {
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
        case .projectType:
            return "Welche Art von Videoproduktion planst du?"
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
        case .projectType, .shootDays:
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
    let projectType: ProductionProjectKind
    let shootDays: Int
    let selectedExtras: [ProductionExtraOption]
    let totalPrice: Int
    let breakdown: [ProductionQuoteLine]

    var subject: String {
        "Kostenlose Beratung fuer \(projectType.title)"
    }

    var body: String {
        var lines: [String] = [
            "Hallo Skydown Team,",
            "",
            "ich moechte eine kostenlose Beratung fuer eine Videoproduktion anfragen.",
            "",
            "Projektart: \(projectType.title)",
            "Drehtage: \(shootDays)",
            "Zusatzleistungen: \(selectedExtras.isEmpty ? "Keine" : selectedExtras.map(\.title).joined(separator: ", "))",
            "Geschaetztes Budget: \(ProductionPriceFormatter.euro(totalPrice))",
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
            "Firma: \(contact.trimmedCompany.isEmpty ? "Nicht angegeben" : contact.trimmedCompany)",
            "Telefon/WhatsApp: \(contact.trimmedPhone.isEmpty ? "Nicht angegeben" : contact.trimmedPhone)",
            "",
            "Projekt:",
            "Projektart: \(quote.projectType.title)",
            "Drehtage: \(quote.shootDays)",
            "Zusatzleistungen: \(quote.selectedExtras.isEmpty ? "Keine" : quote.selectedExtras.map(\.title).joined(separator: ", "))",
            "Geschaetztes Budget: \(ProductionPriceFormatter.euro(quote.totalPrice))",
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
