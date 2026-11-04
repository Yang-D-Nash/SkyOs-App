# Gesicherte Direktbestellung sichtbar fortsetzen

Stand: 05.11.2026. Lokale native Umsetzung, keine Veröffentlichung.

## Für Nutzer

Im Warenkorb erscheint auf Android und iOS eine eigene Karte „Gesicherte Bestellanfrage“.
Sie lädt zunächst nur den geschützten Geräteeintrag, keine Serverdaten. Angezeigt werden
ursprüngliche Artikel/Mengen sowie vorhandene gesicherte Kontakt-/Adress-/Zahlartangaben.
Das ist die ursprüngliche Anfrage, keine aktuelle Preis- oder Zahlungsbestätigung.

Die Karte bietet bewusst unterschiedliche Wege:

- Gesicherte Anfrage fortsetzen: erst nach ausdrücklicher Bestätigung. Falls sie serverseitig
  noch nicht angenommen war, kann dabei die ursprüngliche Bestellung angelegt werden.
- Sicherung erneut laden: lokales erneutes Lesen, keine neue Bestellanfrage.
- Bestellungen ansehen: vorhandener Orders-Weg zur Kontrolle, statt nur einer Sperrmeldung.

Es wird die gespeicherte Vorgangs-ID mit dem unveränderten gespeicherten Inhalt gesendet,
nicht eine aus den aktuellen Formularfeldern zusammengestellte neue Bestellung. Der Dialog
weist darauf hin, dass zwischenzeitliche Formularänderungen nicht die alte Anfrage ändern.

Eine normale neue Direkt- oder Hosted-Bestellung ist bei bekanntem ungeklärtem Direktvorgang
gesperrt. Die Auswahl wird nicht automatisch überschrieben: Nur ein leerer Warenkorb oder
dieselbe ursprüngliche Produkt-/Varianten-/Größen-/Farb-/Mengenidentität darf abgeschlossen
werden. Bei anderer Auswahl bleibt beides geschützt; der Hinweis verweist zu Bestellungen
oder Support. Es gibt in diesem Pass kein stilles Verwerfen oder automatisches Repricing.

Fehlerhafte/unlesbare Sicherung, Timeout und nicht eindeutig abgeschlossener Vorgang haben
einen sichtbaren Hinweis. Sie erzeugen keine neue ID. Eine erfolgreiche Zuordnung ist keine
Zahlungsbestätigung. Neue UI-Copy ist zunächst deutsch; vollständige weitere Sprachfassungen
dieser Karte sind nicht als abgeschlossen behauptet.

## Für Entwicklung

`DirectOrderRecoveryClient` auf beiden Seiten ist der schmale Geräte-/Transportadapter.
Er liest den bestehenden Keychain-/No-Backup-Journaleintrag und sendet erst bei ausdrücklich
bestätigter Wiederaufnahme an den vorhandenen `submitMerchOrder`-Handler. Keine neuen
Endpoints, Listener, Timer, Abos oder Animationen. iOS verwendet auch hier den etablierten
callbackbasierten `invokeCallable`-Wrapper mit bestehender App-Check-Erholung, nicht den
bekanntermaßen problematischen direkten async Firebase-Wrapper.

Die iOS-Auswahl-/Payloadprüfung ist in `DirectOrderRecoverySelection` SDK-frei extrahiert:
gebundene Geräteinhaltstruktur, 1–100 Zeilen, ganze Mengen 1–10 ohne Bool-/Stringkoerzierung,
Produkt-/Größenidentität und Multiset-Zuordnung ohne Preisautorität. Kotlin prüft dieselben
Basisschranken im Datenadapter. Eine leer sichtbare Auswahl erlaubt kein Umgehen der
gesicherten Payloadvalidierung.

Die Cart-ViewModels besitzen Lade-/Busy-/Fehlerzustand und Ablauf. Views komponieren nur
die vorhandenen Skydown-Flächen, beschrifteten Aktionen und nativen Bestätigungsdialoge.
Ein Refresh erfolgt beim Cart-Einstieg, Accountwechsel und nach einem fehlgeschlagenen
Direktstart. Vor einem normalen neuen Start wird die lokale Sicherung erneut geprüft.

`DirectOrderResumeAdmission` ist auf beiden Seiten SDK-frei. Es bindet ursprüngliche
Request-ID, Owner, eingefrorene Anmeldeepoch und Busy-/Sperrstatus. Android ergänzt die
Cart-Epoche. Bestätigungsdialoge speichern nicht einfach eine gefährliche alte Bestätigung
über Prozess-/Kontowechsel hinweg. A→B→A darf einen alten Klick nicht wieder freigeben.

Vor Netzwerk und nach Antwort werden tatsächlicher Kontext und Cancellation geprüft.
Ein verspätetes Resultat muss zusätzlich zum noch identischen geschützten Journaleintrag
gehören. Die Order-ID wird bereits im Adapter gegen die aus Owner/Request-ID abgeleitete
Serverreferenz geprüft, bevor ein Warenkorb geleert wird. Danach gilt weiterhin die zuvor
eingeführte Reihenfolge: Cartabschluss dauerhaft speichern → Kontext erneut prüfen →
genau passende Journalquittung freigeben. Keine Cross-file-ACID-/fsync-Garantie daraus abgeleitet.

## Lokale Prüfungen und Grenzen

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-05/direct-order-recovery/`.

- Swift: 24 Prüfungen an tatsächlicher Auswahl-/Admissionpolicy. Gleiche/leere Auswahl,
  abweichende Größe/Farbe/Menge/Variante und zusätzliche Zeilen; falsche Mengen einschließlich
  Bool/String/Bruch; alte Epochen, A→B→A, falscher Owner/Request und blockierter Kontext.
  Compile-only Firestore-DocumentID-Shim, keine Keychain-/Firebasefunktion im Test.
- Android: neun gezielte JVMtests in drei Klassen: Journalfehler/Retry/Abschluss, Review-Sperren
  einschließlich Direktpending/Busy und tatsächliche Admissionpolicy mit AB/ABA-Kontexten.
- Zehn bestehende Node-Policy-/Handler-/Cleanup-Tests erneut erfolgreich. Die 20 parallelen
  Handleraufrufe verwenden einen serialisierten Speicheradapter, nicht echten Firestore.
- Android Debug-/Release-Kotlin und vollständiger unsigned iOS-Debugbuild erfolgreich.
  `android-final.log`, `ios-final.log`. Kein Installieren oder Starten einer App auf Geräten.
- 71 registrierte Quellguards und Ressourcensyntax, dazu Diff-Whitespaceprüfung. Neue
  gezielte Recoverygrenzen prüfen echte UIverdrahtung, Bestätigungs-/Epoch-/Journalbindung
  und Modulbudgets; sie sind keine Laufzeit- oder vollständige Sicherheitsevidenz.

Nicht vollständig ausgeführt: echte native Click-/Sheet-/Screenreaderabnahme, SDK-/Auth-
End-to-End-Tests der gesamten neuen ViewModelkette, echter OS-Neustart/Crash, Geräte-Keychain/
Keystore, reale Zahlungs-/Bestellaufrufe oder Firestore-Emulatorkonkurrenz. Die Aufnahme der
geschützten gespeicherten Angaben in die konkrete Anzeige ist kein zusätzlicher Cloudread.

## Für Product Owner

Die sichtbare Wiederaufnahme ist jetzt lokal eingebunden. Vor Veröffentlichung bleiben
Versionsmigration und geordneter Server-/Clientrollout zwingend: veröffentlichte Altclients
senden das neue ID-Feld noch nicht. Neue Sperren nicht mit einer allgemeinen Freigabe des
alten Servers oder einer Storeveröffentlichung verwechseln. Native/Geräteabnahme separat.

Nur lokales main-WIP bei `4e619d36`, uncommittet; keine Installation, Push, Live-/Rules-/
Storeänderung, echten Bestellungen oder bezahlte Aktivierung. Vorhandene App-Serveraufrufe
sind später weiterhin kostenrelevant; kein Eurodeckel oder gesamte-App-1:1-Versprechen.
