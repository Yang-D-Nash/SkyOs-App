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
