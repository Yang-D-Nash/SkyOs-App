# Inhaltsflächen: Musik, Video und Produktdetails

## Umfang und Entscheidungen

Dieses Paket bearbeitet tatsächliche Inhalts-/Bedienflächen statt nur Home-Chrome. Bestehende
Provider-, Variant-, Preis- und Zahlungslogik bleibt erhalten. Keine neue Bibliothek/Cloudmedien.

### Musik / TrackView

- Cover und Inhaltsblock wechseln bei Accessibility-Schriftgröße in eine vertikale Anordnung.
- Vorschau-/Spotifyaktionen werden bei großer Schrift untereinander dargestellt.
- Titel darf bei Accessibility-Schriftgröße vollständig wachsen statt nach zwei Zeilen abzubrechen.
- Spotifyaktionen erhalten eine Mindesthöhe von 44 pt. Wiedergabe-/Auswahllogik bleibt unverändert.
- Offene Punkte: Künstler-/Albummetadaten haben noch einzeilige Grenzen; harte DE-Strings, Provider-
  Fehler und Bildladezustände sind gesondert zu konsolidieren. Keine vollständige Player-Neugestaltung.

### Video / Videothek

- Loading und Ladefehler nutzen den gemeinsamen adaptiven StatePanel-Baustein.
- Ladehinweis erklärt, dass Wiedergabe nicht automatisch startet. Retry bleibt an vorhandenen
  ViewModel-Handler gebunden. Fehlendes Netzwerk wird nicht aus einem leeren Katalog abgeleitet.
- Offene Punkte: Leerzustand, Videolistenzeilen, Detail-/Vollbildplayer, Editor und Webprovider-
  Fehler noch nicht vollständig auf dasselbe System migriert.

### Produktdetails

- Größen- und Farbauswahl: mindestens 44 pt Touchfläche innerhalb des Buttonlabels, volle
  Hit-Test-Fläche und expliziter ausgewählter Accessibilityzustand statt nur Farbmarkierung.
- Mengenbuttons haben lokalisierte Namen und sind an Minimum/Maximum deaktiviert, statt weiterhin
  einen wirkungslosen Tap mit Haptik zu erlauben. Grenzen selbst bleiben unverändert (1 bis 10).
- Keine Änderung der Verfügbarkeit, Variantenauflösung, Steuern oder Servervalidierung.
- Offene Punkte: horizontale Variantenauswahl bei großer Schrift, Bildgalerie, Kaufbestätigung,
  Mengenanzeige und sticky Footer müssen zusammen visuell/funktional geprüft werden.

## Prüfung / Übergabe

Swift-/Lokalisierungssyntax, statische Shopgrenzen, Diffprüfung und vollständiger iOS-Debugbuild.
Buildlogs: `/tmp/skyos-iphone-20261015.QGZGEM/media-product-quality-ios.log` und final
`/tmp/skyos-iphone-20261015.QGZGEM/media-product-quality-final-ios.log`.
Kein Geräte-/Screenshotnachweis oder funktionaler Test. Android in diesem Paket unverändert.
Keine Installation, Veröffentlichung oder aktive Zahlungs-/Workflowausführung.

Nächster zusammenhängender Bereich: die übrigen Musik-/Videometadaten sowie Produktfooter und
Warenkorb auf kleine Displays/große Schrift abstimmen. Danach Profil/Settings/Admin als kompletter
Aufgabenfluss, nicht als zufällige Textgrößenkorrekturen. Noch kein Screenabschluss behaupten.
