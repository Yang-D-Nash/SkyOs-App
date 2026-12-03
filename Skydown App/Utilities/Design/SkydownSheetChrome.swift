import SwiftUI

/// SKYDOWN Deep, Phase 6: ein Sheet-Vokabular für die ganze App.
/// Gleiche Ecken (`SkydownLayout.sheetHeroRadius`), immer sichtbarer Griff, zwei Höhenstufen.
enum SkydownSheetSize {
    /// Eingaben und Abläufe, die den ganzen Raum brauchen (Formulare, Checkout, Anfrage).
    case form
    /// Inhalte zum Stöbern: startet halbhoch, lässt sich ganz aufziehen.
    case browse

    var detents: Set<PresentationDetent> {
        switch self {
        case .form: [.large]
        case .browse: [.medium, .large]
        }
    }
}

extension View {
    /// Griff und Ecken ohne Höhenvorgabe – für Sheets, deren Inhalt die Höhe selbst bestimmt.
    func skydownSheetChrome() -> some View {
        presentationDragIndicator(.visible)
            .presentationCornerRadius(SkydownLayout.sheetHeroRadius)
    }

    /// Griff, Ecken und eine der zwei Höhenstufen.
    func skydownSheet(_ size: SkydownSheetSize) -> some View {
        presentationDetents(size.detents)
            .skydownSheetChrome()
    }
}
