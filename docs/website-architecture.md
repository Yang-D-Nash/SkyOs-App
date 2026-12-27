# SKYDOWN Website

Firebase Hosting liefert den Ordner `site/` direkt aus. Die Seite braucht keinen Bundler. Für lokale Browserprüfungen einen HTTP-Server mit korrektem JavaScript-MIME-Typ und Byte-Range-Unterstützung für MP4 verwenden. Der direkte Aufruf per file:// unterstützt die Modulimporte nicht zuverlässig.

## Struktur und Zuständigkeiten

Die HTML-Dateien sind die öffentlichen Einstiegspunkte. Skripte und Styles liegen gemeinsam bei ihrem jeweiligen Bereich. Die Reihenfolge der Stylesheets in den Seiten bestimmt weiterhin die Kaskade.

| Ordner unter `site/` | Verantwortung |
| --- | --- |
| `showcase/` | Film-Hero, Timeline, Sucher und Transportsteuerung |
| `inquiry/` | Projektanfrage, Paketdialoge und Bildreferenzen |
| `portfolio/` | Archiv, Helix, Filmseiten und externe Player |
| `studio/` | Produktion, Grading, Bildformat, Qualifikation und Profil |
| `edition/` | Musik, Kollektionen und App-Präsentation |
| `channels/` | Kanäle und Live-Vorschau |
| `shared/` | Navigation, Barrierefreiheit, Zwischenablage, Teilen und gemeinsame Styles |

### Neue Komponenten

1. Im fachlichen Ordner beginnen. Bei rein statischer Ausgabe reicht HTML mit CSS. Zustandsbehaftete Komponenten verbinden ihre View über ein kleines ES-Modul mit einem eigenen Zustandsmodell.
2. Daten und Regeln ohne DOM halten. Beispielhaft berechnet `inquiry/model.js` Angebotstexte, E-Mail-Entwürfe und Links. `inquiry/view-model.js` verwaltet Leistung, Film und Bildreferenz pro Formular. Die Zuordnung von Film, Leistung und Format steht als `data-kind` und `data-format` an der jeweiligen Referenzoption.
3. `inquiry/booking.js` liest die gerenderten Optionen ein und bindet Formular, Fokus und Vorschau. `reference-inputs.js` verbindet Bildquellen über Ereignisse. `anfrage.js` verwaltet die unabhängigen Paketentwürfe. Besuchereingaben bleiben im aktuellen Dokument.
4. Über Bereichsgrenzen hinweg nur aus `shared/` importieren. Für fachliche Übergaben Ereignisse wie `studio-frame` nutzen. Direkte Browserzugriffe wie die Zwischenablage gehören in einen Adapter.
5. Die öffentliche Prüfung kontrolliert lokale CSS-Ressourcen, statische ES-Importe, Zyklen und Bereichsgrenzen. Die Liste der DOM-freien Module in `scripts/website/module-graph.mjs` bei neuen Modellen ergänzen. Die Prüfung ist textbasiert und erfasst keine dynamischen Importe.
6. Bei der Veröffentlichung HTML, Skripte und Styles zusammen ausliefern. Vorherige Versionen der HTML-Dateien referenzieren noch die ursprünglichen Asset-Pfade.

## Designsystem

Alle Seiten laden `site/shared/tokens.css` als erstes Stylesheet. Dort werden die lokalen Schriften SKYDOWN Brush, Inter und Barlow Condensed jeweils einmal registriert. Die Familie wird in Komponenten mit einem passenden Fallback kombiniert, etwa `font-family: var(--sd-font-body), sans-serif`.

| Aufgabe | Gemeinsame Werte |
| --- | --- |
| Flächen, Schrift und Fokus | `--sd-surface`, `--sd-paper`, `--sd-focus`, `--sd-link` |
| Schriften und Größen | `--sd-font-brush`, `--sd-font-display`, `--sd-size-caption`, `--sd-title` |
| Abstände und Bedienflächen | `--sd-space-4` bis `--sd-space-32`, `--sd-target` |
| Zeit und Beschleunigung | `--sd-time-quick`, `--sd-time-fade`, `--sd-ease-scene`, `--sd-ease-reveal` |

Neue gemeinsame Werte einmal in der Basis definieren. Motivabhängige Lichtfarben, Kamerafahrten und lokale Maße bleiben in der Komponente. Die öffentliche Prüfung erkennt fehlende oder doppelte Definitionen mit dem Präfix `--sd-` sowie dezentrale Schriftregistrierungen.

Die Styles für Live-Vorschau, Produktauswahl, Paketdialog, E-Mail-Vorschau und Handy-Sucher werden nur auf den betreffenden Seiten eingebunden. Bei Änderungen am Player beide Formate und das Schließen des Dialogs prüfen. Die Live-Vorschau auf der Kanalseite und der Startseiten-Dialog haben unterschiedliche Layouts.

## Navigation

Die Vorlagen liegen in `scripts/website/header.html`, `scripts/website/directory.html` und `scripts/website/footer.html`. Die vier Seiten mit eigener Kontaktfußzeile behalten diese. Im unteren Menü entfallen direkte Selbstverweise. Links dort relativ zur Wurzel von `site/` angeben. Nach einer Änderung `node scripts/sync_website_navigation.mjs --write` ausführen und den Diff prüfen. Ohne Flag prüft das Skript nur. Es erzeugt statisches HTML mit relativen Pfaden, lokalen Ankern und aktuellem Menüpunkt. Auf Filmseiten wird die Anfrage projektspezifisch verlinkt. Ein Track mit der gleichen Kennung hat Vorrang vor der Musikübersicht. Die mobile Navigation verschiebt dieselben Links über `studio-nav.js`.

## Öffentliche Projektanfrage

Die [Projektanfrage](https://www.skydown.de/anfrage) ist der Standardlink für allgemeine
Film- und Schnittanfragen. Das geführte Formular liegt in `site/anfrage.html`, die mehrsprachige
Oberfläche und Paketlogik in `site/inquiry/project-request.js`. Der Kunde prüft die Angaben
und sendet sie über `POST /api/projektanfrage` an `submitWebsiteInquiry`. Die Firebase-Funktion
versendet die Angaben an das SKYDOWN-Postfach und setzt die geprüfte Kundenadresse als
Antwortadresse. Im Betreff stehen Projektart und Wunschpaket. Ohne Paketauswahl erscheint
„Paket offen“. Die Mail stellt Wunschpaket, Bildformate und Wunschtermin voran, gefolgt von
Projektangaben, Kreativbriefing, Lieferumfang und Kontakt. Sie enthält eine HTML- und eine
Textfassung. Nach SMTP-Annahme der internen Nachricht erhält der Kunde automatisch eine
kurze Bestätigung in der Formularsprache mit derselben Anfrage-ID. Die Adresse des
SKYDOWN-Postfachs ist ihre Antwortadresse. Die Bestätigung enthält keine Briefinginhalte.
Die Vorgangs-ID dient als Referenz und schützt vor versehentlichem Doppelversand.
Die Filmreferenzen und Paketdialoge der Website haben eigene Einstiegspunkte, damit Motiv
und Auswahl in der Anfrage erhalten bleiben.

Für den Direktversand zuerst gezielt `submitWebsiteInquiry` mit dem vorhandenen Secret
`SMTP_CONNECTION_URL` bereitstellen. Anschließend den Hosting-Rewrite und die auf
`/anfrage` beschränkte Verbindungserlaubnis für dieselbe Domain veröffentlichen.
Bei unklarer SMTP-Zustellung steht der Vorgang im serverseitigen Bestand
`websiteProjectInquiries` auf `delivery_unknown` oder `sending`. Vor einer manuellen
Wiederholung anhand der Anfrage-ID im Postfach und in den Funktionslogs prüfen, ob eine
Zustellung bereits erfolgt ist. Bei bestätigter SMTP-Annahme bleiben im Datenbankeintrag
die Prüfsumme, der Status, der Zeitpunkt und der getrennte Versandstatus der Kundenbestätigung
erhalten. Ist nur der Status der Bestätigung unklar, bleibt die interne Anfrage als eingegangen
bestätigt. Eine erneute Übertragung mit derselben Vorgangs-ID versendet keine weitere Mail.

Bei Preis- oder Leistungsänderungen den Preisrechner zusätzlich mit dem Serverkatalog
`functions/src/requests/production-packages.json` und der Produktionsseite abgleichen.
Zu Paketpreis, Preisbasis, Lieferumfang und Extras gehören die Texte für Deutsch, Englisch und Französisch.

## Einen Film in die Vorschau aufnehmen

1. Filmseite, Galerie, Archiv und Auswahl in der Anfrage unter derselben Projektkennung pflegen. Die Filmseite enthält die YouTube-ID für den Abgleich. Ein Song ist optional.
2. In `site/index.html` ein article der Klasse feature mit data-project, data-start und eigenem beschriftetem Titel ergänzen. Die Reihenfolge folgt dem Schnitt. Nur den ersten Artikel sichtbar lassen. data-portrait kennzeichnet einen Hochkantfilm. Für einen Sonderlook in `showcase/hero.css` die Projektkennung verwenden. data-active-film am Player folgt der aktuellen Szene.
3. Beide Vorschauvideos und das Vorschaubildraster aus demselben Schnitt erstellen. Die Zeitachse beginnt bei null. data-fps steht am Video, max am Regler ist das letzte Bild inklusive. data-columns und data-rows beschreiben das Raster in Zeilenfolge. Eine neue HTML-Karte allein ändert den Videoschnitt nicht.
4. Schnittgrenzen vor und nach jedem Wechsel ansehen. Auf Hochkant und Querformat, den Abgleich von Bild und Credits beim schnellen Spulen sowie die Bildübernahme in die Anfrage achten.

## Zuständigkeiten

`showcase/showcase.js` liest die Elemente der Seite und verbindet die Komponenten. Die Module in `site/showcase/` haben getrennte Aufgaben.

| Datei | Aufgabe |
| --- | --- |
| playback.js | Wiedergabezustand, Auswahl, Sichtbarkeit und Übergabe an die Anfrage |
| frame-clock.js | Videobild-Zeitstempel und Fallback bei fehlender Browserunterstützung |
| timeline.js | Bildnummern, Kapitel, Zeitangaben und Position im Vorschauraster ohne DOM |
| presentation.js | Aktives Projekt, Titel, Zähler und zugängliche Ausgabe |
| motion.js und motion.css | Kamerafahrt, Auftritte, Lichtverlauf am Schnitt und reduzierte Bewegung |
| navigation.js | Pfeile, Tastatur und Wischen |
| ruler.js | Kapitelmarken und Bildvorschau am Regler |
| premiere.js | Dialog und Laden des externen Players nach Klick |

Kamerafahrt und Schatten nutzen dieselbe Zeitkurve. Für schnittgebundene Bewegung das gelieferte Videobild verwenden. Keine parallele Uhr starten. Bei Pause und reduzierter Bewegung bleiben die Credits vollständig lesbar.

## Lokale Prüfungen

```sh
node scripts/sync_website_navigation.mjs
node scripts/check_website_public.mjs
node scripts/sync_website_packages.mjs
node scripts/check_shop_boundaries.mjs
find site -name '*.js' -exec node --check {} \;
```

Diese Prüfungen ändern keine Live-Daten. Sie ersetzen weder eine Sichtprüfung des Films noch die Abnahme für eine Veröffentlichung.

## Hochformat im Film-Hero

`showcase/viewfinder.js` berechnet den 9:16-Ausschnitt im Koordinatensystem des aktuellen Videomasters. Hover zeigt eine Vorschau. Ziehen und Pfeiltasten halten das Bild an. Escape, Spulen und Wiedergabe lösen die Auswahl. Beim Austausch des Desktop-Masters die Position des Hochformatstreifens für `data-portrait` prüfen.

`showcase/playback.js` übergibt den optionalen Ausschnitt über `studio-frame` an `inquiry/reference-inputs.js`. Die Anfrage zeichnet aus dem Originalframe ohne Sucherlinien. Nur die Textreferenz mit Bildnummer, Mastergröße und Ausschnitt gelangt in den E-Mail-Entwurf. Bei reduzierter Bewegung erfolgt der Wechsel direkt.

## Bewegung beim Scrollen

`shared/flow.js` beobachtet die in `cues` hinterlegten Elemente einmal pro Seitenaufruf. Neue Bereiche verwenden die bestehenden Rollen für Titel, Text, Bilder oder Schallplatte. Die zugehörigen Bewegungen stehen in `shared/flow.css`. Die Dauer einer Szene und den Versatz zwischen Elementen steuert `shared/tokens.css` über `--sd-time-scene` und `--sd-time-beat`.

Der erste sichtbare Bereich bleibt direkt lesbar. Bei lokalen Sprüngen unterdrückt `sd-local-jump` neue Auftritte. Reduzierte Bewegung deaktiviert die Inszenierung. Tastaturfokus oder Druck auf ein Bedienelement beendet nur den betroffenen Auftritt.

## Themenwechsel auf der Startseite

Die Links in `.studio-topics` referenzieren eigenständige Bereiche in `index.html`. Ohne JavaScript bleiben sie untereinander lesbar. `studio/topics.js` schaltet die Ansicht per Fragment um und erhält die bestehenden Formulare und Medien im DOM. Die Entwicklung gehört zur App. `studio-inquiry` macht die Anfrage vor Fokussierung der Bildreferenz sichtbar.
