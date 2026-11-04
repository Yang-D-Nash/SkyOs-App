# Bestellflow: lokaler Abschlussprüfpass

Stand 05.11.2026, main-WIP bei 4e619d36. Keine Installation, Push, Liveänderung oder Zahlung.
Dies ist keine vollständige Geräte-/Provider-End-to-End-Abnahme und keine Releasefreigabe.

## Prüfrahmen und Ergebnis

Quellprüfung beider Cart-ViewModels und ihrer Direkt-/Hosted-Adapter: Auswahl/Review,
gesicherter Start, Antwort, Timeout, Wiederaufnahme, Redirect, serverseitige Verifikation,
Rückholen/Freigabe und Bestellübersicht. Bestehende lokale Wert-/Zustandstests ergänzt
beziehungsweise erneut ausgeführt. Zahlungsstatus bleibt servergeführt; Redirect oder
Direktbestellquittung ist keine Zahlungsbestätigung. POD-Abwicklung bleibt manuell.

Zwei konkrete Lücken dieses Passes sind behoben:

1. Der normale Direktstart nahm vor dem Warenkorbleeren jede nichtleere Orderreferenz an;
   erst die spätere Journalfreigabe prüfte deren Zuordnung. Beide Adapter prüfen jetzt
   ursprünglichen geschützten Intent und deterministische Owner-/Request-Orderreferenz
   bereits vor der Rückgabe an das Cart-ViewModel. Die SDK-freie Journalpolicy prüft
   übereinstimmende, nichtleere Quittung und unveränderten gespeicherten Intent, ohne
   ihn zu löschen. Android prüft zusätzlich Coroutine-Abbruch nach der Antwort und
   vor dem ViewModelabschluss, iOS Task-Abbruch im Adapter. Bei Fehler bleibt die Anfrage.
2. Die iOS-Bestellliste besaß keinen eigenen Session-/Requestschutz. Sie bindet sich
   jetzt beim Ansichtsstart an die vorhandene AuthManager-Sitzung, beendet alte Listener,
   leert alte Daten bei Sitzungswechsel/Logout und verwirft alte Erfolge und Fehler auch
   bei A→B→A oder wiederholtem Refresh. Der Transport prüft zusätzlich die aktuelle UID.
   Android hatte bereits Listener-/Kontextgeneration und Konto-/Ownerrollenprüfungen.

Keine zusätzlichen Listener für Recovery, keine neuen Endpoints, keine Preis-/Zahlungs-
autorität auf dem Client. Keine Änderungen an echten Bestellungen oder Finanzdaten.

## Lokale Belege

Verzeichnis: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-05/order-flow-final/`.

- Android: 29 JVMtests, null Fehler; DirectOrderJournal einschließlich falscher/leerer
  Quittung, ersetztem/fehlendem Intent; Admission, Review, Mutationen, Checkout-Commit,
  Recovery-Abbruch/Generation und Returnlinks. Debug/Release Kotlin kompiliert, offline.
- Swift: 24 tatsächliche Auswahl-/Admissionprüfungen; Checkout-Recovery-Wertgrenzen
  88 Assertions und tatsächlicher Resume-/Recordstore mit Speicherports 275 Assertions.
- Swift-Journal: tatsächliche Policy mit simuliertem serialisiertem Speicher; ergänzt
  richtige/falsche/leere Quittung, ersetzten und fehlenden Intent. Keine Keychain-Tests.
- Tatsächliches iOS OrderViewModel mit kompilierten Testports: Refresh, A→B→A, alte
  Erfolge/Fehler, Logout und Listenerbeendigung. Kein SDK oder nativer UIklick.
- 20 Node-Tests: Direktrequestpolicy, Handler und Cleanup, Checkout-Closure und
  manuelle Versand-/Statuspolicy. Speicheradapter, keine Firestore-Emulatorkonkurrenz.
- Vollständiger unsigned iOS-Debugbuild; Quellguards/Ressourcenprüfung und Diffprüfung.
  Quellguards belegen Verdrahtung, ersetzen keine Runtime-/Sicherheitsprüfung.

Der erste Android-Shellaufruf scheiterte an einem falschen Cachepfad, der zweite am
fehlenden SDKpfad. Anschließend bestehender SSD-Gradlestarter und vorhandenes Android-SDK
verwendet; nichts installiert oder kostenpflichtig aktiviert. Abschließender Lauf grün.

## Noch ausdrücklich offen vor Release

- Native Klick-/Tastatur-/Screenreaderprüfung, echter Prozessabbruch/Neustart und
  Keychain-/Keystorefehler; vollständige ViewModelketten mit tatsächlichem SDK.
- Provider-Testmodus/Webhooks und echte Firestore-Transaktionskonkurrenz separat;
  keine echten Zahlungen oder Provideraufrufe in diesem Pass.
- Altclientmigration für verpflichtende Vorgangs-ID und kontrollierter Server-/Clientrollout.
- Recovery-Text ist zunächst deutsch; vollständige weitere Lokalisierung nicht behauptet.

Die lokale Bestellflowprüfung ist damit verbessert, nicht die gesamte App als 1:1,
fehlerfrei oder weltweit veröffentlichungsfertig zertifiziert. Vorhandenes unrelated WIP
bleibt erhalten; keine pauschale Code-/Datenlöschung oder Git-Bereinigung.
