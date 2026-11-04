# Lokale Geräteinstallation — 16.10.2026

## Neuester Stand: Medien-Hintergrund und Audiofokus — 04.11.2026

Auf erneuten ausdrücklichen Installationswunsch aktuellen lokalen main-Arbeitsstand
als iOS-Debugversion **1.0.7 (10059)** gerätebezogen signiert gebaut und auf
„iPhone von Yang D. Nash“ (iPhone 16 Pro) installiert. `devicectl` bestätigt
`com.skydown.ios`, Exit0. Keine Deinstallation, bewusste Datenrücksetzung oder
anschließender Prozessstart. Keine Git-/Cloud-/Rules-/Storeveröffentlichung.

Enthält den aktuellen [Hintergrund-/Audiofokuspass](design/skydown-media-background-focus-2026-11-04.md)
mit Musik, nativen Videos/Reels, Home, Künstlerfilmen, Agentmedien und einmaligem
Intro. Signierter Build und strenge tiefe Signaturprüfung erfolgreich. Belege auf
Yotta: `IDE/CI-2026-11-04/background-focus/device-install/` mit `build-signed.log`,
`signature.log`, `installation.json` und `installation.log`.

Installation ist keine funktionale Geräteabnahme. Telefon/Bluetooth/Kopfhörer,
native Steuerelemente, Wiederkehr und visuelle Darstellung prüft der Betreiber.
Normale Appdienste können beim späteren manuellen Öffnen angesprochen werden;
die App wurde durch diesen Installationsschritt nicht gestartet.

## Aktuell: Rive-Home-Pilot — 04.11.2026

Auf erneuten ausdrücklichen Nutzerwunsch aktueller lokaler `main`-Arbeitsstand als
iOS-Debugversion **1.0.7 (10059)** vollständig signiert gebaut und auf „iPhone von
Yang D. Nash“ (iPhone 16 Pro) installiert. `devicectl` bestätigt `com.skydown.ios`,
Exitcode 0. Keine Deinstallation, Datenrücksetzung oder anschließender Prozessstart.

Die neue eigene Rive-Lichtschicht ist im Debugbuild aktiv. Das installierte Appbundle
enthält dieselbe 1.519-Byte-Grafik wie die Quelldatei; SHA-256
`9359e0d4ec7bf8a61579a5d316fcd861c099ac4bf0d0338599c83f952cdab569`.
Reduzierte Bewegung und Energiesparen zeigen bewusst den nativen Fallback.

Für den vollständigen Build wurden die fehlenden iOS-Anbindungen der begonnenen
Cloudtitel-Pipeline geschlossen: Combine-Import, awaited UI mit synchronem
Gesten-Snapshot, erforderlicher Session-/Epochprüfung, passender Entwurfsrevision
und echter Receipt-Rückmeldung. Konflikte werden nicht automatisch überschrieben
oder erneut gesendet; neuere Texte bleiben erhalten. Android-Cloudtitel und weitere
Echo-/Aufbewahrungsfragen bleiben WIP, keine volle Funktionsabnahme behauptet.

Belege auf Yotta unter `IDE/CI-2026-11-04/rive-home/device-install/`:
`build-installed.log` (`BUILD SUCCEEDED`), `signature-verification.log` (strict/deep
gültig), `installation.json` und `installation.log` (erfolgreiche Installation),
`source-checks.log` (60 Quellguards und Apple-Ressourcensyntax erfolgreich).
Frühere fehlgeschlagene Zwischenbuilds sind erhalten, nicht als Erfolg verwendet.

Kein Commit/Push, Server-/Rules-/Store-Update, Rive-Abo oder echter Chat-/Kauf-/
Modellaufruf durch diesen Installationsschritt. Normale Appdienste können beim späteren
manuellen Öffnen angesprochen werden. Native Darstellung, Interaktionen, Accessibility,
GPU/Energie und tatsächliche Mehrgeräte-/Cloudfälle bleiben Betreiberprüfung.

## Neuester Stand: Full-Zip tatsächlich gespeichert, SKU-Abgleich

Nach tatsächlicher Firebase-Ergänzung der 18 Full-Zip-Varianten samt SKUs und
89,90-EUR-Preisen signiert gebaut (/tmp/skyos-fullzip-live-skus-device-20261016.log,
BUILD SUCCEEDED) und com.skydown.ios auf Yangs iPhone installiert (devicectl bestätigt).
Keine Appdatenrücksetzung/Appstart. Shop/Verkaufsflags unverändert geschlossen;
Full-Zip noch nicht in der Checkout-Startliste. Gesamtkatalog 149 Varianten-SKUs
ohne fehlende Nummern oder globale Duplikate. Keine funktionale Zahlungsabnahme.

## Neuester Stand: Owner-Freigabeweg

Signierter Build /tmp/skyos-owner-release-flow-device-20261016.log erfolgreich,
devicectl bestätigt Installation com.skydown.ios auf Yangs iPhone. Enthält Full-Zip-
Vorbereitung, gemeinsame Variantenfreigabe im Entwurf, ausdrückliche Owner-
Prüfbestätigung und abgesicherten Store-Schalter. Keine Datenrücksetzung/Appstart,
keine tatsächliche Kostenbestätigung/Variantenaktivierung/Shopöffnung durch Installation.
Keine funktionale Abnahme; owner-variant-release-flow-2026-10-16.md.

## Neuester konsolidierter UI-Stand

Auf ausdrücklichen Betreiberwunsch signiert gebaut und auf iPhone von Yang D. Nash
installiert. Log /tmp/skyos-consolidated-ui-device-20261016.log: BUILD SUCCEEDED;
devicectl bestätigt Installation von com.skydown.ios, Exitcode 0. Kein Deinstallieren,
Appdatenreset oder Prozessstart durch den Agenten. Enthält die aktuellen begrenzten
Inhaltslisten, gemeinsamen Seitensteuerungen, Shop-Piece-Bereiche, kompaktere
Ownerkonfiguration, private Kostenquellenanzeige und KI-Scroll-/Sessionverbesserungen.
Keine funktionale/visuelle Abnahme oder Kauf-/Zahlungstests. Installation ändert
weder Store-Öffnung noch Variantenfreigabe. Keine neue Cloudmutation, kein Gitpush
oder App-Store-Release. Ältere „noch nicht installiert“-Notizen beschreiben damalige Pakete.

## Aktuellster Stand: Preisstaffel gesamte Kollektion

Nach dem vorherigen Vier-Piece-Stand auf Betreiberklarstellung auf alle 17 Pieces
erweitert. Signierter iOS-Debugbuild erfolgreich
(`/tmp/skyos-collection-retail-device-20261016.log`, BUILD SUCCEEDED), devicectl
bestätigt Installation von com.skydown.ios auf iPhone von Yang D. Nash.
Keine Deinstallation/Appdatenrücksetzung, kein anschließender Prozessstart durch
den Agenten. Neue Preisplanung und 17 Preisvorschläge sind damit auf dem Gerät;
keine Preise automatisch auf Firebase geschrieben, keine Sichtbarkeit oder
Verkaufsfreigabe geändert. Vier bestätigte HORIZON-Preise, 13 neue ausdrücklich
gekennzeichnete Vorschläge. Funktionale/visuelle Abnahme bleibt beim Betreiber.
Keine Cloud-/Rules-Veröffentlichung, kein Commit/Push oder App-Store-Release.
Details: collection-price-proposals-2026-10-16.md.

## Aktualisierung nach dem Musik-Umbau

Auf erneuten ausdrücklichen Wunsch wurde der Stand mit MusicListeningStage, Künstlerleiste und sichtbarem Musik-Einstieg erneut für das iPhone gebaut (`/tmp/skyos-iphone-20261015.QGZGEM/yang-music-install-build.log`, BUILD SUCCEEDED). devicectl bestätigt die Installation von com.skydown.ios. Keine Deinstallation, Cloudänderung oder App-Store-Veröffentlichung. Die visuelle/funktionale Abnahme bleibt beim Betreiber.

Auf ausdrücklichen Nutzerwunsch wurde der aktuelle lokale main-Arbeitsstand als Debug-Build auf „iPhone von Yang D. Nash“ (iPhone 16 Pro) installiert und gestartet.

- Gerätebezogener xcodebuild erfolgreich: `/tmp/skyos-iphone-20261015.QGZGEM/yang-iphone-install-build.log` (BUILD SUCCEEDED).
- Appbundle: `/tmp/skyos-iphone-20261015.QGZGEM/DerivedData/Build/Products/Debug-iphoneos/Skydown App.app`.
- devicectl bestätigt Installation von `com.skydown.ios` und anschließend erfolgreichen Prozessstart.
- Keine Deinstallation oder bewusste Rücksetzung von Appdaten.
- Keine funktionale/visuelle Abnahme durchgeführt. Installation/Prozessstart bestätigen keine Fehlerfreiheit der Flows.
- Kein Git-Commit/Push, Cloud-/Rules-Rollout oder App-Store-Release. Bereits konfigurierte App-Dienste können beim normalen Start angesprochen werden; diese Installation ist keine isolierte Testumgebung.

Für die Betreiberabnahme: Hauptnavigation, Hell/Dunkel, lange Inhalte/große Schrift, Medien sowie die zuletzt bearbeiteten Shop-/Konto-/Abo-Verwaltungsseiten ansehen. Kauf- und Adminschreibaktionen nicht mit einer rein visuellen Prüfung verwechseln.
