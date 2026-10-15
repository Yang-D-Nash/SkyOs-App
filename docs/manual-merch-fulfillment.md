# Manuelle PODpartner-Abwicklung – Implementierungsstand

Betreiber nimmt Verkäufe im eigenen App-Shop an und bestellt selbst bei PODpartner. Keine zusätzliche Store-Plattform, keine automatische Lieferantenbelastung. Stand 15. Oktober 2026: Quelltext, nicht gebaut/getestet/deployt.

## Enthalten

Aktualisierung der Altaktionen: iOS-/Android-Bestellkarten zeigen keine direkten Bezahlt-/Abgeschlossen-/Wiederöffnen-/Löschen-Aktionen mehr. iOS bietet für bestätigte manuelle Bestellungen den dokumentierten Fulfillment-Editor an; Android weist auf die noch fehlende Editor-Parität hin. Native Repositorymethoden für direktes Abschließen/Löschen führen keine Schreibzugriffe mehr aus, sondern liefern explizite Fehler als Kompatibilitätsschutz. Vorbereitete Order-Rules erlauben jetzt überhaupt kein Client-Update mehr; Server-Callable übernimmt Lieferstatus/Abschluss. Untenstehender frühere Hinweis auf die Owner-isCompleted-Ausnahme ist damit für den Quelltext überholt, nicht für die noch nicht deployten Live-Regeln.

Wichtig: Dadurch ist kein manueller Zahlungsabgleich implementiert. Bank-/Offline-Zahlungsfälle benötigen einen eigenen autorisierten Beleg-/Bestätigungsablauf, bevor solche Zahlmethoden freigegeben werden. Der bestehende Payment-Callable bleibt gesondert zu prüfen. Storno-/Erstattungsaktionen werden nicht durch generisches Löschen ersetzt. Kein Build/Test/Deploy.

Historie jetzt sichtbar: iOS-Fulfillment-Store liest die letzten 25 Revisionen nur vom Server; Editor zeigt Revision, Status, Bearbeiter-UID, Zeit, Lieferantenreferenz und Sendungsnummer. Historie wird nach Laden/Speichern und auf Wunsch separat aktualisiert. Fehler beim Laden der Historie machen einen erfolgreich gespeicherten Auftrag nicht nachträglich zum Speicherfehler, sondern erscheinen getrennt als Aktualisierungsproblem. Ältere Einträge bleiben gespeichert. Historie wird bei Kontowechsel geleert. Kein Nachweis der tatsächlichen externen Produktion, keine kryptografische oder rechtliche Revisionssicherheitszusage. Statische Checks, keine Tests/Builds/Veröffentlichung.

Kundenansicht ergänzt: iOS und Android lesen Trackingnummer/-URL aus dem öffentlichen Bestellsnapshot. Beide zeigen die Sendungsnummer und deutsche/englische manuelle Statusbezeichnungen. iOS bietet zusätzlich den HTTPS-Trackinglink ohne eingebettete Zugangsdaten an; Android-Linkaktion bleibt offen. Keine private Lieferantenreferenz oder Kosten an Kunden übertragen. Keine Tests oder Builds ausgeführt; statische Diffkontrolle allein ist kein Funktionsnachweis.

Fortsetzung: iOS-Übersicht lädt serverseitig 50 Bestellungen je Seite mit Timestamp-/Dokument-ID-Cursor, dedupliziert Seiten und erhält vorhandene Einträge bei Fehlern beim Nachladen. Lokale Suche nach ID/Kundenname ist ausdrücklich auf geladene Treffer begrenzt. Strukturierte Adressfelder werden bevorzugt dargestellt, Legacy-Adressstring bleibt Rückfall. Manuelle Bearbeitungszustände werden deutsch erläutert. Dokumente ohne Timestamp sind durch diese Sortierung nicht enthalten; Datenqualitätsprüfung bleibt erforderlich. Keine Adressvalidierung oder Zustellgarantie.

- iOS-Bestellübersicht mit Einstieg in die Bearbeitung bezahlter manueller Bestellungen.
- Privater servergeschriebener Datensatz `manualMerchFulfillment/{orderId}`: PODpartner-Referenz, explizite Ist-Kosten in Minor Units und Währung, Tracking, Bearbeitung und Revision. Unbekannte Kosten sind null statt null Euro.
- App-Check-erforderlicher Owner-Callable `saveManualMerchFulfillment`, Runtime-Schreibsperre, Transaktion liest Bestell-/Zahlungsstatus und aktuelle Revision. Nicht manuelle, unbestätigte oder erkennbare Erstattungs-/Storno-/historisch übergebene Fälle werden abgelehnt.
- Schritte preparing → ordered → shipped → completed. Gleicher Zustand erlaubt Korrekturen. Referenz ab ordered, Sendungsnummer ab shipped erforderlich. Kein Zurücksetzen und kein Löschen. Zu jedem Speichern revisionsbasierte unveränderliche History mit Bearbeiter/Zeit.
- Auf öffentlich lesbare Bestellungen werden ausschließlich Lieferstatus, Tracking und Abschlussstatus übertragen. Kunden erhalten keine interne Referenz oder Kosten über diesen Schreibweg. Rules erlauben ausschließlich Owner-Lesen der privaten Daten und Historie; Client-Schreiben gesperrt.
- UI liest zwingend Serverstand. Konflikte/unbestätigte Antwort blockieren weiteres Speichern bis zum Neuladen; keine blinde Wiederholung. Raw-Kosteneingaben werden vor Übergabe auf endliche nichtnegative Centbeträge geprüft.

## Noch erforderlich vor Verkauf

Kein vollständiger Abschluss und keine Fehlerfreiheitszusage. Noch offen: Build und gezielte E2E-/Rules-/Concurrency-Tests, Backend-/Rules-Rollout nach Freigabe, Android-Bearbeitungsparität, Pagination und strukturierte Adressanzeige, Benachrichtigungen, zugängliche Statusübersetzungen und Kunden-Trackingansicht, Belegdateien, tatsächliche Zahlungsgebühren, Vorsteueraufteilung/Währungsumrechnung, Erstattungs-/Stornobearbeitung, Abgleich der Ist-Kosten mit Finanzexport. Eine manuelle Lieferantenbestellung außerhalb der App lässt sich nicht technisch gegen doppelte externe Bestellung garantieren. Kundenzahlung muss ausreichend finanziert werden, auch wenn die Auszahlung später erfolgt.

Der Callable kann nur die aktuell gespeicherten Bestelldaten prüfen. Vollständiger Abgleich mit aktuellen Provider-Erstattungen/Disputes ist gesondert nachzuweisen. Generisches `isCompleted` bleibt gemäß bestehenden Rules vom Owner separat veränderbar; der neue revisionsgeprüfte Ablauf ersetzt diese Altaktion noch nicht.

Bei POD-Produkten wird nicht automatisch der vorhandene Fulfillmentmodus umgeschrieben. Neue, manuell bei PODpartner erfüllbare Pieces müssen bewusst als manuelle Abwicklung gepflegt und korrekt kalkuliert werden. Bestehende POD-Sperren bleiben unverändert.
