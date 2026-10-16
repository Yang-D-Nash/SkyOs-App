# Home-Komponenten und sichere Formularrückmeldung

## Struktur

HomeView enthält nun primär Navigation, Screen-Komposition, Bindings und Weiterleitung von Aktionen (rund 600 statt 1.900 Zeilen vor diesem Schritt). Acht fokussierte UI-Dateien trennen Produktivitätsübersicht, Zeilen, kleine Bedienelemente, Owner-Briefing, Mediensektionen, Vollbildvideo und die Erfassungs-/Verwaltungssheets. Interne Helfer der Verwaltung bleiben dateiprivat. Ein unreferenzierter Video-Navigationstarget wurde entfernt.

Die neuen Komponenten behalten die bisherigen Daten-/Callback-Verträge. Es wurden keine Firebase-Zugriffe oder neue Frameworks in sie eingeführt. Medienwiedergabe bleibt native AVKit-Verantwortung im Vollbildbaustein. Noch bestehende HomeViewModel-Abhängigkeiten sind ausdrücklich kein bereits abgeschlossenes Domain-Modell-Refactoring.

## Formularverhalten

HomeProductivityMutationStore verwaltet pro Sheet genau eine laufende Mutation und deren Fehler. Persistenz und Kontoprüfung bleiben im aufrufenden Feature. Erstellen schließt erst nach erfolgreichem Callback; Umbenennen behält bei Fehler den Entwurf und Editiermodus. Fehler beim Löschen werden nicht mehr mit try? unterdrückt. Während einer Mutation sind Eingaben, Done und interaktives Schließen gesperrt; ein Fortschrittshinweis ist sichtbar. Die Callback-Grenze garantiert keine serverseitige Idempotenz oder Rücknahme einer bereits ausgeführten Operation.

Fehler-/Fortschrittstitel sind für Deutsch und Englisch lokalisiert. Für weitere Sprachen gilt der vorhandene Fallbackmechanismus.

## Statische Sicherung und Grenzen

Verifiziert: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/home-components-verified-ios.log`, BUILD SUCCEEDED). Alle vier vorhandenen Boundaryguards (Shop, AI, Android-Fulfillment und Launch/Home/Briefing), Git-Whitespaceprüfung und Deutsch-/Englisch-Stringdateiprüfung erfolgreich. Aktueller Home-Einstieg: 592 Zeilen. Die CI-Konfiguration wurde lokal geändert, nicht auf GitHub ausgeführt.

Launch-/Briefing-Boundaryguard umfasst die neuen Home-Bausteine mit verantwortungsspezifischen Zeilenbudgets, SDK-Grenzen und Schutz gegen erneut verschluckte Formularfehler. Die bestehende Code-Hygiene-CI führt ihn nun zusätzlich aus. Das ist Textinspektion, keine vollständige Abhängigkeitsanalyse und kein Verhaltenstest.

Funktional offen: Speichern/Löschen bei Netzwerk- und Berechtigungsfehlern, schnelle Mehrfacheingaben, Kontowechsel, große Schrift sowie Medien-/Navigationsregression auf dem Gerät. Keine Test-Suite, Installation, Cloud-Änderung, kein Commit/Push in diesem Schritt. Weitere Settings-/Musik-/Video-Großdateien bleiben schrittweise zu bearbeiten.
