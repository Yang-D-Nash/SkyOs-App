# Android: Kategorien und Preis-/Kostenverwaltung

Stand: 31.10.2026. Nur lokaler `main`-Stand auf Yotta. Keine Installation, kein Commit/Push und keine Live-/Rules-/Storeänderung. Keine echten Preise, Bestellungen, Uploads oder Konten geändert.

## Bedienung für Owner

Katalogpflege → Piece auswählen → „Preise & private Kosten bearbeiten“. Vorher einen bestehenden Text-/Bildentwurf speichern oder bewusst verwerfen. Dadurch verdrängt die Preisverwaltung keinen ungespeicherten Hauptentwurf.

Der neue Preiseditor zeigt den Grundpreis und alle vorhandenen Variantenpreise mit ihrer gespeicherten Währung. „Grundpreis auf Varianten gleicher Währung übernehmen“ ersetzt zunächst nur Werte im Entwurf und fragt vorher nach. Speichern bleibt eine separate Aktion. Preise und optionale private Stückkosten pro Variante lassen sich einzeln bearbeiten; ferner Basis-Stückkosten und Mindestdeckungsbeitrag. Letzterer verwendet den bestehenden iOS-Schemaschlüssel `minimumProfitAmount`, ist aber keine Zusage über endgültigen Gewinn.

Eingaben verwenden exakte Centbeträge, Komma oder Punkt, maximal zwei Nachkommastellen, keine Tausendertrennzeichen oder Exponenten. Beträge sind auf 1.000.000 Währungseinheiten begrenzt. Bestehende Zwei-Nachkommastellen-Währungen bleiben unverändert; keine Währungsumrechnung. Leer bei Kosten heißt unbekannt, ausdrücklich 0 heißt keine Kosten. Nicht verkäufliche Entwürfe dürfen einen Nullpreis behalten; bereits freigegebene Varianten benötigen einen positiven Preis sowie Titel und SKU.

Öffentlich verkäufliche Pieces brauchen wie im vorhandenen iOS-Basischeck einen positiven Grundpreis, bekannte Basis-Stückkosten in Verkaufswährung und manuelle Abwicklung. Bestände, Archiv-/Sichtbarkeits-/Verkaufsflags und Bestellungen werden nicht durch diesen Editor verändert. Ein gesetzter Variantenpreis öffnet den Verkauf nicht automatisch. Vorhandene detaillierte Preisplanung bleibt erhalten; Versand, Gebühren, Steuern und tatsächlichen Deckungsbeitrag vor Verkauf prüfen. Der vollständige iOS-Kalkulationsassistent wurde nicht portiert, es gibt keinen neuen Gewinn- oder Kostenhöchstbetrag-Nachweis.

Nach bestätigtem Speichern sind weitere Eingaben bis zum Neuladen gesperrt. Bei unklarer Antwort/Versionskonflikt bleibt der Entwurf erhalten. Neu laden bzw. Schließen mit Änderungen fragt ausdrücklich nach dem Verwerfen. Nach einem bestätigten Speichervorgang wird beim Schließen der Hauptbestand neu geladen, auch wenn zwischendurch im Preiseditor nochmals neu geladen wurde. Reines initiales Laden kann geschlossen werden; ein laufender Schreibvorgang nicht.

## Kategorien

Erstellung und Metadatenpflege waren im lokalen Android-Stand teilweise bereits vorhanden. Ergänzt wurden:

- explizite Kurzkennung (Slug) mit Vorschau der normalisierten Schreibweise, inklusive diakritischer Zeichen und sicherem ID-Fallback;
- Kategoriebild aus der Mediathek mit bestehendem Uploadslot-/Bildservice, Bildvorschau sowie weiter nutzbarer HTTPS-Adresse;
- großflächiger nativer Editor mit Markenbühne, Tastaturabständen und sichtbarem Entwurf;
- Schließen nach erfolgreichem Speichern ausschließlich über dessen bestätigten Callback, nicht aus „busy vorbei / kein Fehler vorhanden“ abgeleitet.

Name, Untertitel, Sortierzahl, Bildadresse und bestehende Freigaben bleiben pflegbar. Der Upload startet bei Auswahl; die Kategoriezuordnung erst beim Speichern. Nicht gespeicherte Assets können Speicher belegen und werden durch Abbrechen nicht gelöscht.

Schutzgrenze bleibt: Eine bestehende sichtbare Kategorie kann auf Android noch nicht ausgeblendet oder gelöscht werden. Dafür fehlt weiterhin ein servereigener, gegen konkurrierende neue Produktzuordnungen abgesicherter Referenzablauf. Den vorhandenen Schutz nur für optische iOS-Parität zu entfernen wäre keine saubere Lösung. Neue Kategorien können verborgen angelegt und später sichtbar geschaltet werden. Vollständige Kategorie-CRUD-/Reorder-Parität bleibt offen.

## Entwickler: getrennte Verantwortlichkeiten

`model/catalog/MerchPriceEditing.kt` definiert SDK-freie Fenster/Entwürfe, einen schmalen Dokumentport und die exakte Eingabevalidierung. `MerchPriceMutation` erstellt die erlaubten Preis-/Kostenänderungen ohne SDK. `MerchPriceEditorRepository` bindet ein geladenes Fenster an eine nicht persistierte Version und prüft öffentlichen Produktstand und privaten Kostenstand vollständig.

`FirestoreMerchPriceGateway` liest nur mit `Source.SERVER`, verweigert Cache-/Pending-Snapshots und bindet den Zugriff an das beim Öffnen angemeldete Konto. Er liest Produkt, Kosten und gegebenenfalls Kategorie innerhalb der Transaktion vor sämtlichen Schreibzugriffen. Änderungen an Preis/Kosten, Bestand oder sonstigen Produktfeldern durch andere Bearbeiter führen zum Konflikt statt Überschreiben. Eine inzwischen fehlende/ausgeblendete Kategorie verhindert die Änderung eines sichtbaren Pieces. Der endgültige Ownerzugriff bleibt bei den vorhandenen Rules.

Die Transaktion schreibt öffentliche Preise nach `merchandise` und private Stück-/Variantenkosten nach `merchandiseCosts`. Bekannte veraltete öffentliche Kostenfelder werden entfernt und, falls vorhanden, einmalig im privaten `legacyPublicCostBackup` gesichert. Sie dienen niemals als Eingabe-Fallback für unbekannte private Kosten. Unbekannte öffentliche/private Felder und vorhandene `pricingPlan`-Daten bleiben erhalten. Das CAS-geprüfte private Dokument wird vollständig zurückgeschrieben: ein verschachteltes Merge würde absichtlich geleerte Variantenkosten stehen lassen. Keine Order-, Zahlungs-, Bestands- oder Freigabeschreibzugriffe.

`MerchPriceEditorViewModel` besitzt Busy-/Entwurfs-/Konflikt-/Bestätigungszustand, Generation und Invalidierung; keine Firebaseinitialisierung. Der Dialog verdrahtet die konkreten Adapter in einem separaten ViewModelStore. Bei Kontowechsel werden private Werte und Fenster verworfen, späte Rückgaben ignoriert und Auth-Beobachter entfernt. Der bestehende Maintenance-ViewModel delegiert Kategorie-Uploads an seinen bisherigen Bildadapter; die Kategorieoberfläche prüft die Ziel-ID vor Übernahme einer Uploadantwort.

Keine neuen Frameworks oder Provider, keine automatische Produktion, Shopify-Anbindung, Preisempfehlung oder Cloudaktivierung. Laufzeitkosten: zusätzliche serverlesende Ownerzugriffe beim Öffnen und transaktionale Zugriffe beim Speichern; Bildauswahl nutzt weiterhin Storage/Uploadslots. Kein garantierter Eurodeckel für Firebase. Während dieser Arbeit ausschließlich lokale Emulator-/Testdaten verwendet.

## Nachweise

- 23 gezielte Kotlin/JVM-Tests bestanden: Cent-/Währungsgrenzen, unbekannt vs. null, Slugs, private statt öffentliche Kostenquellen, Erhalt unbekannter Felder und Verkaufs-/Bestandsflags, verschachteltes Leeren, notwendige positive Preise/Kosten, öffentliche/private Konflikte, Kontowechsel/späte Laderückgabe, unzulässige Variantenänderung, konkurrierende Fenster, Antwortverlust und private Legacy-Sicherung. Diese prüfen den tatsächlich produktiv verwendeten SDK-freien Repository-/Mutationscode mit injiziertem In-Memory-Port; kein Android-Firebase- oder Gerätetest.
- 8 Firestore-Emulator-Tests bestanden: öffentliche/private Atomizität und verschachteltes Leeren, Kunden-/Gastleserechte, verweigerte Admin-/Kundenmutation, Versionskonflikte, Kategorienfreigabe, konkurrierende Transaktionen sowie Owner-Metadatenpflege. Prüft die bestehenden Rules und den entsprechenden Web-SDK-Transaktionsvertrag, nicht die Android-UI oder den Android-SDK-Adapter auf einem Gerät.
- Android-Debugkompilation und Detekt erfolgreich, vollständiger lokaler statischer Qualitätslauf und `git diff --check` bestanden. iOS-Quellen in diesem Schritt unverändert; kein neuer iOS-Build behauptet. Hauptlauf mit Tests: 36 Aufgaben, 14 Sekunden.

Protokolle auf SSD: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/android-catalog-pricing-{tests,emulator,static}.log`.

Gezielt lokal wiederholen:

```sh
/Volumes/SkyOS-Workspace/gradle-skyos --offline --no-daemon -Pandroid.builder.sdkDownload=false :androidApp:testDebugUnitTest --tests com.nash.skyos.catalog.MerchPriceEditorTest :androidApp:compileDebugKotlin detektAll
```

Emulatorkonfiguration `firebase.catalog-emulator.json` verwendet ausschließlich `127.0.0.1:8187`, Projekt `demo-skydown-catalog`. Der Test verweigert den Start ohne den passenden lokalen Emulatorhost:

```sh
./functions/node_modules/.bin/firebase emulators:exec --project demo-skydown-catalog --config firebase.catalog-emulator.json --only firestore 'node --test functions/tests/android-catalog-prices.emulator.test.js'
```

Dabei den vorhandenen JDK-21-/Emulatorcache auf Yotta verwenden, keine Produktionsprojektkennung einsetzen. Die explizite Testfreigabe dieses Arbeitsschritts ersetzt nicht die Betreiberentscheidung für spätere Testläufe.

## Noch offen

Manuelle UI-/Tastatur-/Großschrift-/Screenreader- und Geräteabnahme, tatsächlicher Android-Firebase-Transport, echte Uploads und die konkreten produktiven Ownerclaims wurden nicht ausgeführt. Unverifizierbare bzw. fehlende Kostenwährung bei vorhandenen Beträgen blockiert das Preisfenster; es gibt keine automatische Umdeklarierung. Volle Preisplan-/Währungs-/Veröffentlichungs-/Finanzexport-Parität, Kategorie-Ausblenden/Löschen mit Referenzprotokoll und vollständige Lokalisierung sind nicht erledigt. Daher keine vollständige 1:1- oder Releasefreigabe der gesamten App.
