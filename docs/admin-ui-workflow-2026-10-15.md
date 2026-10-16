# Admin-UI: Katalog bis manuelle Abwicklung

## Ziel und Grenzen

Zusammenhängendes iOS-Arbeitspaket über sechs vorhandene Adminflächen. Datenadapter,
Ownerberechtigung, Transaktionen, Preise, Variantenauswertung, Export und Fulfillment-Transitions
bleiben unverändert. Kein tatsächlicher PODpartner-Auftrag, keine Nachricht und kein Upload
durch die Entwicklungsarbeit ausgelöst. Kein neuer Abodienst oder Medienasset.

## 1. Katalogübersicht

- Ladezustand nutzt gemeinsamen StatePanel: erklärt vollständigen Serverstand als Voraussetzung.
- Sourcebezogene Lesefehler bleiben einzeln sichtbar, nun Body-Schrift statt Caption.
- Bereichswahl Pieces/Kategorien/Finanzen bei Accessibility-Schriftgröße als Menü statt enger
  Segmente. Normale Größe behält bekannte Segmente. Filter, Suche und Sortierbedingungen erhalten.
- Produkt-/Kategoriezeilen stapeln Bild, Information und Status bei großer Schrift. Kostenwarnung
  mit Text und Symbol statt nur Farbwechsel. Fehlende Kosten bleiben fehlend, keine neue Kalkulation.
- Sichtbarkeit/Entwurf/Archiv sowie vorhandene Publikationsprobleme werden weiter angezeigt.

## 2. Piece- und Kategorieeditor

- Während Upload oder Speicherung Formeingaben deaktiviert, damit laufende Operation und
  dargestellter Entwurf nicht durch neue Eingaben auseinanderlaufen.
- Sichtbares Statuspanel während Busy, ohne Fake-Prozentwerte oder Erfolg vor Serverrückmeldung.
- Interaktives Tastatur-Schließen und bestehender Keyboard-Dismiss-Toolbar auch für Zahlenfelder.
- Vorhandene Discard-/Unsaved-Changes-Sperren und Fehlermeldungen bleiben bestehen.

## 3. Bestellübersicht

- Lade-/Fehler-/Leerzustand über gemeinsame Panels; vorhandener Reloadcallback erhalten und bei
  laufendem Laden gesperrt. Kundenname als Headline, Zahlstatus als Subheadline.
- Suche bleibt ausdrücklich auf geladene Seiten begrenzt; Nachladen älterer Daten bleibt explizit.
- Nicht bestätigte Zahlung erlaubt weiterhin keine Abwicklungsnavigation. Backend bleibt Autorität.

## 4. Manuelle Abwicklung

- Body-Schrift für Store-Rückmeldung statt kleiner Caption; Text bleibt auswählbar.
- Sichtbarer Serverabgleich während Busy und Tastatur-Dismiss für Kosten-/Trackingeingaben.
- Hinweis, dass kein neuer Lieferantenauftrag ausgelöst wird. Die separate PODpartner-Handlung
  des Betreibers bleibt erforderlich. Bestehende Kontowechsel-/Revision-/Discardlogik unverändert.

## Abnahme und offene Punkte

Syntax, statische Modulgrenzen, Diff und vollständiger iOS-Debugbuild. Log:
`/tmp/skyos-iphone-20261015.QGZGEM/admin-ui-workflow-ios.log`.
Keine Testsuiten, Screenshot-/Geräteabnahme, Installation oder Cloud-/Storeveröffentlichung.

Offen: sehr große Busy-Panels auf kleinen Geräten, Fokus beim Uploadabschluss, VoiceOver-Reihenfolge,
vollständige DE/EN-Lokalisierung des bereits überwiegend deutschen Adminbereichs, Bildfehlerzustände,
Variantentabellen, Finanzdetails sowie Android-Editorparität. Live-Rules/Functions weiterhin separat.
Diese UI-Arbeit ersetzt weder Bestellung-/Zahlungsabnahme noch Backend-Rollout oder Steuerprüfung.
