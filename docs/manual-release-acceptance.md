# Betreiber-Abnahme vor Merch-Verkauf

Diese Schritte sind für den Betreiber vorbereitet, nicht vom Agenten ausgeführt. Erst in einer ausdrücklich freigegebenen Testumgebung mit Provider-Testmodus arbeiten. Keine echten Zahlungen/Produktionen als Probe auslösen. Build-Erfolg ist kein Nachweis dieser Abläufe.

## Katalog

1. Neue ausgeblendete Kategorie mit Bild anlegen, Namen/Text/Position ändern, neu öffnen und gespeicherten Stand vergleichen.
2. Piece ausgeblendet anlegen, Bilder hochladen und Titelbild wechseln. Abbrechen mit Änderungen: Verwerfen bestätigen; Speichern: Angaben bleiben erhalten. Nicht gespeicherte Uploads können im Storage bleiben.
3. Varianten mit eigenen IDs, eindeutigen SKUs, Preisen und Beständen anlegen. Ungültige Kosten/Preise dürfen nicht still übernommen werden. 0 und unbekannt unterscheiden.
4. Kategorie/Produktfilter und Reihenfolge prüfen. Featured-Priorität beachten. Ausgeblendete Kategorien dürfen zugehörige Produkte nicht verkaufen.
5. Piece duplizieren: Identität/SKUs/Kosten/Bestände neu pflegen, Kopie ist kein Liveprodukt. Original bleibt unverändert.
6. Archivieren: aus Kundenshop entfernen; Wiederherstellen bleibt ausgeblendeter Entwurf. Alter Warenkorb muss serverseitig abgelehnt werden. Bestehende Bestellreferenzen bleiben erhalten.
7. Dasselbe Piece in zwei Editoren öffnen: Preis/Bilder/Text und private Kosten getrennt verändern. Der ältere Editor muss beim Speichern abbrechen, auch wenn Bestand unverändert ist. Ebenso veraltete Kategorieänderungen und Archivierungsaktionen prüfen. Neue/duplizierte Pieces und neue Kategorien müssen weiterhin anlegbar sein.
8. Kategorie während eines sichtbaren Produktspeicherns ausblenden/entfernen: Speichern muss bei fehlender/unsichtbarer Kategorie abbrechen. Gleichzeitiges Löschen und neue Produktzuordnung ist noch nicht vollständig serverseitig abgesichert.

## Bestellung und Zahlung

1. Kundensicht mit korrekter Variante, Preis, Adresse, Versand, Steuer und Gesamtbetrag prüfen. Nicht konfigurierte Lieferländer/Zahlmethoden nicht freischalten.
2. Veraltete Produkt-/Variantenpreise, doppelte Klicks, Zahlungsabbruch und Netzunterbrechung nachvollziehen. Eine sichtbare Checkout-Rückkehr allein ist keine Zahlungsbestätigung.
3. Nur verifiziert bestätigte Zahlungen dürfen in den manuellen Bearbeitungsweg. Vor Bank-/Offlinezahlungen fehlt noch ein vollständiger Belegabgleich.
4. Kundensicht darf keine Lieferantenkosten, privaten PODpartner-Referenzen oder internen Benachrichtigungsfehler lesen können. Nicht-Owner darf keine Adminbearbeitung speichern.
5. Fehlende/doppelte Varianten-IDs, pausierte Varianten, entfernte Varianten und widersprüchliche ID-/Größen-/Farbauswahl müssen den Kauf blockieren. Varianten dürfen beim erneuten Laden keine neue zufällige Identität erhalten. Alte Shopify-Variantenreferenzen bleiben abgelehnt. Eindeutige vorhandene Optionsauswahl ohne ID bleibt als Kompatibilitätsweg erhalten.

## Manuelle PODpartner-Abwicklung

Jetzt auf beiden Plattformen im Quelltext verfügbar: iOS unter Shopverwaltung/Bestellbearbeitung;
Android in der Owner-Bestellliste für bestätigte manuelle Bestellungen. Android-Katalog-CRUD ist
damit nicht vollständig umgesetzt. Android zusätzlich mit System-Zurück, Dialog-Schließen,
Kontowechsel und erneuter Öffnung auf frischen Serverstand prüfen.

1. Adresse, Menge, Größe/Farbe und SKU abgleichen. Vor externer Bestellung prüfen, ob bereits eine Produktionsbestellung besteht. Die App löst keine Produktion aus.
2. Vorbereitung speichern, anschließend extern bestellen und genau diese Referenz als ordered dokumentieren. Referenz darf keiner anderen App-Bestellung zugeordnet werden. Nach Zuordnung ist eine falsche Referenz ein Support-Korrekturfall.
3. Tatsächliche Lieferantenkosten und deren Währung gemäß Beleg erfassen. Nullwerte nicht als fehlend interpretieren; keine unbestätigte Währungsumrechnung oder Vorsteuerberechnung annehmen.
4. Versand mit Sendungsnummer dokumentieren, Tracking beim Kunden kontrollieren, danach bewusst abschließen. Schrittfolgen und History kontrollieren.
5. Zwei Editorinstanzen öffnen: veraltete Revision muss abgelehnt werden. Bei unklarer Speicherantwort neu laden, nicht erneut extern bestellen.
6. Konto während Laden/Speichern wechseln: private Daten müssen verschwinden und alte Antworten dürfen neue Eingaben nicht überschreiben.

## Benachrichtigungen und Abrechnung

1. SMTP-Absender/Empfänger und Owner-Pushgerät müssen freigegeben konfiguriert sein. Dienstübergabe ist keine Lesebestätigung.
2. Mehrfaches Triggerereignis darf keine blinde zweite Zustellung auslösen. Ein processing-Datensatz nach Abbruch benötigt manuelle Zustellklärung; es gibt noch keinen automatischen sicheren Recoveryprozess.
3. Rechnungen, Belege, tatsächliche Gebühren, Stornos, Erstattungen und CSV gegenüberstellen. Der bisherige CSV bleibt ein Kalkulationsexport, keine vollständige Buchhaltung.

## Releasegrenze

KI: Owner-Anfragen müssen vor Generierung die Serverautorisierung passieren. Fehlende verifizierte EUR-Schätzung, Budgetüberschreitung, fehlende Berechtigung und fehlendes Backend dürfen keinen direkten Modell-Fallback auslösen. Normale Nutzer gegen bestehende Server-Planbeschränkungen prüfen. Streaming-Abbruch und unklare Antworten nicht automatisch erneut senden. Direkte API-Zugriffe alter Clients separat absichern; geschätztes Anfragebudget ist kein Rechnungsdeckel.

Offene Storno-/Erstattungsabläufe, Android-Editor-Parität, Belegdateien/Nachkalkulation, aktive KI-Budgetabsicherung und automatische Benachrichtigungs-Recovery sind keine erledigten Punkte. Ohne bewusste Klärung keinen uneingeschränkten Liveverkauf freigeben. Backend/Rules müssen gemeinsam und separat freigegeben ausgerollt werden; das Installieren einer App aktiviert sie nicht.
