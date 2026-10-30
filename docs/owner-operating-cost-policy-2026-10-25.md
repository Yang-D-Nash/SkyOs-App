# Betriebskosten: bestätigte Richtung und eingetragene Vorgaben

Der Owner akzeptiert 5 EUR monatlichen Eigenzuschuss als Richtwert, keine centgenaue Gesamtsperre. Kleine Überschreitungen sind akzeptabel; es gibt aber keine bezifferte Freigabe für einen höheren dauerhaften Betrag. Unkontrolliertes Wachstum ist nicht freigegeben.

## Zentral hinterlegt

`functions/config/operating-cost-policy.json` enthält maschinenlesbar:

- 5 EUR monatlicher Eigenzuschuss als Ziel, keine Behauptung einer Rechnungssperre.
- Vorgeschlagene Vorwarnung ab 4 EUR und Prüfung ab 5 EUR; noch kein angeschlossener Alarm.
- KI, Firestore, Speicher, Datentransfer, Functions und Automatisierung als gemeinsame Kostensicht.
- Keine automatische Budgeterhöhung, keine Gleichsetzung von Bruttoumsatz und verfügbarem Budget. Erst bestätigte Nettoerlöse und Betriebs-/Erstattungsreserve berücksichtigen.
- Fehlende Kosten bleiben unbekannt; kein neuer Billingexport und keine Storepreisänderung.
- Keine unbegrenzte KI und keine Aktivierung nicht kalkulierter Routen.

Statische Validierung: `node scripts/check_operating_cost_policy.mjs`. Sie liest nur lokale Konfiguration; sie ist kein funktionaler Sicherheitsnachweis.

## Was ausdrücklich noch nicht aktiv ist

### Ergänzung 26.10.: gezielt freigegebene Textmigration

Owner hat 2 EUR gemeinsame monatliche Text-Kostenreservierung und gezielten Server-Rollout ausdrücklich bestätigt. Neue `generateAiText`-Revision `generateaitext-00025-fex` ACTIVE, Gemini 3.5 Flash-Lite/EU mit begrenztem Kontext/Output und gemeinsamem transaktionalen Monatsledger auch für Owner. Die unten beschriebene frühere Nicht-Owner-Tagesgrenze bleibt zusätzlich vorhanden. Kein 5-EUR-Gesamtrechnungsdeckel, keine Änderung anderer KI-Dienste. [Details und Verifikation](vertex-text-migration-2026-10-26.md).

### Teilaktivierung am 25.10.2026, 16:17:22 UTC

Nach ausdrücklichem Auftrag, den Schutz live zu aktivieren, wurde die vorhandene private Konfiguration `adminConfig/aiRuntime` im Projekt `skydown-a6add` gezielt angepasst und erneut serverseitig gelesen:

- `costGuardEnabled=true` bestätigt.
- `costGuardrails.dailyBurnCapMicros=100000` gesetzt (kleinster im vorhandenen Resolver unterstützter Wert).
- Nur diese beiden Feldpfade geändert, transaktionaler Commit mit `updateTime`-Vorbedingung und Audit `adminOperationAudit/ai-burn-protection-1792945042452`. Andere Runtimefelder, Abos, Kundendaten, Rules und Billingexport unverändert.
- Skript: `scripts/activate_ai_burn_protection.mjs`, standardmäßig Dry-run, Schreiben nur mit `--apply`. Wiederholung bei bereits passender Konfiguration schreibt nicht erneut.

Das ist **ein realer Live-Konfigurationseintrag für den vorhandenen Nicht-Owner-KI-Tagesguard**, nicht die Aktivierung des vollständigen geplanten Betriebsschutzes. Die Einheit ist die bisherige Kosten-Schätzeinheit; keine bestätigte EUR-Rechnungsmessung. Teure Einzelanfragen können bereits vollständig abgewiesen werden. Gemeinsames Tagesbudget kann zahlende Nutzer gegenseitig begrenzen; es ersetzt keine fertigen Kundenkontingente. Bestehende Vertrags-/Leistungsgrenzen müssen vor breiter Vermarktung abgeglichen werden.

Kein neuer Functionsdeploy und kein kostenpflichtiger Testrequest. Die Quellfassung cached Runtimekonfiguration bis zu 60 Sekunden; der tatsächlich bereitgestellte Code und seine Funktionsabnahme wurden durch den Datenbank-Readback nicht bewiesen. Konfigurationslesefehler fallen im bestehenden Quellpfad auf großzügigere Defaults zurück: fail-closed Umstellung vor vollständiger Sicherheitsfreigabe erforderlich. Owner-Ausnahme unverändert. Firebase-/Medienkosten sind nicht durch diesen Eintrag gedeckelt.

Diese Datei ist ein versionierter Konfigurationsvertrag, kein angeschlossener Laufzeitguard. Sie setzt keine Cloud-Budgets, sendet keine Warnungen, sperrt keine laufenden Requests und verändert keine Kundenverträge. Ohne Billinganbindung gibt es keine vollständige aktuelle Projektkostenmessung. Verzögerte Providerdaten bleiben auch mit Anbindung möglich.

Der bestehende Owner-KI-Guard begrenzt weiterhin separat geschätzte KI-Reservierungen auf 15 EUR im Quelltext. Er wurde nicht stillschweigend auf 5 EUR umgestellt: 5 EUR für alle Betriebskosten sind kein zusätzliches 5-EUR-KI-Budget. Vor Liveänderung müssen Infrastrukturanteil und Reserve festgelegt werden; bis dahin ist der alte Guard kein Nachweis für das neue Gesamtziel.

## Nächste technische Schritte

1. Vorhandene Kostenquellen und aktive Modellpfade vollständig lesen; Billingexport bleibt bis gesonderter Freigabe aus.
2. Betriebssockel/Reserve sowie maximal zulässige Requestkosten festlegen; nicht aus der Zahl registrierter Nutzer ableiten.
3. Bestehende KI-/Chat-/Upload-/Download-/Automationslimits mit atomaren Reservierungen und Accountschutz verknüpfen. Unbekannte Preise verweigern eine neue kostenpflichtige Route.
4. Owner-Übersicht und Benachrichtigungen anschließen: Datenstand, Istkosten, reservierte Schätzungen und Eigenzuschuss getrennt zeigen. Keine zusätzlichen bezahlten Activepieces-Flows ohne Kalkulation.
5. Kundenkontingente und Verträge fertigstellen; danach gesonderter Backend-Rollout und Überprüfung der tatsächlich wirksamen Konfiguration.

Apple Creator 4,99 EUR und Studio 9,99 EUR bleiben unverändert. Kein neuer 19,99-EUR-Tarif angelegt. Kein Clouddeploy, Kauf, Modellaufruf oder Livekonto verändert.
