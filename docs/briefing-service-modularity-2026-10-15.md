# Home-Briefing: Transport und Parser aus der View lösen

## Neue Grenzen

- Models/Home/FounderBriefingServing.swift: Foundation-Vertrag und typisierte Antwort (Privattext,
  Teamtext, Metazeile). Kein Firebase-/UI-Import, keine SDK-Initialisierung.
- Models/Home/FounderBriefingResponseParser.swift: Antwortauswertung inklusive geschachtelter
  Body-/Results-Felder, Pending-/Failed-Erkennung, expliziter Teamfassung und Metazeile. Kein Netzwerk.
- Services/App/FirebaseFounderBriefingService.swift: Callable-Payload, Regionswahl und bestehender
  invokeCallable-Transport; Claims-Aktualisierung und Firebase-spezifische Retryklassifizierung.
- HomeView/HomeViewContent: Interface durch Initializer injizierbar. Der Standardadapter erzeugt
  bei Konstruktion keinen SDK-/Netzwerkzustand; Aufrufe sind MainActor-gebunden. Home konsumiert
  typisierte Antwort statt Rohdictionary und importiert FirebaseFunctions nicht mehr.

Sessiontoken/Ownerprüfung vor/nach Await, begrenzter Auth-Retry und Präsentation verbleiben in Home.
Es ist kein zusätzlicher automatischer Retry hinzugefügt. Derselbe Request-Identifier wird bei
Claims-Retry weitergereicht; daraus folgt keine garantierte serverseitige Exactly-once-Ausführung.

## Bewusst unverändert

Region, Callable-Namen, Payloadschlüssel, Statusregeln und bisherige Body-/Results-Kompatibilität.
Keine Ausgabe neu generiert, kein Activepieces-Flow verändert, keine URL/Secrets übernommen.
Privattext wird weiterhin nicht zum Teamfallback. Ein explizites group-Feld ist keine Inhaltsfreigabe.
Backendänderungen aus vorherigem Paket bleiben unpubliziert.

## Hygiene und nächster Schritt

HomeView sinkt nach diesem Paket von 2213 auf 2021 Zeilen. Entscheidend ist die entfernte direkte
IO-/Parsingverantwortung, nicht die Zeilenzahl. Neuer Guard verbietet ihre Rückkehr sowie UI-/Firebase-
Imports im Parser/Vertrag. Adapter besitzt eigenen Größen-/UI-Importguard. Kein vollständiger
Dependencygraph und keine Compiler-modulübergreifende Sichtbarkeitsgrenze.

Nächste Schritte: zustandsgebundene Briefing-Orchestrierung aus Home in Stateholder; typisierte
Metadaten statt vorbereiteter Metazeile; strikterer Responsevertrag nach Providerabgleich. Keine
pauschale Concurrency-/Observationmigration, solange Session-/Cancelverhalten nicht abgenommen ist.

## Verifikation

Statische Launch-/Briefinggrenzen, bestehende Shopgrenzen, Swift-/JS-Syntax, Diff und iOS-Build.
Erster Build deckte Actor-Isolation des Standardadapter-Initializers auf; mit explizitem zustandsfreiem
nonisolated init korrigiert. Finales Log:
`/tmp/skyos-iphone-20261015.QGZGEM/briefing-service-modularity-final-ios.log`.
Keine Testsuiten oder Parser-Regressionstests gemäß Betreiberentscheidung. Kompilierung beweist
keine identische Auswertung aller historischen Providerantworten. Geräte-/Funktionsabnahme offen.
Keine Installation, Cloud-/Storeveröffentlichung, Git-Push oder Commit. Arbeit auf main bleibt lokal.
