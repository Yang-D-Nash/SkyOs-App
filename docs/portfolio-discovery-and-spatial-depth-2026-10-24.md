# Portfolio-Discovery und räumliche Tiefe

## Implementiert

- iOS-/Android-Kollabos nach Name, Rolle, Highlight und Vibe durchsuchen; wortweise Suche unabhängig von Groß-/Kleinschreibung und diakritischen Zeichen, Trefferzahl und explizites Zurücksetzen. Keine neue automatische Identitätszuordnung.
- Eigene native Portfolio-Komponenten statt Inline-Werklisten im großen Screen. Bestehende Künstlerzuordnung bleibt ein getrimmter Namensvergleich ohne Beachtung der Groß-/Kleinschreibung, kein neuer stabiler Personen-ID-Vertrag.
- Nur ausdrücklich zugeordnete, öffentliche, geladene YouTube-Arbeiten im Portfolio. Gleiche Video-ID zählt einmal, auch bei mehreren Dokumenten/Linkformen. Keine Vermischung privater Ownerentwürfe mit dem öffentlichen Portfolio.
- Portfolio aufklappen, Werke durchsuchen, zunächst vier passende Clips sehen und jeweils vier weitere ausdrücklich einblenden. Das ist lokale Darstellungsbegrenzung, keine serverseitige Pagination oder Reduktion der bereits geladenen Firebase-Dokumente.
- Leere Verknüpfung und erfolglose Suche sind unterschiedliche Zustände. Vorhandene Einzel-/Sociallinks bleiben bestehen. Kapitelnummern, umbrechende Titel und Play-Icon mit mindestens 48 pt/dp großen Aktionen. Rückweg nutzt bestehende Player-/Sheet-Routen; keine zusätzliche Zwischenstation.
- Gemeinsame statische Atmosphären auf beiden Plattformen um eine weiche Horizontzone und dunklere Vordergrundtiefe ergänzt. Fünf separate, plattformgleich geprüfte Tokens; bestehende Weltfarben und Horizontpositionen bleiben erhalten. Keine neue Animation, Hintergrundvideo, Bibliothek oder Netzwerkressource.
- iOS schaltet die prozeduralen Lichtfelder bei reduzierter Transparenz oder erhöhtem Kontrast ab. Eine entsprechende Android-Systemeinstellungsanbindung ist nicht in diesem Paket umgesetzt; keine vollständige Accessibility-Parität zugesagt.

## Grenzen und nächste Abnahme

Kein Live-Inhaltsabgleich oder Datenimport: bisheriger öffentlicher Auditlauf scheiterte bei der Videoauflistung an HTTP 403. Vollständigkeit aller Kollabos, Socials und Produktionscredits weiterhin offen. Portfolios enthalten nur geladene, ausdrücklich zugeordnete YouTube-Clips; kein umfassender Audio-/Film-/Storage-Werkkatalog.

Die Tiefenänderung wirkt dort, wo die bestehenden gemeinsamen Atmosphären bereits verwendet werden. Sie ist keine komplette räumliche Neugestaltung aller Screens und kein Screenshot-/Performancebeleg. Lesbarkeit, Hell/Dunkel, große Schrift, Such-/Aufklappzustand nach Player-Rückkehr und Android-Systemkontrast sind am Gerät abzunehmen. Neue explizite Texte sind Deutsch/Englisch, andere Sprachen verwenden bestehende Fallbacks.

Keine funktionalen Tests, Installation, Cloudbereitstellung, neuen Rechtstexte oder Steueränderungen. Gezielter statischer Guard ergänzt die Gerätefrei-Prüfung; ein Sourceguard beweist keine Laufzeitkorrektheit.

Verifikation: vollständiger unsignierter iOS-Debug-Build erfolgreich (`/tmp/skyos-portfolio-spatial-ios-20261024.log`); Android `compileReleaseKotlin` erfolgreich (`/tmp/skyos-portfolio-spatial-android-final-20261024.log`). Git-Whitespaceprüfung und gezielter Portfolio-/Token-Guard bestanden.
