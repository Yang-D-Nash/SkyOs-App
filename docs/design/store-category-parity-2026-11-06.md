# Storeproduktkennungen und Kategorieverweise

Lokaler Folgeabschnitt vom 06.11.2026. Arbeit auf der externen Workspace-SSD, auf `main`.
Keine Installation, kein Commit/Push, keine Store-/Cloudveröffentlichung und keine Liveänderung.
Dies schließt die ausdrücklich benannten Lücken des vorherigen
[Katalog-/Kontingentdurchgangs](catalog-account-world-2026-11-06.md), nicht die gesamte App-Abnahme.

## Für Owner: Storeprodukte pflegen

Unter Einstellungen → Owner → Zahlungen steht auf beiden Plattformen derselbe fokussierte
Bereich „Storeprodukte & Abos“ bereit. Die iOS-Reviewdarstellung behält ihre bisherige Ausblendung
der Androidfelder; die geladenen Werte dieser Felder bleiben beim Speichern erhalten.

1. Ein bestätigter Serverstand wird beim ersten Öffnen geladen. Kein neuer Dauerlistener.
2. Bearbeitbar sind Freigabe, Creator-/Studio-Stripe-Preiskennungen, die beiden iOS-Produktkennungen,
   die Apple App ID und die beiden Android-Produktkennungen.
3. Leere Konfiguration ist bei pausierter Freigabe möglich. Aktive Freigabe erfordert dieselben
   fünf Stripe-/Apple-Kennungen wie der vorherige iOS-Vertrag. Androidkennungen sind kein Ersatz
   dafür. Ohne passende Play-Produkte entsteht keine Android-Kaufmöglichkeit durch den Schalter.
4. Die lokale Prüfung blockiert URLs/Leerzeichen/ungültige Zeichen, zu lange Kennungen,
   doppelte Creator-/Studio-IDs und ungültige Apple-/Stripe-Kennungen. Das ist ein konservativer
   Eingabevertrag, keine Abfrage oder Gültigkeitsprüfung bei Apple, Google oder Stripe.
5. Beim Speichern wird die gesamte geladene `aiSubscriptions`-Map in einer Transaktion verglichen.
   Ein abweichender Serverstand wird nicht mit einer neuen Revision an den alten Entwurf gehängt.
   Der Entwurf bleibt bei Fehler/Konflikt erhalten. Doppeltippen und Bearbeitung während des Writes
   sind gesperrt. Kontowechsel/A→B→A dürfen keine alte Lade-/Erfolgsmeldung zurückbringen.
6. Nach bestätigtem Speichern ist vor weiteren Änderungen ein neuer Serverstand erforderlich.
   Neuladen ersetzt einen geänderten Entwurf nur nach ausdrücklicher Bestätigung. Bei einem
   unterbrochenen Write wird keine erfolgreiche oder sicher gescheiterte Änderung behauptet:
   Der Write kann bereits angekommen sein, deshalb erst Serverstand prüfen.

Hier werden keine Storeprodukte angelegt, Preise festgelegt, Abos gekauft/gekündigt oder
Entitlements vergeben. Die allgemeinen iOS-Zahlungsrouten speichern nicht länger nebenbei die
Abo-Konfiguration mit. Jahresprodukte, Sortierung, Warnschwellen und unbekannte bestehende
Konfigurationsfelder bleiben durch den gezielten Konfigurationswrite erhalten.
Unbekannte Feldtypen werden beim Laden zurückgewiesen statt still mit Defaults überschrieben.

## Für Owner: Kategorien und Zuordnungen

- Der Editor zeigt die Zahl und bis zu drei Namen zugeordneter Pieces aus dem vollständig
  geladenen Serverstand. Archivierte/alte Einträge zählen mit. Es wird nicht „leer“ behauptet,
  wenn die Daten fehlen. Die Liste ist ausdrücklich eine Momentaufnahme, keine Referenzsperre.
- Beide Plattformen können eine bestehende Kategorie ausdrücklich bestätigt ausblenden und
  später wieder einblenden. Die Kategorie und alle Zuordnungen bleiben bestehen; ausgeblendete
  Kategorien verschwinden mit ihren Pieces aus dem Kundenshop. Einzelne pausierte/versteckte
  Pieces werden durch Einblenden nicht automatisch verkäuflich.
- Endgültiges Löschen ist kein angebotener Workflow mehr. Der alte iOS-Swipe-Löschpfad,
  Storebefehl und Writervertrag wurden entfernt. Eine zuvor beobachtete Anzahl von null wäre
  keine sichere Löschfreigabe bei gleichzeitiger Produktzuordnung gewesen.
- Die Transaktion vergleicht weiterhin den geladenen Kategoriedatensatz. Die Ausblendebestätigung
  ist an den unveränderten Entwurf gebunden. Späte Upload-/Speicherantworten bleiben öffnungsgebunden.
  Android hält zusätzlich eine lokale Laderevision am Kategorieentwurf fest: Ein späterer Reload
  darf einem alten Entwurf keine neue erwartete Speicherbasis unterschieben. Überlappende
  Katalogloads werden im ViewModel blockiert. Diese konkreten SDK-/UI-Verdrahtungen sind quell-
  und kompilierungsgeprüft; die reine Revisionszulassung ist lokal getestet.
- Kategorie-Sortierung ist jetzt auch im iOS-Storevertrag 0–100.000, nicht nur im Eingabefeld.
  Fehlende alte Sichtbarkeitsflags werden auf Android wie auf iOS als sichtbar gelesen.
- iOS-Produktspeicherung prüft nun auch bei unsichtbaren Entwürfen, ob die zugeordnete Kategorie
  tatsächlich existiert. Ein fehlender Verweis muss ausdrücklich entfernt oder neu zugeordnet
  werden, nicht durch Erfinden einer Kategorie repariert werden.

## Entwicklervertrag und Rules-Rollout

Die neuen nativen Eingabe-/Codec-/Mutationsverträge sind SDK-frei. Stores/Editorstate besitzen
Lade-/Speicherzustand und Entwürfe; die fokussierten Firebaseadapter besitzen den festen Pfad,
Serverlesung und Transaktion. Die Präsentationsblätter enthalten keine Firebaseaufrufe.
Ownerkontext/UID/Sessiongeneration werden zusätzlich zur echten Serverberechtigung geprüft.
Der Swift-Settingsroot ist auf 5.568 Zeilen reduziert; seine Quellobergrenze sinkt auf 5.570.
Android bleibt unter der vorhandenen Obergrenze 5.880. Das sind Migrationsgrenzen, keine fertige
Zerlegung der weiterhin großen Settingsroots.

Die lokal vorbereiteten Firestore-Regeln:

- verbieten Clientlöschungen von Kategorien auch für Owner;
- verlangen bei einem Produktwrite eine vorhandene zugeordnete Kategorie im atomaren Nachzustand;
- erlauben unsichtbare Entwürfe in versteckten Kategorien, aber keine neue Veröffentlichung/
  Neuzuordnung eines sichtbaren Pieces in eine versteckte Kategorie;
- erlauben das spätere bewusste Ausblenden einer Kategorie, ohne deren Referenzen zu entfernen.

`getAfter`/`existsAfter` prüfen den Nachzustand des Schreibvorgangs, nicht einen vorher separat
gelesenen Zähler. Grundlage: [Firebase Rules-Referenz](https://firebase.google.com/docs/reference/rules/rules.firestore).
Die Rules greifen erst nach einem separat freigegebenen Deployment. Alte Appversionen würden
danach beim bisherigen Kategorie-Löschversuch abgewiesen; Kundenlesezugriffe bleiben unverändert.
Admin-SDK-Importe umgehen Clientregeln und müssen ihren eigenen Verweisvertrag einhalten.
Bestehende ungültige Verweise werden nicht migriert. Kein serverseitiger Lösch-/Referenzzählerdienst.

## Kosten und Datenschutz

Kein Kauf, Modellaufruf, neuer Cloudjob, Abo oder Dienst wurde aktiviert. Die Kategorieübersicht
verwendet bereits geladene Daten, keine zusätzliche Produktabfrage pro Aufklappen. Der Kennungseditor
verursacht später pro Öffnen/ausdrücklichem Neuladen eine Serverdokumentlesung und beim Speichern
eine Transaktionslesung plus Write; Wiederholungen können zusätzliche Lesevorgänge verursachen.
Kategoriebezogene Rules-Zugriffe können zusätzliche Reads verursachen, auch bei abgewiesenen
Anfragen: [Firebase-Dokumentation](https://firebase.google.com/docs/firestore/security/rules-conditions#access_calls_and_pricing).
Kein garantierter Eurodeckel. Die Konfiguration enthält öffentliche Produkt-/Preisreferenzen,
keine Schlüssel, privaten Produktionskosten, Rechnungen oder Kontodaten.

## Tatsächliche lokale Prüfung

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/store-category-parity/`.

- Swift: tatsächlicher Store, Codec und Mutationsvertrag mit Speichertransport; 43 Assertions.
- Android: 10 neue JVM-Tests plus 4 bestehende Editor- und 23 Preisprüfungen, insgesamt 37.
- Firebase-Emulator: 9 neue Rules-/Transaktionsfälle plus 8 bestehende Preis-/Kostenfälle, insgesamt 17.
  Unter anderem unberechtigte Writes, fehlende Kategorie, Soft-Hide/Restore, atomarer Nachzustand,
  verbotene Löschung, konkurrierende Konfigurationswrites sowie unbekannte Felder.
- Native SDK-Transportadapter sind kompiliert, nicht mit echten Konten/Produkten aufgerufen.
  Die JS-Emulatortests prüfen den Rules-/Transaktionsvertrag, nicht die Ausführung der nativen Adapter.
  Native Sicht-/Großschrift-/Tastatur-/Dialog-/Gesten-/Mehrgeräteabnahme bleibt offen.

Swift reproduzieren:

```sh
bash scripts/tests/run-store-category-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/store-category-parity
```

## Abschließender lokaler Nachweis

Android Debug-/Release-Kotlin, unsigned iOS-Debugbuild, alle 89 registrierten Quellguards und
`git diff --check` erfolgreich. Die bestehende iOS-AppIntents-Meldung zur übersprungenen
Metadatenextraktion ohne Framework-Abhängigkeit bleibt eine Warnung; kein „warnungsfrei“ behauptet.
Die iOS-Buildversion 1.0.9/10061 wurde nur im lokalen Buildbefehl überschrieben, nicht exportiert.

Die geschützten 1.0.8/10060-Exports sind per SHA-256 unverändert:

- IPA: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- AAB: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`

Uncommitted auf `main`, unveränderter letzter Commit
`78b2a292 chore: secure Skydown modernization and order-flow checkpoint [skip ci]`.
Vorhandene andere lokale Modernisierungen bleiben erhalten. Keine GitHub Actions ausgelöst.
