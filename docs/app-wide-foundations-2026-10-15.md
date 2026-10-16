# Appweite Designgrundlagen: plattformübergreifendes Paket

Nicht nur Home: vorhandene gemeinsame Bausteine weiterentwickelt, keine neue Frameworkschicht.

## Dieses Paket

- Android `SkydownAtmosphereWorld` definiert Home, Music, Video, Shop, Intelligence und
  Administration mit korrespondierenden iOS-Lichtrollen/Horizonten. Der vorhandene Hintergrund-
  Modifier erhält einen optionalen Kontext. Bestehende Aufrufer bleiben kompatibel.
- Vier Lichtfelder werden per drawWithCache vorbereitet; kein Timer, Netzwerk oder Hintergrundvideo.
  Hell/Dunkel haben unterschiedliche Intensitäten. Keine neue kontinuierliche Bewegung.
- Android Musik, Video, Shop-Hauptseite, KI und Agent sind ausdrücklich zugeordnet. Home verwendet
  den Standardkontext. Administration ist nur definiert, noch nicht angebunden. Login/Registrierung
  bleiben standardmäßig Home; weitere Shopdialoge ebenfalls noch zu differenzieren.
- Android Hero-Untertext und redaktionelle/Body-Metadaten verwenden jetzt native Default-Schrift;
  Displaytitel, Markenakzente und Originalassets bleiben erhalten.
- iOS VideoHub erhält eine explizite Videoatmosphäre über dem vorhandenen Screenverlauf.

## Noch keine vollständige visuelle Parität

Android verwendet weiterhin das bestehende Skyline-Raster. iOS nutzt bereits die Logo-
Helligkeitsmaske. Android-Zustandsrollen und ein Reduce-Transparency-Äquivalent sind nicht
implementiert; keine Gleichheit behaupten. Native Accessibility-Einstellungen und Bild-/Cloud-
Schichtung benötigen visuelle Prüfung. Zusätzliche Karten-/Playerflächen können Hintergründe verdecken.

## Nächste zusammenhängende Pakete

1. Gemeinsame Lade-/Leer-/Fehler-/Offlineanzeigen in Medien, Shop und KI inventarisieren und
   konsolidieren; konkrete Aktionen und bestehende Datenzustände erhalten.
2. Navigation/Player und Galerien: Auswahl, Rückkehr, Tastatur, lange Inhalte und große Schrift.
3. Produktdetail bis Checkout und Admineditoren: einheitliche Zustände und Eingabe-/Konfliktfeedback.
4. Profil/Settings/Auth: ruhige Gruppen, verständliche Rechte, Rollen und Kontowechsel.
5. Erst nach Geräteabnahme stärkere Cloudbewegung oder komplexere Renderingeffekte.

Keine automatisierten Tests, Installation, neuen Medienuploads, Abos oder Live-Rollouts.
Kompiliernachweise (keine Funktions-/Visualabnahme):
`/tmp/skyos-iphone-20261015.QGZGEM/app-wide-foundations-ios.log` und
`/tmp/skyos-iphone-20261015.QGZGEM/app-wide-foundations-android.log`.
