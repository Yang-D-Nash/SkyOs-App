import CoreText
import Foundation

/// Single place to swap the Skydown typefaces (Android twin: `ui/theme/SkydownFonts.kt`).
///
/// The bespoke editorial face comes from the SKYDOWN website; the other faces come from google/fonts.
/// Files live in `Resources/Fonts` with the same
/// lowercase file names as `androidApp/src/main/res/font`. Licence texts live in `Resources/Licenses`.
/// To exchange a face: replace the `.ttf` on both platforms, update `postScriptName`, the licence entry and,
/// if needed, the floors below.
enum SkydownFonts {
    struct Face {
        let file: String
        let postScriptName: String
    }

    /// Sedgwick Ave Display: display and logo headlines only.
    static let display = Face(file: "sedgwick_ave_display_regular", postScriptName: "SedgwickAveDisplay-Regular")
    /// Rubik Spray Paint: hero and splash moments (≥ `sprayMinimumSize`).
    static let spray = Face(file: "rubik_spray_paint_regular", postScriptName: "RubikSprayPaint-Regular")
    /// Caveat Brush: accents and short titles.
    static let brush = Face(file: "caveat_brush_regular", postScriptName: "CaveatBrush-Regular")
    static let editorial = Face(file: "skydown_brush_regular", postScriptName: "SKYDOWNBrush-Regular")
    /// Permanent Marker: badges and calls to action.
    static let marker = Face(file: "permanent_marker_regular", postScriptName: "PermanentMarker-Regular")
    /// Inter (static instances of the google/fonts variable font, opsz 14): every other text.
    static let interRegular = Face(file: "inter_regular", postScriptName: "Inter-Regular")
    static let interMedium = Face(file: "inter_medium", postScriptName: "Inter-Medium")
    static let interSemiBold = Face(file: "inter_semibold", postScriptName: "Inter-SemiBold")

    /// Smallest point size for Sedgwick, Caveat Brush and Permanent Marker at every Dynamic Type size.
    static let brushMinimumSize: CGFloat = 24
    /// Smallest point size for Rubik Spray Paint at every Dynamic Type size.
    static let sprayMinimumSize: CGFloat = 30
    /// Display line height window (multiple of the font size).
    static let displayLineHeight: ClosedRange<CGFloat> = 1.1...1.2

    static let graffitiFaces: [Face] = [display, spray, brush, editorial, marker, interRegular, interMedium, interSemiBold]

    /// Registers the bundled graffiti faces for this process (idempotent; CoreText ignores duplicates).
    static func register() {
        for face in graffitiFaces {
            guard let url = Bundle.main.url(forResource: face.file, withExtension: "ttf", subdirectory: "Resources/Fonts")
                ?? Bundle.main.url(forResource: face.file, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

/// One bundled typeface with its licence, shown on the Open-Source-Lizenzen screen.
struct SkydownFontLicense: Identifiable, Hashable {
    let name: String
    let role: String
    let copyright: String
    let licenseName: String
    /// Resource name of the licence text (`.txt`) in `Resources/Licenses`.
    let licenseFile: String

    var id: String { name }

    /// Full licence text from the bundle, or nil if the file is missing.
    var fullText: String? {
        guard let url = Bundle.main.url(forResource: licenseFile, withExtension: "txt", subdirectory: "Resources/Licenses")
            ?? Bundle.main.url(forResource: licenseFile, withExtension: "txt") else { return nil }
        return try? String(contentsOf: url, encoding: .utf8)
    }

    static let bundledFonts: [SkydownFontLicense] = [
        SkydownFontLicense(
            name: "Sedgwick Ave Display",
            role: "Display & Logo",
            copyright: "Copyright 2017 The Sedgwick Ave Project Authors (https://github.com/googlefonts/sedgwickave)",
            licenseName: "SIL Open Font License 1.1",
            licenseFile: "license_sedgwick_ave_display"
        ),
        SkydownFontLicense(
            name: "Rubik Spray Paint",
            role: "Hero & Splash",
            copyright: "Copyright 2020 The Rubik Filtered Project Authors (https://github.com/NaN-xyz/Rubik-Filtered)",
            licenseName: "SIL Open Font License 1.1",
            licenseFile: "license_rubik_spray_paint"
        ),
        SkydownFontLicense(
            name: "Caveat Brush",
            role: "Akzente & kurze Titel",
            copyright: "Copyright 2015 Google Inc. All Rights Reserved.",
            licenseName: "SIL Open Font License 1.1",
            licenseFile: "license_caveat_brush"
        ),
        SkydownFontLicense(
            name: "Permanent Marker",
            role: "Badges & CTAs",
            copyright: "Copyright (c) 2010 by Font Diner, Inc. All rights reserved.",
            licenseName: "Apache License 2.0",
            licenseFile: "license_permanent_marker"
        ),
        SkydownFontLicense(
            name: "Inter",
            role: "Interface & Fließtext",
            copyright: "Copyright 2020 The Inter Project Authors (https://github.com/rsms/inter)",
            licenseName: "SIL Open Font License 1.1",
            licenseFile: "license_inter"
        ),
    ]
}
