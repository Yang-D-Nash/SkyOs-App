# Auftakt und Musik: Hierarchie vor zusätzlicher Dekoration

Lokaler Quell- und Buildstand, 05.11.2026. Fortsetzung des
[Erlebnis-Masterplans](skydown-experience-masterplan-2026-11-05.md), Paket B/C1.
Kein Abschluss der gesamten App und keine native Sicht-/Funktionsabnahme.

## Konkrete Änderungen auf beiden Plattformen

- Einstieg: originales transparentes Logo oberhalb des Bildfreiraums, nicht mehr erst
  unmittelbar vor dem unteren Lesebereich. Die zusätzliche Lottie-Horizontüberlagerung
  entfällt; eine gemeinsame Lichtkante bleibt. Optionale Intro- und Zielaktionen unverändert.
- Home: der vorhandene benannte Künstlerlink erhält die volle Zeilenbreite, Personenicon
  und einen eigenen Navigationspfeil. Er bleibt visuell sekundär zum Musikeinstieg.
- Musik: neue native `MusicStageActions`-Darstellung trennt Künstlernavigation und externen
  Spotifyweg vertikal, auch bei normaler Schriftgröße. Die längeren deutschen Beschriftungen
  müssen sich nicht mehr zwei schmale nebeneinanderliegende Flächen teilen.
- Der bestehende Songtransport bleibt die Hauptaktion, sobald ein Song vorliegt. Ohne Song
  wird die Künstleraktion hervorgehoben. Kein neuer Player, keine automatische Wiedergabe.
- Android rendert den Spotifyweg nur bei einer vorhandenen HTTPS-Adresse ohne eingebettete
  Zugangsdaten. Das vorhandene Pausieren vor externer Übergabe bleibt im aufrufenden Kontext.
- Musik-/Künstlerfotos verwenden den bereits eingeführten endlichen Motivzug. Nur die
  dekorative Ansicht ist an den Künstlernamen gebunden; Katalog, Entwürfe, Filter, Listener
  und Player bekommen keine neue View-/Composition-Identität.
- Künstlerkopf: eine gemeinsame Lichtkante statt zweier übereinanderliegender Horizonte.
  Metadaten, Avatar und Werkeaktion bleiben eigenständige lesbare Elemente.
- Bestehende fotografische `SkydownWorldHeroStage`-Verbraucher erhalten denselben
  photo-only Auftakt. Normale Formulare, Composer und Bedienelemente werden nicht animiert.

## Zustandsvertrag

| Vorhandener Zustand | Darstellung / Zuständigkeit |
| --- | --- |
| Song und Hörprobe vorhanden | bisherige echte Play-/Pause-/Weiterhören-Aktion; Künstlerweg sekundär |
| Player wartet oder meldet Fehler | bisheriger tatsächlicher Status und Retry; keine erfundene Prozentanzeige |
| Song ohne Hörprobe | bisherige explizite Originalübergabe, sofern gültig/verfügbar |
| Kein Song | Künstlerweg hervorgehoben; kein vorgetäuschter Playbutton |
| Kein Künstlercallback | keine leere oder wirkungslose Künstleraktion |
| Kein Spotifycallback / ungültige Android-Adresse | keine aktiv aussehende Spotifyaktion |
| Lange Beschriftung / große Schrift | vertikaler Aufbau, wachsende Texte und bestehende Mindest-Touchziele |
| Reduzierte Bewegung / Energiesparen / Hintergrund | vorhandene Motivzug-Policy unterdrückt bzw. beendet den Zoom; Text und Aktionen warten nie |

Diese Tabelle beschreibt Quellverträge, nicht neu ausgeführte funktionale Fälle. Die
bestehenden Transport-/Rückkehr-/Auswahlmechanismen wurden nicht ersetzt. Eine Bildbewegung
ist weder eine Ladebestätigung noch ein Beleg für erfolgreichen Stream oder Navigation.

## Architektur und Prüfungen

`MusicStageActions.swift/.kt` sind fokussierte Präsentationsbausteine unter80 Zeilen,
verwenden vorhandene Tokens/Buttons und dispatchen ausschließlich übergebene Callbacks.
Die alten nebeneinanderliegenden Routen und der Android-Hilfsbutton sind abgelöst.
Keine neue Bibliothek, Firebasequelle, Abfrage, Cloudfunktion oder Animationsdatei.

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-05/music-scene-c1/`.

- `static.log`: alle74 registrierten Quellguards und Apple-Strings-/Plistprüfung erfolgreich.
  Neuer Guard schützt die Aktionshierarchie; Komponentenbudgets um beide Blätter ergänzt.
  Künstlerguard schützt jetzt eine Lichtkante statt der früheren zusätzlichen Lottiedekoration.
- `android.log`: Debug- und Release-Kotlin erfolgreich kompiliert, finaler Lauf51s.
- `ios.log`: vollständiger unsigned Debugbuild erfolgreich; nur im Prüfbefehl1.0.9/10061.
  Xcodes nichtblockierender Hinweis zur fehlenden AppIntents-Metadatenextraktion bleibt sichtbar.
- `git diff --check`: erfolgreich. Keine funktionalen Testläufe oder Emulator-/Gerätetests.
- Gesicherte10060-IPA/AAB unverändert nach SHA256-Vergleich mit dem bisherigen Bericht.
  Branch weiterhin `main`, kein neuer Commit oder Push, keine Installation oder Liveänderung.

## Offen, bevor die Wirkung als freigegeben gilt

1. Native Gegenüberstellung bei schmalem Display, großer Schrift, Hell/Dunkel und mit
   echten langen Künstler-/Songnamen; Logo über dem konkreten Foto auf Lesbarkeit prüfen.
2. Sichtbare Künstlerwechsel und Rückkehr im echten Medienkontext vergleichen. Die neue
   Fotoidentität ist nicht Beweis für erhaltenen Playerzustand oder gemessene Performance.
3. Paket C2 Artist → Video → zurück: Bild-/Werkfokus und Herkunft deutlicher verbinden,
   ohne bestehende Positions-/Auswahlsicherung umzubauen.
4. Gerätebasierte Kontrast-, Screenreader-, Bildausfall- und Frametimingprüfung. Keine
   Behauptung pixelidentischer Plattformen, garantierter Flüssigkeit oder abgeschlossener Wowwirkung.

## Fachliche Leitplanken

Die konkrete Art Direction ist eine Produktentscheidung, keine aus Richtlinien abgeleitete
Garantie. Native Animation wird auf dekorative Fotoebenen begrenzt; wichtige Aktionen werden
nicht nur unsichtbar gemacht oder verspätet eingeblendet. Quellen zur weiteren Abnahme:
[Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion) und
[Android Compose Animation Guide](https://developer.android.com/develop/ui/compose/animation/quick-guide).
Letzterer erläutert insbesondere Sichtbarkeit/Semantik bei Alpha sowie Layoutfolgen von
Positionsanimationen. Das ersetzt weder native Gestaltungsfreigabe noch Laufzeitmessung.
