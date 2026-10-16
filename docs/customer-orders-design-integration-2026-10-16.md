# Kundenbestellungen: UI-Integration und modularer Schnitt

## Umsetzung

- OrderView komponiert Hero, Checkout-Hinweis, Zustandsanzeige und Bestellkarten; die vorher rund 800 Zeilen liegen jetzt in fokussierten Dateien. OrdersOrderCard bleibt für Bestellinhalte verantwortlich, Overview-/Detailkomponenten für jeweilige UI-Hierarchie.
- Lade-/Fehler-/Leerzustände verwenden SkydownStatePanel mit vorhandenem Retry und Supporthinweis. Sektionen, passive Badges, Next-Step-Status und technische Details verwenden gemeinsame Section-/Status-/Disclosurekomponenten.
- Meta-Zeilen und Badgegruppen nutzen adaptive Layouts für große Schrift; Metawerte sind auswählbar und können umbrechen. Die Karte erhält zusätzlich die Bestell-ID als lokale SwiftUI-Identität, damit der Aufklappzustand bei neu belegtem Listenindex nicht derselben Positionskarte zugeordnet bleibt. Fehlende IDs nutzen weiter einen Indexfallback; kein Ersatz für korrekte persistierte IDs.
- Der Checkout-Rückkehrhinweis verwendet ein neutrales Info-Symbol und erklärt explizit, dass die Rückkehr keine Zahlungsbestätigung ist. Message/Schließen bleiben erhalten.
- Bestellstatusformatierung liegt SDK-frei unter Models/Order mit featurebezogenen String-Helfern. Bestehende Statuszuordnung und Completed-/Fulfillment-/Paymentpriorität wurden nicht geändert. Eine ungenutzte private Order-Erweiterung wurde entfernt.
- Schutz gegen direkte Zahlungsbestätigung/Abschluss/Löschen wird im statischen Guard auch für die extrahierte Bestellkarte geprüft, nicht nur für den Root. Keine neuen Datenzugriffe in Präsentationsdateien.

## Unverändert und offen

Verifikation: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/customer-orders-integration-final-ios.log`), alle fünf statischen Boundaryguards, Guard-JS-Syntax, Deutsch-/Englisch-Stringdateiprüfung und Git-Whitespaceprüfung erfolgreich. Kein Funktions-/Sicherheits-/Kontrastnachweis.

Bestehender OrderViewModel/OrderService und öffentliche/private Datenverträge bleiben unverändert. Owner-Abwicklungsnavigation bleibt an Ownerstatus sowie manual/confirmed gebunden; das ist UI-Gating, keine neue serverseitige Sicherheitsgarantie. Lieferantenkosten werden nicht hinzugefügt.

Historische Shopify-Referenzen können weiterhin im technischen Detailmodell angezeigt werden; ihre Migration ist nicht mit dieser UI-Aufteilung erledigt. Bestehende Summendarstellung verwendet EUR-Texte; Währungs-/Beleg-/Steuerabgleich ist nicht durch neue Komponenten gelöst. Statussemantik, Completed-Flag, Listener-/Sitzungsisolation und kundenbezogene Zugriffskontrolle brauchen weiterhin fachliche bzw. funktionale Abnahme.

Offen: Gerät mit großer Schrift/VoiceOver, lange Artikel/Adressen, Checkout-Abbruch/Rückkehr, ausstehende/fehlgeschlagene/erstattete Zahlungen, Navigation, Tracking und Konto-/Listenwechsel. Keine Test-Suite, Installation, echten Bestellzugriffe oder Cloud-Veröffentlichung. Änderungen lokal auf main, kein Commit/Push. Android unverändert.
