# Abo-Kostensicherung: implementierter Kern, noch kein Live-Rollout

Folgecheckpoint 06.11.2026: Der nachfolgende Bericht bleibt historisch. Ein zusätzlicher lokal
implementierter Schema-2-Vertrag unterstützt Monat/Jahr, feste Konto-Monatsanker, parallele
Monats-/Laufzeitgrenzen und verifizierte native Preis-/Periodenbelege. Kein Live-Rollout oder
automatischer Wechsel bestehender Verträge. [Aktueller Vertrag und Betriebsgates](design/paid-ai-monthly-annual-contract-2026-11-06.md).

## Auftrag und Autorisierung

Professionelle Zusammenführung von Preisen, Leistungsumfang, Modellpfaden und Verbrauchsschutz. Der Betreiber hat ausdrücklich **gezielte lokale und Firebase-Emulator-Tests** freigegeben, ohne echte Käufe, Modellaufrufe oder Livekontoänderungen. Storepreise und Bestandsverträge werden nicht stillschweigend verändert. Billingexport bleibt ausgeschaltet.

## Konkrete Implementierung

- `estimated-ai-cost.js`: SDK-freie, konservativ gerundete Ganzzahl-/BigInt-Kostenschätzung je Einheit. `null`, 0, Boolean, leere oder zu niedrige explizite Schätzungen dürfen die serverseitige Reservierungsbasis nicht auf 0 absenken. Der bisherige `Number(null) === 0`-Pfad wurde aus dem gemeinsamen Autorisierungseinstieg entfernt. Gewichtung wird anschließend genau einmal im Ledger angewandt, nicht zusätzlich in der Basisschätzung.
- `paid-ai-policy.js`: reine Regeln für bestätigte monatliche Produktions-Storezeiträume (kein Sandbox-/unbekanntes Environment als bezahlter Zugang), positive EUR-Reservierungen, konkrete Produkt-/Plan-/Fähigkeits-/Provider-/Modellzuordnung, explizite Policymigration, Mengen je Zeitraum und ein gemeinsames Kostenbudget. Kontingent 0 bedeutet gesperrt, niemals unbegrenzt. Ungültige Zahlen, unbekannte Währung, fehlende Perioden und nicht eingepreiste Routen verweigern die Freigabe.
- `paid-ai-reservation.js`: ausschließlich injizierter Firestore-Adapter. Policy, Benutzer, aktuelle kanonische Berechtigung, Kontolöschmarker, Periodenledger und stabile Anfrage-ID werden in derselben Transaktion gelesen. Budget-/Anfragereservierung werden mit den vorhandenen Tages-/globalen Zählern atomar geschrieben, erst nachdem sämtliche vorhandenen Guards zugestimmt haben.
- Gleichzeitige Requests können das Periodenbudget nicht überziehen. Dieselbe Anfrage-ID darf keinen zweiten Providerlauf starten, auch nicht nach Policywechsel/Verlängerung. Original-ID wird gehasht; keine Prompts, Nachrichten oder Zahlungsbelege im Budgetledger.
- Der Budgetpfad prüft das aktuelle kanonische Entitlement erneut in der Transaktion und vergleicht den vorab fürs Routing verwendeten Plan. Ein paralleler Planwechsel darf keine alte Studio-Providerauthorität weiterverwenden.
- Neue Datensätze unter `users/{uid}/aiPaidBudgets` und `aiPaidRequests` bleiben durch bestehende Rules auch für direkte Owner-Clients gesperrt. Kontolöschung nutzt bereits rekursive Bereinigung des Userbaums. Neue Schreibvorgänge serialisieren über den vorhandenen Lifecycle-Marker gegen Löschung.
- App-Store-Auflösung übernimmt den Zeitraumstart jetzt aus dem aktuellen verifizierten Transaktionskaufdatum, nicht aus dem ursprünglichen Aboabschluss oder einem erfundenen Kalender-Monatsanfang. Nur Datenverarbeitung des bereits verifizierten Transaktionspfades; keine neue Zertifikats-/Storefreigabe.

## Schutz vor ungeprüfter Änderung bestehender Abos

Der neue Paid-Zweig benötigt ausdrücklich `AI_PAID_POLICY_V1_ENABLED=true`. Ohne diesen Opt-in entstehen **keine zusätzlichen Datenbankzugriffe** durch den neuen Adapter und keine neuen Kundenlimits. Auch bei eingeschaltetem Deploymentgate muss private Policy `adminConfig/aiPaidPolicy` existieren und enabled sein. Die Werte sind in dieser Änderung weder angelegt noch aktiviert.

Ein gültiger Entwurf verlangt schemaVersion=1, currency=EUR, freigegebene revision und je Plan:

- konkrete Storeprodukt-IDs;
- bestätigtes Periodenbudget in EUR-Micros;
- explizite Text-/Visual-/Agentkontingente;
- konkrete Provider-/Modellrouten mit positiver Mindestreservierung;
- korrespondierende serverseitige `policyRevision` im kanonischen Entitlement.

Ein bloßes Aktivieren des Flags ohne fertige Konfiguration sperrt kostenpflichtige Anfragen, statt auf eine ungesicherte Freigabe zurückzufallen. Bestehende Entitlements werden nicht automatisch mit einer neuen Policymigration markiert. Kein Operatorendpunkt zum Setzen von Aborechten oder Zustimmung geschaffen.

Es werden **keine neuen Kundenmengen oder Preise behauptet**. Aktuelle Applepreise bleiben Creator 4,99 EUR / Studio 9,99 EUR in Deutschland. Der Preisprüfbericht beschreibt die tatsächlichen Erlöse und offenen Wirtschaftlichkeitsannahmen.

## Verifikation

- 18 lokale Fälle erfolgreich: Preisfloor/Nullwerte, Ganzzahlüberlauf, gültige/ungültige Storezeiträume, Perioden-/Budget-/Mengen-Grenzen, Anfragewiederholung, Policy-/Produkt-/Routen-/Planwechsel und App-Store-Zeitraumauflösung.
- 8 Firestore-Emulatorfälle erfolgreich: parallele Budgetvergabe, parallele Duplikate, Providerblockade und atomare Tageszähler bei Ablehnung, Löschung/Aboablauf, Vertragsrevision/Währung, Wiederholung über Verlängerung, private Rules und ausgeschalteter Pfad ohne IO.
- Ausschließlich lokaler Emulator (`127.0.0.1`/`localhost`) mit festem `demo-skydown-paid-ai`; Tests verweigern fehlenden oder nichtlokalen Emulator. Keine Provider/Kauf-/Produktionsanfrage. Echte Provider wurden durch lokale Funktionen ersetzt.
- JS-Syntax und vollständige gerätefreie statische Checks erfolgreich; neuer fokussierter Paid-AI-Grenzenguard in lokale/CI-Statik aufgenommen. Kein nativer Code geändert, daher keine neue native Kompilation als Nachweis behauptet.
- Reproduzierbar: `npm run test:paid-ai:local` und `npm run test:paid-ai:emulator` in `functions/`. Java 21+ für Emulator nötig. Log: `/Users/yangd.nashblank/.cache/skyos-paid-ai-emulator-20261025.log`.

## Bewusste Freigabeblocker, nicht durch Tests gelöst

1. **Aktuelle Modelle/Region:** veraltete Vertex-Defaults/Fallbacks nicht live migriert. Google nennt für den möglichen Textnachfolger `gemini-3.1-flash-lite` Global/Multi-Region (`global`, `us`, `eu`), nicht einfach die bisher voreingestellte Einzelregion `us-central1`. SDK unterstützt Request-Location, aber kein Provideraufruf wurde durchgeführt. Routing, Preis und Grenzen müssen zusammen migrieren.
2. **Vollständige Kostengrenze:** Reservierungen sind Schätzungen, keine Rechnung und kein garantierter globaler Eurodeckel. Maximaler Kontext, Ausgabe-/Thinkingtokens, Bilder/Auflösung, Toolaufrufe, alle Fallbacks und Wiederholungen müssen zur genehmigten Routenreservierung passen. Es gibt hier noch keine Kosten-Reconciliation oder automatische Erstattung. Fehlgeschlagene angenommene Läufe behalten ihre Reservierung konservativ bis geprüftem Abgleich.
3. **Kundenvertrag:** konkrete neue Kontingente, Bestandsschutz und transparente native Anzeige/Migrationszustimmung fehlen vor Aktivierung. Tages-/globale Legacyguards bleiben zusätzlich wirksam und können größere Mengen begrenzen. Kein monatliches Leistungsversprechen in die UI geschrieben, solange dies nicht konsistent ausgeliefert wird.
4. **Zeiträume:** Apple-Start ist im Quellpfad ergänzt, noch nicht live. Google-/Stripe-Startdaten müssen aus ihren verifizierten aktuellen Perioden übernommen werden; nie das ursprüngliche Google-Abostartdatum als erneuerten Monatsanfang verwenden. Fehlende Perioden bleiben gesperrt. Jahrespläne und Zeiträume über 32 Tagen sind mit diesem Vertrag bewusst nicht freigegeben.
5. **Planwechsel:** identische Periodengrenzen teilen ihr Ledger auch bei Produktwechsel. Verkürzte/verlängerte Grenzen, anteilige Erstattungen und mehrfache Up-/Downgrades brauchen vor Aktivierung einen kanonischen Allokations-/Prorationsvertrag, damit kein Budget durch neue Perioden-IDs vervielfacht wird.
6. **Lebenszyklus/UX:** kein dauerhafter Provider-Outbox-/Resultat-Replay oder Retry-UI. Duplikat bedeutet derzeit „bereits angenommen“, kein ungeprüfter zweiter Lauf. Hintergrundabbruch oder bereits laufende Generation werden damit nicht fernabgebrochen. Aufbewahrung/Retention der Hashmarker und sicherer Reconciliation-Endpunkt separat implementieren.
7. **Store:** Google-Händlerkonto fehlt, Androidprodukt-IDs fehlen; Apple-Leistungsrangfolge muss mit bestätigter Planhierarchie abgeglichen werden. Echte Kauf-/Restore-/Verlängerungs-/Erstattungsabnahme ist nicht durch lokale Tests ersetzt.

## Auslieferung

**Nur Quelltext und gezielte lokale/emulierte Verifikation. Kein Deploy, kein Flag aktiviert, kein Preis verändert, keine Installation oder Storeeinreichung.** Die 26 bestandenen Fälle sind ein gezielter Sicherheitsnachweis für diesen Kern, keine Gesamtfreigabe der KI-Abos.

Quellen: [Google-Modellnachfolger und Regionen](https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/gemini/3-1-flash-lite), [Google-Modelllebenszyklen](https://docs.cloud.google.com/vertex-ai/generative-ai/docs/learn/model-versions), [interner Preisabgleich](ai-subscription-price-audit-2026-10-25.md).
