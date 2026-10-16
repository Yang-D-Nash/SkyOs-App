# Ownerbestätigung und Öffnen-/Schließen-Steuerung

## Autorisierung und tatsächliche Änderung

Der Betreiber bestätigte im Gespräch einen früher vollständig getesteten Kauf mit erfolgreicher Zahlung, gespeicherter Bestellung und Ownerbenachrichtigung. Er akzeptiert die bestehende Kalkulation und beschreibt manuelle PODpartner-Bestellung nach Zahlung mit Lieferung innerhalb von sechs Wochen. Anschließend bat er ausdrücklich um Ermöglichung der Shopöffnung und Installation auf Yangs iPhone.

Diese Betreiberbestätigung wurde mit `scripts/record_owner_merch_release.mjs --apply` in `appConfig/merchandiseStore` hinterlegt und zurückgelesen: `launchCostsReviewed:true`, `manualFulfillmentAfterPayment:true`, `deliveryMaxWeeksAfterPayment:6`, Quelle der Bestätigung und Serverzeit. Nicht als neue Agententest-/Lieferantenbestätigung dargestellt. Keine privaten Beschaffungskosten in öffentliche Dokumente geschrieben.

Vorbedingungen: Shop geschlossen, vereinbarter DE-/Stripe-15-Scope, Stripe als verbunden/aktiviert konfiguriert, Kostenpflicht und Margenschutz aktiv. Firestore-Update mit Versionsvorbedingung und Verify der gelesenen Payment-/Commerce-Dokumente. Nur Freigabe-/Erklärfelder, kein `isOpen`-Update. Readback bestätigt Store false und Ownerfreigabe true.

## App

Owner-Freigabetext beschreibt manuelle Beschaffung nach Zahlung und sechs Wochen Lieferzusage, nicht eigenen Lagerbestand. Unbestätigte Freigabe zeigt konkreten Weg zur Bestätigung statt pauschalem Kostenfehler. Produkt-Kaufinformation nennt bis zu sechs Wochen ab Zahlungseingang. Bestätigungsservice speichert diese Abwicklungsdaten bei erneuter expliziter Ownerbestätigung ebenfalls.

Bestehender Schalter bleibt Owner-only und prüft weiterhin Scope, veröffentlichtes Piece, Stripekonfiguration und Kosten-/Margenschutzansätze. Keine Sicherheitsgates entfernt und kein Full-Zip/Tank-Verkauf freigeschaltet. Der Owner kann die Öffnung jetzt auf Basis gespeicherter Freigabe anfordern. Kein echter Open-/Close-Vorgang ausgeführt; dessen Geräte-/Live-Rules-Verhalten nicht als getestet behaupten.

## Belege und Grenzen

Shop-/Screen-Komponentengrenzen, JS-Syntax und diff-Prüfung erfolgreich. Signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-owner-shop-release-20261016.log`). Kein neuer Kauf, keine Zahlung, Produktion oder Nachricht ausgelöst; kein Rules-/Functions-Deployment, Commit, Push oder App-Store-Release. Frühere Abnahme ist eine Betreiberangabe, kein vorhandenes neues Transaktionsprotokoll. Lieferzusage ist Betreiberentscheidung, keine verifizierte Provider-Garantie oder Zusage endgültigen Gewinns.

Erfolgreich auf iPhone von Yang D. Nash (`00008140-000A05163E98801C`) installiert: Bundle `com.skydown.ios`, Sequenz 3908. Keine Deinstallation/Datenlöschung. Funktionale Abnahme des aktualisierten Schalters bleibt beim Betreiber.
