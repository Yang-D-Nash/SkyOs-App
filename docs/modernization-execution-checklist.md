# Modernisierung: verbindliche Umsetzungsliste

Statusdefinition: `[x]` bedeutet im Quelltext umgesetzt, nicht getestet, installiert oder veröffentlicht. Funktionale Abnahme übernimmt der Betreiber; keine automatischen Tests ohne neue Freigabe. Kein Cloud-Rollout aus einer Quelltextfreigabe ableiten.

## A. Architektur und Shopify-Ablösung

- [x] iOS-Shopverwaltung in zwölf Module aufteilen.
- [x] Manuellen Fulfillment-Handler aus Functions-Einstieg auslagern, Infrastruktur injizieren.
- [x] Shopify-Settings, Listener, Collection-/Sync-Aufrufe und sechs ungenutzte native Providerdateien entfernen.
- [x] Statische Modulgrenzen, CI-Berechtigungen und Job-Zeitlimits ergänzen.
- [x] Nicht mehr aufgerufene Shopify-Netzwerk-/Import-/Bestellerstellungshelfer und Token-/Konfigurationsabrufe entfernen; allgemeine Helfer und historische Datenleser erhalten.
- [ ] Verbleibende Legacy-Schemafelder, Kompatibilitätsendpunkte und produktive Altinstanzen gesondert inventarisieren/stilllegen.
- [ ] Produkt-/Warenkorbmodell auf eigene stabile Varianten-IDs prüfen; Legacy-Felder gezielt aus aktiven Entscheidungen lösen.
- [x] Bestelllisten-Datenzugriff in eigenen Observable Store auslagern; Kontowechsel/Stale-Responses im Quelltext absichern.
- [x] Fulfillment-Editor-Datenzugriff und Zustand in separaten Store auslagern; Kontowechsel invalidiert den Editor.
- [ ] Weitere Großdateien strukturiert zerlegen und Repository-Schnittstellen für Stores einführen.
- [x] Bestelllisten-Repository injizierbar machen; Firestore-Abfragen/Mapping aus dem Store entfernen, SDK-freie Page-/Cursor-Modelle ergänzen.
- [x] Fulfillment-Repository injizieren; Serverzugriff, Historie und Benachrichtigungsabruf aus Editor-Store lösen.
- [x] Katalog-Schreibzugriffe über injizierbaren Adapter abwickeln; Produkt-/Kosten-Transaktion und Kategorie-/Sortier-/Archivoperationen aus dem Store lösen.
- [x] Echtzeit-Katalogleser und Finanz-/Kosten-Mapping aus dem Store lösen; Kontowechsel und veraltete Listenerantworten im Quelltext absichern. Serverdaten-Vollständigkeit vor Produktbearbeitung prüfen; funktionale Abnahme bleibt offen.
- [x] Vollständige Dokumentstände von Produkt und privaten Kosten beim Speichern transaktional vergleichen; Kategorieänderung/-löschung und Archivierung gegen veraltete Dokumentstände absichern. Funktionale Konfliktabnahme bleibt offen.
- [ ] Kategorien-Referenzen serverseitig absichern, damit gleichzeitiges Löschen und neue Produktzuordnung nicht auseinanderlaufen.
- [ ] Shopify-bezogene Übersetzungen/Testfixtures/Dokumentation nachziehen.
- [ ] Secrets und deployte alte Funktionen separat inventarisieren und nach Freigabe stilllegen.

## B. Katalog und manuelle Auftragsbearbeitung

- [x] Eigene Pieces/Kategorien, Bilder, Varianten, Entwürfe, Duplizieren, Reihenfolge und Basisprüfungen.
- [x] Interne deutsche EUR-/19-%-Preisvorschau, ausdrücklich keine endgültige Gewinnberechnung.
- [x] Bestellliste mit Serverpagination, lokaler Suche und strukturierter Adressdarstellung.
- [x] Owner-Callable für PODpartner-Referenz, Ist-Kosten, Tracking, Revision und History.
- [x] Öffentliche Trackingdaten und lokale Kundenstatusanzeige ohne Lieferantenkosten.
- [x] Letzte 25 Bearbeitungsrevisionen im iOS-Admin anzeigen; Status, Bearbeiter-ID, Zeit und Referenzen, getrennte Ladefehler.
- [ ] Archivieren/Entfernen, ungespeicherte Änderungen und Upload-Orphans konsistent behandeln.
- [ ] Android-Adminpflege an iOS angleichen.
- [x] Android-Editor für manuelle Abwicklung mit privaten Ist-Kosten, Referenz, Tracking, Revision, Historie und Zustellprotokoll ergänzen; funktionale Abnahme offen.
- [x] Android-Bestellliste bei Konto-/Rollenwechsel leeren und verspätete Antworten aus altem Kontext verwerfen; funktionale Abnahme offen.
- [x] Alte direkte Abschluss-/Zahlungs-/Löschbuttons aus Bestellkarten entfernen; direkte Repositoryschreibwege sperren und Order-Clientupdates in Rules untersagen.
- [ ] Separate verifizierte Zahlungsbearbeitung für Bank-/Offlinefälle samt Belegabgleich umsetzen, bevor solche Zahlmethoden freigegeben werden.
- [ ] Admin-Mail/Push und Kundenbenachrichtigungen mit Zustell-/Fehlerstatus anschließen.
- [ ] Rechnungen, Lieferantenbelege, Erstattungen, tatsächliche Gebühren und Nachkalkulation verbinden.
- [ ] Finanzexport um echten Belegabgleich erweitern; keine DATEV-/Steuerkonformitätsbehauptung ohne Nachweis.

## C. Gesamte App und Kosten

- [ ] Home/Music/Video/Galerie/Profile/Settings gegen einheitliche Komponenten- und Accessibilityregeln abschließen.
- [x] Native Standard-Textpfade an Server-Streaming mit Autorisierung vor Generierung anbinden; direkten Modell-Fallback entfernen.
- [ ] Verifizierte EUR-Kostenschätzungen, Modell-/Fallbackkosten, übrige KI-Routen und tatsächliche Abrechnung gegen das 15-EUR-Owner-Budget abnehmen. Kein garantierter Rechnungsdeckel.
- [ ] Security-/Lifecycle-Lücken und Aufbewahrung aus dem Risiko-Register schließen.
- [ ] CI-Spending/Branch-Schutz und getrennten Releaseprozess auf GitHub konfigurieren (nicht lokal simulierbar).

## D. Sicherung, Geräte und Veröffentlichung

- [ ] Gesamten aktuellen Diff konsolidieren und nächsten nachvollziehbaren Git-Snapshot erstellen.
- [ ] GitHub-main erst mit bewusstem CI-Verhalten aktualisieren; vorhandene Testjobs bleiben erhalten.
- [x] Modularen iOS-Debugstand bauen und Android-Kotlinquellen kompilieren (keine Tests); Nachweis in consolidation-2026-10-15.md.
- [x] Signierten iOS-Debugstand auf Betreiber-iPhone installieren (2026-10-15, Yang D. Nash, com.skydown.ios). Nicht gestartet; Backendabhängigkeiten bleiben bis separatem Rollout unaktiviert. Kein Nachweis funktionaler Abnahme.
- [x] Konkrete Betreiber-Abnahmeliste in manual-release-acceptance.md für CRUD, Zahlungsabbrüche, Doppelklicks, Kontowechsel, Versand und Erstattung vorbereiten; nicht ausgeführt.
- [ ] Cloudfunktionen und Rules gemeinsam nach separater Freigabe veröffentlichen.
- [ ] App-Store-Update erst nach bewusster Betreiberfreigabe; keine unbelegte Fehlerfreiheits-/Gewinnzusage.

Aktuelles Paket: verbleibende Release-Risiken schrittweise schließen. Bestell-/Katalogdatenzugriff ist separiert. Variantenauflösung nutzt eigene gespeicherte IDs; fehlende/doppelte IDs und alte Shopify-Referenzen werden abgelehnt. Plattformübergreifende Funktionsabnahme und die offenen Punkte oben bleiben erforderlich. Keine neue Storeplattform, keine automatische PODpartner-Produktion.
