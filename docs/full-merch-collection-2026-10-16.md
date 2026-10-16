# Gesamte vereinbarte Kollektion: Firebase und iOS

## Tatsächlich ausgeführt

Alle 17 eigenen Pieces in MAIN, HORIZON und HENTAI haben jetzt ihre passenden echten PODpartner-Vorschauen in Firebase. Erfasst sind 33 vereinbarte Colorways und 66 Vorder-/Rückansichten, zusammen 2.440.679 JPEG-Bytes. Bestehende geprüfte Grundfarben wurden wiederverwendet; fehlende Farben über sichtbare Designer-Farbfelder und Seitenpfeile erfasst und visuell geprüft. Keine KI-Umfärbung und keine Vorlage gespeichert. Einmalige Arbeits-Tabs wurden nach Erfassung geschlossen; vorhandene Benutzer-Tabs nicht geschlossen.

Alle 149 Größen-/Farbvarianten sind mit genau zwei farblich passenden Bildadressen belegt. Dateien wurden Create-only unter inhaltsadressierten Namen hochgeladen, erneut heruntergeladen und per SHA-256 verglichen. Jede Produktänderung nutzte die gelesene updateTime als Vorbedingung. Keine Preise, SKU, Kosten, Bestände oder Verkaufsflags im Bildimport geändert. Teilimporte stoppen beim ersten Fehler und lassen erledigte Pieces bestehen; erneuter Lauf verwendet vorhandene passende Objekte ohne Überschreiben.

Alle 17 Pieces und alle drei Kategorien sind sichtbar konfiguriert. MAIN Full-Zip und HORIZON Tank wurden zusätzlich ausdrücklich nur als sichtbare Vorschau gesetzt: Produkt- und Variantenverkauf bleiben false. Die anderen 15 Pieces mit 127 Varianten behalten ihre vorbereitete Verkaufsfreigabe. TANGAJOE, Duplicate- und alte Shopify-Importe wurden nicht reaktiviert.

Globaler Shop weiterhin geschlossen, Owner-Kosten-/Zahlungsfreigabe weiterhin nicht bestätigt. Kein Checkout oder Produktionsauftrag ausgelöst. Bildabdeckung ist keine Zusage aktueller Lieferfähigkeit oder bestätigter Stickdigitalisierung. Firebase-Abrechnung bleibt nutzungsabhängig; keine Zusage absoluter Kostenfreiheit.

## App-Änderungen

- Produktkarten nennen Anzahl Farben und Größen.
- Auch nicht kaufbare Varianten können im Detail mit ihren echten Bildern angesehen werden. Das ist ausdrücklich nur Vorschau; der normale Resolver verlangt weiterhin Verfügbarkeit, sofern der Aufrufer dies nicht explizit für reine Vorschau deaktiviert.
- Warenkorbfreigabe verlangt zusätzlich Produkt-Verkaufsfreigabe und nicht archivierten Status. Backend-Gates unverändert.
- Echte Variantenbilder und Bildindexwechsel aus dem vorherigen Arbeitsschritt bleiben aktiv.

## Belege

- `scripts/import_merch_collection_images.mjs`: Vorschau für alle 17 Pieces erfolgreich; anschließender Apply-Lauf mit `completedPieces:17, applied:true` abgeschlossen. Jeder Einzelimport mit Download-Hashprüfung und Firestore-Readback erfolgreich.
- `scripts/publish_merch_preview_pieces.mjs`: zwei Vorschau-Pieces sichtbar, Verkauf false, Store nicht geöffnet; anschließend zurückgelesen.
- `scripts/audit_live_merch_catalog.mjs`: ausschließlich öffentliche Katalogdaten read-only geprüft. Ergebnis: 17 sichtbare Pieces, 33 Colorways, 149 Varianten, 15 verkaufsfreigegebene Pieces; alle Größen-/Farbmatrizen vollständig, positive EUR-Preise, eindeutige SKU/Varianten-IDs, Größentabellen vorhanden, zwei Bildadressen pro Variante, drei Kategorien sichtbar. `errors:[]`, Store false, Ownerfreigabe false. Keine privaten Kosten, Konten oder Bestellungen gelesen.
- Statische Shop-Grenzen, JS-Syntax und `git diff --check` erfolgreich.
- Finaler signierter iOS-Debug-Build erfolgreich: `/tmp/skyos-full-shop-final-20261016.log`, `BUILD SUCCEEDED`.

## Bewusst offen

### Nachtrag: Geräteinstallation bestätigt

Der finale signierte Build wurde am 16.10.2026 erfolgreich auf **iPhone von Yang D. Nash**, UDID `00008140-000A05163E98801C`, installiert. `devicectl` bestätigte `com.skydown.ios`, databaseSequenceNumber `3844`. Keine Deinstallation, kein Datenreset, kein App-Store-Release. Die nachfolgende frühere Aussage „noch nicht installiert“ ist damit überholt. Keine funktionale Abnahme oder Shopöffnung erfolgt.

Keine Test-Suite ausgeführt. Funktionale/visuelle Geräteabnahme, Checkout-/Zahlungsabnahme und Lieferfähigkeit offen. Neue iOS-Version noch nicht installiert; bestehende Geräteversionen können neue Variantenbilder ignorieren. Android-Bildparität nicht umgesetzt. Geschlossener Shop zeigt normalen Kunden weiterhin die vorhandene Pausenoberfläche; der Owner kann den Katalog prüfen. Full-Zip/Tank benötigen vor Verkauf separate Kalkulations-/Launchfreigabe, nicht nur Bilder. Manuelle PODpartner-Abwicklung bleibt gewähltes Modell, kein automatischer Provider-Sync.

Arbeit auf `main`; keine Commits, Pushes, Rules-/Functions-Deployments oder App-Store-Veröffentlichung dieses Arbeitsschritts.
