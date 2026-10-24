# Yotta: erste kuratierte App-Auswahl

## Aktualisierte Freigabe des Owners · 24.10.2026

Der Owner bestätigt ausdrücklich, dass sein Material auf Yotta und seine eigenen Uploads für die App verwendet werden dürfen. Zuvor hat er die Zustimmung der Main Artists bestätigt. Für diese Quellen ist eine erneute allgemeine Freigabefrage daher nicht erforderlich. Dies dokumentiert die Erklärung des Owners, keine unabhängige Rechteprüfung und keine Freigabe beliebiger fremder Internetbilder.

Die älteren Angaben „Rechte offen“ und „not-approved“ in dieser Vorauswahl beschreiben den damaligen Stand. Für Yotta-Material gilt jetzt: Nutzung vom Owner freigegeben; technische und redaktionelle Auswahl weiterhin offen. Ungeeignete Ausschnitte, falsche Personen-/Werkzuordnungen und nicht lesbare Exporte bleiben ausgeschlossen. Öffentliche Profile erhalten keine privaten Originalpfade. Eine Inhaltsfreigabe ist keine Store-Einreichung oder Geräteinstallation.

## Ergebnis und Umfang

Sieben Produktions-/Arbeitsordner nach Dateinamen und Erweiterungen inventarisiert, keine komplette qualitative Sichtung sämtlicher Dateien. Neun vorhandene Bilder/Kontaktbögen visuell angesehen: Inlitore-Sheet, Grandtheft-final, 3D-Hero-Übersicht, Project-X-Pilot-Übersicht, Cop-Sheet, Portal-Sheet, CLEAN-V9-Logo, Sampler-Cover, Crowd-Vorschau. Zusätzlich das vorhandene App-Logo zum Vergleich angesehen. Kontaktbögen sind nur Vorauswahl, kein Nachweis vollständiger Filmqualität, Flickerfreiheit oder finaler Freigabe. Keine Personen anhand ihres Aussehens identifiziert.

Dateibestand in den sieben geprüften Ordnern: SKYDOWN PRODUCTIONS 1.315, LONGCUTS 34, INSTAGRAM PIPELINE 113, 22 MAIN 1.692, Inlitore 158, MD Auftritt BTS 36, 2Finger 731. Diese Zahlen enthalten Projekte, Skripte, Dokumente, Vorschauen und mögliche Duplikate, nicht ausschließlich eigenständige Medienwerke. Private NASH/Dari-Fotoarchive nicht qualitativ gesichtet.

## Redaktionelle Entscheidungen

1. Home: ein reales Inlitore-Motiv mit Bühne, Nebel und Licht als erster Kandidat. Der zugehörige Kontaktbogen zeigt unterschiedliche Blickwinkel; sauberen Originalframe auswählen, nicht den beschrifteten Kontaktbogen verwenden. Nicht als einziges dauerhaftes Motiv für die gesamte Marke behandeln.
2. Musik: J3r-ry-/Adnan-Live-Material für einen werkbezogenen Einstieg. Cop bleibt nach Owner-Bestätigung ein Track von Adnan. Jerrys Solo-Auftritt nicht pauschal Adnan zuordnen. Medienaktion führt zum tatsächlichen Werk und seinen Beteiligten.
3. Film: Kamera-/BTS-Perspektive als klares Signal eigener Produktion. Showreel ist nur gefunden, noch nicht vollständig angesehen; bis dahin keine Empfehlung bestimmter Sekunden oder Aussage zu dessen Qualität.
4. Release-Detail: ZweiZwei-Sampler-Cover ist visuell geprüft. Als eigenes Release-Motiv brauchbar, nicht als globaler Hintergrund für Shop, Einstellungen oder Chat. Artwork-/Bildrechte noch offen.
5. Marke: vorhandenes lesbares App-Logo vorerst behalten. Das Yotta-CLEAN-V9-PNG zeigt in der Vorschau rechteckige Flächen statt lesbarer Markenzeichnung; kein Import. Ursache (Export, Alpha-/Renderingproblem oder Quelldatei) noch nicht diagnostiziert. 3D-Hero nur als Kandidat nach Prüfung der auffälligen Helligkeitsspitzen und Alpha-Komposition.
6. Shop: farbtreue Produktbilder, keine Clubbilder als Ersatz für ausgewählte Farbvarianten. Kampagnenbilder getrennt von Produktansichten.
7. Menschen: Angelique, Lisa und Blank gehören in den redaktionellen Zusammenhang. Noch keine eindeutigen freigegebenen Medienquellen für ihre Profile ausgewählt; keine automatische Gesichtserkennung oder Gleichsetzung anhand eines Dateinamens. Blank als bestätigter Anzeigename aus dem Owner-Briefing.

Die Crowd-PNG-Vorschau ist nur 180 px breit und enthält Beschriftung. Als App-Hero verworfen; stattdessen einen ausreichend großen Originalframe verwenden. Bestehende Logoanimationen nicht mit verpflichtender Wartezeit vor Navigation einsetzen.

## Technische Zielbudgets (Vorschläge, noch keine erzeugten Exporte)

- Home-Poster: maximal 240 kB, längste Kante zunächst 1.600 px, bedarfsgerechte kleinere Variante. Sichtbaren Ausschnitt auf Hoch-/Querformat und großer Schrift prüfen.
- Werk-/Künstlerkarte: maximal 180 kB, angemessene Zielauflösung; kein hochskaliertes Miniaturbild.
- Optionaler Atmosphärenclip: 3–5 Sekunden, ohne Ton, maximal 2 MB als Startbudget; nur nach realer Encoder-/Qualitätsprüfung. Bei Reduce Motion oder Datensparen Standbild. Keine Animation für Kauf-/Fehlerzustände erforderlich.
- Keine über 120-MB-Langfassung als Hintergrund laden. Inlitore-Quelle 145,92 MiB, Jerry-Quelle 126,82 MiB; Originale bleiben außerhalb der App und des Git-Repositories.
- Quellen und Ableitungen trennen; nie Originalpfade in öffentliche Firebase-Dokumente übernehmen. Keine Personen-/Rechtefreigabe aus Besitz einer Datei ableiten.
- Versionsgebundene Medien-URLs, explizite Pixelmaße, Alt-Text bzw. dekorative Kennzeichnung; Farbe nicht als einziges Zustandssignal. Bildcache und Platzhalter nutzen, keine neuen Firestore-Listener pro Animation.
- Diese Budgets begrenzen einzelne Assets, nicht die monatliche Firebase-Rechnung. Traffic hängt von Zugriffen, Cacheverhalten und Nutzungsverteilung ab; keine kostenlose Skalierung versprechen.

## Ausführbare Grundlage

`yotta-shortlist-2026-10-24.json` enthält acht konkrete Quellen, Entscheidung, Sichtungsumfang und ungeprüften Rechtestatus. Kein Runtime-Manifest und keine Veröffentlichungserlaubnis. `node scripts/inspect_media_shortlist.mjs` liest nur Dateiverfügbarkeit und Größe. Alle acht Quellen derzeit vorhanden. Nichts kopiert, transkodiert, hochgeladen oder live ersetzt.

## Nächster Umsetzungsschritt

Aus den drei Kandidaten Originalframes bestimmen und als lokale Entwürfe vorbereiten; Filmquellen vollständig sichten. Danach Home-/Musik-/Film-Komponenten mit gleichem Medienvertrag auf iOS und Android anbinden. Vor Veröffentlichung Rechte/Personendarstellung und Zuordnung prüfen. Kein großer Asset-Import vor diesem Schritt. Funktionale Tests bleiben beim Owner; diese Sichtung enthält keine Geräteabnahme.

## Zweiter Durchgang: tatsächliche Originalframes

Fünf Frames mit AVFoundation aus Videos extrahiert und visuell angesehen; keine Farbkorrektur und keine Änderungen an Yotta. Das neue Hilfsskript `scripts/extract_media_poster.swift` verwendet die asynchrone Frame-API, berücksichtigt die Track-Orientierung, begrenzt auf 1.600 px und verweigert vorhandene Ausgabepfade. JPEG-Ableitungen enthalten keine kopierten GPS-Metadaten; das ist kein vollständiger Datenschutz-/Rechtenachweis.

| Quelle / Zeitpunkt | Entscheidung |
| --- | --- |
| INL_3VIEWS_02… / 8 s | Nicht als Home-Poster: eingebrannte STAGE-Beschriftung und Logo, Person stark durch Nebel verdeckt |
| MD_L01_JERRY_SOLO_LONG… / 12 s | Nicht als ruhiges Poster: geteiltes Bild mit THE SHOT / MY POV |
| Inlitore/Totale/DJI_20260815213558_0005_D.MP4 / 8 s | Erster brauchbarer Home-/Film-Kandidat: Abendhimmel, Bühne, Crowd; sauberer Frame ohne redaktionelle Overlays |
| J3rry Adnan Aufttitt MD 3.10.26/C9379.MP4 / 12 s | Musikmotiv vorgemerkt, aber flacher Kontrast; Farbmanagement/Grading vor finalem Einsatz prüfen. Kein Gesicht automatisch einer Person zugeordnet |
| Inlitore/Backstage/C9223.MP4 / 4 s | Menschlicher BTS-Moment, ebenfalls flache Darstellung und unruhiger Vordergrund; noch kein finales Hero |

Zwei lokale, nicht veröffentlichte Ableitungen liegen in `/Users/yangd.nashblank/.cache/skyos-media-review-20261024/`: `inlitore-home-draft.jpg` mit 227.271 Bytes und `music-live-ungraded.jpg` mit 79.897 Bytes, beide 1.600 × 899 px. Das Home-Budget von 240.000 Bytes wird eingehalten. Der kleinere Musikexport ist dadurch nicht automatisch qualitativ freigegeben. Keine Vollvideos vollständig gesichtet, keine Flicker-/HDR-/sRGB-Abnahme; keine Cloudkosten durch Uploads, keine funktionalen Tests oder App-Änderung. Temporäre erste Sichtungsframes zusätzlich unter `/tmp/skyos-media-review.KE3aQV/`.

## Umsetzung nach Owner-Freigabe

### Korrektur der Bildauswahl nach Owner-Feedback

Fotoarchive haben Vorrang vor beliebigen Video-Frames und Spotify-Porträts. Der Owner hat die kühl/warm-cineastische Farbrichtung bestätigt, den verrauschten Live-Probe-Frame jedoch als finales Motiv verworfen. Die generativ entrauschte Vorschau ist ebenfalls kein freigegebenes App-Asset. Zwei GTFU-Performance-Frames wurden in Adobe bearbeitet, nach erneuter Richtungspräzisierung aber nicht eingebaut oder veröffentlicht.

Sechs zusätzliche echte Fotos anhand eingebetteter Kamera-JPEGs aus Sony-RAW-Dateien gesichtet (Originale unverändert):

| Quelle | Redaktionelle Sichtung |
| --- | --- |
| NASH/Raw Bewerbung/Fotos/DSC00912.ARW | Urbanes Gruppen-/Drehmotiv; möglicher Projekt-/Crew-Kontext, keine automatische Namenszuordnung |
| NASH/Raw Bewerbung/Fotos/DSC00865.ARW | Klares seitliches Porträt mit urbaner Tiefe; Zuordnung vor Profileinsatz erforderlich |
| 22 MAIN/Fotos 22/Fotos/DSC01525.ARW | Tatsächlicher Drehmoment; als BTS möglich, überhelle linke Fläche und Equipment stören Hero-Einsatz |
| 22 MAIN/Fotos 22/Fotos/DSC01655.ARW | Spontaner Gruppenmoment mit Hund; kein primäres universelles Hero |
| 22 MAIN/Fotos 22/Joe/Fotos/DSC01843.ARW | Nahes Nachtporträt, negativer Raum rechts; brauchbarer Kandidat, harte Beleuchtung angleichen |
| Inlitore/Fotos/DSC01069.ARW | Ruhiger Backstage-Gruppenmoment; nicht als Actionmotiv verkaufen |

Das sind sechs Stichproben, keine vollständige Sichtung der Archive. Eingebettete JPEGs liegen lokal im Review-Cache; sie ersetzen keine finale RAW-Entwicklung. `extract_embedded_photo_preview.mjs` kopiert vorhandene JPEG-Vorschauen ohne Überschreiben und ohne Änderung des RAWs. Native RAW-Vorschau über Quick Look/sips war bei diesen Dateien nicht erfolgreich. Keine neuen Foto-Uploads nach dieser Korrektur, keine Live-Ersetzung der zuvor ergänzten Profilbilder.

Das Inlitore-Standbild ist jetzt unverändert als lokales JPEG auf beiden Plattformen eingebunden: iOS `SkydownInlitoreArrival`, Android `skydown_inlitore_arrival`. Der interaktive Einstieg zeigt es als dekorative, ausgeblendete obere Bildebene. Navigation und vorhandene Ziele bleiben bedienbar; kein Autoplay, Netzwerkabruf, zusätzlicher Listener oder Start-Timer. Je Plattform rund 227 kB zusätzliches gebündeltes Material. Kein Firebase-Upload, keine Live-Konfigurationsänderung, Installation oder Store-Einreichung. Die ältere Aussage „keine App-Änderung“ oben bezieht sich auf den zweiten Sichtungsdurchgang, nicht diesen Umsetzungsschritt.

Das ist ein erster tatsächlicher Medienimport, keine vollständig gefüllte App und kein Nachweis der gewünschten räumlichen Gesamtwirkung. Artist-Porträts, Werkzuordnungen und weitere Screen-Motive bleiben separate redaktionelle Schritte. Die neuen nativen Kollaborationsfilter verwenden bestehende Rollenbegriffe; unbekannte Rollen werden nicht erfunden, sondern unter weiteren Mitwirkenden geführt.
