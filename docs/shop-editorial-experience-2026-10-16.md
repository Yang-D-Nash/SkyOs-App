# Shop: visuelle kuratierte Auswahl

ShopLandingCuratedModule ist aus ShopView als eigenständige SDK-freie Präsentation ausgelagert. Die bestehende kuratierte Auswahl zeigt nun Produktbilder statt reiner Textzettel. ShopEditorialArtwork nutzt die vorhandene Override-/Katalogbildquelle mit vollständiger scaledToFit-Darstellung und neutralem Shirt-Symbol bei fehlendem/fehlerhaftem Bild. Kein generiertes Produktbild, kein neuer Katalog oder Upload.

Die Piece-Leiste bleibt horizontal, verwendet LazyHStack und größere Bild-/Textflächen. Accessibility-Schrift erhält breitere Karten und ungekürzte Namen. Preise und vorhandene Währungsdarstellung bleiben unverändert; kein Nachweis fachlicher Preis-/Steuerkorrektheit. Die Highlightüberschrift ist adaptiv, der Hauptproduktname nutzt Markentypografie und darf mehrzeilig sein. Produktdetailcallback und Reihenfolge unverändert; keine Checkout-/Variantenänderung.

Bildabrufe in der kuratierten Leiste sind zusätzliche mögliche Netzwerkanfragen; LazyHStack ist keine Garantie für feste Speicher-/Trafficgrenzen. Bestehende Original-URLs werden nicht automatisch in Thumbnails umgewandelt. Bilder müssen weiterhin angemessen komprimiert sein. Keine künstlichen Verkäufe, Rabatte, Verknappung oder Empfehlungen ergänzt.

Beide Module im Screen-Komponentenguard. Keine funktionalen Tests, Installation, Cloudänderung oder Gitübertragung; Android unverändert. Visuelle Abnahme echter Kollektionen, großer Schrift und Bilder sowie Preis-/Varianten-/Checkoutabnahme bleiben offen.

Verifikation: generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/shop-editorial-experience-ios.log`, BUILD SUCCEEDED). Sechs statische Boundaryguards, DE-/EN-Stringprüfung und Git-Whitespaceprüfung erfolgreich. Lokal auf main, ohne Commit/Push.
