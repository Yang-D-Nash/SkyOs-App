import CoreText
import SwiftUI
import UIKit

enum AppTypography {
    private enum DisplayWeight {
        case regular
        case medium
        case semibold
        case bold
        case extraBold

        var postScriptName: String {
            switch self {
            // SKYDOWN Deep: Bodoni Moda (as in the offer book) for editorial roles.
            // ExtraBold stays the shared Syne poster face of the Home opening.
            case .regular, .medium, .semibold:
                return "SKYBodoni-Mid"
            case .bold:
                return "SKYBodoni-DisplayBold"
            case .extraBold:
                return "Syne-ExtraBold"
            }
        }

        var fallbackWeight: UIFont.Weight {
            switch self {
            case .regular:
                return .regular
            case .medium:
                return .medium
            case .semibold:
                return .semibold
            case .bold:
                return .bold
            case .extraBold:
                return .heavy
            }
        }

        var fallbackSwiftUIWeight: Font.Weight {
            switch self {
            case .regular:
                return .regular
            case .medium:
                return .medium
            case .semibold:
                return .semibold
            case .bold:
                return .bold
            case .extraBold:
                return .heavy
            }
        }
    }

    private enum BrushWeight {
        case regular

        var postScriptName: String {
            switch self {
            case .regular:
                return "Awergy-Regular"
            }
        }
    }

    private enum InterfaceWeight {
        case regular
        case medium
        case semibold
        case bold

        var uiKitWeight: UIFont.Weight {
            switch self {
            case .regular:
                return .regular
            case .medium:
                return .medium
            case .semibold:
                return .semibold
            case .bold:
                return .bold
            }
        }

        var swiftUIWeight: Font.Weight {
            switch self {
            case .regular:
                return .regular
            case .medium:
                return .medium
            case .semibold:
                return .semibold
            case .bold:
                return .bold
            }
        }
    }

    private static let bundledFonts: [(name: String, ext: String)] = [
        ("Awergy-Regular", "otf"),
        ("Syne-Regular", "ttf"),
        ("Syne-Medium", "ttf"),
        ("Syne-SemiBold", "ttf"),
        ("Syne-Bold", "ttf"),
        ("Syne-ExtraBold", "ttf"),
        ("SKYBodoni-DisplayBold", "ttf"),
        ("SKYBodoni-DisplayItalic", "ttf"),
        ("SKYBodoni-Mid", "ttf"),
        ("SKYBarlowCondensed-SemiBold", "ttf"),
        ("SKYBarlowCondensed-Bold", "ttf"),
    ]

    static func configure() {
        registerFontsIfNeeded()
        configureAppearance()
    }

    static var heroEyebrow: Font {
        labelFont(size: 14, relativeTo: .caption, postScriptName: "BarlowCondensed-Bold")
    }

    static var sectionEyebrow: Font {
        labelFont(size: 13, relativeTo: .caption, postScriptName: "BarlowCondensed-SemiBold")
    }

    /// Condensed camera-slate labels (Barlow Condensed), falling back to the system face.
    private static func labelFont(size: CGFloat, relativeTo textStyle: Font.TextStyle, postScriptName: String) -> Font {
        if UIFont(name: postScriptName, size: size) != nil {
            return .custom(postScriptName, size: size, relativeTo: textStyle)
        }
        return .system(textStyle, design: .default).weight(.semibold)
    }

    static var heroTitle: Font {
        brushFont(size: 38, relativeTo: .largeTitle)
    }

    static var cinemaSignature: Font {
        brushFont(size: 52, relativeTo: .largeTitle)
    }
    static var cinemaEditorialTitle: Font {
        displayFont(size: SkydownCinemaTokens.editorialTitleSize, relativeTo: .largeTitle, weight: .bold)
    }
    /// SKYDOWN Deep: the Home opening headline uses Bodoni Moda Display, like the offer book.
    static func cinemaEntryTitle(size: CGFloat) -> Font {
        displayFont(size: size, relativeTo: .largeTitle, weight: .bold)
    }

    static var heroSubtitle: Font {
        interfaceFont(size: 17.0, relativeTo: .body, weight: .medium)
    }

    static var sectionTitle: Font {
        displayFont(size: 31, relativeTo: .title2, weight: .bold)
    }

    static var sectionHeadline: Font {
        interfaceFont(size: 18.5, relativeTo: .headline, weight: .semibold)
    }

    static var workspaceTitle: Font {
        interfaceFont(size: SkydownWorldHeaderTokens.workspaceTitleSize, relativeTo: .headline, weight: .semibold)
    }

    static var cardTitle: Font {
        displayFont(size: 22, relativeTo: .title3, weight: .semibold)
    }

    /// Kompaktes Awergy-Brush-Label (Music-Katalog: Künstlernamen-Buttons).
    static var musicArtistName: Font {
        brushFont(size: 17.5, relativeTo: .headline)
    }

    static var body: Font {
        interfaceFont(size: 17.0, relativeTo: .body, weight: .regular)
    }

    static var bodyCaption: Font {
        interfaceFont(size: 13.4, relativeTo: .caption, weight: .medium)
    }

    static var buttonLabel: Font {
        interfaceFont(size: 14.2, relativeTo: .subheadline, weight: .semibold)
    }
    static var primaryAction: Font {
        interfaceFont(size: 17, relativeTo: .body, weight: .semibold)
    }

    static var metricLabel: Font {
        interfaceFont(size: 16.2, relativeTo: .headline, weight: .semibold)
    }

    static var listTitle: Font {
        interfaceFont(size: 16.2, relativeTo: .headline, weight: .semibold)
    }

    static var listMeta: Font {
        interfaceFont(size: 12.8, relativeTo: .caption, weight: .medium)
    }

    static var editorialBody: Font {
        interfaceFont(size: 16.2, relativeTo: .body, weight: .regular)
    }

    static var editorialCaption: Font {
        interfaceFont(size: 13.4, relativeTo: .caption, weight: .medium)
    }

    static var editorialFootnote: Font {
        interfaceFont(size: 12.6, relativeTo: .footnote, weight: .medium)
    }

    static var tabBarLabelUIFont: UIFont {
        interfaceUIFont(size: 11.5, textStyle: .caption1, weight: .medium)
    }

    private static func displayFont(
        size: CGFloat,
        relativeTo textStyle: Font.TextStyle,
        weight: DisplayWeight = .semibold
    ) -> Font {
        if UIFont(name: weight.postScriptName, size: size) != nil {
            return .custom(weight.postScriptName, size: size, relativeTo: textStyle)
        }

        return fallbackDisplayFont(size: size, relativeTo: textStyle, weight: weight)
    }

    private static func brushFont(
        size: CGFloat,
        relativeTo textStyle: Font.TextStyle
    ) -> Font {
        if UIFont(name: BrushWeight.regular.postScriptName, size: size) != nil {
            return .custom(BrushWeight.regular.postScriptName, size: size, relativeTo: textStyle)
        }

        return fallbackDisplayFont(size: size, relativeTo: textStyle, weight: .bold)
    }

    private static func interfaceFont(
        size: CGFloat,
        relativeTo textStyle: Font.TextStyle,
        weight: InterfaceWeight = .regular
    ) -> Font {
        // Keep expressive typography in displayFont/brushFont. Interface text
        // follows the platform's readable, accessible semantic text styles.
        return Font.system(textStyle, design: .default).weight(weight.swiftUIWeight)
    }

    private static func interfaceUIFont(
        size: CGFloat,
        textStyle: UIFont.TextStyle,
        weight: InterfaceWeight = .regular
    ) -> UIFont {
        let baseFont = UIFont.systemFont(ofSize: size, weight: weight.uiKitWeight)
        return UIFontMetrics(forTextStyle: textStyle).scaledFont(for: baseFont)
    }

    private static func registerFontsIfNeeded() {
        for font in bundledFonts {
            guard let fontURL = Bundle.main.url(
                forResource: font.name,
                withExtension: font.ext,
                subdirectory: "Resources/Fonts"
            ) ?? Bundle.main.url(forResource: font.name, withExtension: font.ext) else {
                continue
            }

            CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, nil)
        }
    }

    private static func configureAppearance() {
        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.configureWithTransparentBackground()
        navigationAppearance.titleTextAttributes = [
            .font: interfaceUIFont(size: 18.5, textStyle: .headline, weight: .semibold)
        ]
        navigationAppearance.largeTitleTextAttributes = [
            .font: interfaceUIFont(size: 34, textStyle: .largeTitle, weight: .bold)
        ]

        UINavigationBar.appearance().standardAppearance = navigationAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationAppearance
        UINavigationBar.appearance().compactAppearance = navigationAppearance
    }

    private static func fallbackDisplayFont(
        size: CGFloat,
        relativeTo textStyle: Font.TextStyle,
        weight: DisplayWeight
    ) -> Font {
        switch textStyle {
        case .largeTitle:
            return .system(textStyle, design: .rounded).weight(.bold)
        case .title, .title2, .title3, .headline:
            return .system(textStyle, design: .rounded).weight(weight.fallbackSwiftUIWeight)
        case .caption, .caption2, .footnote:
            return .system(textStyle, design: .rounded).weight(.medium)
        default:
            return .system(textStyle, design: .rounded).weight(.regular)
        }
    }
}
