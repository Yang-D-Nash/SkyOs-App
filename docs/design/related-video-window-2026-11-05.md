# Videoversionen: kompakte Auswahl und direktes Wiederfinden

05.11.2026, lokal auf SSD/main. Fortsetzung von
[Künstler → Video → zurück](artist-video-return-scene-2026-11-05.md).
Keine Installation, kein Push, keine Cloud-/Storeänderung.

## Behobenes Orientierungsproblem

Die bisherige Versionsauswahl begann mit drei Clips und hängte weitere an. Ein markierter
Clip konnte außerhalb dieses Fensters liegen. Die Auswahl war gespeichert, aber beim
Aufklappen nicht unmittelbar auffindbar. Eine umfangreiche Liste wurde außerdem immer länger.

Jetzt zeigen beide Plattformen bis zu drei **weitere Versionen pro Seite**. Das primäre Werk
bleibt davor unabhängig erreichbar. Beim Öffnen wird die Seite des exakt gewählten Clips
gezeigt, sofern er in den aktuellen Optionen enthalten ist. Ohne diese Auswahl bleibt die
zuletzt betrachtete Seite erhalten. Keine Such-/Formatfilter werden dafür heimlich gelöscht.

Vor-/Zurück-Aktionen, Seitenzahl und deaktivierte Randaktionen machen die Menge überschaubar.
Beim Wegblättern vom gewählten Clip erscheint „Auswahl anzeigen“/„Show selection“; diese
Aktion ändert ausschließlich das lokale Seitenfenster, nicht die Videoauswahl oder Wiedergabe.
Alle Clips bleiben erreichbar. Keine automatische Wiedergabe, neue Providerverbindung oder
scrollgetriebene Nachladung durch die Seitenaktionen.

## Zustand und Komponenten

- SDK-freie `MusicRelatedVideoWindow.swift/.kt`-Policies besitzen Aufklappzustand, Seite,
  Auswahlindex-Reveal, sichere Grenzen und Quellenlisten-Abgleich. Sie besitzen keine Medien.
- Seiten bleiben bei Schrumpfung gültig. Bei Umsortierung wird der bisherige erste sichtbare
  Clip als Anker genutzt, soweit er noch existiert. Völlig andere Optionen beginnen geschlossen.
  Ungültige Wiederherstellungswerte und native Integergrenzen sind berücksichtigt.
- Beim erneuten Mounten einer bereits offenen Auswahl wird ein vorhandener gewählter Clip
  sichtbar. Ein gewöhnlicher Renderdurchlauf springt nicht beim manuellen Blättern zurück.
- iOS hält Fenster nach stabiler Song-/Track-ID im vorhandenen Artist-Präsentationswert
  oberhalb beider Pane; `ArtistRelatedVideoBindings` liefert nur Bindungen. Gleicher Künstler
  und Filterreset erhalten sie, ein anderer Künstler-/Kontokontext verwirft sie.
- Android erhält seine bestehende Saveable-Pane-Struktur. Ein eigener kleiner Saver speichert
  ausschließlich Boolean/Int; Wiederherstellung erzeugt keinen Player oder Katalogadapter.
- Die neuen nativen `MusicRelatedVideoNavigation`-Blätter komponieren gemeinsame Seitenkontrollen
  und den optionalen Auswahlrückweg. Keine Geschäfts- oder Wiedergabelogik in UI-Helfern.
- Der bestehende iOS-Seitenkontrollbaustein nutzt nun48-Punkt-Touchziele statt44 und richtungsbezogene
  Chevrons. Android erhält das entsprechende generische Gegenstück mit48-dp-Zielen. Diese
  Mindestgröße wirkt auch auf bestehende iOS-Verbraucher; native Layoutabnahme bleibt nötig.

Die bestehenden exakten Quellen-/Kontoprüfungen und RAM-Positionscheckpoints bleiben unberührt.
Dies ist **lokale Darstellungspaginierung des bereits geladenen Katalogs**, keine neue
Firestore-Cursorabfrage, kleinere Serverabfrage oder zugesagte Cloudkostenersparnis.

## Ausgeführte Prüfungen

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-05/related-video-window/`.

- Gemeinsame Fixture:9 Szenarien/34 Übergänge auf beiden Produktionspolicies – spätere
  Auswahlseite, Blättern/Schließen/Rückkehr, Umsortierung, Schrumpfung, neue Gruppe,
  ungültige Restorewerte, leere/negative Mengen und Integergrenzen.
- Swift-Policy:173 Assertions erfolgreich. Tatsächliche SwiftUI-Bindung separat mit8
  Assertions geprüft, ohne eine Ansicht oder einen Account zu starten.
- Bestehender Swift-Präsentations-/Auswahl-/Focus-Source-Test um Fenstererhalt und
  Kontextbereinigung ergänzt:50 Assertions erfolgreich.
- Android:8 gezielte JVM-Tests in2 Klassen erfolgreich. Darunter dieselben9 Fixture-Szenarien,
  native Integergrenzen und der tatsächliche Compose-Saver mit Roundtrip/fehlerhaften Werten.
- Android Debug-/Release-Kotlin und vollständiger unsigned iOS-Debugbuild erfolgreich.
  iOS nur im Prüfbefehl1.0.9/10061; kein neues signiertes Releaseartefakt.
- Alle76 registrierten Quellguards und Apple-Strings-/Plistprüfung erfolgreich.
  Komponentenbudgets ergänzt, keine bestehenden Zeilenlimits erhöht; Whitespaceprüfung grün.
- Bekannte nichtblockierende Toolinghinweise: Android SDK-XML-v3/v4 sowie Xcodes fehlende
  AppIntents-Metadatenextraktion. Diese wurden nicht als neue Appfehler oder behobene Warnungen ausgegeben.
- Gesicherte10060-IPA/AAB per SHA256 unverändert. Branch main, letzter Commit weiterhin
  `78b2a292`; Änderungen nur lokal. Keine GitHub Actions, Installation oder Liveänderungen.

## Noch nicht abgenommen

Echte Gesten, VoiceOver/TalkBack-Seitenansage und Rückkehrfokus, schmale/querformatige
Displays, große Schrift, Hell/Dunkel, dynamische Katalogänderungen während echter Wiedergabe
und Frametiming. Die Speicher-/Saver-/Bindungstests sind kein OS-Prozess-Restore-, Provider-
oder pixelidentischer Plattformnachweis. Erweiterungsfenster anderer Katalogbereiche bleiben
außerhalb dieses Schritts; keine appweite UX-Fertigstellung behauptet.
