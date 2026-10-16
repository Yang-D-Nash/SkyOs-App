# PODpartner → App: geprüfter Entwurfsimport

## Implementierter lokaler Stand

iOS-Shopverwaltung erhält einen Importbutton mit Vorschau der 17 vorgesehenen Pieces:
MAIN 8, HORIZON 7, HENTAI 2. TANGAJOE wurde auf ausdrücklichen Betreiberwunsch
wegen nötiger Design-/Stickkorrektur ausgeschlossen; Provider-Vorlage erhalten. Datenquelle ist der manuell geprüfte
PODpartner-Vorlagenbestand vom 16.10.2026, kein API-Sync. DELETE und beide ausdrücklich
benannten Dubletten einschließlich der neu erzeugten Sweatshirt-Arbeitskopie sind ausgeschlossen.

Der Button legt drei ausgeblendete Kollektionen und fehlende Pieces mit Namen,
Grundproduktbeschreibung, eigener SKU, Sortierung, zwei Produktvorschauen und modellbezogener
Größentabelle in Zentimetern an. Aus den ausdrücklich ausgelesenen Modellgrößen und
kuratierten Stofffarben werden 131 **gesperrte Variantenentwürfe** mit stabilen eigenen
IDs/SKUs vorbereitet. Dies sind Kandidaten, kein bestätigter Lieferbestand und keine
PODpartner-SKUs. MAIN-Full-Zip bleibt wegen offener Farbauswahl ohne Varianten.
Preis 0 ist ein unverkäuflicher Entwurfsplatzhalter,
kein Preisangebot. Alle Verfügbarkeits-/Sichtbarkeitsschalter sind false,
Shopify-Sync false, Abwicklung manual. Keine Stückkosten oder Lieferantenreferenzen
werden in öffentlich lesbare Produktdokumente geschrieben.

## Colorway-Entscheidung des Betreibers

- HORIZON ausschließlich **schwarzer Stoff mit blauem Motiv**, nicht zwei Stofffarben.
- HENTAI zwei Colorways: Hell und Dunkel.
- Rest maximal drei Colorways. Neutrale Zielpalette Schwarz / Off-White / Grau ist
  ein Umsetzungsvorschlag, noch keine bestätigte Verfügbarkeit je Grundprodukt.
- Auswahlkriterien: Motivkontrast, Sticklesbarkeit, konsistente Stofftöne und Lieferbarkeit.
  Erst tatsächlich belegte Modell-/Farb-/Größenkombinationen als Varianten speichern.

Die sichtbaren Farbfelder aller 18 Vorlagen wurden zusätzlich gelesen, siehe
podpartner-colorway-audit-2026-10-16.md. Modellgenaue Vorschläge stehen im MerchColorwayPlan.
Sweatshirts: nur Faded Black. MAIN-Full-Zip: kein Schwarz/Off-White; Auswahl offen.
Cap: Black / Navy / Black/White. Diese Ausnahmen werden in der Importvorschau angezeigt.
Provider-Vorlagen wurden nicht auf Farben eingeschränkt; keine verkäufliche Variantenmatrix importiert.

## Größentabellen in der App

11 offizielle Grundmodell-Tabellen wurden mit aktivierter Metric-Auswahl ausgelesen,
statt gerundete Zollwerte umzurechnen. Die 17 Pieces erhalten explizit die zum Modell
gehörige Tabelle. Quelle und Werte stehen in podpartner-size-guides-2026-10-16.md.
Kundenansicht iOS/Android: aufklappbare, horizontal scrollbare Zentimetertabelle mit
Messhinweis und Stand. Produktmaße sind keine Körpermaße oder Passformgarantie.
iOS-Admineditor: vorhandene Tabellenwerte, Hinweis und Prüfdatum editierbar; ungültige
Tabellen verhindern Speichern. Das Schema ist optional und abwärtskompatibel.
Die neue Tabelle wird beim Speichern eines importierten Pieces erhalten.

## Produktvorschauen ohne Einzelupload

34 Front-/Rückansichten wurden aus den tatsächlich gerenderten PODpartner-Designeransichten
erfasst und visuell angesehen: 1048 × 1048 Pixel, JPEG, zusammen weniger als 1 MB Bilddaten.
Das lokale JSON-Importpaket benötigt durch Base64 rund 1,29 MB. Keine Druckdateien
oder KI-generierten Ersatzfotos. Eine dunkle Previewfarbe je Piece; MAIN-Full-Zip in
Light Gray, Sweatshirts in Faded Black. Weitere Colorway-Fotos bleiben offen.

Ein eigener injizierter Storage-Adapter lädt nur Bilder der noch fehlenden Pieces hoch,
prüft Dateiformat/Größe und den Kontokontext und verwendet inhaltsadressierte Pfade mit
SHA-256-Metadaten. Bestehende identische Dateien werden wiederverwendet. Kein Fremd-CDN,
keine Provider-Zugangsdaten. Uploads/Abrufe unterliegen Firebase-Tarif und Usage, kein
garantiertes Euro-Kostenlimit. Upload wird erst beim ausdrücklichen Importbutton ausgelöst.

## Sicherheit und Wiederholung

Import nutzt den bestehenden Owner-autorisierenden Firestore-Zugriff, keinen Adminschlüssel
und keinen neuen Backendendpunkt. Vollständige Serverdaten und dasselbe angemeldete Konto
sind Voraussetzung. Eine Transaktion liest vor allen Writes. Deterministische eigene
Katalog-IDs machen Wiederholungen idempotent: bestehende Pieces werden nicht überschrieben
oder erneut sichtbar gemacht. SKU-/Kategorie-ID-Konflikte und verwaiste private Kosten
brechen die Katalogtransaktion ab. Storage-Uploads finden davor statt und sind nicht
gemeinsam mit Firestore atomar: nach einem Fehler können bereits übertragene Bilder
ohne Produktreferenz bestehen bleiben. Wiederholung verwendet dieselben Pfade; keine
automatische Löschung. Vorabprüfung erkennt gleiche Import-SKU bzw. gleichen Titel
unter anderer ID im geladenen Katalog; anders benannte manuelle Duplikate sind damit
nicht generell ausgeschlossen. Keine Löschung und keine Bestellung.

Öffentlich lesbare Firestore-Produkte bleiben auch als unsichtbare Entwürfe technisch
öffentlich lesbar; deshalb enthält dieses Paket ausschließlich kundentaugliche Basisdaten.
Keine vollständige Sicherheits- oder Funktionsabnahme daraus ableiten.

## Noch nicht ausgeführt / offen

- Kein tatsächlicher Firebaseimport aus dieser Arbeitsrunde; der Button muss im gebauten
  neuen Appstand vom Owner ausgeführt werden. Installation siehe Nachtrag unten; keine Cloudveröffentlichung.
- Front-/Rückansichten und Größentabellen sind im Import enthalten; zusätzliche Colorway-Galerien,
  Lieferbestätigung der Varianten und private Lieferantenzuordnung fehlen noch.
- Vollkosten, Versand, Branding, Digitisierung, Steuern und Zahlungsgebühren vor finalem
  Bruttopreis abgleichen. Keine garantierte Marge. Beide neuen Stickvorlagen weiterhin
  Pending digitization.
- Android-Adminimport noch nicht implementiert; gemeinsame Firestore-Produkte werden
  erst nach expliziter Veröffentlichung als Kundenkatalog sichtbar.
- Funktionstests bleiben auf Betreiberwunsch aus; Compiler-/statische Prüfung separat berichten.

## Prüfung und Auslieferung

Statische Shop-Grenzprüfung und `git diff --check` bestanden. iOS Debugbuild für
`generic/platform=iOS`, ohne Signierung, erfolgreich; keine Funktionstests.
Statischer Ressourcenabgleich bestätigt 17 eindeutige Piece-IDs, 34 JPEGs mit
zusammen 962.761 Bytes und vollständige Abdeckung des aktuellen Importbestands.
Der Build kopiert die JSON-Ressource tatsächlich in das App-Bundle.
Größentabellen-Paket anschließend ebenfalls verifiziert: finaler iOS-Debugbuild
(`generic/platform=iOS`, keine Signierung) und Android `:androidApp:compileDebugKotlin`
erfolgreich. Keine Funktionstests, kein Geräte-/Layoutnachweis. Die statische Prüfung
kontrolliert zusätzlich Tabellenabdeckung, cm-Einheit und rechteckige Wertematrizen.
Import bleibt Create-only: bereits vorhandene Pieces erhalten nicht nachträglich
automatisch neue Tabellen/Varianten oder Bilder. Kein stilles Überschreiben manueller Pflege.

## Bereinigung der alten Shopify-Testimporte

Betreiber bestätigte: Shopify wird nicht mehr gebraucht, bisheriger Bestand ist Testbestand.
Die angemeldete Firestore-Konsole wurde am 16.10.2026 gelesen: sichtbare merchandise-Liste
enthält weiterhin zahlreiche `shopify_*`-Dokumente. Keine Cloud-Schreiboperation daraus abgeleitet
oder ausgeführt. Browserlogin ist nicht automatisch ein angemeldeter SDK-/CLI-Zugang.

Der Owner-Import zeigt nun die Zahl der zu bereinigenden Altimporte an. Neue Entwürfe und
Archivierung der geladenen alten Shopify-Importe laufen in derselben Katalogtransaktion:
`isArchived=true`, Sichtbarkeit/Verfügbarkeit/Verkauf/Sync jeweils false. Vollständiger
Dokumentfingerprint schützt vor Überschreiben zwischenzeitlicher Änderungen. Maximal 200
Altimporte pro Vorgang, andernfalls Abbruch. Keine Löschung von Dokumenten, Konten,
Bestellreferenzen oder privaten Kosten. Andere manuelle Produkte bleiben unverändert.
Vorhandene Shopify-Testimporte blockieren neue Pieces nicht allein durch gleiche Namen.

Zusätzlicher echter Quelltextfehler korrigiert: Checkout-Verfügbarkeit hing noch am alten
`shopifySyncActive`-Schalter, obwohl manuelle Produkte diesen korrekt false setzen.
Diese Abhängigkeit entfernt; explizite Ablehnung echter Shopify-Importe bleibt bestehen.
Owner-Briefing filtert jetzt echte Altimporte/archivierte/unsichtbare Produkte statt eigene
Produkte wegen ausgeschaltetem Shopify-Sync zu verlieren. Neue Modelle/Reader/Kopien
verwenden keinen aktiven Shopify-Sync als Standard mehr. Alte Schemaschlüssel und
ablehnende Retirement-Endpunkte sind Kompatibilitätsreste, keine aktive Shopanbindung.

Backendkorrektur noch nicht auf Firebase veröffentlicht. Ohne diesen getrennten Rollout
ist kein funktionierender Live-Checkout für die neuen Produkte belegt. Der vorbereitete
Owner-Import muss im neuen Appstand ausgeführt werden; keine Installation dieser Runde.

## Installationsnachtrag – 16.10.2026

Nach ausdrücklichem Go zur Installation: signierter iOS-Debugbuild erfolgreich,
auf **iPhone von Yang D. Nash** installiert. Installer bestätigt `com.skydown.ios`.
Kein Uninstall, kein Appdaten-Reset, kein Start oder funktionaler Test durchgeführt.
Quellstand lokal auf main, keine neue Commit-/Push-Aktion.

Der Owner öffnet Shop → Katalogverwaltung → Import-Symbol →
„Kollektion als Entwürfe übernehmen“. Vorschau enthält 17 Pieces, 34 Produktbilder,
Größentabellen, gesperrte Varianten und die aktuelle Anzahl zu archivierender Altimporte.
Firebaseimport und Archivierung wurden durch diese Installation **nicht** ausgeführt.
Backendkorrektur nicht deployt, keine Verkaufs-/Preisfreigabe. Signierter Buildnachweis:
`/tmp/skyos-owner-import-device-build-20261016.log`.

## Tatsächlicher Owner-Import bestätigt – 16.10.2026

Der Betreiber startete den Sammelimport auf dem iPhone und bestätigte anschließend
„ist fertig“. Während der Ladeanzeige wurden ausschließlich lesende Diagnoseabfragen
ausgeführt, kein zweiter Import oder manuelle Cloudmutation. Der erste Bildtransfer
läuft im installierten Stand sequenziell, ohne Einzelbildzähler.

Serverseitiger Iststand danach über die öffentliche Firestore-REST-Leseoberfläche geprüft:
17 neue `catalog-*`-Dokumente, insgesamt 34 zugeordnete Produktbilder, 17 persistierte
cm-Größentabellen und 131 gesperrte Varianten. Bei allen 17 Produkten sind available,
availableForSale, isVisibleInApp und shopifySyncActive ausdrücklich false; keine
verkaufbare Variante gefunden. Storage-Konsole bestätigt 34 Dateien im Importordner.
Alle 58 verbliebenen `shopify_*`-Dokumente sind nun archiviert; keine Dokumente gelöscht.
Gesamtbestand 75 Produktdokumente, keine weitere Ergebnisseite.

Damit ist die Basisübernahme nach Firebase tatsächlich erfolgt, nicht nur vorbereitet.
Noch offen: Lieferfähigkeit und Farbentscheidungen, weitere Colorway-Fotos, Kalkulation/
Preisfreigabe sowie der getrennte Backendrollout. Keine Bestellung, Zahlung oder
Shopveröffentlichung durch diesen Import. Keine Zusage von Checkout-/Steuer-/Produktionsabnahme.
Xcode meldet einen veralteten lokalen CoreSimulator, der physische iOS-Buildpfad
war davon nicht blockiert. Quelltext liegt lokal auf main, nicht committed/gepusht,
nicht auf dem iPhone installiert. Kein Firebase-/Rules-Deployment.
