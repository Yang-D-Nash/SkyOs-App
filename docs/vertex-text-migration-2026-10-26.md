# KI-Textchat: Modellmigration und gemeinsames Reservierungsbudget

## Autorisierung

Owner bestätigt am 26.10.2026 ausdrücklich 2 EUR gemeinsame monatliche Text-Kostenreservierung, lokale/Emulator-Tests und gezielten Server-Rollout. Keine echten Modellaufrufe in Tests, keine neuen Storepreise. Kein Billingexport, keine Regelbereitstellung, keine Installation, keine Bilder-/Manus-/Agentmigration.

## Gewählte Route

### Nachtrag: tatsächlicher Transportfehler und Korrektur

Korrekturdeploy ausschließlich `generateAiText` erfolgreich; separater Metadatencheck ACTIVE, Revision `generateaitext-00026-nuf`, 26.10.2026 07:26:47 UTC (08:26 Berlin). Kein echter Modellreply angefordert/bewiesen; erste erfolgreiche Antwort nach dieser Korrektur bleibt Betreiberprüfung. Der ältere Auslieferungsabschnitt unten bezieht sich auf den fehlgeschlagenen ersten Versuch.

Nach dem Betreiberbericht „es geht nicht“ wurden zwei neue Livefehler gelesen (26.10., 07:09 und 07:18 UTC): `INVALID_ARGUMENT`, HTTP 400, `Invalid hostname: eu-aiplatform.googleapis.com`. Die vorherige bloße Prüfung einer vorhandenen `config.location`-Option war unzureichend: Die installierte Genkit-Version reicht eu weiter, baut daraus aber das falsche regionale Hostnamenschema. Das erste Deployment war ACTIVE, aber kein funktionierender Reply war bewiesen; der Betreiberfehler bestätigt den fehlenden Transportnachweis.

Google nennt für die EU-Multiregion ausdrücklich `https://aiplatform.eu.rep.googleapis.com`, nicht eu-aiplatform. Ein fokussierter, injizierter `vertex-text-transport.js` verwendet deshalb den offiziellen REST-Host `/v1/projects/.../locations/eu/publishers/google/models/...`, ADC-Token aus dem vorhandenen Admin-Credential und native fetch. Kein globaler Fetchpatch, keine Manipulation von node_modules, kein stiller Wechsel auf Global/USA, kein neuer API-Key oder Providervertrag. Model-/Prompt-/Output-/Thinking-/Kandidatenlimits bleiben dieselben; ein Request, keine Retry-/Fallbackschleife. Streaming wird ins vorhandene delta-Format übersetzt, Thinkingteile werden nicht angezeigt; 45-Sekunden-Transporttimeout, Abbruch räumt den Reader auf. Fehlermeldungen enthalten nur Statuscodes, nicht Providerresponsebodies.

9 lokale Fälle (4 Routen- und 5 Transportfälle) bestanden, darunter exakter Host/URL/Body, gesplittetes UTF-8/SSE/CRLF, kein Thinking-Text, keine Wiederholung bei 400, Stream-Cancel und fehlende Credentials/ungültige Projekte. Transportantworten ausschließlich lokale Response-/ReadableStream-Fixtures; kein echter Modellaufruf. Die vorherigen 5 Emulatorfälle des unveränderten Budgetmoduls bleiben separater Reservierungsnachweis. Bekannte fehlgeschlagene Liveanfragen behalten konservativ ihre Reservierung; keine manuelle Löschung/Rückerstattung ohne verifizierte Requestzuordnung.

Die nachfolgenden ursprünglichen Genkit-Konfigurationsbefunde erklären den ersten Versuch; sie sind **kein Nachweis für korrekte EU-Transportunterstützung**. Für den neuen Textpfad wird Genkits fehlerhafter Hostbau nicht mehr benutzt. [Offizielle Multi-Region-Hosts](https://docs.cloud.google.com/gemini-enterprise-agent-platform/resources/locations?hl=en).

- Modell: `gemini-3.5-flash-lite`, GA seit 21.07.2026, aktueller Flash-Lite-Nachfolger.
- Standort für diesen Request: `eu`; Cloud-Function bleibt in us-central1, damit veröffentlichte Clients ihren bestehenden Endpunkt erreichen. Keine Behauptung umfassender EU-Datenresidenz der gesamten Firebase-App.
- API-/SDK-Konfiguration aus installierter Vertex-Genkit-Implementierung überprüft: per-Request `location`, `thinkingConfig` werden durchgereicht; Vertex-Transport nutzt fetch ohne eigene Retry-Schleife. Keine neue SDK-/Frameworkinstallation.
- Zusammengesetzter Prompt maximal 32.000 UTF-8-Bytes, maximal 1.024 Ausgabetokens einschließlich Modell-Denken, Thinking MINIMAL, keine Thought-Ausgabe. Kein vom neuen Modell ignorierter Temperature-Override, keine Tools, Bilder, zusätzlichen Kandidaten oder automatischen Fallbackläufe in dieser Route.
- Alte `gemini-2.5-flash-lite`-Konfiguration wird im neuen Textserver bewusst auf die geprüfte Route abgebildet. Andere Modelloverrides werden abgelehnt, nicht ungeprüft ausgeführt. Primär- und Fallbackmodell lösen zum selben Modell auf, sodass kein zweiter Modelllauf nach einem Fehler startet. Globale private Modellfelder bleiben unverändert, weil alte Agentfunktionen die EU-Region sonst nicht korrekt übernehmen würden. UI-BotDecision enthält das tatsächlich ausgewählte neue Modell.

## Kostenvertrag

Google-Standardpreis für Nicht-Global/EU am 26.10.: 0,33 USD / 1 Mio. Eingabetokens und 2,75 USD / 1 Mio. Ausgabetokens (Antwort und Reasoning). Priority/Flex/Batch-Tabellen sind nicht damit vermischt. Grobe vorsichtige Oberrechnung mit höchstens einem Token pro UTF-8-Byte plus 256 Tokens Rollen-/Protokollreserve und 1.024 Ausgabe: ca. 0,01346 USD pro angenommenem maximalen Request.

Jeder Request reserviert 30.000 EUR-Micros (0,03 EUR), mit expliziter Kalkulationsannahme von bis zu 2 EUR pro USD als Reserve, **nicht** als behauptetem Wechselkurs. Providerpreise, Steuern und Währungsabrechnung bleiben Rechnungs-/Betriebskosten; diese Reservierung ist keine tatsächliche Kosten-Reconciliation oder garantierte Rechnungsgrenze. Preisanpassungen müssen erneut geprüft werden.

Ein privates transaktionales Ledger `aiTextRouteBudgets/YYYY-MM` gilt für **alle** Konten, ausdrücklich auch Owner und Team. Höchstens 2.000.000 EUR-Micros je UTC-Kalendermonat; mit dieser konservativen Reservierung maximal 66 angenommene Requests (1,98 EUR reserviert). Keine automatische Vergrößerung anhand Nutzerzahl oder Umsatz. Bestehende Tages-/Abo-/Ownerguards bleiben zusätzlich wirksam und können früher stoppen. Dies ist kein neues verkauftes Kundenkontingent und keine Freigabe unbegrenzter bezahlter Leistung.

Die geprüfte serverseitige EUR-Reservierung wird nur für diese Route ausdrücklich an den bestehenden Guard weitergegeben. Es wird keine globale `AI_ESTIMATE_CURRENCY=EUR`-Umdeklaration anderer ungeprüfter Kosten vorgenommen. Das alte separate 15-EUR-Ownerledger ist nicht in einen angeblichen 5-EUR-Gesamtdeckel umbenannt; dieser Textpfad hat zusätzlich den gemeinsamen 2-EUR-Guard.

## Sicherheit und Fehler

Bestehende Auth-/App-Check-/Rollen-/Aboregeln werden zuerst geprüft. Danach gemeinsame Reservierung, dann erst Modellaufruf. Transaktion mit Kontolöschbarriere, Monatsledger und gehashter UID/Request-ID; parallele Annahmen können nicht überziehen. Gleiche Request-ID innerhalb eines Monats erlaubt keinen zweiten Lauf. Alte Clients ohne ID bekommen eine neue serverseitige UUID; keine semantische Deduplizierung solcher Wiederholungen versprochen. Native aktuelle Calls liefern IDs.

Fehlgeschlagene Läufe behalten ihre Reservierung, auch wenn vorher schon Guards belastet wurden oder ein später zusammengesetzter Kontext zu lang ist. Keine automatische ungesicherte Freigabe/Rückerstattung. Kein automatisches Resultat-Replay bei Abbruch. Ledger enthält keine Texte/Prompts/rohen UIDs, Hashmarker bleiben privat; keine TTL-Kosten oder neue Aufbewahrungsworker angelegt. Weitergehende Lösch-/Retention-/Reconciliationprozesse separat prüfen.

## Verifikation

- 4 lokale Fälle bestanden: bekannte Modellzuordnung, unbepreiste Modelle verweigert, Region/Output/Thinking/UTF-8-Grenzen und konservative Kostenarithmetik.
- 5 Emulatorfälle bestanden: letzte gemeinsame Reservierung bei parallelem Owner/Kundenaufruf, Duplikate nur ein Fakeproviderlauf, Budgetfehler/Währung/Löschung, Monatswechsel/Fehlschlagreservierung, private Rules für Owner und Kunde.
- Festes lokales `demo-skydown-text-route`, localhost-Prüfung; Provider ausschließlich lokale Fakefunktionen. Keine echten Modell-/Kauf-/Liveaufrufe in Tests. KI-Schichtenguard, JS-Syntax, Betriebspolicy und Whitespace geprüft.
- Bestehende App-Antwortstruktur und Streamingvertrag bleiben erhalten; Clientupdate für diese Servermigration nicht erforderlich. Kein erfolgreicher echter Gemini-Reply durch diese Tests bewiesen.

## Auslieferung

Gezielter Deploy `functions:generateAiText` erfolgreich. Separater Cloud-Functions-Metadatencheck bestätigt **ACTIVE**, Revision `generateaitext-00025-fex`, Update 26.10.2026, 06:59:48 UTC (07:59 Uhr Berlin). Kein dauerhaft warmer Server (minInstances=0), Paid-Policygate weiterhin off. Die neue gemeinsame Textbudgetreservierung ist davon unabhängig und nicht per Ownerrolle ausnehmbar. Kein echter Modellreply nach Deploy angefordert; der Betreiber soll den ersten Text in der App prüfen. ACTIVE beweist Bereitstellung, nicht Antwortqualität oder erfolgreichen Provideraufruf.

Echtzeit-Nutzerchat-Rules und Clientumbau bleiben lokal und werden nicht mit diesem Deploy veröffentlicht. Andere KI-Endpunkte, insbesondere Manus/Agent/Bildfallbacks, bleiben separat zu migrieren. Nach dem Packen ergänzte npm-Testskripte betreffen nur lokale Reproduzierbarkeit, nicht den veröffentlichten Requestpfad. Kein Gitcommit/-push in diesem Arbeitspaket.

Quellen: [Google: Gemini 3.5 Flash-Lite, Änderungen und Regionen](https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/gemini/3-5-flash-lite), [Google: Preise](https://cloud.google.com/gemini-enterprise-agent-platform/generative-ai/pricing), [Modelllebenszyklen](https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/model-versions).
