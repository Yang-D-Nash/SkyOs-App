# Mitgliedschaft und Kontoverwaltung

NativeAISubscriptionStatusCard und AISubscriptionPricingCard sind aus SettingsView in eigene SwiftUI-Komponenten ausgelagert. SettingsAdminAccountHeader trennt Identität und vorhandene Entwurf-/Speicherstatusdarstellung von der Rollenbearbeitung. Alle drei Komponenten erhalten Werte, Bindings und Callbacks; kein neuer Transport oder globaler Store.

Die Aboübersicht verwendet gemeinsame Markentitel und ruhige Paneloberflächen. Produkt-, Status- und Restore-/Verwalten-Gruppen passen sich Accessibility-Schrift an. Store-Preistexte bleiben unverändert; keine neue Preisberechnung oder Entitlemententscheidung. Kauf-, Restore-, Verwalten-Callbacks und bestehende Disabled-Gates bleiben erhalten. Der private Kontingent-Anzeigename wird am Root übergeben statt den privaten Extension-Zugriff global zu öffnen.

Produkt-/Price-IDs nutzen technische Tastaturen ohne automatische Korrektur; die Apple-App-ID eine Zahlentastatur. Dies validiert keine Storekonfiguration. Vorhandene Leerwertprüfungen, Review-Gates und Aktivierungsbinding bleiben unverändert. Abo- und Konto-Speicherfehler erscheinen in gemeinsamen Statuskarten. Kontonamen und Mailadressen dürfen mehrzeilig sein; die bereits angezeigte Mailadresse ist selektierbar.

Neue Module sind im bestehenden Settings-Guard enthalten. Rootgrößenlimit von 6.300 auf 6.000 Zeilen gesenkt. Die verbleibende Kontobearbeitungslogik im Root und die lange Settings-Orchestrierung sind weiterhin Migrationsarbeit.

Keine funktionalen Tests, Storekäufe, externen Aktionen, Installation, Cloudänderungen oder Gitübertragung. Android unverändert. Visuelle Abnahme und funktionale Store-/Sitzungswechselabnahme bleiben offen.

Verifikation: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/membership-admin-brand-verified-ios.log`, BUILD SUCCEEDED). Alle sechs statischen Boundaryguards, JS-Syntaxprüfung des Settings-Guards und Git-Whitespaceprüfung erfolgreich. SettingsView jetzt 5.930 Zeilen; weiterhin keine abgeschlossene Root-Modularisierung. Änderungen lokal auf main, ohne Commit/Push.
