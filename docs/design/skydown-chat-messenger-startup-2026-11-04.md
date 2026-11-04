# Nutzerchat: vertrauter Messenger und verlässlicher Einstieg

04.11.2026, lokaler `main`-Arbeitsstand auf Yotta. Auf Rückmeldung nach der
Rive-Geräteinstallation umgesetzt; **diese nachfolgenden Chatänderungen sind noch
nicht installiert**. Keine Pushs, Server-/Rules-/Storeänderungen oder neuen Abos.
Der akzeptierte Rive-/Home-Stand bleibt in diesem Durchgang unverändert.

## Für Nutzer

- Chats öffnen mit Suche und tatsächlichen Gesprächen, nicht mit zusätzlicher
  Werbeüberschrift, Supportmenü und Erklärblöcken vor der Liste. Aktive Gespräche
  zuerst; eingehende/gesendete Anfragen und blockierte Kontakte bleiben erreichbar.
- Ein Infozugang enthält eigenen Chatnamen/Teilen, FAQ, Support, berechtigte
  Verwaltungsziele und Datenschutzhinweise. Auch aus einem Gespräch erreichbar.
- Kompakte links/rechts ausgerichtete Nachrichtenblasen mit lokaler Uhrzeit und
  einem Haken bei eigenen, serverbestätigten Nachrichten. Dieser Haken bedeutet
  ausdrücklich **nicht zugestellt oder gelesen**. Keine erfundenen Vorschauen,
  Kontaktfotos, Ungelesenzahlen, Tipp- oder Onlineanzeigen.
- Kopieren/Teilen über langes Drücken bzw. assistive Aktionen statt eines
  44-/48-Punkte-Menüknopfs unter jeder Nachricht. Schlanke Eingabe mit 48-Punkte-
  Sendebutton; Hinweise nur während tatsächlicher Arbeit oder bei Textgrenzen.
- Gesunde Verbindung benötigt keinen dauerhaften Statusstreifen. Erstladen,
  Wiederverbinden und Fehler behalten unterscheidbare, erreichbare Zustände.

Bei erneuter Öffnung innerhalb derselben geladenen Anmeldung steht der letzte
RAM-Stand zur Verfügung; die Verbindung wird separat wiederhergestellt. Das ist
kein dauerhaft gespeicherter Offlineverlauf. Ein Appneustart, Kontowechsel oder
neuer Login beginnt bewusst ohne diesen privaten RAM-Zustand.

## Bestätigte Ursachen und technische Korrekturen

### iOS

1. **Listener-Reihenfolgerace:** `onAppear` konnte vor `task → open` einen Scope
   reservieren, aber wegen fehlender `selectedID` keinen Nachrichtenlistener
   installieren. Die spätere Deduplizierung verwechselte diesen Scope mit einer
   fertigen Verbindung. Die Auswahl muss jetzt vor dem Reservieren passen;
   `open` setzt sie und verbindet anschließend explizit.
2. **Doppelte Erstseite:** Der Gesprächseinstieg lud zusätzlich zur Livequery eine
   Callable-Nachrichtenseite und blockierte dafür den allgemeinen Busy-Zustand.
   Mit Liveadapter liefert nur dessen erste autorisierte Seite den Erstverlauf.
   Bewusstes Aktualisieren und ältere Seiten bleiben separate Callable-Aktionen;
   der injizierbare Nicht-Live-Fallback bleibt erhalten.
3. **Verlorener Arbeitsbereich:** Jeder neue Sheet-Einstieg erzeugte zuvor einen
   neuen Store samt Profilabfrage. `DirectChatWorkspace` hält jetzt genau einen
   Store für UID plus Login-Epoch. Haupt- und Benachrichtigungseinstieg verwenden
   denselben Besitzer. Die Factory arbeitet erst beim tatsächlichen Öffnen.
4. **Kontosicherheit:** `AuthManager.sessionIdentityChanges` sendet die zusammengehörige
   UID/Epoch nach `didSet`, nicht aus einem `Published`-willSet mit alter Epoch.
   Der Workspace sperrt aktuelle und synchrone Übergangsleser; veraltete Ansichten
   können ihn nicht zurückbinden. Ersetzte Stores werden dauerhaft `retire`d:
   Auch erst später gestartete alte UI-Tasks dürfen keine neue Auth-Epoch nutzen.
5. **Falscher Kontaktkontext:** Timeline, Suche und Eingabe sind zusätzlich an
   `selectedID == original.id` gebunden. Ein zurückgehaltener X-Verlauf darf vor
   der Auswahl von Y nicht unter dem Namen von Y erscheinen.

### Android

- Ebenfalls keine zweite Callable-Erstseite bei Öffnen oder Annahme. Erneutes
  Antippen desselben Gesprächs erhält seinen bereits deduplizierten Listener.
- Ein Activity-besessener `DirectChatWorkspaceViewModel` hält genau einen
  untergeordneten ViewModelStore für UID plus Sessiongeneration, kein wachsendes
  Konto→ViewModel-Verzeichnis. Alte Routen dürfen weder neu binden noch alte
  Modelle auslesen; Logout/Generationswechsel entsorgt den alten Scope.
- Haupt- und Benachrichtigungseinstieg teilen den Besitzer. Sichtbare Oberflächen
  melden getrennte Ownershiptokens: Das Schließen einer Benachrichtigungsansicht
  beendet nicht die Verbindung eines noch sichtbaren Hauptchats. Letzte verborgene
  Oberfläche beendet weiterhin die Beobachtung.

Beide Adapter behalten ihre bisherigen Querygrenzen von 30 Inboxeinträgen und
40 Nachrichten, Auth-/Epochprüfungen, Cachefilter und serverbesessenen Schreibwege.
Keine Diskcache-Ausgabe als frische Serverberechtigung, neuen Vorabloads,
Hintergrundpoller, Modellaufrufe oder kostenpflichtig warm gehaltenen Instanzen.

Firebase dokumentiert, dass der Listener selbst den Anfangszustand liefert und
dieser zunächst aus dem Cache stammen kann. Deshalb entfällt hier nur die
doppelte Callable-Erstseite; der vorhandene Filter für eine autorisierte
Serverantwort bleibt bestehen. [Firebase: Echtzeitlistener und Anfangszustand](https://firebase.google.com/docs/firestore/query-data/listen).

## Tatsächliche lokale Nachweise

Alle Belege unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/chat-startup/`.

| Nachweis | Ergebnis / Grenze |
| --- | --- |
| `chat-reconnect-state-final.log` | Produktions-Swiftstore mit Speicherports: beide Öffnungsreihenfolgen, null Callable-Erstnachrichtenreads, gleicher Login, manuelle/ältere Seiten, veraltete Antworten und dauerhaft gesperrte alte Stores bestanden |
| `workspace-tests-final.log` | Produktions-Workspace: Lazy-Factory, Wiederöffnung, UID-/Epoch-/Logoutwechsel, A→B→A, synchrone Combine-Übergänge, reentrante Factory, verspätete Profilantwort und alter Entwurf bestanden |
| `android-verified.log` | Debug- und Release-Kotlin kompilieren; **21/21** gezielte JVM-Fälle ohne Fehler oder Skips: Cancellation14, Workspace4, AccountEpoch3 |
| `ios-build.log` | Vollständiger unsigned iOS-Debugbuild `BUILD SUCCEEDED`; kein Start oder Installieren einer App |
| `source-checks.log` | 60 lokale Quellguards und Apple-Ressourcensyntax bestanden; Regeln für neue Besitz-/UIgrenzen ergänzt, keine bestehenden Zeilenlimits erhöht |
| `git diff --check` | Erfolgreich; keine Commit-/Pushoperation |

Ein erster Android-Aufruf fand wegen fehlendem `ANDROID_HOME` kein SDK; ein
anschließender Compile fand das nicht verfügbare Symbol `InfoOutline`. Beide
Zwischenfehler sind behoben bzw. mit dem bestehenden SDK und vorhandenen
`Info`-Symbol erneut geprüft. Ihre Logs bleiben erhalten, der Erfolgsnachweis
ist ausschließlich `android-verified.log`. Der iOS-AppIntents-Metadatenhinweis
ist nicht-blockierend und keine neue AppIntents-Funktion.

## Was ausdrücklich noch nicht bewiesen oder umgesetzt ist

- Keine gemessene Startzeit auf dem Gerät, native Pixelparität, Longpress-/Scroll-/
  Tastatur-/TalkBack-/VoiceOver-/Energieabnahme oder reale Mehrgeräteprüfung.
- Der **erste** Profileinstieg benötigt weiterhin eine echte Callable-/App-Check-
  Antwort und eine autorisierte Listenerseite. Ein Backend-Kaltstart oder eine
  langsame Verbindung ist dadurch nicht als behoben nachgewiesen. Keine erfundene
  Ladezeit, Prozentanzeige oder pauschale „sofort geladen“-Zusage.
- Livefehler bleiben fail-closed; eine künftige differenzierte Offline-/Transient-
  Darstellung benötigt eigene typisierte Fehler und eine geprüfte Cachepolicy.
- Beim Gesprächswechsel kann der Inboxlistener weiterhin mit umgebaut werden;
  eine weitergehende unabhängige Inbox-/Nachrichten-Lebensdauer ist separat offen.
- Keine neue persistente Offline-Sendewarteschlange, Gruppen-, Zustell-/Lesebelege
  oder Ende-zu-Ende-Verschlüsselung. Vorhandene Server-/Pushfreigaben nicht neu geprüft.
- Keine gesamte-App-/Cloudtitel-/Backend-CI-Abnahme. Die bekannte unverdrahtete
  Android-Cloudtitelpipeline und ihr Detektbefund gehören nicht zu diesem Chatpass.
