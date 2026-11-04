# Skydown: Musik → Künstler → Studio → Video

Lokaler Detailpass vom 04.11.2026 zum [appweiten Screenplan](skydown-screen-direction-2026-11-04.md).
Keine Installation, Git-Sicherung/Push, Live-/Store-/Rulesänderung oder bezahlte Aktivierung.
Kein Nachweis, dass die ganze App jetzt visuell identisch oder vollständig abgenommen ist.

## Für Nutzer: Orientierung und nächste Aktion

### Musik

- Der ausgewählte Künstler bleibt auch dann namentlich sichtbar, wenn ein Song im Fokus
  steht. Dieser Seitenkontext und die tatsächlichen Song-/Kollabo-Credits sind unterschiedliche
  Informationen; ein Songtitel ersetzt nicht mehr die einzige sichtbare Künstleridentität.
- Die Künstlerauswahl erklärt, dass sie Songs und zugehörige Videos auswählt. Das ist keine
  Behauptung, dass jeder Tipp sofort eine andere Künstlerseite öffnet.
- Play, Pause und Wiederholen bleiben große, eindeutig bedienbare Aktionssymbole. Der bisherige
  Spinner über einem winzigen Pausezeichen entfällt. Tatsächliche Aktivität verwendet den
  bereits vorhandenen festen 28×20-Indikator mit Pending-/Signal-/Fehler-/Ruheentscheidung.
- Auswahllicht und -rand wechseln endlich und beachten reduzierte Bewegung. Keine neue
  Vorschauwiedergabe beim bloßen Wählen, Erscheinen oder Zurückkommen.

### Künstler und Studio

- Künstleridentität erhält einen einmaligen Horizon-Lichtakzent. Avatar und Name stehen bei
  schmaler Fläche oder großer Schrift untereinander; leere Metazeilen werden ausgelassen.
- „Songs & Videos entdecken“ ist auf beiden Seiten ein **sichtbarer nativer Button**. Android
  besitzt dafür keinen versteckten Tap auf der gesamten Identität mehr. iOS scrollt zum
  tatsächlichen Werkbereich mit stabilem Anker; Android verwendet sein bisheriges Scrollziel.
- Die Studioseite behält Bild-/Lichtwelt, reale Zuständigkeiten und Kontakthandlungen. Bei großer
  Schrift wird die dekorative Fotozone kompakter. Ein endlicher Lichtakzent ergänzt den Einstieg.
- Eine Leistung erklärt nun ihr Aufklappen. Titel und gelieferter Preis haben getrennte Zeilen;
  eine Lichtkante kennzeichnet offene Details. Das ist keine Buchung, Kaufbestätigung oder
  neue Preisberechnung. Musik-/Studio-Profilwahl hat beidseitig eine vertikale Alternative.

### Videos

- Kategorieauswahl ist beidseitig als anpassbares Raster mit lesbarer Auswahlmarke, Mindesthöhe
  48 und Video-Lichtfarbe gestaltet. Kategorienamen werden nicht verkleinert oder abgeschnitten.
- Die Kategorienzahlen beschreiben den **geladenen Katalog**, nicht den gesamten YouTube-Kanal
  oder ein entferntes Suchergebnis. Auswahl ist ergänzend für Screenreader benannt.
- Treffer- und Ladeumfang sind lesbar bezeichnet statt nur als „x / y“. Der Hinweis erklärt,
  dass Filter die Ergebnisliste eingrenzen und nicht den ausgewählten Film austauschen.
- Tatsächliche Suche/Filterwahl öffnet die vorhandene Ergebnisliste. Auch erneutes Antippen
  der aktuellen Kategorie zeigt ihre Ergebnisse auf Seite 1. Keine automatische Wiedergabe.
- Ein gespeicherter, inzwischen fehlender Kanal-/Format-/Songwert wird nicht fälschlich als
  „Alle“ angezeigt. Der Songpicker bleibt selbst dann sichtbar und einzeln zurücksetzbar,
  wenn seine gesamte Optionsliste verschwunden ist. Ein fehlender Wert wird nicht gelöscht.
- Eine Filmzeile sagt „Ausgewählt“, nicht „Wird abgespielt“. Erneutes Antippen kann zum
  bestehenden Player zurückführen; eine neue Auswahl erzeugt nur Auswahlfeedback.
- Der leere Katalog zeigt den vorhandenen tatsächlichen Player-Lade-/Fehler-/Leerzustand,
  keine zusätzliche scheinbar fertige Null-Trefferfläche. Eine tatsächlich erfolglose Suche
  bietet einen endlichen Guidance-Cue und Filter-Reset. Androids äußerer Browserkasten entfällt;
  die eigentliche Playerfläche bleibt eigenständig.

## Für Entwickler: Zuständigkeiten und Erhalt

- `MusicListeningStage` hält Seitenidentität lesbar, `MusicFocusWork` bindet echte bestehende
  Playbackflags an `MusicPreviewActivityPresentation` und den vorhandenen festen Indikator.
  Keine neue oder parallele Player-/Session-/Listenerinstanz.
- `VideoCategoryChoice` ist ein fokussierter nativer Präsentationsbaustein mit abgestimmten
  Geometrietokens, explizitem Auswahlstatus und vorhandenen Press-/Reduce-Motion-Mechanismen.
  Androids Spaltenanzahl ist durch echte Breiten-/Kategoriengrenzen beschränkt.
- `VideoCatalogSummary` erhält tatsächliche Zahlen und Resetcallback, keine Datenquelle.
  `VideoCatalogControls`/Browser erhalten die Filterwerte, auch bei fehlenden Optionen.
- Der zusätzliche iOS-`onBrowseRequested`-Callback ist nur eine ausdrückliche UI-Aktion:
  bestehende Ergebnisliste öffnen und lokale Seite zurücksetzen, nicht Medien wählen oder laden.
- Der iOS-Scrollproxy umschließt nur den bestehenden Künstler-Scrollinhalt. Toolbar, Entwürfe,
  Save/Discard, Kontokontext und Medien-Lifecycle bleiben bei ihren bisherigen Besitzern.
- `StudioServiceRow` ist ein kleines Compose-Leaf. Preis-/Paketinhalt und offene Zeile werden
  weiter vom Studio bereitgestellt; Kontakt und Buchung bleiben getrennt.
- DE-/EN-Texte für die neuen Anweisungen sind abgeglichen. Gespeicherte IDs, Providerlinks,
  Künstler-Aliasse, Playbackposition, Return-/Account- und Auswahlverträge werden nicht migriert.

Bestehende Katalog- und Playbackpolicies bleiben maßgeblich. Dieser Präsentationspass ersetzt
keine Funktionsprüfung der vorgelagerten Daten-/Providerpfade und behebt keine bereits früher
falsch zugeordneten Inhalte. Leere Daten und nicht verfügbare Medien werden nicht erfunden.

## Für Owner: Kosten und Auslieferung

Keine neuen Rive-/Lottie-Abhängigkeiten, Marketplace-Dateien, Fonts, Rasterbilder oder Remote-
Animationsdownloads. Die sechs vorhandenen Lottie-Eigenassets und deren Lifecyclegates bleiben.
Rive bleibt unverändert der Debug-Home-Pilot; keine öffentliche Export-/Releasefreigabe.

Keine neuen Firebase-/Modell-/Activepieces-Abfragen oder -Schreibwege durch dieses Paket.
Bestehende Cover-, Profil-, Katalog- und Provideraufrufe bleiben davon unabhängig kostenrelevant.
Es wird weder eine Umsatzsteigerung noch ein Eurodeckel oder „kostenlose ganze App“ behauptet.

## Nachweise und bewusst offene Grenzen

Belegordner: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/media-self-explanatory/`.

- Android: Debug-/Release-Kotlin, Debug-/Release-Ressourcen und Unit-Testquellen offline mit
  vorhandenen SDKs kompiliert; `android-build.log`. Keine Unit-Testausführung oder APK-Installation.
- iOS: vollständiger unsigned Debugbuild für generisches Gerät; abschließender Nachweis in
  `ios-build-final.log`, nicht der vor der letzten UI-Rückrufkorrektur erzeugte erste Build.
- 67 statische Quellguards plus Apple-Ressourcensyntax und `git diff --check`; neuer Guard
  `check_media_discovery_direction.mjs`, gezielte Bausteinbudgets und aktualisierter Vertrag
  für den tatsächlich delegierten Musikindikator. `source-checks-final.log`.
- Unabhängiger Quellenreview fand den weiterhin wirksamen, aber bei leerer Optionsliste
  ausgeblendeten Songfilter. Beidseitig korrigiert und erneut lesend geprüft. Sichtbare
  Künstler-Werkaktion ebenfalls im begrenzten Review ohne weiteren konkreten P1/P2-Befund.
- Keine funktionalen Tests aus alten Genehmigungen abgeleitet oder ausgeführt. Statische
  Bindungsprüfung und Kompilierung beweisen keine realen Gesten, Speicherung oder Wiedergabe.

Weiter offen: echte native Darstellung/Schriftmetriken, VoiceOver/TalkBack, Scroll-/Sheet-/
Tastaturgesten, Provider-/Audiofokus-/Framepacing-/Energieabnahme. Die innere Künstlerkatalog-
Komposition war am Ende dieses Passes noch unterschiedlich (iOS eigene Video-/Spotlight-/
Songabschnitte, Android gemeinsamer Katalog). Die anschließende
[Katalogfortsetzung](skydown-artist-catalog-workspace-2026-11-04.md) gleicht genau diese
Struktur und deren gehaltenen Präsentationszustand an und ergänzt lokal genehmigte Tests;
auch das ist keine native 1:1-Abnahme. Die obigen Nachweise bleiben der historische Medienpass.
Neue Copy ist gezielt DE/EN; keine vollständige Revision sämtlicher unterstützter Sprachen.

Bekannte Toolinggrenzen: Android-SDK-XML-v3/v4-Hinweis und iOS-AppIntents-Metadatenhinweis
bleiben sichtbar, soweit die jeweiligen Tasks sie ausgeben. Der vorher dokumentierte Gesamt-
Detektstand mit 28 bestehenden Befunden wurde in diesem Medienpass nicht erneut ausgeführt,
unterdrückt oder als behoben bezeichnet. Remote-CI ungeprüft. Main bleibt `4e619d36` mit lokalem WIP.
