# Warenkorb und Checkout-Rückkehr: Auswahl bleibt geschützt

Stand: 04.11.2026. Lokaler Clientpass auf Yotta, kein Release und keine Liveänderung.
Fortsetzung des [Produkt-/Variantenpasses](skydown-shop-product-selection-2026-11-04.md).

## Für Nutzer

Die vorhandenen Skydown-Flächen und nativen Bedienelemente tragen weiterhin die Gestaltung.
Bei Geld und persönlichen Daten bleibt die Bedienung ruhig: nachvollziehbare Übersicht,
tatsächlich laufende Prüfung, eindeutige nächste Aktion. Kein dekorativer Zahlungsfortschritt,
keine Erfolgsmeldung aus einer Animation und kein automatisches erneutes Bestellen.

Statusprüfung, bestehenden Checkout öffnen und Auswahl zurückholen sind auf beiden Plattformen
getrennte Aktionen. Eine Rückkehr aus dem Browser bestätigt weder Zahlung noch Stornierung.
Eine fremde oder nicht zuordenbare Rückkehr löst keine Serverprüfung für die aktuelle Bestellung
aus. Android hat außerdem eine echte Bestellübersicht vor beiden Startpfaden statt eines
„Bestellung prüfen“-Buttons, der sofort absendet.

| Tatsächlicher Zustand | Erlaubter nächster Weg |
| --- | --- |
| Checkout wird vorbereitet | Auswahl/Anfrage gesichert; keine zweite Anfrage oder Warenkorbänderung |
| Rückkehr oder unbekannter Ausgang | Zahlungsstatus prüfen, Bestellungen ansehen; nicht als bezahlt/unbezahlt interpretieren |
| Server meldet weiter offen | Bestehenden validierten Checkout ausdrücklich öffnen oder erneut prüfen |
| Server bestätigt unbezahltes Ende / Anfrage ohne Bestellung geschlossen | Auswahl ausdrücklich zurückholen oder nach Bestätigung verwerfen; keine automatische Wiederherstellung |
| Server bestätigt bezahlt | Bestellungen ansehen; keine Auswahl als unbezahlten Vorgang zurückholen |
| Lokale Speicherung fehlt/schlägt fehl | Sicherungsproblem kenntlich machen, keine neue Bestellung freigeben; lesende Statusprüfung bleibt möglich |

Auf iOS gehört die gesamte Formularansicht einschließlich Kontakt, Adresse, Nachricht, Zahlart,
Sheets und Bestätigung zu einer Login-Lebensdauer. Ein echter Sessionwechsel A→B→A darf die
alten Felder nicht in die neue Ansicht mitnehmen. Die bestehende Android-Kontobindung wird
durch eingefrorene Checkout-/Reviewkontexte ergänzt. Rückkehr innerhalb derselben Sitzung
verwirft nicht pauschal den Formularentwurf.

Androids Bestellübersicht hält ihre Auswahl/Angaben/Preisbasis fest und prüft sie vor dem Start
noch einmal gegen tatsächlichen Warenkorb, Formdaten, Einstellungen und Konto-Epochen.
Eine geänderte Quelle verlangt erneutes Prüfen. Die iOS-Übersicht bleibt dagegen eine live
aktualisierte Ansicht; ihre Eingaben und asynchronen Wirkungen sind accountgebunden. Diese
beiden nativen Reviewvarianten sind nicht als identisch eingefrorene Angebotsannahme abgenommen.

Beide Recoveryflächen bieten den direkten Weg zu den Bestellungen. Bestätigungsdialoge für
Schließen/Verwerfen sind an den jeweiligen Vorgang/Sitzungskontext gebunden und werden nicht
als gefährliche alte Dialoge nach Kontowechsel wiederhergestellt. Schließen ist keine Stornierung.

## Für Entwicklung

### Gefundene und korrigierte Fehler

- iOS-Kontakt-/Adress-`@State` war nicht an eine Login-Epoche gebunden. Jetzt komponiert der
  öffentliche `CartView` genau einen per Auth-Epoche gekeyten `CartSessionContent`-Formbaum.
- Der iOS-Cartowner verwendet den synchronen `sessionIdentityChanges`-Vertrag statt eines
  nachlaufenden UID-Taskobservers. Auch das Ergebnis eines reentrant unterbrochenen lokalen
  Ladevorgangs wird erst nach erneuter Epochenprüfung als sichtbarer Warenkorb übernommen.
- iOS-URL-/Mail-/Highlight-/Toastwirkungen nach einem Await verlangen den ursprünglichen
  Authkontext. Auswahländerung, Löschen und Leeren sind bei offenem/prüfendem/gesperrtem
  Checkout blockiert. Ein sicher zugeordnetes Checkout wird erst danach aus dem Cart entfernt.
- `CheckoutResumeRecordStore` besitzt die synchrone Record-Persistenz. Ein Write reserviert
  eine Operation, speichert und prüft Generation/Owner/Write-ID erneut, bevor der Record
  veröffentlicht wird. Reentrante und alte Schreibantworten dürfen kein neues Konto überschreiben.
- Reserve, Attach, Paid-Abschluss, Restore und ausdrückliches Discard verwenden diese Grenze.
  Fehlgeschlagene Attach-/Paid-Sicherung lässt den Vorgang geschützt; ein erfolgreicher späterer
  Attach darf die lokale Sperre wieder lösen. Abgebrochene/alte Reads dürfen keine Bestätigung
  oder Wiederherstellungsfreigabe veröffentlichen.
- Android übergab zuvor nur den Redirectstatus an den Cartowner. Nun prüft der tatsächliche
  `CheckoutReturnContext` Bestell-/Sessionreferenz vor einer Serverabfrage; der Status beweist
  weiterhin keine Zahlung. Ein lokales Lesen der gespeicherten Referenz ist keine Serverabfrage.
- Android stellte terminal-unbezahlte Auswahl beim bloßen Prüfen automatisch wieder her und
  konnte Pending nach intern fehlgeschlagener Cartpersistenz löschen. Jetzt ist Prüfen rein lesend
  in Bezug auf den Warenkorb; die Auswahl benötigt eine ausdrückliche Aktion.
- Die Android-Reserve speichert zuerst Pending, dann einen leeren Cart, bevor Start-IO erlaubt
  wird. Ein unklarer Start lässt damit nicht dieselbe bereits reservierte Auswahl erneut kaufbar.
- `CheckoutRecoveryCommit` ordnet bei Android Persistenz → Pending-Abschluss → sichtbare
  Veröffentlichung an und prüft dazwischen den aktuellen Kontext. Scheitert der erste Schritt,
  wird Pending nicht entfernt. Scheitert der Abschluss, kann Cart bereits auf Disk gespeichert
  sein; Pending bleibt geschützt. Ein Retry akzeptiert nur leeren oder exakt denselben
  reservierten Cart, nie eine andere aktuelle Auswahl und nie ein duplizierendes Mengenmerge.
- Recovery bindet die tatsächliche App-Epoche zusätzlich zur Cart-Lease/UID ein, auch nach
  Antworten, zwischen Schreibschritten und beim Freigeben von Busy. Cancellation wird vor
  Ergebniswirkungen erneut geprüft. Bestätigte Zahlung plus lokaler Sicherungsfehler bleibt
  sprachlich von einer unbekannten oder unbezahlten Zahlung getrennt.
- Androids bestehende Katalog-Revalidation prüft zusätzlich `variant.availableForSale` und
  endliche Zeilentotale. iOS-Restore begrenzt Kapazität/Mengen/Multiplikation und behält bei
  Schreibweisenänderungen dieselbe Auswahl; Preis-/SKU-Konflikte überschreiben keine Zeile.

### Grenzen der Verträge

`CheckoutRecoveryCommit` ist keine Cross-file-Transaktion oder Crash-/fsync-Garantie. Nach
einem Prozessabbruch können Cart und Pending beide vorhanden sein; die Identitäts-/Retryprüfung
und die erneute Serverprüfung bleiben notwendig. Die lokalen Tests belegen In-Memory-Reihenfolge,
nicht AndroidKeystore/AtomicFile oder iOS-Keychainverhalten auf echten Geräten.

iOS stellt eine gesicherte Auswahl zunächst aus ihrem Geräte-Snapshot wieder her. Android lädt
die Auswahl über seinen bestehenden Katalogadapter mit aktuellen Daten neu. Preise müssen vor
einem neuen Kauf erneut geprüft werden; der Server bleibt für endgültige Preise, Bestand und
Zahlung zuständig. Keine neue gemeinsame Preis-/Steuer-/Währungsautorität wurde eingeführt.

Der iOS-Bestätigungsbereich wurde als eigenständige `CartCheckoutConfirmSheet`-Leaf extrahiert:
154 Zeilen mit bisherigem Vertrag; Cart-Root wieder 1657 unter seinem bestehenden 1800-Deckel.
RecordStore 50/80, ResumeStore 239/240, iOS-Recoverykarte 70/80; bestehende Limits nicht erhöht.
Android erhält fokussierte Review-/Recoveryleaves und eine SDK-freie Reviewpolicy. Die großen
Alt-Roots sind dadurch nicht insgesamt modularisiert oder als technisch fertig abgenommen.

## Lokale Nachweise

Belegordner: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/cart-checkout-return/`.

- Tatsächlicher Swift-Record-/Resume-Store und Recoverypolicy mit Speicheradaptern:
  **275 Assertions**; AB/ABA vor/nach Writes, verschachtelte Writes, Fehler/Retry, Paid-/Restore-/
  Discard-Persistenz, alte und abgebrochene Antworten, Kapazität/Mengen/Preis-/SKU-/Überlaufgrenzen.
  `reentrant-swift/results.log` und `reentrant-swift-final.log`.
- Tatsächlicher Swift-ReturnContext/RedirectStore: **53 Assertions**, darunter dieselben
  17 Korrelationsvektoren für beide Status wie auf Android. `checkout-return-context-results.log`
  sowie abschließende `swift-regression.log`.
- Bestehende Swift-Commerce-Speicherregression mit aktuellem RecordStore/Codec, Cartaddition
  und Redirectparser erneut erfolgreich. Kein echter Keychainzugriff oder Providerrequest.
- Android: **28 Tests in sechs Klassen**, keine Fehler oder Skips. Commitreihenfolge,
  Fehler/Retry/ABA, Reviewquellen, Returnparser/-korrelation, Abbruch/Busy und bestehender
  Cart-Commit. `android-build-tests-final.log`, gesicherte JUnit-XMLs in `junit-results/`.
- Android Debug-/Release-Kotlin und beide Ressourcen offline erfolgreich; vollständiger unsigned
  iOS-Debugbuild nach letzter Korrektur. `android-build-tests-final.log`, `ios-build-final-frozen.log`.
- Alle **70** registrierten Quellguards, Apple-Ressourcensyntax und Diff-Whitespace grün;
  `source-checks-final.log`. Die gezielten 18 DE-/EN-Copy-Keys sind in vier Tabellen abgestimmt,
  keine Vollrevision sämtlicher Sprachen. Guards sind keine Laufzeit- oder Sicherheitsabnahme.

Es wurden keine simulierten Callbacktests als echte native Form-, Browser-, SDK-, Provider- oder
Zahlungsabnahme ausgegeben. Die tatsächlichen nativen Cart-ViewModels mit allen Firebase-/Auth-
Adaptern sind nicht vollständig in einem gemeinsamen Fake-End-to-End-Harness getestet.

## Für Product Owner: wichtiger offener Releasepunkt

Der alte direkte Nicht-Hosted-Bestellpfad besitzt noch keinen durchgängigen persistenten
Request-/Backend-Idempotenzvertrag. Ein Timeout mit anschließendem erneuten Absenden kann
dort doppelte Bestellanfragen erzeugen. Ein Reviewdialog und ein Busy-Flag lösen diesen
Serverfall nicht. Dieser Pfad wurde nicht still auf eine andere Zahlungsmethode umgestellt,
gelöscht oder als sicher freigegeben. Vor Veröffentlichung separat absichern oder bewusst
deaktivieren. Das ist nicht gleichbedeutend mit nachgewiesenen doppelten Kartenbelastungen.

Weitere Abnahmen: echte native Darstellung/Touch/Schrift/Accessibility, Kontaktentwürfe nach
Prozessende, Browser-/App-Handoff, tatsächliche Auth-/Firestore-/Keychain-/Keystore-Lebensdauer,
mehrere Geräte und Provider-/Zahlungsabläufe. Keine ganze App als 1:1 oder fehlerfrei erklärt.

Nur lokales main-WIP auf Yotta, HEAD `4e619d36` unverändert. Keine Installation, Commit/Push,
Remote-CI, Store-/Cloud-/Rulesänderung, echten Konten, Käufe, Nachrichten oder bezahlte Aktivierung.
Keine neue Lottie-/Rive-Datei, Runtime, dauernde Abfrage oder Timer. Bestehende und ausdrücklich
erneut ausgelöste Server-/Katalogprüfungen der später laufenden App bleiben kostenrelevant;
dieser Codepass ist kein Eurodeckel. Gesamte Detekt- und native Performanceabnahme bleiben separat.
