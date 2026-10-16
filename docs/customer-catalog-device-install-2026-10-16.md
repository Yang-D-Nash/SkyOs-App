# Aktuelle Käufer-Katalogversion auf Yangs iPhone

Auftrag: aktuelle Version installieren, sofern der Käufer die Kollektion ansehen und Größen/Farben wählen kann.

Read-only-Katalogabgleich: 17 sichtbare Pieces, drei sichtbare Kategorien, 33 Colorways, 149 Varianten mit jeweils zwei Bildadressen, vorhandene Größentabellen und positive EUR-Preise; errors leer. 15 Pieces verkaufsseitig vorbereitet, Full-Zip und Tank weiterhin Vorschau. Store false und Ownerfreigabe false unverändert.

Quellprüfung: ShopView verbirgt Katalog nicht mehr hinter geschlossenem Store; Nicht-Admins erhalten sichtbare Katalogstücke. MerchandiseDetailView liest Größen und Farben einschließlich Vorschauvarianten; Bilder/Preise über exakte Auswahl, Kaufbereitschaft separat. Keine Runtime-/Geräteabnahme daraus ableiten.

Signierter aktueller iOS-Debug-Build erfolgreich: `/tmp/skyos-customer-catalog-install-20261016.log`. Erstinstallation scheiterte durch unterbrochene CoreDevice-Verbindung; erneute Geräteliste bestätigte das Ziel verfügbar, zweiter Installationsversuch erfolgreich. Ziel: iPhone von Yang D. Nash, `00008140-000A05163E98801C`; Bundle `com.skydown.ios`, bestätigte databaseSequenceNumber `3892`. Keine Deinstallation, kein Datenreset, kein Appstart oder funktionaler Test, keine Veröffentlichung. Alle bis dahin im Build enthaltenen lokalen UX-/Designänderungen mitinstalliert.

Betreiberabnahme offen: als normaler Käufer Shop öffnen → MAIN-Piece → Größen/Farben auswählen → passende Bilder prüfen. HORIZON absichtlich eine Stofffarbe; Modellausnahmen wie Sweatshirt Faded Black bleiben. Geschlossener Shop erlaubt keine Bestellung. Keine Shopöffnung/Zahlung/Produktion ausgeführt. Arbeit auf main, kein Commit/Push.
