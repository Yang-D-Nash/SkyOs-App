//
//  Appcolors.swift
//  Skydown App
//
//  Created by Yang D. Nash on 24.07.25.
//

import SwiftUI

/// SKYDOWN Deep: accent and night base come from the SKYDOWN skyline logo (steel / cloud / night).
struct AppColors {
    static func accent(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 46/255, green: 74/255, blue: 107/255)
        case .dark:
            return Color(red: 159/255, green: 184/255, blue: 207/255)
        @unknown default:
            return Color(red: 46/255, green: 74/255, blue: 107/255)
        }
    }

    static func accentMystic(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 113/255, green: 54/255, blue: 184/255)
        case .dark:
            return Color(red: 183/255, green: 134/255, blue: 255/255)
        @unknown default:
            return Color(red: 113/255, green: 54/255, blue: 184/255)
        }
    }

    static func accentHighlight(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 134/255, green: 80/255, blue: 21/255)
        case .dark:
            return Color(red: 255/255, green: 192/255, blue: 106/255)
        @unknown default:
            return Color(red: 134/255, green: 80/255, blue: 21/255)
        }
    }

    static func success(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 39/255, green: 104/255, blue: 83/255)
        case .dark:
            return Color(red: 168/255, green: 222/255, blue: 200/255)
        @unknown default:
            return Color(red: 39/255, green: 104/255, blue: 83/255)
        }
    }

    static func error(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 174/255, green: 47/255, blue: 64/255)
        case .dark:
            return Color(red: 255/255, green: 126/255, blue: 141/255)
        @unknown default:
            return Color(red: 174/255, green: 47/255, blue: 64/255)
        }
    }

    static func primaryBackground(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 246/255, green: 243/255, blue: 238/255)
        case .dark:
            return Color(red: 4/255, green: 6/255, blue: 11/255)
        @unknown default:
            return Color(red: 246/255, green: 243/255, blue: 238/255)
        }
    }

    static func secondaryBackground(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 233/255, green: 237/255, blue: 245/255)
        case .dark:
            return Color(red: 11/255, green: 19/255, blue: 36/255)
        @unknown default:
            return Color(red: 233/255, green: 237/255, blue: 245/255)
        }
    }

    /// Neutral 1-pt edge for cards and rows (design 03.12.): quiet, never brand-coloured.
    static func hairline(for colorScheme: ColorScheme) -> Color {
        text(for: colorScheme).opacity(colorScheme == .dark ? 0.10 : 0.08)
    }

    static func cardBackground(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 255/255, green: 252/255, blue: 246/255)
        case .dark:
            return Color(red: 18/255, green: 30/255, blue: 52/255)
        @unknown default:
            return Color(red: 255/255, green: 252/255, blue: 246/255)
        }
    }

    static func text(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 17/255, green: 26/255, blue: 43/255)
        case .dark:
            return Color(red: 245/255, green: 242/255, blue: 234/255)
        @unknown default:
            return Color(red: 17/255, green: 26/255, blue: 43/255)
        }
    }

    static func secondaryText(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 50/255, green: 66/255, blue: 90/255)
        case .dark:
            return Color(red: 208/255, green: 220/255, blue: 240/255)
        @unknown default:
            return Color(red: 50/255, green: 66/255, blue: 90/255)
        }
    }

    static func luminanceLift(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 255/255, green: 248/255, blue: 235/255)
        case .dark:
            return Color(red: 229/255, green: 232/255, blue: 255/255)
        @unknown default:
            return Color(red: 255/255, green: 248/255, blue: 235/255)
        }
    }

    static func cinematicShadow(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 9/255, green: 17/255, blue: 38/255)
        case .dark:
            return Color(red: 2/255, green: 4/255, blue: 11/255)
        @unknown default:
            return Color(red: 9/255, green: 17/255, blue: 38/255)
        }
    }

    static func spotify(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 30/255, green: 215/255, blue: 96/255)
        case .dark:
            return Color(red: 30/255, green: 215/255, blue: 96/255)
        @unknown default:
            return Color(red: 30/255, green: 215/255, blue: 96/255)
        }
    }

    static func spotifySurface(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 30/255, green: 215/255, blue: 96/255).opacity(0.12)
        case .dark:
            return Color(red: 30/255, green: 215/255, blue: 96/255).opacity(0.11)
        @unknown default:
            return Color(red: 30/255, green: 215/255, blue: 96/255).opacity(0.12)
        }
    }

    static func youtube(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 255/255, green: 49/255, blue: 81/255)
        case .dark:
            return Color(red: 255/255, green: 92/255, blue: 116/255)
        @unknown default:
            return Color(red: 255/255, green: 49/255, blue: 81/255)
        }
    }

    static func youtubeDeep(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 184/255, green: 21/255, blue: 56/255)
        case .dark:
            return Color(red: 214/255, green: 43/255, blue: 84/255)
        @unknown default:
            return Color(red: 184/255, green: 21/255, blue: 56/255)
        }
    }

    static func youtubeSurface(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return youtube(for: colorScheme).opacity(0.12)
        case .dark:
            return youtube(for: colorScheme).opacity(0.18)
        @unknown default:
            return youtube(for: colorScheme).opacity(0.12)
        }
    }

    static func instagramStart(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 131/255, green: 58/255, blue: 180/255)
        case .dark:
            return Color(red: 176/255, green: 92/255, blue: 255/255)
        @unknown default:
            return Color(red: 131/255, green: 58/255, blue: 180/255)
        }
    }

    static func instagramEnd(for colorScheme: ColorScheme) -> Color {
        switch colorScheme {
        case .light:
            return Color(red: 253/255, green: 29/255, blue: 29/255)
        case .dark:
            return Color(red: 255/255, green: 154/255, blue: 111/255)
        @unknown default:
            return Color(red: 253/255, green: 29/255, blue: 29/255)
        }
    }

    /// Opaque distance planes: decorative world lights are composed above, never used as text backing.
    /// secondaryAccent remains a source-compatible parameter; the world owns decorative hue.
    static func screenGradient(
        for colorScheme: ColorScheme,
        secondaryAccent: Color? = nil
    ) -> LinearGradient {
        let dark = colorScheme == .dark
        return LinearGradient(stops: [
            .init(color: dark ? Color(red: 13/255, green: 20/255, blue: 40/255)
                : Color(red: 244/255, green: 240/255, blue: 232/255), location: 0),
            .init(color: dark ? Color(red: 20/255, green: 29/255, blue: 53/255)
                : Color(red: 232/255, green: 237/255, blue: 248/255), location: 0.35),
            .init(color: dark ? Color(red: 27/255, green: 41/255, blue: 73/255)
                : Color(red: 220/255, green: 228/255, blue: 244/255), location: 0.64),
            .init(color: primaryBackground(for: colorScheme), location: 1)
        ], startPoint: .top, endPoint: .bottom)
    }
}
