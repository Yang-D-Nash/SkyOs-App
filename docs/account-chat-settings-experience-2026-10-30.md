# Chat, Profil und Einstellungen: gemeinsamer Erlebnispass

Stand: 30.10.2026. Nur lokale Quellen und Builds auf Yotta. Neuer als die zuletzt auf Nash installierte Fassung; keine Installation, kein Commit/Push und kein Cloud-/Store-Rollout in diesem Arbeitsschritt.

## Für Nutzer

- Chat: Gemeinsame Markenbühne beim leeren Postfach; bei vorhandenen Chats nur eine kompakte Überschrift, damit Gespräche erreichbar bleiben. FAQ und Support sind unter „Hilfe & Support“ aufklappbar. Die bestehenden Suche-, Anfrage-, Blockier- und Versandabläufe bleiben erhalten.
- Gesprächszeilen verwenden Symbole für den tatsächlichen Anfrage-/Blockier-/Entwurfszustand, nicht für erfundene Onlineaktivität oder Lesebestätigungen. Das Eingabefeld ist weicher gerundet; iOS zeigt einen dezenten Fokuswechsel. Vorhandene Längenbegrenzung und tatsächlicher Sendezustand bleiben maßgeblich. Der Entwurf bleibt während des Sendens bearbeitbar.
- Profil: Identität und Foto bilden die Bühne. Bearbeiten, Profilbild und Galerie folgen darunter in einer eigenen beschrifteten Aktionsfläche statt über Name und Kontoinformationen zu schweben. Bild-/Linkaktionen sind nachgeordnet; Entfernen bleibt eine separate destruktive Aktion. „Bearbeitung schließen“ behauptet keinen Speichervorgang.
- Textplatten hinter Namen, Rollen, Plan und Social-Links stabilisieren die Lesbarkeit auf hellen Fotos. Android behält die Initiale unter einem ladenden/fehlgeschlagenen Avatarbild; das ersetzt keinen echten Artist- oder Profilnamen.
- Einstellungen: Gemeinsame Marken-Kopfkarte mit angemeldetem Namen beziehungsweise neutralem Gasttitel, tatsächlichem Erscheinungsmodus und vorhandenem Owner-Zugang. Deckende Navigationskarten unterscheiden Auswahl und Hintergrund. „Angemeldet“ ist keine Zahlungs- oder Verifizierungszusage.

## Für Owner

Keine Änderung an Rollen, Supportzuständigkeiten, Kontingenten, Kostenlimits, Abos, Benachrichtigungsfreigaben oder Firebase-Regeln. Sichtbare Badges vergeben keine Rechte. Support-/Moderationsziele verwenden weiterhin die bisherigen Rollenprüfungen und Navigationspfade. Weder neue Nachrichten noch Uploads, Käufe oder Modellaufrufe wurden ausgelöst. Bestehende Profilbilder können beim späteren Öffnen weiterhin normale Bild-/Transferkosten verursachen.

## Für Entwickler

- Neue kleine Präsentationskomponenten: `ProfileHeaderActions`, `DirectChatInboxHeader` und `DirectChatSupportLinks` auf beiden Plattformen; Android `SettingsHeroCard` ergänzt die vorhandene iOS-Komponente. Callback- und Zustandseingaben statt neuer SDK-Zugriffe.
- Gemeinsame Bühnen-, Aktions-, Radien- und Farbtokens werden wiederverwendet. Deckende Leseebenen bleiben getrennt von der atmosphärischen Markenebene. Keine neuen Assets, Frameworks, Timer oder endlosen Animationen. Neue Fokus-/Aufklappwechsel respektieren die Einstellung für reduzierte Bewegung.
- Profilaktionen sind bei bestehenden Speicher-/Uploadzuständen gesperrt. Bestehende Speichern-/Senden-/Löschlogik bleibt im ViewModel/Store. Rootgrößen nicht angehoben; der iOS-Profilroot wurde durch Auslagerung verkleinert. Androids alte private `ProfileHeroFab` entfernt.
- `scripts/check_account_experience_boundaries.mjs` ergänzt den lokalen statischen Qualitätslauf: begrenzte SDK-freie Blätter, benannte Aktionsverfügbarkeit, Kontrastplatten, gemeinsame Settings-Bühnen, kompakter Eingang und Composergrenzen. Diese Text-/Quellverträge sind keine Interaktions- oder Sicherheitsprüfung.

## Nachweise und offene Abnahme

Erfolgreich: iOS-Debugbuild; Android-Debugkompilation und Detekt (14 Aufgaben, 15 Sekunden); gesamter lokaler statischer Qualitätslauf und `git diff --check`. Keine funktionalen Tests oder Geräte-/Emulatorabnahme. Android-Lauf ohne Compilerwarnung in diesem Protokoll; iOS meldet weiterhin den bekannten generischen DVTiPhonePlaceholder-Hinweis zur Betriebssystemversion. Keine projektweite Warnungsfreiheit behauptet.

Protokolle auf SSD unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/`: `account-chat-settings-ios.log`, `account-chat-settings-android.log`, `account-chat-settings-static.log`.

Offen: gerenderter Hell-/Dunkelvergleich, große Schrift und lange Namen, Tastatur-/Fokusführung, VoiceOver/TalkBack, Fotoüberlagerungen, alle Speicher-/Upload-/Sende-/Fehlerpfade und reales Bewegungs-/Leistungsverhalten. Die Plattformen teilen nun die Gestaltungsabsicht; vollständige Pixel-, Navigations- oder Funktionsparität ist damit nicht nachgewiesen. Bestehende native Support-/Owner-Navigationsunterschiede bleiben zu prüfen. Neue Profil-/Settings-Texte haben Deutsch/Englisch; weitere Sprachen und bestehende deutschsprachige Chattexte sind nicht vollständig lokalisiert. Keine vollständige Modernisierung der gesamten App behauptet.
