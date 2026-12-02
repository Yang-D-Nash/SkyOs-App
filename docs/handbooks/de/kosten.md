# Kosten ohne Nebel

Internes Kosten- und Steuerungshandbuch, Edition 06.11.2026. Es trennt Verbrauch, Reservierungen, Erlöse und echte Abrechnung. Keine Steuerberatung, keine aktuelle individuelle Anbieterrechnung und keine Nullkosten- oder Gewinnzusage. Zahlenbeispiele sind bewusst als Rechenbeispiele gekennzeichnet.

## 1. Was der Betrieb tatsächlich bezahlt

### Die Kostenlandkarte

Firebase ist keine einzige Kostenposition. Welche Posten entstehen, hängt von tatsächlich genutzten Diensten, Region, Tarif, Freikontingent und Vertrag ab. Die aktuelle Preisquelle vor Entscheidungen prüfen: https://firebase.google.com/pricing.

- Firestore: Datenzugriffe, Speicherung und gegebenenfalls weitere abrechnungsrelevante Abfragebestandteile.
- Storage und Übertragung: gespeicherte Medien, Operationen und Abrufe; ein großes Original kann teurer auszuliefern sein als ein Thumbnail.
- Functions/Cloud Run: Verarbeitung und Laufzeit; zusätzlich können Build-/Artefakt-, Logging-, Ereignis- und Secretwege relevant sein.
- Auth: abhängig von verwendeter Anmeldeart und Tarif; insbesondere SMS separat betrachten.
- KI: tatsächlicher Modellanbieter und Route, Eingabe-/Ausgabeumfang und Nutzung.
- Externe Dienste: Zahlungs-/Storegebühren, Mail, Automationsdienste, Domains und Entwicklerkonten getrennt erfassen.

FCM wird als kostenloses Produkt geführt; die Datenbank-, Funktions- und Logwege einer Benachrichtigung sind dadurch nicht insgesamt kostenlos. Keine ungenutzte Realtime Database pauschal zusätzlich zu Firestore ansetzen.

### Ein Konto ist keine Verbrauchseinheit

20 aktive Teamkonten mit langen Modellantworten können mehr kosten als 500 selten aktive Leser. Nutzerzahl allein beantwortet keine Kostenfrage. Für Entscheidungen braucht es tatsächliche aktive Nutzung, Requests, Medienvolumen, Nachrichten, Gerätezahl, Antwortlänge und Wiederholungsrate.

Das Geschäftsziel „kostenlos für Nutzer“ bedeutet nicht „keine Betriebskosten“. Eine kostenlose Funktion benötigt trotzdem finanzierten Betrieb und begrenzte Nutzung. Erst messen und kalkulieren, dann Angebot oder Kontingent erweitern.

## 2. Schutz, Zielwert und Rechnung unterscheiden

### Verbindlicher Quellenstand

functions/config/operating-cost-policy.json dokumentiert 5 EUR monatlichen Eigenzuschuss als Ziel, keine Gesamtrechnungssperre. Vorschläge für Vorwarnung ab 4 EUR und Prüfung ab 5 EUR sind dort keine angeschlossenen Alarme. Automatische Erhöhung ist nicht erlaubt; fehlende Kosten werden nicht Null.

Die Textquellen reservieren gemeinsam 2.000.000 EUR-Mikroeinheiten pro Monat und 30.000 pro angenommenem Request: 2 EUR bzw. 0,03 EUR. Rein rechnerisch passen höchstens 66 solche Reservierungen in diesen Pool; 0,02 EUR verbleiben. Das ist ein gemeinsamer Reservierungsvertrag, kein Pro-Konto-Abo und keine gemessene Anbieterrechnung. Weitere Guards können früher stoppen.

### Vier getrennte Werte

- Ziel: gewünschter Eigenzuschuss.
- Reservierung: konservativ zugelassener geschätzter Verbrauch.
- Ist-/Abrechnungsdaten: beobachtete, zeitlich verzögerte Anbieterwerte.
- Nettofinanzierung: bestätigte verfügbare Mittel nach definierten Abzügen und Reserven.

Diese Werte nicht zusammenaddieren, wenn sie denselben Sachverhalt mehrfach darstellen. Ein reservierter Betrag ist nicht zusätzlich noch einmal als tatsächliche Rechnung zu zählen. Bei fehlender Quelle Zeitraum, Ursache und Unbekanntstatus zeigen.

### Google-Budgets und neuere Spend Caps

Die aktuelle Google-Dokumentation unterscheidet reine Alarmbudgets und dienstbezogene Spend Caps. Letztere werden für bestimmte Dienste beschrieben, nicht als allgemeiner Firebase-Gesamtdeckel. Laufende Anfragen und verbleibende Ressourcen sowie verzögerte Durchsetzung können weitere Kosten verursachen. Im Projekt wurde keine solche Einrichtung geprüft oder aktiviert.

Vor einer Entscheidung Dienstabdeckung, Berechtigung und Auswirkung auf Erreichbarkeit prüfen. Quelle: https://docs.cloud.google.com/billing/docs/how-to/budgets-spend-caps. Ein vorhandener Alarm, maxInstances oder Requestlimit allein belegt keine harte Projekt-Rechnungsobergrenze.

## 3. Nutzung nachvollziehbar kalkulieren

### Chat und Datenbank

Listener und Wiederverbindungen können neue Reads verursachen; Regel- und Indexzugriffe können zusätzlich relevant sein. Eine Nachricht kann außerdem Chatmetadaten, Quoten, Jobs und Geräteabfragen betreffen. Nur die Anzahl sichtbarer Nachrichten zu zählen ist deshalb kein vollständiger Kostenansatz. Quelle: https://firebase.google.com/docs/firestore/pricing.

Rechenbeispiel: 100 Personen öffnen jeweils 20 Dokumente. Das sind 2.000 dokumentbezogene Leseereignisse im vereinfachten Modell, ohne weitere Listener-, Regeln- oder Indexeffekte. Die Eurohöhe folgt daraus erst mit tatsächlicher Region, Tarif und freiem Kontingent.

### Medien

Rechenbeispiel: 1.000 Abrufe eines 200-kB-Bilds ergeben ungefähr 200 MB Nutzdaten; ein 4-MB-Original ergibt ungefähr 4 GB. Cache, Protokolloverhead und weitere Bilder sind darin nicht berücksichtigt. Optimierte Vorschaubilder, sinnvolle Größen und begrenzte Listen sind deshalb wichtige Stellhebel. Keine unkontrollierte Originalauslieferung nur für einen kleinen Artistavatar.

### Funktionen, Push und Automatisierung

Ein Event kann mehrere Writes und einen Versandjob auslösen. Mehrere Geräte erhöhen den Fanout. Wiederholungen und Logs zählen zur Betriebslast, auch wenn kein Nutzer eine Pushmeldung sieht. Begrenzte Wiederholungsfenster und Deduplikation schützen Funktion und Kosten, garantieren aber keinen Eurodeckel.

Activepieces Free nicht mit unbegrenzter Ausführung gleichsetzen. Aktuellen Plan und tatsächlich verwendete Schritte prüfen. Ein externer Agent oder Automationslauf kann weitere Anbieter belasten. Keine Aktivierung allein aus einer Modellantwort oder einem vorbereiteten Workflow.

### Kapazität planen

Erfasse für eine definierte Woche aktive Nutzer, Nachrichten, Listeneröffnungen, Bild-/Videovolumen, Modellrequests und Betriebsjobs. Leite daraus Szenarien für 20, 100, 500, 1.000 und 10.000 aktive Nutzer ab. Nutzungsannahmen, Quelle, Zeitraum und Reserve angeben. Nicht linear hochrechnen, wenn Cache, Hintergrundverhalten oder Produktnutzung sich ändern.

## 4. Merch, Abos und verfügbare Mittel

### Brutto ist nicht Gewinn

Ein kalkulierter Deckungsbeitrag ist noch kein Unternehmensgewinn. Trenne Kundengesamtbetrag, Umsatzsteuerannahme, Anbietergebühren, Produktion, Versand, Verpackung, Reklamations-/Erstattungsreserve und sonstigen Betrieb. Währungen nicht ohne belegten Kurs mischen. Vorsteuer-/Steuerbehandlung fachlich klären; fehlende Kennungen nicht durch erfundene Werte ersetzen.

Reines Rechenbeispiel mit ausdrücklich angenommener 19-%-Umsatzsteuer: 59,50 EUR brutto entsprechen 50,00 EUR netto und 9,50 EUR Steueranteil. Werden im Beispiel 30 EUR Produktion, 5 EUR Versand, 2 EUR Gebühren und 3 EUR Reserve bereits auf vergleichbarer Kostenbasis angesetzt, bleiben 10 EUR vor weiteren Betriebskosten. Das ist weder ein realer Piecepreis noch eine bestätigte steuerliche Behandlung oder Gewinngarantie.

### Auszahlung und Liquidität

Bestätigter Kundeneingang beim Provider bedeutet nicht sofort verfügbares Bankguthaben. Produktionsbestellung kann früher bezahlt werden müssen. Auszahlungstermine, Rückbehalte, Wechselkurse und Erstattungen getrennt erfassen. Keine Lieferantenzahlung aus einem bloß ausstehenden Kundenkauf ableiten.

### Bezahlte KI solide finanzieren

Ein aktives Storeabo belegt nicht automatisch frei verfügbare Nettoerlöse. Die vorbereitete Architektur trennt kostenlosen/Team-Textpool und bezahlte Finanzierung. Reale Nettoquelle, geprüfte Periodenbindung, Betriebs-/Erstattungsreserve und begrenzte KI-Allokation sind Voraussetzungen. Diese neue Finanzierung ist nicht live aktiviert.

Google-Einzelkaufnachweise und Apple-Sammelberichte sind unterschiedliche Quellen. Einen aggregierten Applebericht nicht mehrfach vollständig einzelnen Kunden gutschreiben. Jahresaboerlöse nicht als sofort frei verbrauchbares Jahreskontingent behandeln. Bei fehlenden Mitteln keine automatische Belastung des Betreiberpools als Ausweichroute freigeben.

## 5. Briefing und Billinganbindung

### Warum ein Briefing 0 nicht behaupten darf

Die letzte gezielte Quellenprüfung fand keinen belegten vollständigen Projektkostenwert. Ein fehlender Snapshot, ein fehlendes Monatsledger oder eine gescheiterte Abfrage ist kein Nachweis für 0 EUR. Berichtstext muss unbekannt, veraltet und vollständig unterscheiden.

Jeder echte Kostenwert braucht Betrag, Währung, Berichtszeitraum, Quelle und Quellzeitpunkt. Erstellungszeitpunkt des Briefings ist eine zusätzliche Angabe und darf den tatsächlichen Datenstand nicht ersetzen. Ein WhatsApp-Export bleibt statisch.

### Geplanter Weg, keine Aktivierung

Autorisierter Billingexport, begrenzter Import und serverseitige Aufbereitung sind belastbarer als Scraping einer angemeldeten Konsole. Google beschreibt automatisierten Export nach BigQuery; Daten stehen nicht zwingend sofort bereit. Quelle: https://docs.cloud.google.com/billing/docs/how-to/export-data-bigquery.

Vor Einrichtung vorhandenes Exportprojekt, Rechte, Tabellen, Aufbewahrung, Datenmenge, Abfragekosten und Fehlerpfad prüfen. Der bisherige Importentwurf ist begrenzt, aber nicht allein dadurch aktiv oder kostenlos. Activepieces kann den Ablauf aufrufen; ohne Quelle kann es keine echten Kosten erzeugen. Keine neue Billing-/BigQuery-/Schedulerressource wurde durch dieses Buch eingerichtet.

## 6. Betriebsroutine und Eingriff

### Wöchentlich

1. Tatsächliche Anbieterwerte mit Zeitraum und Währung sichern.
2. Schätzreservierungen getrennt gegen Verbrauch vergleichen.
3. Ungewöhnliche Requests, Fanout, Medienabrufe und Fehlerwiederholungen untersuchen.
4. Abo-/Mercherlöse nicht doppelt als Finanzierungsquelle verwenden.
5. Forecast mit Unsicherheit und Reserve dokumentieren.
6. Nur ausdrücklich genehmigte Änderungen an Kontingenten oder Diensten umsetzen.

### Bei Abweichung

Zunächst Quelle und Dienst bestimmen. Bei Kostenanstieg nicht pauschal Billing deaktivieren: Das kann Betrieb, Wiederaufnahme und Zahlungsverarbeitung treffen. Geeignete genehmigte Routensperren, Upload-/Ausführungslimits und begrenzte Wiederholungen verwenden. Finanzdaten und Auditbelege erhalten. Unbekannter Wert heißt Prüfung, nicht automatische Entwarnung.

### Vor Skalierung

Der Owner bestätigt finanzierbares Angebot, zulässigen Eigenzuschuss, tatsächlich beobachteten Verbrauch, Supportkapazität und Rücknahmeplan. Entwicklung weist passende Quoten-/Konto-/Parallelitätsgrenzen nach. Erst anschließend schrittweise freigeben. Weder Nutzerwachstum noch „Premium“ begründet eine automatische Budgeterhöhung.

### Belegstellen und Aktualisierung

Interne Quellen: functions/config/operating-cost-policy.json, functions/src/security/vertex-text-route.js, docs/release/commerce-endpoint-preparation-2026-11-06.md sowie die aktuellen Nettofinanzierungsverträge unter docs/design. Öffentliche Preis-/Produktdokumentation ist veränderlich; vor einer Kostenentscheidung erneut prüfen. Dieses Buch enthält bewusst keine individuellen Zugangsdaten oder als aktuell ausgegebenen historischen Storepreise.
