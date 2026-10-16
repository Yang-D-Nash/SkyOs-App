# Settings: fokussierte Präsentationsmodule

## Umfang

Sieben UI-Module wurden aus SettingsView gelöst: SettingsInputFields, SettingsProfileEditorCard, SettingsHeroCard, OwnerCommandCenterCard, SettingsSurfaceComponents, SettingsStatusComponents und SettingsAdminWorkspaceNavigation. Sie erhalten Werte, Bindings und Aktionen statt neue globale Store-/Firebase-Zugriffe einzuführen. Dateilokale Feld-/Button-Helfer bleiben privat. Der neue SettingsFormInputField ist vom bestehenden privaten Membership-Eingabefeld namens SettingsInputField getrennt.

SettingsView sank von 7.867 auf 6.777 Zeilen. Das ist ein erster gezielter Präsentationsschnitt, keine abgeschlossene Modularisierung: Die umfangreiche bestehende Zustands-, Verwaltungs- und Datenlogik bleibt weitere Migrationsarbeit. Kein neues Framework und keine Änderung an Zahlungs-/Rollenautorität.

## Konkrete UX-Korrekturen

- SettingsBadge ist ohne Callback eine passive Statusanzeige, ohne Pfeil/Button-/Haptik-Semantik. Ein ausdrücklich übergebener Callback bleibt ein echter Button mit Mindest-Touchhöhe.
- Eingabefelder, SecureField und TextEditor besitzen sprechende Accessibility-Labels. Versteckte Schalterlabels werden durch Titel und Hinweis ersetzt. SecureField deaktiviert Autokorrektur.
- Profilfeldtitel/-platzhalter sind Deutsch/Englisch lokalisiert; WhatsApp nutzt die Telefontastatur. Während eines laufenden Speicherns sind die Profilfelder ebenfalls gesperrt.
- Owner-Kommandopaare stehen bei Accessibility-Schriftgrößen untereinander; deren Details werden dann nicht auf zwei Zeilen begrenzt.
- Erscheinungsauswahl und Admin-Navigationsauswahl melden den ausgewählten Zustand. Admin-Chips/-Sidebar haben mindestens die bestehende Designsystem-Touchhöhe.
- Inline-Statusdetails können umbrechen, statt auf eine Zeile abgeschnitten zu werden.

## Sicherung und Grenzen

Verifikation: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/settings-components-verified-ios.log`, BUILD SUCCEEDED). Alle fünf statischen Boundaryguards (Settings, Home/Launch/Briefing, Shop, AI, Android-Fulfillment), JS-Syntaxprüfung des neuen Guards, Git-Whitespaceprüfung sowie Deutsch-/Englisch-Stringdateiprüfung erfolgreich. Kein Android-Build für diese ausschließlich iOS-seitige Änderung.

check_settings_boundaries.mjs prüft Zeilenbudgets und verhindert Infrastruktur-/Singletonzugriffe in den extrahierten UI-Dateien. Für die noch große Hauptdatei gilt nur eine explizite Obergrenze von 6.800 Zeilen, keine Behauptung sauberer Layertrennung. Die bestehende Code-Hygiene-CI ist um diesen Guard ergänzt; der GitHub-Lauf wurde hier nicht ausgelöst.

Funktional offen: VoiceOver-Fokus/-Ansagen, große Schrift, Profil speichern bei Fehler/Kontowechsel und sämtliche Settings-/Admin-Navigationswege auf dem Gerät. Keine automatisierte Test-Suite, keine Installation, kein Cloud-Rollout und kein Commit/Push in diesem Schritt. Änderungen lokal auf main.
