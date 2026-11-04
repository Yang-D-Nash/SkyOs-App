# Skydown: Verlauf, Suche und Fehler-Rückwege — 04.11.2026

## Umfang und Status

Lokaler Folgepass auf Yotta/`main`, aufbauend auf
[Chat-/KI-Motion](skydown-conversation-motion-2026-11-04.md). Keine Installation, Git-Sicherung,
Push, Store-/Serveränderung, reale Nachricht, KI-Anfrage oder Löschung ausgelöst.
Neben Präsentation wurde eine gezielte Support-Zustandsabweichung korrigiert; kein neuer
Provider, Listener oder Backendablauf eingeführt.

## Für Nutzer

- KI-/Agent-Verlauf auf beiden Plattformen lokal durchsuchbar, mit höchstens acht geladenen
  Chats pro Seite. Android erhält den zuvor fehlenden scrollbaren, tastaturgerechten Inhalt
  und einen separaten erreichbaren Fertig-Header. Aktiv markierter Chat, Umbenennen, Auswahl
  und vorhandene Löschaktionen bleiben vorhanden.
- Suche durchsucht nur die bereits geladenen Chattitel. Leerer geladener Verlauf und kein
  Suchtreffer werden ehrlich unterschieden; Guidance ist endlich und startet nicht bei jedem
  Suchzeichen neu. Seitenwechsel erzeugen keine zwei gleichzeitig bedienbaren Listen.
- Kontokontextwechsel setzt Suche, Seite und Scrollposition zurück. Gleichnamige Chats bleiben
  über ihre IDs getrennt, schrumpfende Listen lassen keine ungültige letzte Seite stehen.
- Im Nutzerchat sind „Suchtext löschen“ und „Suche schließen“ getrennt. Löschen leert nur
  Suchtext und Trefferwahl, nicht die Nachrichten oder den Suchmodus. Die Suche bleibt auf das
  geladene Nachrichtenfenster begrenzt.
- Fehlererklärungen werden nicht mehr auf drei Zeilen gekürzt. iOS zeigt den vollen Text in
  seiner scrollbaren Listenzeile. Android hält Header/Detailsaktion vor einer bis zu 160 dp
  hohen, vollständig scrollbar/selektierbaren Erklärung; der vollständige Dialogtext ist
  ebenfalls scrollbar. Das erhält die bisherigen Nachrichtenindizes und Sprungziele.
- Support-/Verlaufsrückmeldungen zeigen aktuelle Pending-/Attention-Cues statt gleichzeitig
  einen alten Fehler und den laufenden Ladevorgang. Alle Erklärungen bleiben erhalten; keine
  automatische Wiederholung und keine Zusage eines verfügbaren menschlichen Live-Supports.
- „Vorgang prüfen“ behauptet keinen fehlgeschlagenen Write: Eine Nachricht kann bereits
  bestätigt gesendet sein, obwohl das Nachladen scheitert. Die Erholungshinweise verlangen
  bewusstes Aktualisieren statt erneutes Senden einer bereits bestätigten Nachricht.
- Android-Agent-Löschen verlangt nun wie iOS eine zweite Bestätigung. Beide Android-Zugänge
  (Optionsmenü und Verlaufseditor) bereiten nur diese Bestätigung vor. Sie ist an Kontorevision
  und aktive Session gebunden und während blockierender Arbeit deaktiviert. Umbenennen schließt
  den Android-Editor nicht mehr sofort nach dem Dispatch; damit bleibt er wie auf iOS offen.

## Für Entwickler

Native Session-Browser, Zeilen und Android-Editor-/Sheetinhalt sind fokussierte Präsentations-
Leaves mit bestehenden Tokens/Controls. SDK-freie `AIConversationSessionWindow`- und
`AiConversationSessionWindow`-Policies filtern ohne Umsortierung, berechnen das Achterfenster,
klemmen ungültige Positionen und trennen Zustand über den Sessionepoch.

Swift verwendet `authManager.currentSessionIdentity`, Android die bestehende `accountRevision`
mit Bot-/Agent-Scope. `NavigationStack.id(contextKey)` bzw. `key(contextKey)` binden auch den
lokalen Such-/Seiten-/Scrollzustand an diesen Kontext. Keine bloßen Titel-/Kontonamen als Key.
Die vergleichbaren Suchbeispiele falten Groß-/Kleinschreibung, lateinische Akzente und ß; volle
Unicode-Gleichheit zwischen Foundation und Java-Normalisierung wird nicht behauptet.

Das ist **lokale Darstellungspaginierung**, keine neue Backendpaginierung. Bestehende manuelle
iOS-History-Ladeaktionen sind erhalten und als reine History-Lesevorgänge gekennzeichnet;
Android bekommt dadurch keine erfundene API-/Cursor-Parität. KI-Generierung wird durch Suche,
Seitenwechsel oder einen Lottie-Cue nicht gestartet.

### Gezielte Support-Korrektur

Der Quellreview fand: Android behielt nach einem fehlgeschlagenen Transcript-Reload seine alten
Nachrichten und `canSend`, während iOS beides verwarf. Android invalidiert jetzt bei Lese- und
Sendefehlern/Cancellation nur das noch aktuelle Ticket-/Kontofenster: Nachrichten leer,
Cursor `null`, Senden gesperrt. Generations- und Ticket-ID-Prüfung schützen neuere Ansichten
vor verspäteten Fehlern. iOS verwirft zusätzlich den bisherigen Cursor.

Die ausstehende Nachrichten-ID wird bei mehrdeutiger Sendebestätigung nicht gelöscht; nach
bewusstem Neuladen kann ein expliziter Retry dieselbe ID verwenden. Kein automatischer Retry,
keine zusätzliche Nachrichtenkopie oder Änderung der serverseitigen Autorisierung.
Bestätigte Writes bleiben von späteren Lesefehlern getrennt. Diese Clientgrenzen ersetzen
keine Rules-/Serverprüfung und bedeuten nicht, dass sämtliche Ticket-Metadaten gelöscht werden.

Neue Source-Budgets schützen Browser/Zeilen/Policies/Feedback; bestehende Limits wurden nicht
erhöht. `check_conversation_navigation.mjs` ergänzt gezielte Strukturverträge; die vollständige
gerätefreie Strecke enthält jetzt 59 statt 58 Guards. Kein Guard wurde entfernt.

## Für Owner: Kosten und Daten

Weiterhin dieselben sechs lokalen Vektorassets, 21.617 Bytes Artwork pro Plattform, gleiche
gepinnten Runtimes. Kein neues Abo, kostenpflichtiger Dienst, Export oder CDN. Keine zusätzlichen
Firestore-/Modellaufrufe durch Suche, lokale Seiten, Clear oder Motion. Bestehende manuelle
Lese-/Rename-/Delete-Aktionen behalten ihre vorhandenen Services und Kostenbedingungen.
Keine Billinganbindung oder garantierter Gesamt-Eurodeckel Bestandteil dieses Passes.

## Nachweise

- Vollständiger unsigned iOS-Debugbuild erfolgreich; bestehender AppIntents-Metadatenhinweis
  ohne Frameworkabhängigkeit bleibt nicht blockierend.
- Android-Kotlin/Ressourcen/Asset-Merge/Detekt erfolgreich, auch nach den finalen
  Delete-/Rename-UI-Korrekturen.
- **34/34 gezielte Android-JVM-Tests**, keine Fehler/Skips: Sessionfenster 5, Support-Reset/
  Wiederholung 8 (davon drei ergänzte Regressionen), Chat-Abbruch 9, Lottiepolicy 7,
  vorhandene Support-/Operationsentwurfsregeln 5. Nur Speicheradapter und virtuelle Zeit.
- Swift: fünf Sessionfenster-Testgruppen (0/8/9/17, letzte Seite, Filter, ID-Identität,
  Kontorevision A1→B2→A3); sechs Support-Speicherszenarien einschließlich bestätigter Writes
  bei Folgelesefehler, mehrdeutiger Wiederholung und Transcript-/Cursorentzug bestanden.
- Alle 59 Sourceguards, Apple-Ressourcensyntax und Diffprüfung erfolgreich. Unabhängiger
  Quellreview fand die Support- sowie Rename-/Delete-Unterschiede; lokale Korrekturen umgesetzt.

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/conversation-history/`, insbesondere
`ios-build.log`, `android-tests-build-final.log`, `source-guards-final.log`,
`session-window.log` und `support-tests/support-write-recovery.log`.

## Noch nicht abgenommen

Native Scroll-/Dialog-/Fokusreihenfolge bei Tastatur, Querformat, großer Schrift und langen
Texten; VoiceOver/TalkBack, tatsächlicher Kontrast und Framepacing. Insbesondere ist die
Android-Fehlerfläche bewusst anders gescrollt als die iOS-Listenzeile. Kein pixelgenauer
1:1-Nachweis oder vollständiger Unicode-/Firebase-/Mehrgerätebeweis.

Rename/Delete-Speicherbestätigung und Fehlerdarstellung bleiben bei den vorhandenen Stores;
keine echten Umbenennungen/Löschungen oder nativen Dialogtests durchgeführt. Die neue
Bestätigungsverdrahtung ist quellengeprüft und kompiliert, nicht als Geräteabnahme ausgegeben.
Weitere Backend-History-Parität bleibt ein separater Schritt.
