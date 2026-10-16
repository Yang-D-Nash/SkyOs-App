# Bestellübersicht: Karten und Pagination-Fehler

## Umsetzung

- ManualMerchOrderCard ist ein eigenständiger, wertbasierter UI-Baustein auf SkydownDisclosureSection. Eigener Aufklappzustand, gemeinsame Touch-/Typografie-/Kontrast-/Motiongrundlage. Adresse/Bestell-ID/Artikel bleiben auswählbar; keine privaten Finanzdaten ins Kartenmodell aufgenommen.
- Der vorhandene Navigationsweg zur manuellen Abwicklung bleibt nur für manual + confirmed sichtbar. Die Karte bestätigt/ändert keine Zahlung und fordert ausdrücklich Abgleich von Erstattungen, Adresse, Variante und schon erfolgter Lieferantenübergabe. Serverautorisierung bleibt notwendig.
- Nicht bestätigte Zahlung und Hinweise vor Produktion nutzen gemeinsame Statuskarten statt nur kompakter farbiger Textzeilen.
- Listenansicht komponiert Karten, Loader/Fehler/Leerzustand und Pagination. Kein Treffer in geladenen Bestellungen erhält ein StatePanel mit Suche-leeren-Aktion; das ist keine globale Datenbanksuche.
- Store merkt ausdrücklich, ob die fehlgeschlagene Anfrage eine Folgeseite betraf. Retry wiederholt dann dieselbe Pagination-Operation mit bestehendem Cursor und vorhandenen Einträgen. Initial-/Refreshfehler behalten die vorhandene Strategie des Leerens. Kein neuer automatischer Retry oder Hintergrund-Polling.
- Kontoänderung setzt auch den Pagination-Fehlermodus zurück. Vorhandene Generations-/UID-Prüfungen, Repository und Datenvertrag bleiben bestehen.

## Grenzen und Abnahme

Verifikation: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/order-list-integration-final-ios.log`), alle fünf statischen Boundaryguards, Shop-Guard-JS-Syntax und Git-Whitespaceprüfung erfolgreich. Das ist keine funktionale/visuelle Abnahme.

Kein Beweis aktueller Zahlung/Erstattung durch einen geladenen Snapshot. Keine neue Lieferantenanbindung, kein Zugriff auf echte Bestellungen, keine öffentliche/private Schemamigration. Der neue Kartenbaustein ist im Shop-Boundaryguard enthalten. Preview mit Testwerten vorbereitet, nicht gerendert oder funktional abgenommen.

Offen auf Gerät/Backend: Erstladen/Refreshfehler, Folgeseitenfehler + Retry, Suche über geladene Daten, lange Artikel-/Adresswerte, große Schrift/VoiceOver, Expand/Navigation und Kontowechsel während Requests. Betreiber übernimmt funktionale Abnahme; keine automatisierten Tests ausgeführt. Android unverändert.

Änderungen lokal auf main, kein Commit/Push, keine Installation und kein Cloud-Rollout.
