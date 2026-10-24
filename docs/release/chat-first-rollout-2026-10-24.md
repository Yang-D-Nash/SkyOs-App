# Nutzerchat: erster begrenzter Live-Rollout

24.10.2026, Abschluss und Readback ca. 23:14 Europe/Berlin.
Projekt skydown-a6add, Region us-central1, Firebase CLI 15.15.0, Node.js 22 Gen 2.

## Autorisierung

Owner hat ausdrücklich Deployment und anschließend folgende Erstfreigabe bestätigt:
500 Sendeversuche / 3.000 normale Aktionen appweit je UTC-Tag, 50 / 200 je Konto;
Nachrichten bis zur Kontolöschung, gemeinsame Historie wird dabei für beide entfernt;
Owner übernimmt Moderation, Supportkontakt skydownent@gmail.com. Kein garantierter
Eurodeckel und kein neues kostenpflichtiges Abo/Activepieces-Nachrichtenrouting.

## Tatsächlich veröffentlicht

- directChat: erfolgreich neu erstellt.
- directChatModeration: erfolgreich neu erstellt.
- directChatOperations: erfolgreich neu erstellt.
- deleteCurrentUserAccount: erfolgreich aktualisiert mit Chatbereinigung.

Deployment explizit auf diese vier Exporte begrenzt. Keine Rules-/Hosting-/Index-
Veröffentlichung, kein breiter Functionsdeploy. Reminderworker, Briefingfamilie,
KI-/Zahlungsexporte nicht als aktualisiert behaupten; deren lokale Korrekturen
bleiben gesondert zu veröffentlichen. Appstore unverändert. Aktueller iOS-Client
war auf Nash installiert und gestartet; in diesem Schritt keine erneute Installation.

Ein erster Analyseversuch scheiterte vor Erstellung/Update wegen fehlendem Import
invalidateRuntimeConfigCache im Einstieg. Import korrigiert; gesamter Functions-
Einstieg unter Demo-Kontext erfolgreich geladen, keine Function dabei aufgerufen.
Zweiter gezielter Deploy für alle vier Exporte erfolgreich abgeschlossen.
Vorherige 17 lokale + 6 Emulatorfälle, iOS-Gerätebuild und statische Guards bestanden;
das Ladesmoke zeigt zusätzlich, warum Syntaxchecks allein keine Verdrahtungsabnahme sind.

## Aktivierung

scripts/activate_owner_confirmed_chat.mjs zuerst als Dry-Run, dann mit --apply.
Atomarer Firestorecommit mit updateTime-Vorbedingung und create-only Audit:
nur Chatgates, bestätigte vier Countlimits, Chatrevision, Support-/Retention-
Metadaten und Rolloutbasis. Keine sonstigen Runtimeflags überschrieben; Lockdown
oder Schreibstopp wären ein Abbruchgrund. Snapshotwerte nicht als Kostenrechnung.

Readback 2026-10-24T21:14:33Z bestätigt:
directChatEnabled=true, directChatModerationReady=true, directChatDeletionReady=true;
dailyActions=3000, dailySendAttempts=500, perUserDailyActions=200,
perUserDailySendAttempts=50. lockdown=false unverändert. Support-/Retention-
Metadaten sind Betriebsdokumentation; sie ersetzen keine vollständige Rechtsabnahme.

## Erreichbarkeitscheck und Grenzen

Unauthentifizierter POST action=profile an directChat liefert HTTP 401 UNAUTHENTICATED,
nicht mehr 404. Keine Nachrichten erstellt, keine Profile angelegt, keine echte
Kontolöschung oder Moderationsentscheidung für diesen Check. Anmeldung/App Check
werden nicht umgangen. Vollständige echte Zwei-Konten-Geräteprüfung steht aus.

Bitte im installierten iOS-Client Chats neu laden, bei Bedarf eigene Sitzung/Claims
aktualisieren; dann Chatprofil anlegen und mit einem zweiten freiwilligen Konto
Kontaktanfrage → annehmen → Nachricht → blockieren prüfen. Kein automatisches
Anschreiben realer Nutzer. Android-Nutzerchat und Android-Owneransicht fehlen weiter.

## Betrieb und Rücknahme

Owner: Chat → Flagge → Chatbetrieb & Tageslimits. Pausieren schaltet ausschließlich
neue Chataktionen ab (Runtimecache bis 15 Sekunden), löscht keine Nachrichten und
deaktiviert nicht den Moderations-/Kontolöschdienst. Rücknahme einer pausierten
Freigabe ist nicht als generischer Wiederfreigabebutton implementiert.
Aktivierungsskript nicht als unkontrollierten Enable-Schalter wiederverwenden.

Tatsächliches aktuelles Billing bleibt offen; vorhandener Snapshot stammt aus April.
Countlimits begrenzen nicht abgewiesene Anfragen/Retry-/Speicherkosten vollständig.
Auditaufbewahrung und Entsperr-/Beschwerdeprozess weiterentwickeln; keine pauschale
Sicherheits-, Ende-zu-Ende-Verschlüsselungs- oder Verlustfreiheitszusage.
