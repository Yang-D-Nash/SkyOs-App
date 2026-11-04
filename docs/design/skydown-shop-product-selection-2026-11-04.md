# Shop → Produkt → Variante: gleiche Auswahl, aktuelle Quelle

Stand: 04.11.2026. Lokale Fortsetzung des
[Screenplans](skydown-screen-direction-2026-11-04.md), kein Release oder Live-Katalogeingriff.
Umfang: bestehender eigener Shop, Produktdetail, Farben/Größen/Menge, Bildauswahl und lokales
Hinzufügen zum Warenkorb. Checkout, Zahlungsanbieter und manuelle Produktion bleiben unverändert.

## Für Käufer

- Die vorhandene Skydown-Produktbühne, beschriftete Auswahlflächen, Tast-/Auswahlreaktionen,
  Bildzoom und endliche Warenkorbrückmeldung werden weiterverwendet. Keine neuen Neonflächen,
  dauernden Shimmer oder behaupteten 3D-Kleidungsmodelle.
- Farben und Größen stammen aus den tatsächlichen Varianten. Eine vorbereitete, derzeit
  unverkäufliche Variante bleibt zum Anschauen sichtbar. Bekannter Vorschaupreis und
  Kaufberechtigung sind getrennt; „Variante nicht verfügbar“ erklärt diesen Zustand beidseitig.
- Bei Aktualisierungen bleibt eine weiterhin vorhandene Auswahl erhalten, auch wenn nur
  Großschreibung oder Leerzeichen eines Labels geändert wurden. Eine entfernte Farbe wird
  nicht durch eine andere ersetzt. Eine nicht mehr passende Größe wird gezielt zurückgesetzt.
- Die Farbe steuert ihre eigenen Bilder. Bilder der exakten Größe werden innerhalb derselben
  Farbe bevorzugt; fehlende Farbbilder verwenden die ausdrücklich als allgemein bezeichnete
  Produktansicht. Kein Bild einer anderen Variante wird als ausgewählte Farbe ausgegeben.
- Alle Galeriezulieferungen werden auf HTTPS ohne Zugangsdaten geprüft, dedupliziert und auf
  acht Bilder begrenzt. Ein fehlendes brauchbares Bild bleibt eine Platzhalter-/Hinweissituation.
  Die eigentlichen Produktpixel werden nicht umgefärbt, zugeschnitten oder künstlich verändert.
- Das geöffnete Detail verwendet das aktuell eindeutig geladene Produkt statt eines alten
  Öffnungssnapshots. Entfernte, versteckte oder mehrdeutige Produkte zeigen auf beiden Seiten
  eine verständliche Karte mit „Zur Kollektion“, keinen alten Preis und kein stilles Schließen.
- Menge ist auf 1–10 begrenzt. Ein unberechenbarer Gesamtpreis, ungültige Auswahl, geschlossener
  Shop oder fehlende Anmeldung darf kein Hinzufügen freigeben. Große, aber endliche Stückpreise,
  deren Multiplikation überläuft, werden ebenfalls abgefangen.
- Ändert sich der Preis oder die Währung einer bereits enthaltenen identischen Variante, wird
  der alte Warenkorb weder still umgebucht noch mit dem alten Preis aufgestockt. Der Hinweis
  führt zum Warenkorb: alten Eintrag entfernen und bei Bedarf zum aktuellen Preis neu auswählen.
  Die abgewiesene Addition verändert die vorhandenen Zeilen nicht.

„Im Warenkorb“ bleibt eine lokale Speicherbestätigung, keine Bestellung oder Zahlung. Bestehende
Warenkorb- und Checkoutzustände werden durch Produktupdates nicht automatisch neu bepreist.
Ein ausgeblendetes/entferntes Detail erhält keine neue dauerhafte Entwurfspersistenz; verschwindet
seine Detailansicht, können deren lokale Größen-/Mengen-/Galeriestände enden. Native Gesten und
Zustandswiederherstellung nach Prozessende sind separat zu prüfen.

## Für Entwicklung

Die gepaarten SDK-freien `MerchProductOptions`-Policies besitzen ausschließlich Ableitungen:
Optionen, kanonisch behaltene Labels, Vorschauvariante, Bildquellen und Vergleich der angezeigten
mit der aktuell geladenen Kaufquelle. Keine Datenbank-, Bildlade-, Player- oder Zahlungsinstanz
wird dort konstruiert. SwiftUI und Compose verwenden dieselben Regeln und gemeinsame Fixturedaten.

`samePurchaseSource` verlangt eine nichtleere gleiche Produkt-ID, gleichen Stückpreis und
normalisierte Währung, gleiche Veröffentlichungsflags und gleiche Varianten. Reine andere
Produktmetadaten dürfen aktualisiert werden. Der Vergleich ist weder ein Serverversionstoken
noch eine Berechtigung. Aktuelle Sichtbarkeit wird vom bestehenden Featureowner aufgelöst.

Auf iOS beobachtet `ShopProductDetailDestination` den vorhandenen `MerchandiseViewModel` und
löst die Auswahl anhand genau einer stabilen ID auf. Der Produktname ist kein Identitätsschlüssel.
Ein eigener Initialisierungsmarker verhindert, dass `nil == nil` die erste Auswahlinitialisierung
überspringt; identitätslose Produkte erhalten dadurch trotzdem keine Kaufberechtigung.

Auf Android bleibt `selectedItem` eine ausgewählte Identität mit Öffnungsfallback. Tatsächliche
Detaildaten kommen ausschließlich aus der eindeutigen aktuell sichtbaren Liste; andernfalls
erscheint `MerchProductUnavailableDialog`. Der ViewModel-Addpfad vergleicht vor dem bestehenden
Speichercommit noch einmal mit dem eindeutig geladenen Produkt und der tatsächlichen aktuellen
Rolle/Sichtbarkeit. Es gibt keinen neuen Listener oder zusätzlichen Katalogread.

Angezeigte Kaufaktionen und Rückwege tragen Anmeldesitzung/Generation, nicht nur UID. Beide
Plattformen prüfen den Kontext vor der Addition und vor Veröffentlichung ihrer Erfolgsmeldung.
Android friert Callbackidentitäten als lokale Werte ein; ein alter Callback darf nicht eine
inzwischen neu gelesene Delegated-State-Identität als seine ursprüngliche ausgeben. Die bestehende
Persistenzprüfung vor/nach dem Speichern bleibt erhalten. Alte A→B→A-Aktionen können dadurch
nicht aus UID-Gleichheit wieder freigegeben werden. Diese UI-Gates ersetzen keine Backendregeln.

Der KMP-Resolver lehnt jetzt wie iOS global leere oder doppelte Varianten-IDs ab. Exakte
normalisierte Größe/Farbe muss weiterhin genau eine Variante ergeben. KMP-Vorschau bleibt
verfügbarkeitsneutral; Kaufpolicies prüfen `availableForSale` separat. Es wurden keine neuen IDs
erfunden und keine bestehenden Bestell-/Katalogreferenzen verändert.

`MerchCartAddition` und `MerchCartSelectionPolicy` blockieren einen veralteten bestehenden
Zeilenpreis mit typisiertem `priceChanged`/`PRICE_CHANGED`. Sie prüfen außerdem Menge und
endliche Multiplikation einschließlich des prospektiven Mengenmerges. Der allgemeine
`CartUseCase` wurde nicht zu einem stillen Repricingmechanismus umgebaut. Anzeige-Doublewerte
werden damit nicht zu einem neuen Cent-/Steuer-/Währungsumrechnungsmodell erklärt.

Fokussierte Bausteine: Swift Options 64 Zeilen, Kotlin Options 49, iOS-Destination 56,
Android-Unavailable-Dialog 33. Neue Budgets 100/100/100/80; keine bestehenden Limits erhöht.
Die großen Alt-Roots sind dadurch nicht pauschal modularisiert oder hygienisch abgenommen.

## Lokale Nachweise

Belegordner: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/shop-product-selection/`.

| Prüfung | Tatsächlicher Umfang | Beleg |
| --- | --- | --- |
| Gemeinsame Auswahl-/Kaufquellen-/Warenkorbfixture | 13 Options-, 17 Quellen- und 9 Warenkorbfälle, identische Erwartungen für beide tatsächlichen Produktionspolicies | `scripts/tests/fixtures/merch-product-options.json` |
| Swift Produktionsregeln | 192 Assertions mit tatsächlichen DTOs, Resolver, Options und CartAddition; DocumentID lediglich durch Compile-Shim ersetzt | `swift/results.log` |
| Bestehende Swift-Speicherregression | Tatsächlicher Resume-Store mit Speicheradapter: Save-before-success, Speicherfehler/Retry, Kontowechsel/A→B→A, bestehender Checkout bleibt erhalten | `swift-cart-regression.log` |
| Android gezielte Regression | 28 Tests in 6 Klassen, keine Fehler oder Skips; Fixture, Cartpolicy, Commit, Mutation und endliche Rückmeldung | `android-build-tests-final.log`, gesicherte `junit-results/` |
| KMP bestehender Resolververtrag | 7 Hosttests der betroffenen Auth-/Variantenklasse, keine Fehler oder Skips | `shared-variant-regression.log`, gesicherte `junit-results/` |
| Native Kompilierung | Android Debug-/Release-Kotlin und beide Ressourcen offline; vollständiger unsigned iOS-Debugbuild für generisches Gerät erfolgreich | `android-build-tests-final.log`, `ios-build-final.log` |
| Statische Prüfung | Alle 69 Quellguards, Apple-Ressourcensyntax und Diff-Whitespace grün; neue Optionen-/Quellen-/Locale-/Budgetverträge | `source-checks-final.log` |

Die Fixture ist ein tatsächlicher Android-Testinput mit relativer Pfadsensitivität. Ein geändertes
Fixture darf nicht durch einen alten Up-to-date-Bericht scheinbar geprüft sein. Neue DE-/EN-Copy
ist in vier Tabellen abgestimmt, nicht in jeder unterstützten Sprache vollständig revidiert.

Ein begrenzter unabhängiger Quellenreview fand die Android-Auto-Dismiss-Asymmetrie, fehlendes
Postresult-Gating und den Multiplikationsrandfall; diese Punkte wurden korrigiert und statisch
erneut geprüft. Kein vollständiger Audit der App, Firebase oder sämtlicher finanzieller Pfade.

## Für Product Owner: Grenzen

Keine echte Bestellung, Zahlung, Anmeldung, Nachricht, Bildabfrage oder Firebaseoperation wurde
für diese Tests ausgelöst. Es gab keine Installation, Git-Sicherung/Push, Remote-CI, Server-/Rules-/
Storeveröffentlichung oder Änderung an Liveprodukten. Main bleibt lokal uncommittet bei `4e619d36`.

Vorhandene Skydown-Tokens, Bildbühne, Lottie-/Motiongates und native Controls bleiben erhalten.
Keine neue Runtime, Aboaktivierung, Bilddatei oder Rive-Releasefreigabe. Bestehende Katalog-/Bild-/
Providerzugriffe der laufenden App bleiben unabhängig davon kostenrelevant; kein Eurodeckel.

Offen bleiben echte Geräte-/Scroll-/Sheet-/Tast-/Zoom-/Accessibilityabnahme, Prozessneustart,
mehrere Geräte, Performance/Energie und echte Provider-/Zahlungsabläufe. Aktuelle Quell-/Build-
und Speicherprüfungen beweisen keine visuelle 1:1-Parität oder vollständige Fehlerfreiheit.
Die bisherigen Gesamt-Detektbefunde wurden hier nicht erneut abgenommen; der iOS-Build meldet
weiterhin den bekannten AppIntents-Metadatenhinweis.
