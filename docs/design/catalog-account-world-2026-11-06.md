# Katalog, Konten und Kontingente — Skydown-Arbeitswelt

Lokaler Stand 06.11.2026. Kein Commit/Push, keine Installation, keine Liveänderung.
Der veröffentlichte Build 10060 bleibt unangetastet. Die folgenden Punkte sind ein
konkreter weiterer Abgleich, keine behauptete vollständige Store-/CRUD-/Pixelparität.

Fortsetzung am selben Tag: Der damals noch fehlende Android-Kennungseditor und die Kategorie-
Soft-Hide-/Referenzregeln sind im [Folgedurchgang](store-category-parity-2026-11-06.md) behandelt.
Die nachfolgenden offenen Punkte beschreiben den damaligen Zwischenstand, nicht den Abschluss
dieser Fortsetzung. Rules-Rollout und native Abnahme bleiben separat offen.

## Für Owner: Bedienung und Wirkung

### Katalog und Preise

- Katalog-, Kategorie-, Piece- und Preispflege verwenden dieselbe Shop-Horizontnaht und die
  vorhandene Lichtwelt/Typografie. Keine neue Animationsbibliothek oder Dauerdekoration.
- Private Basiskosten sind in beiden Preisoberflächen optional aufklappbar. Die Daten bleiben
  bei den bisherigen Root-/ViewModel-Entwürfen, nicht bei der Lebensdauer der sichtbaren Felder.
  Einklappen setzt keine Beträge zurück. Leer bleibt unbekannt, null bleibt ein ausdrücklicher Wert.
- Kategorie-Sortierung ist auf 0–100.000 angeglichen, entsprechend dem bestehenden Androidvertrag.
- Jede Kategorieöffnung besitzt einen eigenen Token. Ein spätes Bildergebnis passt nur noch
  zu derselben Öffnung und demselben unveränderten Bild-URL-Entwurf. Eine erfolgreiche Android-
  Speicherantwort schließt nur die entsprechende noch aktuelle Editoröffnung, nicht einen neu
  geöffneten Entwurf derselben Kategorie. iOS prüft zusätzlich den bestehenden Ownerkontext.
- Upload und Kategorieveröffentlichung bleiben getrennt. Bereits gestartete Uploads können
  Speicher belegen, auch wenn ein Ergebnis nicht mehr in den Entwurf übernommen wird.

### Rollen, Kontingente und Limits

- Kontoidentität und Status bleiben sichtbar; der umfangreiche Editor wird pro Konto gezielt
  geöffnet. Die Felder gehören weiterhin zum übergeordneten Kontoentwurf und bleiben beim
  Einklappen erhalten. Keine neue dauerhafte Autosave-Funktion.
- Gespeicherter **Profilstand** und eigener Entwurf werden getrennt angezeigt. Profilrolle ist
  kein Nachweis für fertig synchronisierte Claims oder ein aktives bezahltes Abo.
- Rollen und Kontingente nutzen benannte native Auswahlfelder statt uneinheitlicher Menü-/
  horizontaler Buttonreihen. Ownerbindung, Selbstschutz und Serverberechtigungen bleiben erhalten.
- KI-Tageslimits werden auf beiden Plattformen ausdrücklich als ganze Zahlen 1–100.000 geprüft,
  wie im bestehenden Serververtrag. Leer, negativ, Dezimalwert, Überlauf oder ungültige Zeichen
  zeigen Fehler und blockieren Speichern. Die alten Fallbacks können nicht mehr still als
  tatsächlich zu speichernde Ersatzwerte durch diese Oberfläche geschickt werden.
- iOS behandelte Admin-`internal_team` bisher als Creator; Android erzwang `internal_team` und
  konnte beim bloßen Öffnen individuelle Werte zurücksetzen. Die neuen Regeln erhalten gültige
  bestehende Adminpläne und überspringen die initialen Android-Default-Effekte.
- Normale Konten können ein bereits serverbestätigtes Creator-/Studio-Kontingent behalten,
  ohne durch Bearbeitung anderer Felder allein wegen `role=user` auf Free gesetzt zu werden.
  Premium-/Subadminauswahl bleibt Creator/Studio, Owner bleibt fest gebunden. Ein bewusster
  Rollenwechsel setzt ausdrücklich die vorgeschlagenen Rollen-/Planlimits zurück; das wird erklärt.
- Eingeklappte ungültige Entwürfe bleiben als Entwurf markiert. Während des Speicherns sind
  die relevanten Eingaben/Selektionen gesperrt; der abgesendete Datensatz ist eingefroren.
  Ein laufender Android-Speicherindikator wird nicht mehr als dauerhafter Prozesszustand gespeichert.

## Profilkonflikte und bewusste Übernahme

Die Kontoentwürfe führen die Revision ihres Eröffnungsstands mit. Ein neuer Profilstand aus
dem Listener darf die alte Eingabe nicht still auf eine neue erwartete Revision umhängen.
Der Payload trägt die ursprüngliche Revision; bei abweichendem geladenem Stand ist weiteres
Speichern gesperrt. Android setzt die einzelnen Felder nicht mehr durch serverwertabhängige
`rememberSaveable`-Schlüssel automatisch zurück.

„Geladenen Profilstand übernehmen“ ist eine ausdrückliche, bestätigte **lokale** Ersetzung des
Entwurfs. Sie verwendet den zuletzt in der Übersicht geladenen Stand, nicht einen behaupteten
neuen Serverabruf. Rollen-/Plan-Default-Effekte werden bei dieser Übernahme unterdrückt, damit
individuelle gespeicherte Limits nicht wieder überschrieben werden. Weitere Änderungen können
danach auf dieser Revision erfolgen. Reale Parallelupdates werden weiter zusätzlich durch die
vorhandene serverseitige Revisions-/Lifecycle-/Claimsprojektion abgesichert.

## Abo-/Kostenabgrenzung

Kontingentzuweisung startet keinen Kauf, keine Kündigung und keine Erstattung. Creator/Studio
benötigen weiterhin eine gültige kanonische Berechtigung; Profilfelder können sie nicht erfinden.
Die bestehenden Backendprüfungen und Zahlungs-/Preisverträge wurden nicht geändert.
Tageslimits sind Nutzungsgrenzen, kein Eurodeckel für KI oder Firebase.

Die vorhandene iOS-Storeproduktkonfiguration erklärt jetzt, dass eingetragene Kennungen keine
Produkt-/Preis-/Kaufprüfung beweisen. Die bisherigen „Stripe ok“/„iOS ok“-Kennzeichnungen allein
aus nichtleeren Textfeldern wurden ersetzt. Der Zustand wird als Freigabe-Entwurf benannt.
Keine Produkte, Preise, Verträge oder Freigabeflags wurden tatsächlich live geändert.

**Offene Paritätslücke:** Im untersuchten Android-Settingspfad fehlt weiterhin das gleichwertige
Owner-Änderungsmodul für diese Storeprodukt-/Providerkennungen. Der Runtime-Leser ist kein Editor.
Das ist ein separater nächster Vertrag-/UI-Abgleich; hier wurde kein funktionsloser Platzhalter
als fertige Aboverwaltung ausgegeben. Ebenso bleiben die bestehenden strengeren Androidgates
für das Ausblenden sichtbarer Kategorien erhalten, bis die Referenzprüfung vollständig geklärt ist.

## Für Entwickler: Grenzen und Pflege

- `ManagedAccountEditorInput` ist gepaart und SDK-frei: Eingabeprüfung, kompatible Planwerte und
  Revisionsvergleich, keine Entitlement-/Geld-/Rollenautorität.
- `CatalogEditorAttempt`/`CatalogImageDraftCheckpoint` binden nur lokale Öffnung und URL-Entwurf.
  UTF-16-Vergleiche verhindern plattformverschiedene Behandlung ähnlich aussehender Unicodewerte.
- Neue native Konto-/Limit-/Reloadblätter erhalten Werte, Bindings und Callbacks; keine Firebase-
  oder Provider-IO. Bestehende Stores/Repositories behalten Writes, CAS und Sessionhoheit.
- Die Legacy-Settingsroots sind weiterhin groß. Die Obergrenzen wurden von 5700/5945 auf
  5640/5880 Zeilen verschärft, nicht erhöht. Das ist eine Migrationsratchete, keine vollständige
  Architekturzerlegung. Neue Controls haben 130, Reloadblätter 70, reine Modelle höchstens 100 Zeilen.

## Autorisierte lokale Prüfungen

- Gemeinsame erfundene Limits-/Plan-/Uploadvektoren in
  `scripts/tests/fixtures/catalog-account-editors.json`; zusätzlich Revisionsmatrix.
- Swift: 152 Assertions erfolgreich. Tatsächliche Rollen-/Membership-Stores erneut mit
  Speicheradaptern geprüft: alte Listener/Antworten, A→B→A, Busy-Isolation, keine alte Erfolgsmeldung,
  Doppeldispatch, Logout und Hygieneentwürfe. Firestore-Datentypen nur durch lokalen Typ-Shim.
- Android: 32 gezielte JVM-Tests: 4 Editorvertragsfälle, 5 Ownerkontextfälle und 23 Preis-/Kostenfälle.
  Preisprüfungen verwenden Speichertransporte, keine echten Produkte oder Zahlungen.
- Backend: 17 gezielte Tests gegen Memory-Firestore/Fake-Auth: unter anderem Claimsfences,
  stale Revision, gültiges User-Creator-Kontingent ohne Staffrechte/Entitlementänderung, Grenzen,
  fehlende/abgelaufene Berechtigung. Der lokale Transaktionsscheduler ist seriell; keine echte
  Firestore-Concurrency- oder Emulator-/Rulesabnahme.
- Android Debug-/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich; 88 registrierte
  Quellguards sowie `git diff --check` erfolgreich. Der abschließende Premium-Rollenwechsel
  setzt auf Android auch dann alle vier vorgeschlagenen Werte, wenn Creator bereits gewählt
  war; das konkrete Wiring ist zusätzlich quellgeprüft, nicht als nativer UI-Test ausgegeben.
- Die vorhandene iOS-AppIntents-Meldung zur übersprungenen Metadatenextraktion ohne
  Framework-Abhängigkeit bleibt eine Buildwarnung; kein pauschales „warnungsfrei“.

## Releaseabgrenzung

Uncommitted auf `main`; kein Commit/Push, keine Installation, kein Export und kein Deployment.
Die lokale unsigned Kompilierung verwendet ausschließlich Befehlsüberschreibungen für
1.0.9/10061. Die geschützten Exportdateien für 1.0.8/10060 sind nach der letzten Kompilierung
per SHA-256 unverändert bestätigt:

- IPA: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- AAB: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/catalog-account-world/`.
Swift-Reproduktion:

```sh
bash scripts/tests/run-catalog-account-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/catalog-account-world/swift
```

## Noch zu prüfen

Native Sicht-/Großschrift-/Tastatur-/Menü-/Disclosure-/Picker-/Accessibilityabnahme und echtes
Scope-/Prozess-/Mehrgeräteverhalten bleiben offen. Policy-/Speichertests sind keine Ausführung
der SwiftUI-/Compose-Eventscheduler. Die konkreten Erstöffnungs-/Übernahmeeffekte sind source-
und kompilierungsgeprüft, nicht durch Geräte-UI-Tests belegt. Keine Pixelidentität behauptet.

Texte in diesen Ownereditoren bleiben überwiegend deutsch; keine vollständige Sprachabnahme.
Keine echten Käufe, Abo-/Rollenänderungen, Modellaufrufe, Uploads, Kostensnapshots oder Deployments.
Kein pauschaler Abschluss der gesamten Katalog-/Aboverwaltung oder der Gesamtmodernisierung.
