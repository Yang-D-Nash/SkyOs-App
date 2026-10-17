//
//  Appearance.swift
//  Skydown App
//
//  Created by Yang D. Nash on 19.08.25.
//

import Foundation

enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var title: String {
        switch self {
        case .system: return AppLocalized.text("settings.appearance.system", fallback: "System")
        case .light: return AppLocalized.text("settings.appearance.light", fallback: "Hell")
        case .dark: return AppLocalized.text("settings.appearance.dark", fallback: "Dunkel")
        }
    }
}
