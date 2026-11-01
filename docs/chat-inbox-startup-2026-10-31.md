# Nutzerchat: schnellerer Einstieg ohne doppelte Erstabfrage

Stand: 31.10.2026, lokal auf Yotta. Betrifft Gespräche zwischen Nutzern, nicht
den KI-Verlauf. Keine Installation, kein Commit/Push oder Server-Rollout.

## Befund und Änderung

Beide Clients warteten im normalen Erstladepfad erst auf die Profil-Callable und
danach auf eine zusätzliche Inbox-Callable. Der vorhandene Echtzeitkanal fragte
dieselbe erste Liste anschließend noch einmal ab. Auf iOS konnten Profil- und
Ready-Änderungen zudem denselben Listener nacheinander neu starten.

Jetzt prüft die bestehende Profil-Callable weiterhin Konto und Serverfreigaben.
Danach liefert der vorhandene, begrenzte Echtzeitkanal die erste serverbestätigte
Inboxseite. Die zusätzliche Inbox-Callable entfällt im normalen Echtzeit-Erststart.
Die iOS-Kompatibilität ohne Liveadapter behält den bisherigen Callable-Leseweg.

Das ist eine echte Änderung der Aufrufreihenfolge, aber kein gemessener
Ende-zu-Ende-Latenznachweis. Die Profilprüfung bleibt ein Serveraufruf; dessen
Laufzeit, Netzwerk und eine reale Geräte-Ladezeit wurden hier nicht gemessen.
Keine bezahlte Warmhaltung oder versteckten Wiederholungsanfragen eingerichtet.

## Klare Ladezustände

`ready` bestätigt den Profil-Ladeschritt. `inboxLoaded` bestätigt getrennt davon
eine tatsächliche Liste. Ein noch ausstehender Snapshot ist keine leere Liste.

| Phase | Anzeige / Verhalten |
| --- | --- |
| Profil noch ungeprüft | „Chatprofil wird geprüft“; keine Freigabe privater Cachezeilen |
| Profil geprüft, erste Liste offen | „Gespräche werden verbunden“; Support bleibt erreichbar |
| Server bestätigt leere Liste | Erst jetzt „Noch keine Gespräche“ |
| Livefehler oder Verbindungsfrist | Fehler-/Verbindungsstatus, kein falscher Leerzustand; explizit „Liste laden“ möglich |

Der manuelle Rückfallweg nutzt weiterhin die metrierte Inbox-Callable samt
Account-/Serverprüfungen. Er läuft nur durch eine Nutzeraktion, nicht als neue
Polling- oder automatische Retryschleife. Ein bestehender Echtzeitkanal bleibt
bei einer normalen manuellen Listenaktualisierung erhalten.

## Lifecycle und Sicherheit

- Gleicher Gesprächs-/Statuskontext erzeugt bei wiederholten Startsignalen keinen
  weiteren Listener. Fehler, Hintergrund und Kontowechsel brechen den Kontext ab.
- iOS trennt Token, Gültigkeitsgeneration, Scope und Timeout in den SDK-freien
  `DirectChatLiveConnection` vom datenhaltenden `DirectChatStore`. Ein verspätet
  zurückgegebener Registrierungstoken wird sofort abgebrochen.
- Verschwindet die Inbox während eine Unterhaltung bereits verbunden ist, darf
  ihre Lifecycle-Instanz nicht den neuen Unterhaltungskanal stoppen. Das Stoppen
  berücksichtigt deshalb die Scopezugehörigkeit.
- Accountwechsel löschen weiterhin Profil, Nachrichten, Inbox, Entwürfe und
  neue Ladeflags. Alte Profilantworten und alte Streamereignisse dürfen den neuen
  Zustand nicht füllen. Navigation allein löscht keine Entwürfe.
- Fehlendes/gesperrtes Profil startet keine Livebeobachtung. Bei einer erneuten
  Profilprüfung werden dann vorhandene Listen-/Nachrichtendaten entfernt.
- Liveadapter, Rules, Profil-Callable, Quoten, Indexanforderungen und Querylimits
  bleiben unverändert. Insbesondere werden weiterhin nur serverbestätigte,
  nicht bloß aus dem Firestorecache stammende Snapshots veröffentlicht.
- Die vorhandene Verbindungsfrist von 15 Sekunden bleibt. Auch eine noch offene
  erste Inbox wird dabei berücksichtigt. Die UI unterscheidet fehlende Echtzeit-
  Verbindung und ausdrücklich bestätigte manuelle Listendaten.

## Verifikation und Betrieb

Vom Betreiber genehmigte lokale Prüfungen, ausschließlich Speicheradapter:

- Swift: Produktionsstore plus Produktions-Livekoordinator mit gezielten Startup-/
  Reconnectfällen. Geprüft: eine Profilabfrage, keine redundante Inboxabfrage,
  Listener-Deduplizierung, echte Leerbestätigung, manueller Rückfall, gesperrtes/
  fehlendes Profil, Scope-Stopp, synchrone Registrierungsfehler, verspätete
  Streamereignisse und A→B→A-Profilantworten/Entwurfsbereinigung.
- Android: `DirectChatCancellationTest` und `DirectChatAccountEpochTest`, insgesamt
  12 Fälle. Dazu virtueller 15-Sekunden-Timeout, fehlgeschlagener manueller
  Leseversuch mit Wiederholung sowie Accountwechsel vor dem ersten Snapshot.
- Sourceverträge bewachen Erstladepfad, bestätigten Leerzustand, deduplizierte
  Registrierung und weiter vorhandenen expliziten servergeprüften Rückfallweg.
  Kein vollständiger SDK-/Rules-/Interaktionsnachweis durch diese Sourceprüfungen.

Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`, Präfix
`chat-startup-`. Abschließende Builds und Prüfungen stehen in der Ausführungsliste.
Keine echten Nachrichten oder Livekonten für die Tests verwendet. Verbleibend:
Messung der Profil-/Snapshotlatenz auf dem iPhone und Androidgerät sowie echte
Netzwechsel-/SDK-/Lifecycleabnahme. Dieser lokale Stand benötigt eine neue
Installation beziehungsweise ein späteres Storeupdate; kein Backendrollout für
die hier vorgenommenen Clientänderungen ausgeführt.
