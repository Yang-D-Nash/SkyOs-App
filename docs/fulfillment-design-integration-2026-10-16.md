# Manuelle Abwicklung: Komponenten und klare Rückmeldungen

## Umsetzung

- Referenz, Kostenwährung, Produktion/Versand/weitere Kosten und Tracking verwenden die gemeinsamen Felder. Technische Eingaben ohne Satzkorrektur, Währung mit Großschreibung. Bestehende Form-Tastaturleiste bleibt allein zuständig.
- ManualFulfillmentCostInput enthält die vorherige Kostenprüfung unverändert in einem Foundation-Modul: leer bleibt nil, 0 bleibt 0; endlich/nichtnegativ, höchstens 1.000.000 und Centgenauigkeit mit bestehender Rundungstoleranz. Store und direkte Feldhinweise verwenden denselben Parser. Kein neuer Steuersatz, Währungsumrechnung oder Gewinnmodell.
- Store-Feedback ist explizit information/success/error. Die Oberfläche klassifiziert nicht anhand von Nachrichtentexten und behauptet bei geladenem Stand keinen Speicherungserfolg. Serverzugriffsfehler, Feedback und Zustellprotokoll verwenden Statuskarten mit vollständigem Text.
- Dokumentieren/Neuladen verwenden vorhandene Markenbuttons in adaptiver Aktionsgruppe. Neuladen behält die Verwerfen-Bestätigung, unklare Save-Antwort sperrt weiterhin die Bearbeitung bis zum erneuten Laden.
- Die rein lesende Historie ist ein eigener Baustein mit Werten und Refresh-Callback. Speicherung, Authkontext und Abfragen bleiben im vorhandenen Store/Repository. Die Begrenzung auf 25 Revisionen und Fehlermeldungen bleiben erhalten.
- notificationBusy verhindert parallele Zustellstatus-Abfragen, zeigt Ladefeedback und sperrt den Button. Kein Nachrichtennachversand, keine neue Produktion und keine Zahlung werden ausgelöst.

## Grenzen

Verifikation: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/fulfillment-design-final-ios.log`), alle fünf statischen Boundaryguards, Shop-Guard-JS-Syntax, Git-Whitespaceprüfung sowie Deutsch-/Englisch-Stringdateiprüfung erfolgreich. Kein Nachweis funktionaler Sicherheit oder visueller Fehlerfreiheit.

Keine funktionale Abnahme von Serverantworten, Authwechseln, Revisionkonflikten oder Fehler-/Reloadabläufen. Keine Veröffentlichung von Backend/Rules, kein Zugriff auf echte Bestellungen. Private Kosten bleiben im vorhandenen Owner-Repository; öffentliche Datenverträge wurden nicht geändert. Bestehende Auth-/Rollenautorisierung ist nicht durch diese UI-Arbeit neu bewiesen. Weitere native Plattform bleibt unverändert.

Geräteprüfung offen: große Schrift/VoiceOver, negative/überpräzise/zu hohe Beträge, leere Kosten vs. Null, Tracking, Speichern, unklare Antwort, Historien-/Zustellfehler, Verwerfen und Kontowechsel. Deutsche/englische Kostenfehlermeldung lokalisiert; restliche bestehende Admintexte bleiben überwiegend Deutsch.

Lokal auf main, keine Tests, kein Commit/Push, keine Installation oder Live-Änderung. Statischer Shop-Guard umfasst neuen Historienbaustein und SDK-freien Kostenparser.
