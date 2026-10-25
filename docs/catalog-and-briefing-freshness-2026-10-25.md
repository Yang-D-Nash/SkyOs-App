# Bibliothek und Briefing: ehrliche Aktualität

## Abgleich am 25.10.2026

- YouTube-Sync-Policies, API-Adapter, Entwurfs-/Budgetrepository sind im Quelltext vorhanden. Kein öffentlicher Serverexport dieser Module und keine fertige native Owner-Freigabefläche. Private Livekonfiguration `youtubeCatalogSyncPrivate/config` liefert 404: kein aktivierter Sync nachgewiesen. Bisherige Einmalimporte sind kein laufender Sync.
- App-Briefing nutzt seit dem gezielten Rollout den kanonischen Firebase-Generator; jeder neue Abruf aktualisiert KPI-/Kataloglesungen. Ein geteilter Text ist eine unveränderliche Momentaufnahme, kein nachträglich aktualisierter WhatsApp-Bericht.
- Aktueller Billing-Snapshot für Oktober fehlt. Die Firebase-Konsole zeigt Oktoberkosten (zuletzt 0,18 EUR), importiert sie aber nicht automatisch nach Firestore. Das neu erzeugte Briefing allein kann diese fehlende Verbindung nicht ersetzen.
- Der erste BigQuery-Metadatenaufruf verwendete einen unvollständigen API-Pfad und lieferte eine nicht als JSON lesbare Antwort. Nach Korrektur des API-Pfads: keine Datasets im App-Projekt, keine Folgeseite. Zusätzlich zeigt die echte Billingexport-Konsole alle Exporttypen deaktiviert. Keine Query gestartet, keine API/Dataset/IAM-/Billingänderung vorgenommen. Konkrete Preisprüfung: [billing-export-cost-review-2026-10-25.md](billing-export-cost-review-2026-10-25.md).

## In diesem Schritt ergänzt

SDK-freies `functions/src/founder/source-freshness.js` trennt Berichtserstellung von Quellenalter. Der private Bericht und `briefingMeta.projectBilling` enthalten Monatsbezug, Quelle, tatsächlichen Billing-Snapshot-Zeitpunkt und Status `missing`, `unknown_age`, `stale` oder `reported`. Über 36 Stunden wird der Snapshot ausdrücklich als veraltet gekennzeichnet; unbekannte/ungültige Zeitstempel gelten nicht als frisch. Ein vorhandener Quellwert ist eine gemeldete Kostenmomentaufnahme, keine endgültige Rechnung oder garantierte Echtzeitmessung. Projekt- und KI-Kosten bleiben getrennt; keine Addition potenziell überlappender Kosten.

Auslieferung dieses Ergänzungsschritts nicht vollständig bestätigt: ein Cloud Build lief nach Warteschlange mit EXPIRED aus, weitere Funktionsoperationen anschließend noch DEPLOYING. Das ist keine abgeschlossene Liveabnahme. Details im oben verlinkten Kostenprüfbericht; keine Wiederholung ungeprüft gestartet.

Für fehlende Monatswerte steht ausdrücklich „keine gültige Billingquelle angebunden; das bedeutet nicht 0 €“. Neue Generierungszeitstempel ändern nicht den Kostenstand. Keine Quelle erfunden und die 0,18 EUR nicht als manueller scheinbar automatischer Istwert gespeichert.

## Vollständiger Zielablauf und Freigabegrenzen

1. **Bibliothek prüfen:** begrenzter serverweiter Scan nur der vier freigegebenen Kanal-IDs; keine Consumer-getriebenen Scans, keine Medienkopien, kein KI-Aufruf. Höchstens ein reservierter Syncversuch je UTC-Tag und 20 API-Anfragen gemäß vorhandener Policy. UI nennt Stand, Begrenzung und Fehler.
2. **Vorschläge prüfen:** neue Inhalte privat speichern und Owner zeigt „Bestätigen / Ignorieren“. Titel, Kategorie, Format, Artist-/Werkzuordnung kontrollieren. Vor Freigabe Quellen-ID erneut prüfen, atomare Duplicate-/Versionskontrolle; keine automatische Wiederherstellung archivierter Inhalte.
3. **Reupload:** separates bestätigtes Ersetzen der Quelle mit stabiler Werkidentität. BADMEN-Archivierung ist kein frei zu überschreibender neuer Import.
4. **Briefing aktualisieren:** aktuellen Katalog/KPIs aus der Quelle abrufen, verwendete Datenstände nennen. Kataloglesung darf keinen unbegrenzten YouTube-Sync auslösen.
5. **Kosten anbinden:** vorhandenen Cloud-Billing-Export und Berechtigungen prüfen. Falls nicht vorhanden, Standard-Billingexport nach BigQuery nur nach ausdrücklicher Freigabe für neue Ressourcen und deren mögliche Kosten einrichten. Eine solche Einrichtung ist hier nicht erfolgt. Projektfilter, Währung, Zeitfenster, Credits und Gebührenmodell definieren; Querymenge und Ausführungsfrequenz begrenzen. Rechnung versus laufende Kostenschätzung unterscheiden.
6. **Betrieb:** kein pauschales „immer live“. YouTube-Metadaten haben einen eigenen Prüfzeitpunkt; Billingdaten können über 24 Stunden nachlaufen. Aktualisieren muss Fehler und alte Daten sichtbar lassen statt sie als 0 oder frisch darzustellen. Fehlgeschlagene Schritte nicht ungeprüft wiederholen.

Noch keine Behauptung, dass Punkte 1–3 oder 5 bereits vollständig bedienbar/live sind. Kein neuer Scheduler und keine neue Abrechnungsressource angelegt. Statische Quell-/Syntaxprüfung ist keine funktionale Abnahme; keine Testsuites oder Geräteinstallation ausgeführt.

Quellen: [Cloud Billing: verzögerte Kostendaten](https://docs.cloud.google.com/billing/docs/how-to/reports), [Billingexport nach BigQuery](https://docs.cloud.google.com/billing/docs/how-to/export-data-bigquery), vorhandener `youtube-sync-cost-and-approval-2026-10-24.md`.
