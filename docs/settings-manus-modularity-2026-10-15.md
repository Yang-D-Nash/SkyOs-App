# Settings: Manus-Key-Validierung

## Schnitt und Zuständigkeit

- SDK-freier Vertrag `ManusKeyValidating` und typisierte Antwort/Status/Feedback unter Models/Settings.
- `FirebaseManusKeyValidator` besitzt den bestehenden us-central1-Callable validateManusApiKey. Fehlender Bool-Antwortwert ist ein Transport-/Formatfehler, kein bestätigter ungültiger Key. Provider-Freitext wird bewusst nicht in den Client übernommen.
- `ManusKeyValidationStore` besitzt Prüfzustand, Request-Token und die lokalisierten Rückmeldungen. Keine Firebase-/SwiftUI-Abhängigkeit; Validator ist injizierbar.
- Settings bindet den Store, delegiert die Aktion und stellt den aktuellen Konto-/Schlüsselkontext bereit. FirebaseFunctions-Import und direkter Callable-Aufruf sind aus der View entfernt.

## Lebenszyklus und Datenschutz

Vor dem Start sowie vor Ergebnis-/Fehlerübernahme wird der Sitzungskontext geprüft. Der Store akzeptiert nur eine lokale Prüfung gleichzeitig. Konto-/Draftwechsel, Entfernen des Keys und Verlassen der Settings invalidieren die lokale Anfrage; eine verspätete Antwort darf keinen neuen Zustand oder Toast überschreiben. Der inaktive Store nimmt keine nachträglich eingeplanten Prüfungen an. Das ist kein serverseitiger Request-Abbruch oder Konto-Autoritätsnachweis; Auth/AppCheck und der Callable bleiben serverseitig verantwortlich.

Der Key wird nicht als Published-Zustand oder Antwortmodell gespeichert. Er bleibt für den Request in dessen Task/Transport notwendig. Vorhandene Keychain-Speicherung und BYOS-Speichern/Löschen wurden nicht neu implementiert. Provider-Messages und rohe Netzwerkfehler werden bei der Validierung nicht angezeigt, um möglicherweise enthaltene Zugangsdaten nicht in UI/Toast zu übernehmen. Erfolg besagt nur, dass der Validierungsdienst den Key akzeptiert hat; kein Nachweis eines erfolgreichen Agent-Runs, Providerbudgets oder genereller Sicherheit.

## Grenzen

Verifikation: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/settings-manus-final-ios.log`, BUILD SUCCEEDED). Alle fünf statischen Boundaryguards, Git-Whitespaceprüfung sowie Deutsch-/Englisch-Stringdateiprüfung erfolgreich. Kein Android-Build für diese iOS-seitige Änderung.

Keine echte Key-Validierung, kein Workflow-/Agent-Lauf, keine Test-Suite, Geräteinstallation oder Cloud-Änderung. Die serverseitige Antwort und Fehler-/Abmelde-/Keywechselabläufe müssen noch funktional abgenommen werden. Der restliche Settings-Zustand bleibt Migrationsarbeit. Änderungen lokal auf main; kein Commit/Push.

Der bestehende Settings-Boundaryguard prüft zusätzlich Vertrag/Store/Adapter und verhindert die Rückkehr direkter Callable-Aufrufe in SettingsView. Er ist eine gezielte Textprüfung, keine vollständige Sicherheits- oder Abhängigkeitsanalyse.
