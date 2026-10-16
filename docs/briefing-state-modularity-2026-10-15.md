# Home-Briefing: Zustandsmodul

## Umsetzung

- `HomeFounderBriefingStore` besitzt Ladezustand, Request-Token, Ergebnisdarstellung und Fehlermeldungen auf dem MainActor.
- Der injizierte `FounderBriefingServing`-Vertrag bleibt der einzige Transportzugang. Der Store initialisiert keinen Firebase-SDK.
- Home besitzt den Store über StateObject, bindet Sheet/Alert/Feedback und reicht die Aktion mit aktuellem Sitzungskontext weiter.
- Konto- und Ownerwechsel invalidieren den lokalen Zustand. Vor Retry und Ergebnisübernahme werden Request-Token und aktueller Sitzungskontext erneut geprüft. Ein älterer Request darf den Ladezustand eines neueren Requests nicht zurücksetzen.
- Claims-Aktualisierung erlaubt weiterhin genau einen erneuten Aufruf mit derselben Request-ID. Das ist kein Nachweis serverseitiger Idempotenz und keine Zusage, dass ein bereits laufender Workflow abgebrochen wird.
- Statischer Boundaryguard umfasst den Store und verhindert Claims-/Transport-Orchestrierung im Home-Screen.

## Grenzen und Abnahme

Verifikation: iOS-Debug-Build für generisches iOS-Gerät erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/briefing-store-ios.log`, BUILD SUCCEEDED). Launch-/Briefing- und Shop-Boundaryguards sowie Git-Whitespaceprüfung erfolgreich. Änderungen lokal auf `main`, kein Commit/Push in diesem Arbeitsschritt.

Keine Workflow-Ausführung, keine Test-Suite, keine Installation und kein Cloud-Rollout. Sitzungswechsel während Laden/Claims-Retry, leere Antworten, Fehler und private/teambezogene Ausgabe bleiben funktional durch den Betreiber abzunehmen. Weitere große Screens sind nicht durch diese Extraktion modularisiert.
