# Update: Live-Abgleich Chat, Briefing und Kosten

Beobachtet 24.10.2026 um 22:51–22:52 Europe/Berlin, Projekt skydown-a6add.
Rein lesende Firebase-CLI-Inventur und drei feldmaskierte Firestore-Dokumentabfragen.
Keine Modellanfrage, kein Flowstart, kein Deploy und keine Konfigurationsänderung.
Quellstand main, keine Push-/Storefreigabe aus diesem Dokument ableiten.

## Bestätigter Live-Stand

| Bereich | Beobachtung | Bedeutung |
| --- | --- | --- |
| Chat | directChat und directChatModeration fehlen in functions:list | Appinstallation allein kann keinen Chat bereitstellen |
| Freigaben | directChatEnabled/ModerationReady/DeletionReady fehlen im Runtime-Dokument | kein bestätigter Live-Rollout |
| Grenzen | vier Chat-CostPolicy-Werte fehlen | begrenzter Chatbetrieb noch nicht konfiguriert |
| Kontolöschung | deleteCurrentUserAccount ist ACTIVE | Integration der neuen Chatbereinigung damit noch nicht nachgewiesen |
| Briefing | createFounderBriefing, createFounderBriefingFromWorkflow, triggerWorkflowAutomation ACTIVE | ACTIVE beweist nicht den korrigierten Quellstand |
| Erinnerungen | processDueReminders ACTIVE | neue unfertige lokale Deliveryvariante ausdrücklich nicht mitveröffentlichen |
| Kostensnapshot | adminConfig/projectBillingSnapshot: 2026-04, EUR, 4.680.000 Micros, Stand 30.04.2026 | historischer Aprilwert 4,68 EUR; kein Oktoberverbrauch, keine heutige Kostenobergrenze |
| Künstlerlookup | appConfig/founderBriefing.enableExternalMusicLookup=false | erneutes bloßes Abschalten dieses Flags behebt den gemeldeten Altbericht nicht |

Der vom Owner genannte bisherige Verbrauch (ca. 1 EUR ohne KI, bis 5 EUR mit KI)
bleibt ein Erfahrungswert. Er wurde durch diese Abfragen weder widerlegt noch als
aktuelle Providerrechnung verifiziert. Keine Budgetentscheidung aus Aprilzahlen.

## Gezielter Kandidatenumfang, nicht ausgeführt

Briefingfamilie: triggerWorkflowAutomation, createFounderBriefing,
createFounderBriefingFromWorkflow und syncFounderDailyKpis gemeinsam hinsichtlich
kanonischer Quelle/aktueller KPI-Felder prüfen; weitere Aufrufer wie manueller
KPI-Refresh vor Rollout inventarisieren. Keine pauschale Functionsveröffentlichung.

Chatfamilie: directChat, directChatModeration und vorhandene Kontolöschung mit
Chatbereinigung gemeinsam. Nicht nur den 404-Endpunkt erstellen und Gates umgehen.
Keine Rulesfreigabe für private Chatcollections. Neue Tageslimits sind Countlimits,
kein Eurodeckel. Konkrete Ownergrenzen und Retention-/Supportentscheidung fehlen.

## Freigabebedingungen

- Gezielte Funktions-/Berechtigungsabnahme von Chat und Löschung. Aktuelle Betreiber-
  entscheidung erlaubt keine Testsuites; statische Checks ersetzen diese Abnahme nicht.
- Originalbriefing nach gezieltem Rollout mit bestätigten IDs und ehrlicher
  Datenqualität abgleichen; keinen neuen Report mit falschen Ersatzwerten generieren.
- Aktuelle Billingquelle/Zeitraum prüfen; keine globale 5-EUR-Garantie behaupten.
- Ownerentscheidung über konkrete Countlimits, Aufbewahrung, Blockieren/Melden bei
  erreichtem Kontingent und Support festhalten. Keine stillschweigende Liveaktivierung.
- Erst danach gezieltes Backendrelease, Runtimeaktivierung und erneute Geräteprüfung;
  anschließend App-Store-/Google-Update als gesonderter Schritt.

## Reproduzierbare Diagnose

`scripts/read_update_cost_readiness.mjs <firebase-tools-directory>` liest nur die
explizit maskierten Felder. Gibt keine Tokens, Webhooksecrets, Nutzerinhalte oder
privaten Nachrichten aus. Fehlende Felder werden null, nicht false/0. Vollständige
Kosten-/IAM-/Billingkonfiguration wird nicht mit dieser kleinen Diagnose behauptet.
