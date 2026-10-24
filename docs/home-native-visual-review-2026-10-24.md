# Native Home-Sichtung

Aktuellen Quellstand für iOS Simulator separat gebaut und nur im bereits gestarteten
iPhone-18-Pro-Simulator installiert. Start mit vorhandenem Debug-Argument
`-ui_test_start_main_shell` (isolierte Auth-Fixture, kein echter Owner-Account).
Keine Test-Suite gestartet. Dies ist eine manuelle Screenshot-Sichtung, keine Live-Owner-Abnahme.

Vorher: `/Users/yangd.nashblank/.cache/skyos-home-native-ready-20261024.png`.
Tatsächlich gesehen: zweispaltige Entdecken-Karten brechen „Einstellungen“ und
„Kollektionen & Pieces“ unruhig mitten im Wort. Hero zeigt ein konfiguriertes Remote-
Gruppenmotiv statt des lokalen Fallbacks. Die geplante Brush-Schrift ist im Screenshot
nicht eindeutig belegt; Schriftregistrierung/Fallback separat prüfen.

Korrektur: Home-Zielkarten adaptiv mit 260 Punkten Mindestbreite, bei großer Schrift
weiterhin eine Spalte. Android entsprechende 260-dp-Mindestbreite plus 10-dp-Abstand
in BoxWithConstraints. Smartphone einspaltig, breite Flächen weiterhin mehrspaltig.

Nachher: `/Users/yangd.nashblank/.cache/skyos-home-layout-verified-20261024.png`, visuell
angesehen: Musik-/Video-/Merch-Beschriftungen ohne die vorherigen Wortzerlegungen,
Einstellungen als vollständiger Titel. Vier Zeilen brauchen mehr Höhe als zwei;
untere Inhalte liegen entsprechend weiter unten. Kein allgemeiner Doomscrolling-Fix.

Weitere sichtbare Arbeit: doppelte Musik-/Video-Ziele im Hero und Entdecken, große
Toolbar, viel Kartencharakter, zurückhaltende Markenfarbe im Hellmodus. Ein Screenshot
ist kein Nachweis räumlicher Tiefe, Performance oder vollständiger High-End-Qualität.
Dunkelmodus, kleine Geräte, große Schrift, Android-Screenshot und weitere Screens offen.

Nachweise: iOS-Simulator-Build `/tmp/skyos-home-layout-build.log` erfolgreich,
Android-Release-Kotlin `/tmp/skyos-home-layout-android.log` erfolgreich,
gerätefreier Gesamtcheck `/tmp/skyos-home-layout-quality.log` bestanden.
`capture_simulator_visual.sh` sichert Screenshots eines bereits laufenden Simulators,
ohne Installation/Start/Reset und ohne bestehende Ausgabe zu überschreiben.
Keine Installation auf dem physischen iPhone, keine Veröffentlichung.

## Anschließende Markenkomposition

Home-Hero und Tabbar behalten Musik-/Film-Ziele. Die unmittelbar darunter doppelten
Musik-/Videokarten entfallen; Merch und Settings bleiben im Entdecken-Bereich.
`HomeHorizonStatement` auf beiden Plattformen zeigt frei gesetzte, auswählbare
DE/EN-Markenpoesie: „Wenn der Himmel fällt, beginnt ein anderer Horizont.“
Keine faktische Behauptung, kein zufälliger Spruchwechsel, keine neue Hintergrundanimation.
iOS blendet die Aussage bei ausgeblendeten Drittanbieter-Medienflächen ebenfalls aus.
Android hat an dieser Stelle kein entsprechendes Review-Flag; keine vollständige
Review-Mode-Parität daraus ableiten. Es werden keine Funktionen oder Werke gelöscht.
Der Textblock braucht Platz, spart aber zwei vorher doppelte Zielkarten ein.

Native Nachsicht: `/Users/yangd.nashblank/.cache/skyos-home-horizon-20261024.png`,
iOS-Hellmodus mit Debug-Auth, tatsächlich angesehen. Aussage ist dreizeilig lesbar,
vorhandenes Wolken-/Logo-Motiv erscheint dahinter. Noch keine Dunkel-/Android-Sichtung.
Simulator-Build `/tmp/skyos-horizon-ios.log`, Android-Kotlin `/tmp/skyos-horizon-android.log`
und Gesamtcheck `/tmp/skyos-horizon-quality.log` erfolgreich; Komponenten-Guard erneut bestanden.
