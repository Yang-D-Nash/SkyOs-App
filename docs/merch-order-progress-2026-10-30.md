# Bestellfortschritt und Versand: lokale Umsetzung

Stand 30.10.2026. Änderungen lokal auf main, kein Commit/Push, keine Installation, keine Functions-/Rules-/Indexbereitstellung oder echte Bestellung.

## Ownerablauf

In der vorhandenen manuellen Abwicklung wird der gespeicherte Status angezeigt. iOS-Picker und Android-Dropdown bieten nur den aktuellen und den nächsten zulässigen Schritt: **Vorbereitung → Produktion veranlasst → Versandt → Abgeschlossen**. Interne Statuswerte preparing/ordered/shipped/completed bleiben kompatibel; bisherige serverseitige Übergangsprüfung bleibt maßgeblich. „Produktion veranlasst“ dokumentiert die bereits extern veranlasste Bestellung, nicht einen automatisch vom Lieferanten bestätigten Fertigungsbeginn.

Versand enthält optionalen Dienstleister (nicht angegeben/DHL/Hermes/DPD/GLS/UPS/FedEx/anderer), Sendungsnummer und optionalen HTTPS-Trackinglink. Für Versand/Abschluss bleiben Sendungsnummer und zuvor zugeordnete PODpartner-Bestellnummer Pflicht. Der Picker löst keine Produktion, Zahlung oder Benachrichtigung aus; erst explizites Speichern übernimmt die Änderung. Die vorhandene Revisionsprüfung verhindert konkurrierendes Überschreiben, unklare Speicherantwort sperrt weitere Bearbeitung bis zum Neuladen. Alte externe Lieferantenreferenzen können weiterhin nicht einfach ersetzt werden.

Private tatsächliche Kosten sind auf beiden Plattformen zunächst eingeklappt und optional bearbeitbar. Bereits gespeicherte Werte werden dadurch nicht geleert. Vor dem Speichern erscheint die lokale Kundenvorschau; unsaved/discard- und Kontowechselschutz bleiben erhalten. iOS blockiert nun zusätzlich unnötiges Speichern eines unveränderten Entwurfs, wie Android bereits zuvor.

## Kundenansicht und Benachrichtigung

Die vorhandenen kontogebundenen Bestelllistener werden weiterverwendet, kein neues Polling. Nur wenn öffentliche Werte tatsächlich geändert sind, aktualisiert der Server fulfillmentStatus, trackingNumber, trackingURL, shippingCarrier, isCompleted und fulfillmentUpdatedAt gemeinsam. Die Kundenansicht zeigt Dienstleister, Sendungsnummer, sicheren Link und echte Serveraktualisierungszeit. Android hat nun ebenfalls den Tracking-Link-Einstieg. Reine interne Kosten-/Referenzdokumentation schreibt nicht mehr unnötig das öffentliche Bestelldokument und erzeugt keine Kundenaktualisierung.

Das neue optionale Carrierfeld bleibt kompatibel: Alte Clients ohne Feld löschen einen vorhandenen Dienstleister nicht. Native DTOs lesen neue Felder optional. Ein altes bereits deploytes Backend speichert das neue Feld jedoch noch nicht: gezielter Serverrollout muss einer entsprechenden Clientfreigabe vorausgehen.

Der zuvor lokal vorbereitete Benachrichtigungsweg behandelt Statusfortschritte. Zusätzlich erzeugt eine tatsächlich korrigierte Versandnummer, URL oder Carrierangabe im bereits versandten Zustand ein dedupliziertes Ereignis order_tracking_updated. Ein privates Kostenupdate erzeugt kein solches Ereignis. Der Nutzer sieht den aktuellen Stand auch ohne Pusherlaubnis im Verlauf. Push bleibt weiterhin durch Umgebungs-/Runtime-/Kategorie-/Kontingentfreigaben gesperrt; keine Nachricht wurde real versandt. Kundenmail und Rechnung bleiben eigene Prozesse und wurden nicht dupliziert.

**Kein automatischer POD-/Carrierabgleich:** Der Livezustand ist der vom Owner gespeicherte Appstand, kein Trackingwebhook des Versanddienstleisters. Ein Trackinglink kann dessen externe Website öffnen. Lieferung/Abschluss werden nicht aus dem bloßen Vorhandensein einer Sendungsnummer abgeleitet. Keine neue Steuer-/Gewinn-/Refundautorität.

## Prüfung

- Vier lokale Regelprüfungen bestanden: Carrierkompatibilität/Allowlist, Pflichtreferenz und Sendungsnummer, zulässige Übergänge, HTTPS ohne Zugangsdaten.
- Sieben Firestore-Emulatorfälle bestanden: private Kosten ohne öffentlichen Write, gespeicherter Versand/Timestamp, tatsächlicher Kunden-Live-Listener mit Rulesprüfung, parallele Revisionen, unberechtigtes/unbezahltes/ungültiges Speichern, Carriererhalt alter Clients und einmaliges Korrekturereignis ohne Zahlungs-/Mailmutation.
- Emulator ist auf localhost und demo-skydown-fulfillment beschränkt; Provider wurden nicht aufgerufen. Rollen-/App-Verifikation im Handler ist injiziert und kein produktiver IAMnachweis; die Kundenseite verwendet die lokalen Firestore-Regeln. Kein Volltest aller existierenden Shop-/Zahlungsabläufe.
- Android-Kotlin und vollständiger unsignierter iOS-Debugbuild inklusive finaler Einklapp-UI erfolgreich. Gemeinsame gerätefreie statische Prüfungen bestanden; Shop-, Android-Abwicklungs- und Benachrichtigungsgrenzen sowie git diff --check abschließend erneut erfolgreich.
- Gerätedarstellung, plattformübergreifende visuelle Abnahme, tatsächliche Lieferantenbelege, Live-Rules/Funktionsstand und echte Pushzustellung bleiben offen.

Reproduktion aus functions: `npm run test:manual-fulfillment:local` und `npm run test:manual-fulfillment:emulator`. Tests nur mit lokaler Emulatorumgebung und expliziter Testfreigabe verwenden. Source-/Funktionsbereitstellung, Freischaltung und Storeupdate bleiben getrennte Schritte.
