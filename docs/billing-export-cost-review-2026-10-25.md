# Billinganbindung: lesende Bestands- und Kostenprüfung

Betreiberentscheidung: **zuerst konkrete Kosten und vorhandenen Export prüfen, nichts aktivieren**. Kein Export, Dataset, Queryjob, Abo, IAM-Zugriff oder neuer Scheduler wird hier eingerichtet.

## Verifizierter Bestand

- Projekt `skydown-a6add`: Billing aktiv; zugehöriges Rechnungskonto über Cloud Billing API ermittelt.
- Dessen angemeldete Google-Cloud-Exportseite zeigt **FOCUS-Nutzungskosten, Standardnutzungskosten, detaillierte Nutzungskosten und Preise jeweils deaktiviert**.
- Korrekt adressierte BigQuery-Dataset-Metadatenabfrage im App-Projekt: leere Liste, keine Folgeseite. Null Queryjobs gestartet.
- Oktober-Projektkosten zuletzt direkt in Firebase gelesen: **0,18 EUR**, Anzeige zeitverzögert, kein endgültiger Rechnungsbetrag. Im Briefing existiert kein passender Oktober-Billingsnapshot. Einmaliges Kopieren des Betrags wäre kein automatischer Kostenimport.
- Das Freibetrags-Restkontingent des gesamten Rechnungskontos, tatsächliche künftige Exportgröße und die konkrete EUR-SKU sind nicht verifiziert. Keine pauschale Kostenlosigkeitszusage.

## Offizielle Preisbestandteile

- Standard-Billingexport: Batch-Übernahme in BigQuery ist kostenlos; Tabellenaufbewahrung und Auswertung unterliegen BigQuery-Preisen.
- BigQuery-Freikontingent: erste **10 GiB Speicher** und **1 TiB On-Demand-Analyse** pro Monat im jeweiligen Abrechnungskontext. Andere Nutzung kann Freibeträge verbrauchen.
- Veröffentlichter On-Demand-Basistarif im geöffneten Preisblatt: **6,25 USD/TiB** oberhalb des freien Kontingents. Kein verbindliches EUR-Angebot für die noch nicht gewählte Region; Google verweist bei anderer Abrechnungswährung auf die Währungs-SKUs.
- FOCUS-Export ist in der Konsole als Vorschau gekennzeichnet. Google trägt dort die Speicherung des verknüpften unveränderlichen Datasets für zwei Jahre; eigene Kopien und Abfragen haben separate Kosten. Nicht ohne Schema-/Stabilitätsprüfung zum einzigen produktiven Kostenfeed machen.

## Kontrollierbares Rechenbeispiel, noch nicht konfiguriert

Vorgeschlagen: **ein Import pro UTC-Tag**, global reserviert, maximal **100 MiB abrechenbare Daten je Query** (`maximumBytesBilled=104857600`), eine aggregierte Abfrage aus einer Billingtabelle. Bei 31 Tagen höchstens 31 solcher erfolgreichen Abfragen. Ein Bericht liest danach nur den privaten Firestore-Snapshot und startet keine eigene BigQuery-Abfrage.

`31 × 100 MiB = 3,02734375 GiB = 0,002956390380859375 TiB`.

Zum veröffentlichten Beispieltarif entspricht das **0,01847744 USD/Monat reinen Analysegebühren vor Freibeträgen**, also rund zwei US-Cent. Bei vollständig verfügbarem zutreffendem Freikontingent wäre diese Analysekomponente 0. Das ist **keine** Schätzung der vollständigen Projektrechnung und nicht in EUR umgerechnet.

Wenn die Query mehr als das konfigurierte Byte-Maximum benötigen würde, muss sie vor Ausführung scheitern statt das Limit zu erhöhen. Keine automatische teurere Wiederholung. Monats-/Tagesreservierung und Berechtigungen müssen serverseitig durchgesetzt werden; ein Feld in einer Beispielrechnung allein begrenzt nichts.

Zusätzlich zu analysieren: tatsächliche Tabellenaufbewahrung (noch keine Daten vorhanden), Functions-Laufzeit, private Snapshot-/Ledger-Lese- und Schreibvorgänge, Netzwerk/Logs und vorhandene Freibetragsbelegung. Ein vorhandener erlaubter Scheduler könnte den Import übernehmen; keinen zusätzlichen Job aus Komfort anlegen. Keine Slot-Reservierungen, kein BigQuery-Editions-Abo und kein detaillierter Ressourcenexport für diesen kleinen Kostenüberblick einplanen.

**Fazit:** Die begrenzte Analyse ist bei passender Einrichtung sehr klein; eine verbindliche Aussage „alles zusammen kostenlos“ oder „gesamtes Firebase maximal 1 EUR“ ist daraus nicht ableitbar. Vor Einrichtung Region, Quelle, Retention, IAM und Rechnungskontext bestätigen. Erst danach erneut Betreiberfreigabe einholen.

## Aktualität

Ein täglicher Import plus Google-Nachmeldungsverzögerung ist keine Echtzeitkostenmessung. Quelle, Importzeit und Berichtserstellung getrennt zeigen. Fehlender/fehlgeschlagener Import erzeugt fehlend/veraltet statt Nullkosten. Die bestehende App-Briefingquelle kann unabhängig davon weiterhin Katalog-/KPI-Daten neu lesen. WhatsApp-Exports aktualisieren sich nicht nach Versand.

## Begleitender Rolloutstatus

Die zuvor gestartete Auslieferung der Briefing-Quellenstandsanzeige stand in Google Cloud Build **QUEUED** und meldete anschließend für Build `f99cb4da-800f-44ae-8a56-1c22c323b75a` **EXPIRED**. Danach laut Functions-Metadaten: `createFounderBriefingFromWorkflow` ACTIVE, die drei anderen ausgewählten Funktionen noch DEPLOYING. Der Gesamtabschluss/überall identische neue Revision ist nicht bestätigt; keine vollständige erfolgreiche Liveauslieferung behaupten. Nicht mit einem Billingexport-Fehler verwechseln. Keine neue Bereitstellung oder parallele Wiederholung angestoßen. Log: `/Users/yangd.nashblank/.cache/skyos-briefing-freshness-20261025.log`.

## Quellen

- [BigQuery-Preise und Freibeträge](https://cloud.google.com/bigquery/pricing)
- [Cloud-Billingexport: Speicher-/Analyse-/FOCUS-Kosten](https://docs.cloud.google.com/billing/docs/how-to/export-data-bigquery)
- [Query-Kostengrenzen und Maximum Bytes Billed](https://docs.cloud.google.com/bigquery/docs/best-practices-costs)
- [Verzögerte Abrechnungsdaten](https://docs.cloud.google.com/billing/docs/how-to/reports)
