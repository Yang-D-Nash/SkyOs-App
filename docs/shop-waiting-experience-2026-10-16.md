# Shop ohne veröffentlichte Pieces

ShopCollectionWaitingView ist eine SDK-freie Markenoberfläche nur für den geladenen, leeren Katalog ohne Fehler und ohne laufenden Katalogsync. Geschlossen-Zustand für Kunden und initiales Laden bleiben vorgeschaltet. Fehler gehen weiterhin durch den bestehenden Fehlerpfad. Der neue Zustand zeigt keine leeren Filter, Null-Kennzahlen oder Produktaktionen.

Ein abstraktes Shirt-Symbol und „Sound. Vision. Pieces.“ beschreiben den Merchbereich, ohne Produktbilder zu erfinden oder einen Droptermin zu versprechen. Der direkte Musikcallback wird von MainTabView verdrahtet; bei aktivem Third-Party-Media-Reviewgate wird er nicht angeboten. Keine neue Tabbar oder Nutzerchatfunktion.

Der Owner behält dieselbe ShopAdminControlsPanel mit Öffnen/Schließen, Refresh und Katalogpflege auch im neuen Leerzustand. Katalogverwaltung/Sheets, Cart-/Konto-/Settings-Toolbar und Pull-to-Refresh bleiben erhalten. Keine Preis-, Varianten-, Checkout-, Bestands- oder Backendänderung.

Die Aussage „keine veröffentlichten Pieces“ basiert auf der bestehenden MerchandiseViewModel-Kundenliste; es ist keine neue Prüfung aller privaten Entwürfe. Rollen-/Rules-Verifikation und funktionale Abnahme bleiben offen. Keine funktionalen Tests, Installation, Cloudänderung oder Gitübertragung. Android unverändert.

Verifikation: finaler generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/shop-waiting-experience-final-ios.log`, BUILD SUCCEEDED). Sechs statische Boundaryguards, DE-/EN-Stringprüfung und Git-Whitespaceprüfung erfolgreich. Lokal auf main, ohne Commit/Push. Der Nutzerchat bleibt das nächste separate Architektur-/Implementierungspaket, nicht Teil dieser Oberfläche.
