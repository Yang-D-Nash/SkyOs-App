# Produktfooter und Warenkorb: adaptive Lesbarkeit

Fortsetzung: Zahlmethoden bei Accessibility-Schriftgröße einspaltig, Methodenname und Routenerklärung
ohne Zeilenkappung; explizites Selected-Merkmal für VoiceOver. Die zusätzliche ausgeschriebene
Selected-Plakette entfällt bei großer Schrift zugunsten des bestehenden Häkchens und der Semantik.
Warenkorb-Variantenbadges werden gestapelt. Mengensteuerung bleibt als zusammenhängende horizontale
Gruppe erhalten, Entfernen steht bei großer Schrift darunter. Bestätigungs-Artikelzeilen stapeln
Name und Preis und zeigen den Namen ungekürzt. Bestehende Mengengrenzen/Callbacks unverändert.
Zusätzlicher Build: `/tmp/skyos-iphone-20261015.QGZGEM/cart-payment-accessibility-final-ios.log`.

iOS PricingSummaryCard: Geld- und Textzeilen bei Accessibility-Schriftgröße vertikal; keine
gegeneinander gedrückten Label-/Betragszeilen. Geldanzeige erhält tabellarische Ziffern, ohne
Rundungs-/Berechnungs-/Währungslogik zu ändern. Artikelname bei großer Schrift ohne Zweizeilengrenze;
Artikelübersicht stapelt Betrag unter Inhalt. Normale Darstellung bleibt horizontal.

Bestellbestätigung wird scrollbar, Aktionen bei Accessibility-Schriftgröße vertikal. Bestehende
Submitting-Sperren, Callbacks und Zusammenfassung der ersten drei Artikel bleiben erhalten.
Keine neue Bestellung ausgelöst. Produktfooter: Auswahl lesbarer, Gesamtbetrag mit tabellarischen
Ziffern; pauschales „Secure buy“ ersetzt durch konkrete Bitte zur Auswahlprüfung (DE/EN).

Offen: Variant-Badges und Mengen-/Entfernenzeile im Warenkorb, Bestätigungs-Artikelzeilen,
Versand-/Zahlmethoden-Layout sowie hoher Produktfooter auf kleinen Geräten. Deshalb kein
vollständiger Accessibility- oder Checkoutabschluss. Backendpreiswahrheit unverändert.

Prüfung: Swift-Syntax, Diff/Shopgrenzen, iOS-Buildprotokoll
`/tmp/skyos-iphone-20261015.QGZGEM/cart-adaptive-quality-ios.log`.
Keine Testsuiten, Geräte-/Screenshotabnahme, Installation oder Cloud-/Storeveröffentlichung.
