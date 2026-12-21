# SKYDOWN · Übergabe zwischen Website und App

Die App heißt SKYDOWN. ZweiZwei ist der Musikbereich. Die Website nutzt das 180-Pixel-Icon aus dem iOS-Assetkatalog. Der deutsche App Store zeigt Skydown 1.1.1 unter [Apple-ID 6761268946](https://apps.apple.com/de/app/skydown/id6761268946). Die lokale Versionsdatei sowie Xcode und Gradle nennen 1.1.0. Vor dem nächsten Release den Stand des App-Arbeitsbereichs prüfen. Die Website veröffentlicht keine fest eingetragene Versionsnummer.

## Im App-Chat nachziehen

- iOS, Deutsch und Englisch in den Localizable.strings. Die Schlüssel `home.chapter.development.preview` und `home.chapter.development.detail` enthalten den alten Produktnamen. Dieselben Fallbacks in `Skydown App/Views/Home/HomeServicesOverview.swift` prüfen.
- Android in `values/strings.xml` und `values-de/strings.xml`. Die Schlüssel `studio_development_preview` und `studio_development_detail` angleichen.
- Für den nächsten Store-Text auch die Release Notes auf den Produktnamen prüfen.
- Historische Rechnungsnamen in CommerceSettingsStore und CommerceSettingsRepository für die Erkennung alter Daten erhalten. Bundle-IDs, Store-ID und Firebase-Projekt bleiben unverändert.

## Abgleich vor Veröffentlichung

`node scripts/check_website_public.mjs` prüft die Website auf veraltete App-Namen und Icons. `node scripts/sync_website_navigation.mjs` prüft die Vorlagen. `node scripts/sync_website_packages.mjs` vergleicht iOS, Android, Backend, Leistungsseite und Anfrage. `node scripts/check_skydown_package_link_contract.mjs` prüft die Paketpfade statisch. Die Geräteprüfung und der Abgleich mit dem Live-Datenbestand sind separate Schritte.
