# Bestellübersicht und Bestelldetails — 06.11.2026

## Umfang

Lokale Fortsetzung der Shop-/Checkoutwelt auf Android und iOS: kompakte Bestellkarten, ausdrücklich geöffnete Details, gemeinsame Lesekomponenten und begrenzte Darstellung der bereits geladenen Bestellungen. Keine neue Datenquelle, Bestellmutation, Zahlungs-/Versandentscheidung oder Statusautomatik.

## Für Nutzer

- Der Bestelleinstieg verwendet das vorhandene transparente Skydown-Logo, die gemeinsame Editorial-Titelrolle, Shop-Horizontnaht und Lichtwelt. Aggregate beziehen sich weiterhin ausschließlich auf geladene Datensätze, nicht auf Zahlungsbestätigung oder vollständige historische Umsätze.
- Jede Karte zeigt zuerst Titel, Datum/Stückzahl, gespeicherten Gesamtbetrag sowie Zahlung und Versand als getrennte Fakten. Fehlender Zahlungs-/Versandstatus heißt „Nicht angegeben“. Ein fehlender oder nicht endlicher Gesamtbetrag wird nicht als 0 € ersetzt. Das vorhandene `isCompleted`-Merkmal bestätigt keine Zahlung.
- Für Käufer führt der erste Artikelname die Karte; Owner sehen weiter die Käuferidentität. Der vollständige Kundenname und die vollständige Bestellreferenz bleiben in den Details lesbar. Es wird keine Rechnung oder erfundene Bestellnummer erzeugt.
- „Bestelldetails“ öffnet Kontakt/Adresse/Versandangaben, alle Artikel mit Menge/Farbe/Größe und gespeichertem Einzelpreis sowie vorhandene Summen/Steuerangaben. Lange Werte dürfen vollständig umbrechen und Metadaten bleiben kopierbar. Kein Errechnen eines fehlenden Gesamtbetrags oder einer neuen Marge.
- Referenzen und optionale Angaben sind separat aufklappbar. Historische Provider-/Shopreferenzen bleiben erhalten; sie wurden nicht gelöscht und aktivieren keine Shopifyintegration.
- Eine vorhandene Sendungsverfolgung ist vor den Details direkt erreichbar, wenn Sendungsnummer und eine nach dem bestehenden HTTPS-/Host-/Credentialkriterium zulässige URL vorliegen. Das Öffnen bleibt eine Nutzeraktion. Ein Link beweist keine Lieferung oder Echtheit des Versandstatus.
- Auch Android zeigt jetzt sechs geladene Bestellungen pro Seite wie iOS. Geöffnete Details werden über bekannte IDs bei Seitenwechsel/Wiederöffnung beibehalten. Nach Kontowechsel wird der lokale Darstellungszustand neu aufgebaut.
- Ein vorhandenes Benachrichtigungsziel öffnet genau einen eindeutig identifizierten geladenen Eintrag auf der passenden Seite. Fehlende Ziele bleiben ausstehend; doppelte oder fehlende IDs werden nicht einer anderen Bestellung zugeordnet. Das lädt keine fremde Bestellung nach und führt keinen neuen Kauf aus.

## Für Entwickler

Paired `OrdersPresentationState` ist SDK-frei und besitzt nur Sechserfenster, explizite Detailauswahl, ID-Reconciliation und einmaligen Fokus. Fokus auf dasselbe Ziel überschreibt keine manuelle Seitenauswahl bei späteren Datenupdates; ein geändertes Ziel darf neu fokussieren. Schlüssel für eindeutige, fehlende und mehrdeutige Zeilen sind getrennte Namensräume. Nicht identifizierbare Detailzustände werden bei Reconciliation nicht wiederverwendet.

Native Owner gleichen den Zustand nur mit einer vollständig geladenen, fehlerfreien Liste ab. iOS nutzt Scrollziel-IDs, Android den passenden Eintrag der neuen Seite. Die UI wird an vorhandene Accountgenerationen gebunden; auch die Android-Auswahl des Fulfillmentdialogs wird bei neuem Accountscope verworfen. iOS entfernt dann den alten generischen Post-Checkout-Hinweis. Die Datenberechtigung und verspätete Serverantworten bleiben Verantwortung der vorhandenen ViewModels/Repositories/Rules.

`OrdersOrderSummary` und `OrdersItemList` sind kleine native Lesebausteine. Androids frühere große private Bestellkarte liegt jetzt als `OrdersOrderCard.kt` separat und nimmt nur das vorhandene Ordermodell, Darstellung/Ownerflag, Detailtoggle und Trackingcallback entgegen. Das Plattformöffnen bleibt im Screen. Der Root sinkt von ungefähr 700 auf unter 330 Zeilen; der neue Card hat eine 200er-Grenze. iOS-Budgets wurden von 220/400 auf 200/330 Zeilen für Root/Card verschärft, nicht angehoben. Der ungenutzte Swift-Sectionwrapper und alte Android-Card-/Statuspill-/Formathelfer wurden im betroffenen Bereich entfernt; keine pauschale repositoryweite Dead-code-Freigabe.

Vorhandene Statuslabels, historische Referenzen, Steuer-/Versand-/Preiswerte und Ownerbedingungen bleiben erhalten. Geld wird für die Anzeige im vorhandenen EUR-Vertrag lokal formatiert, nicht neu berechnet. Die Owner-Abwicklung erfordert weiter vorhandene Ownerberechtigung, manuellen Anbieter, bestätigten Zahlungsstatus und bekannte ID; Serverautorität ist davon unabhängig. Keine neuen direkten Zahlungsbestätigungs-/Löschaktionen.

## Für Product Owner

Kein zusätzlicher Firebase-Listener, Hintergrundpoll, Medienupload, Bilddownload oder Framework. Die Sechserseiten begrenzen die UI, nicht die vorhandene Datenbankabfrage oder deren Rechnung. Es gibt damit keinen neuen Kosten- oder vollständigen Katalog-/Historiennachweis. Private Lieferantenkosten, Benachrichtigungsdaten und Finanzfelder werden nicht als neue Kundeninformationen eingeführt.

Nur lokal auf `main`, uncommitted. Keine Installation, GitHub Actions, Push, Archiv/Export, Cloud- oder Storeänderung. iOS-Kompilation nur unsigned mit Kommandozeilen-Override 1.0.9/10061; geschützter 1.0.8/10060-Stand bleibt separat.

## Tatsächliche Verifikation

- Autorisierte Speicherprüfung: 8 gemeinsame Szenarien / 46 Übergänge auf beiden tatsächlichen Präsentationsverträgen. Seitenwechsel und erhaltene/geschlossene Details, geänderte/entfernte Reihenfolge, Benachrichtigungsfokus, fehlende/mehrdeutige IDs, frischer Accountscope und leere Eingaben.
- Swift: 325 Assertions erfolgreich, einschließlich nativer Integergrenzen. Nur erfundene IDs und Darstellungszustände; keine Ordermodel-/Firestore-/SwiftUI-/Tracking- oder Authinitialisierung.
- Android: 4 gezielte JVM-Tests erfolgreich, darunter dieselben Vektoren, Integergrenzen, nicht wiederholter Fokus nach manuellem Seitenwechsel und neuer Darstellungszustand ohne Änderung der Datenquelle. Kein ViewModel oder Firebase-/Orderadapter konstruiert.
- 84 Quellguards einschließlich neuem `check_orders_world_presentation.mjs`, erweiterten Bestellkarten-/Mutationsgrenzen und Apple-Strings-/Plistprüfung erfolgreich; `git diff --check` und lokale Runner-Shellsyntax sauber.
- Android Debug-/Release-Kotlin und vollständiger unsigned iOS-Debugbuild erfolgreich. Unveränderter Xcode-Toolhinweis: AppIntents-Metadatenextraktion mangels Frameworkabhängigkeit übersprungen.
- Protokolle: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/orders-world/`.
- Geschützte 10060-SHA-256 unverändert: IPA `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`, AAB `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

## Offene Abnahme

Native Sicht-/Gesture-/Performanceprüfung in Hell/Dunkel, kleiner/querer Fläche und großer Schrift, VoiceOver/TalkBack, Scrollziel nach Seitenwechsel, reale Benachrichtigungsübergabe, fehlendes Ziel außerhalb der geladenen Quelle, Kontowechsel und Trackingbrowser bleiben offen. Speicherprüfungen/Quellguards sind keine native Scroll-/SDK-/Autorisierungsabnahme. Native Disclosure-/Chromeformen und einige vorhandene Status-/Servicemeldungen sind nicht pixel- bzw. textidentisch; globale Übersetzungs- und Dateformatabnahme bleibt separat. Keine Freigabe realer Zahlungen, Rechnungen, Providerdaten oder vollständiger App-/Shopfertigstellung.
