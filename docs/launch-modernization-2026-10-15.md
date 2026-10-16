# iOS-Startscreen modernisieren

## Technische Trennung

`UILaunchScreen` im Info.plist ist der vom Betriebssystem dargestellte statische Launchscreen.
Dieses Paket ersetzt die anschließende interaktive Landing-Ansicht, nicht die OS-Startmechanik.
Keine neuen Startup-Netzwerkzugriffe, keine neue Introdatei oder Renderingbibliothek.

## Umgesetzt

- Neue fokussierte SkydownLaunchArrivalView, im Launch-Phasenrouter angeschlossen.
- Normaler Start führt direkt zur Landing, nicht mehr automatisch zum Introvideo mit Ton.
  Vorhandenes lokales Intro bleibt explizit abrufbar. Debugargument für Intro bleibt unterstützt.
- Originales lokales Skyline-/Skydown-Logo einmal als Helligkeitsmaske ohne schwarzen Bildkasten.
  Hintergrund nutzt Wolkenlicht ohne zweite Logokopie (optionales showsBrandMark im Backdrop).
- System-/App-Einstellung Hell/Dunkel statt erzwungenem Dark. Theme folgt bestehendem AppStorage-
  Schlüssel; kein zusätzlicher paralleler Appearance-State.
- Ein klarer Home-Button, drei eindeutige Ziele für Musik/Video/Merch. Bestehende Shellcallbacks
  erhalten. DE/EN-Copy und Accessibility-Identifier für die direkten Einstiege.
- Scrollbarer Inhalt statt hartem Verdichten auf eine Bildschirmhöhe. Markenüberschrift und
  Lesetext skalieren; Logo wird bei Accessibility-Schriftgröße kompakter.
- Alte Landingimplementierung bleibt vorerst ungenutzt im Quelltext. Deren zusätzliche
  Remote-Bildflächen und Blur-Orbs werden im neuen Einstieg nicht erstellt.

## Offene Abnahme

Light/Dark, kleine Displays, Dynamic Type, VoiceOver, Themewechsel, freiwilliges Intro und
Rückkehr zur Landing, Audio-Unterbrechungen und tatsächliche Sichtbarkeit auf Geräten noch
abzunehmen. Start-/Onboardinganalytics nach verändertem Introablauf gesondert prüfen.
Keine Aussage, dass statischer OS-Splash, Android-Start und interaktive Landing bereits identisch sind.

Prüfungen: Swift-Syntax, DE/EN-Lokalisierung, statische Modulgrenzen und vollständiger iOS-Build.
Logs: `/tmp/skyos-iphone-20261015.QGZGEM/launch-modernization-ios.log` und final
`/tmp/skyos-iphone-20261015.QGZGEM/launch-modernization-final-ios.log`.
Keine Testsuiten, Screenshot-/Geräteabnahme, Installation oder Live-Rollout.
