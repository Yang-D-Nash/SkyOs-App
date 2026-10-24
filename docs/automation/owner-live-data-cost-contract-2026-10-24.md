# Owner-Daten, Activepieces und Teilen

Stand 24.10.2026. Architekturentscheidung und erster Präsentationsschritt;
keine neue Cloudbereitstellung, kein neuer Activepieces-Flow und kein Abonnement.

## Tatsächlich gesehen

Chrome zeigt Firebase Console und Activepieces Personal Project. Die sichtbare
Flowliste enthält Agent Webhook Master PRO, Founder Brain Table, Notes Memory Vault,
CEO Daily Dashboard und Quick Task Capture. Inhalte, veröffentlichte Versionen,
Plan, Laufkontingente und Kosten dieser Flows wurden nicht in der Oberfläche geprüft.
Owner bestätigt anschließend Activepieces Free: kein Upgrade, keine bezahlten
Zusatzfunktionen aktivieren. Kontingentstand und mögliche Bestandsbedingungen bleiben
zu prüfen; aus Free folgt keine Zusage unbegrenzter Läufe oder kostenloser Firebase-Nutzung.

Im Repository ruft der Owner-Button triggerWorkflowAutomation auf. Activepieces
kann createFounderBriefingFromWorkflow aufrufen. Anschließend kann die Firebase-
Antwortaufbereitung buildFounderBriefingResponseData nochmals ausführen.
Diese Funktion startet runSyncFounderDailyKpis und liest zusätzlich begrenzte
Risiko-, Highlight-, Task- und Notizabfragen sowie Enrichment. Deshalb nicht aus
einem einzelnen Button auf einen einzelnen billigen Dokumentzugriff schließen.
Kein Live-Nachweis, dass genau diese Quellversion veröffentlicht ist.

## Zielvertrag

1. Firebase bleibt kanonische Quelle. Activepieces orchestriert ausgewählte Aufgaben;
   es erhält nicht pauschal alle Nutzer-, Bestell- oder Chatdaten.
2. Eine serverseitig berechnete Owner-Zusammenfassung mit Quellzeitpunkten, unbekannten
   Werten, Datenqualität und Revision. Kundentexte und Teamexport separat erlaubnislisten.
3. App liest dieses kleine Dokument, statt bei jedem Öffnen den gesamten Flow auszuführen.
   Listener nur für sichtbaren Ownerbereich, bei Hintergrund/Kontowechsel stoppen.
4. Aggregation ereignis-/änderungsbasiert mit Zusammenfassung mehrerer Änderungen;
   explizites Refresh begrenzen und parallele Läufe deduplizieren. Keine Sekunden-Polls.
5. Keine KI für reine Zahlenformatierung, Zeitstempel oder WhatsApp-Text. KI nur für
   ausdrücklich angeforderte Interpretation innerhalb ihrer separaten Quote.
6. Teamexport entfernt private Kosten, personenbezogene Inhalte, Secrets und interne IDs
   serverseitig. Clientbestätigung ersetzt diese Datengrenze nicht.
7. WhatsApp-Text ist ein datierter Snapshot. Ein späterer Live-Link benötigt eigene
   veröffentlichte Webansicht, Auth/Rechte, Ablauf/Widerruf und Kostenbegrenzung;
   keine Firestore-, Storage-Token- oder Webhook-URL als vermeintlicher Live-Link.
8. Systemteilen öffnet die Empfängerauswahl; es sendet nicht selbst. Automatischer
   WhatsApp-Versand/Business-API ist nicht Bestandteil dieses Schritts.

## Kosten

Firebase berechnet unter anderem Reads/Writes, Functions, Speicherung und Traffic.
Listener kosten auch bei Änderungen und teilweise erneutem Verbinden. Wenige
zusammengefasste Dokumente sind der Ansatz, nicht eine Kostenlosgarantie.
Activepieces hat eigene Plan-/Creditgrenzen; tatsächlichen Accounttarif zuerst lesen.
Das frühere 15-EUR-KI-Budget ist kein Gesamtbudget für Firebase und Activepieces.
Billing-Warnungen allein sind keine harte Abschaltung sämtlicher Kosten.

Offizielle Referenzen, 24.10.2026 gelesen:
- https://www.activepieces.com/pricing
- https://firebase.google.com/docs/firestore/pricing
- https://cloud.google.com/firestore/pricing

## In diesem Schritt im Quelltext geändert

iOS/Android zeigen vorhandenes serverseitiges generatedAt getrennt vom KPI-Zeitpunkt.
Kein neuer Zeitstempel wird als Aktualität der Quelldaten erfunden. Export enthält
Titel, vorhandene Metadaten, lesbaren Text und Snapshot-Hinweis. Android-Fehler-
und Leerantworten sind nicht mehr als fertiger Bericht teilbar. iOS besitzt bereits
eine Bestätigung privater Exporte; Android-Bestätigung/Übersetzungsparität bleibt offen.

## Offen vor Livebetrieb

Verifikation des Präsentationsschritts: iOS-Debug-Gerätebuild und Android-Debug-
Kotlin-Kompilierung erfolgreich; Briefing-Modulgrenzen, Strings-Plist und Diff-
Whitespace bestanden. Keine Funktionstests, Installation oder Veröffentlichung.

Kosten-/Planansichten tatsächlich lesen; einmalige kanonische Aggregation aus dem
Legacy-Backend extrahieren; doppelte Syncpfade entfernen; accountgebundener
Realtime-Adapter und Owneransicht; serverseitige Freigabeprofile; Android-Export-
Privatbestätigung; Kosten-/Quoten-/Fehlerabnahme. Nicht durch Zeitstempel erledigt.
