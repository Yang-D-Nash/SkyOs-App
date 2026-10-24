# Echte Fotos statt Video-Frames · 24.10.2026

## Tatsächlich umgesetzt

Zwei echte Fotos aus Yotta wurden in Adobe ohne generative Bearbeitung farblich angeglichen und als lokale native Assets eingebunden. Keine Gesichtsrekonstruktion, kein künstliches Filmkorn, keine Änderung der Originale. Die vom Owner bestätigte Farbrichtung ist Grundlage; dies ist keine vollständige Archivsichtung oder visuelle Geräteabnahme.

| Motiv | Original | Verwendung |
| --- | --- | --- |
| Graffiti-Raum / Gruppe | 22 MAIN/Fotos 22/wetransfer_dsc_0181-jpg_2025-06-01_1755/DSC_9264.jpg | Home-Hero als lokaler Fallback; vorhandenes Owner-Remote-Motiv hat weiter Vorrang |
| Street / Performance | 22 MAIN/Fotos 22/wetransfer_teil-1_2025-05-14_1830/DSC_8549.jpg | Dekorative obere Ebene des interaktiven Einstiegs |

Die Gruppenszenen werden keiner Einzelperson durch Gesichtserkennung zugeordnet. Sie ersetzen keine Artist-Profilbilder in Firebase. Weitere fotografische Stichprobe: DSC_8374.jpg (Drehmoment mit störendem Vordergrund, nicht ausgewählt). Sechs weitere echte Fotos wurden bereits über eingebettete RAW-Vorschauen gesichtet; siehe yotta-selection-2026-10-24.md.

## Bearbeitung und Dateien

Originale je 8.256 × 5.504 bzw. 5.504 × 8.256 px. App-Ableitungen 1.600 × 1.067 bzw. 1.067 × 1.600 px, unveränderte Proportionen. Adobe Auto-Tone, gemeinsame Anpassungen (tempA 20, tempB -50, tempLuminance 45, Sättigung -20, Kontrast 25), anschließend ein Preset „Creative - Cool Shadows & Warm Highlights“. Endergebnisse visuell angesehen. Nicht mit generativ entrauschter Live-Probe verwechseln; die ist ausdrücklich verworfen.

Native Assets: iOS SkydownCollectiveHome / SkydownStreetArrival; Android skydown_collective_home / skydown_street_arrival. Nach mechanischer Auslieferungskompression: JPEG, längste Kante 1.280 px, Qualitätsparameter 65. Zusammen 538.029 Bytes statt 6.043.473 Bytes PNG je Plattform (rund 91 % weniger). Komprimierte Fassungen visuell angesehen; Plattformdateien per SHA-256 identisch. Beide bleiben unter 300 kB je Motiv. PNG-Arbeitsfassungen im lokalen Review-Cache außerhalb der App gesichert, Originale unverändert. Das ist kein vollständiger Leistungs-/Speichernachweis: Retina-/Tablet-Schärfe und tatsächliche Ausschnitte bleiben abnahmebedürftig. Kein Firebase-Traffic beim Start durch diese lokalen Bilder; App-Download und dekodierter Bildspeicher sind dennoch nicht kostenlos im Sinne von Daten-/Speicherbedarf. Herkunft, Größen und Hashes stehen in `app-photo-assets.json`; ein statischer Guard verhindert abweichende Plattformdateien und versehentlich mitgelieferte PNG-Duplikate.

## Sichtungsgrenzen

Dateinamen-Inventur der vier Fotoarchive: Inlitore/Fotos, NASH/Raw Bewerbung/Fotos, NASH/Dari Fotos und 22 MAIN/Fotos 22 einschließlich Unterordnern. Treffer enthalten RAW/JPEG-Duplikate und unterschiedliche Exporte. Nur die ausdrücklich genannten Bilder sind visuell gesichtet, nicht alle gefundenen Dateien. Private/mehrdeutige Motive werden nicht zur vermeintlichen Vollständigkeit veröffentlicht.

## Offen

## Weiterführung: Musik und Film

Der Musik-Fokus richtet vorhandene Artist-Bilder oben mittig statt geometrisch mittig aus (beide Clients), um Kopfbeschnitt bei hohen Porträts zu reduzieren. Der Scrim bleibt unten stark für Text, die Mitte wird von 58 auf 38 Prozent Schwarz reduziert. Das ist eine konkrete Darstellungskorrektur, kein Ersatz für individuelle Fotoauswahl und keine Kontrastgarantie.

Die Filmübersicht verwendet das bereits gesichtete Inlitore-Standbild aus eigener Produktion als lokalen Fallback. Eine konfigurierte Owner-Bild-URL bleibt vorrangig. Dies ist ausdrücklich ein Video-Originalframe, kein neu gefundenes Shooting-Foto und kein Artist-Porträt. Zusammen mit den beiden Shooting-Fotos sind jetzt 765.300 Bytes gebündeltes Bildmaterial je Plattform im Manifest erfasst; Plattformhashes und Größen werden statisch geprüft. Kein neuer Upload oder Autoplay.

## Weitere offene Arbeiten

- Weitere Shootings und alle Main-Artist-Porträts auswählen, Identität anhand vorhandener Beschriftung/Owner-Zuordnung absichern.
- Musik-/Filmflächen mit eigenen passenden Fotomotiven weiterführen, keine Wiederholung desselben Bilds auf jedem Screen.
- Hell/Dunkel, große Schrift, tatsächliche Bildausschnitte und Lesbarkeit auf beiden Plattformen abnehmen.
- Weitere Motive nach demselben Budget ausliefern; keine neuen Cloud-Uploads, Geräteinstallationen oder Store-Releases in diesem Schritt.
