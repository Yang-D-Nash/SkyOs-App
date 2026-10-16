# Bereichsübergreifende Hierarchie: Urban Cinema, Clear Control

## Gemeinsame Regeln im Quelltext

BrandHeroSurface unterscheidet jetzt explizit `.signature` und `.editorial`. HomeHero wählt Signature und erhält seine expressive Markenschrift. Standard für fachliche Bühnen ist die vorhandene redaktionelle sectionTitle: Video, Shop, Artist-/Studioflächen und der ältere Musik-Hub verwenden dadurch ruhigere Titel. Dies ist kein komplettes Layoutredesign; es ist eine gemeinsame typografische Rollenentscheidung.

Hero-Untertitel und unterschiedliche Detailtexte dürfen in ihrer natürlichen Höhe umbrechen. Vorherige Einzeilenbegrenzung auf kompakten Geräten entfernt; die bestehende Duplikatunterdrückung von identischen Untertitel-/Detailtexten bleibt. Titel sind als Accessibility-Überschrift markiert. Hero-Textflächen mit bestehender Tapaktion erhalten zusammengefasste Semantik und explizite Accessibility-Aktion; Footeraktionen bleiben separat.

SkydownSectionCard und SkydownStatePanel verwenden für Funktionsüberschriften die ruhigere Interface-sectionHeadline statt einer weiteren Displayebene. Zustandsüberschriften erhalten expliziten Umbruch. Bei StatePanel ist die vorhandene erste Aktion visuell primär, eine optionale zweite bleibt zurückhaltend. Auswahl/Fehler/Loadinglogik bleibt bei den Features.

Der gemeinsame Markenbutton behält bei einer Icon-only-Ladeaktion seine Icon-Mindestbreite und horizontale Geometrie. Vorher war die Icon-only-Erkennung beim Laden ausgeschaltet. Kein neues Anfragen-/Wiedergabeverhalten und keine zusätzliche Animation eingeführt.

## Betroffene Bereiche

- Home: Signature-Hero, lesbare Untertitel/Details, bestehende Projekt-/Produktivitätszustände.
- Musik/Artist/Studio: redaktionelle Heroebenen, vorhandene Musik-/Medienzustände und gemeinsame Aktionen. Eigenständige Musikbühne aus vorherigem Paket bleibt erhalten.
- Video: redaktioneller Bereichshero und vorhandene Zustandsflächen.
- Shop/Kauf/Bestellungen: Hero, Katalog-/Editor-/Bestellzustände, Funktionsüberschriften.
- KI: vorhandene Status-/Verlauf-/Mitgliedschaftsflächen und Markenaktionen.
- Profil: Galerie-/Uploadzustände und gemeinsame Aktionen; eigener Profilhero nicht hier neu gestaltet.
- Einstellungen: SettingsSectionCard delegiert an die angepasste gemeinsame SectionCard; weitere Rootlayouts unverändert.

Die angehängte Verwendungsliste ist Quelltextsuche, kein vollständiger transitiver Abhängigkeitsgraph. Wrapper und nur gemeinsame Buttons nutzende Views können zusätzlich betroffen sein. Nicht jede Datei wird zum Screen und nicht jede Komponente wird in jedem Laufzeitpfad angezeigt.

## Abnahme und Grenzen

Keine visuelle Gesamtfreigabe. Längere Herotexte können Flächen verlängern; lange konfigurierte Inhalte, kleine Geräte, große Schrift und Hell/Dunkel müssen geprüft werden. Neue primäre StatePanel-Aktionsgewichtung für Retry, Login und leere Suchergebnisse prüfen. Kontrast auf realen Bildern nicht gemessen. Keine Rollen-, Server-, Finanz-, Provider- oder Katalogänderung. Keine Testsuiten, Installation, Cloudmutation, Commit oder Push. Arbeit auf main.

Statische Screen-/Settings-/Shopgrenzen und `git diff --check` erfolgreich. Finaler signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-cross-app-hierarchy-final-20261016.log`, `BUILD SUCCEEDED`). Keine visuelle oder funktionale Abnahme.

## Direkte Verwendungen (Quellindex)

- `Skydown App/Views/Orders/OrdersDetailComponents.swift`
- `Skydown App/Views/Orders/OrderView.swift`
- `Skydown App/Views/Home/HomeProductivityManagementSheets.swift`
- `Skydown App/Views/Music/ZweizweiTabView.swift`
- `Skydown App/Views/Profile/ProfileGalleryViewer.swift`
- `Skydown App/Views/Home/HomeHero.swift`
- `Skydown App/Views/Profile/ProfileGalleryGrid.swift`
- `Skydown App/Views/Music/MusicView.swift`
- `Skydown App/Views/Music/ArtistPageView.swift`
- `Skydown App/Views/Music/VideoHubView.swift`
- `Skydown App/Views/Profile/ProfileStatusComponents.swift`
- `Skydown App/Views/AI/AIConversationSessionViews.swift`
- `Skydown App/Views/AI/AIView.swift`
- `Skydown App/Views/AI/AgentView.swift`
- `Skydown App/Views/AI/NativeAIMembershipSheet.swift`
- `Skydown App/Views/Settings/SettingsSurfaceComponents.swift`
- `Skydown App/Views/Shop/MerchCatalogAdminView.swift`
- `Skydown App/Views/Shop/ManualMerchOrdersView.swift`
- `Skydown App/Views/Shop/MerchProductEditor.swift`
- `Skydown App/Views/Shop/ManualMerchFulfillmentEditor.swift`
- `Skydown App/Views/Shop/MerchCategoryEditor.swift`
- `Skydown App/Views/Music/SubView/SpotifyEmbedPlayerView.swift`
- `Skydown App/Views/Shop/ShopView.swift`
- `Skydown App/Views/Cart/SubView/MerchandiseDetailView.swift`
