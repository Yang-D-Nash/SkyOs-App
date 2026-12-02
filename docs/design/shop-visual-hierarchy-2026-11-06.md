# Shop als zusammenhängende Skydown-Welt — 06.11.2026

## Ziel und tatsächlicher Umfang

Lokaler Gestaltungsschritt für Shop-Einstieg, kuratierte Pieces, Katalogzeilen und Produktdetail. Keine neue Shoparchitektur, Preislogik, Katalogabfrage oder Bestellfreigabe. Bestehende lokale Medien-/Releaseänderungen wurden beibehalten. Arbeit auf `main`, ohne Commit/Push, Installation, GitHub Actions oder Liveänderung.

## Umsetzung

- Shop-Einstieg nutzt dieselbe Editorial-Titelrolle und Horizontnaht wie die Medienwelt. Das vorhandene Kampagnenfoto erhält den bestehenden einmaligen Motivzug; ohne Foto wird kein zusätzliches Motiv angefordert. Transparente Originalmarke bleibt unverändert.
- Die Bewegung betrifft nur den dekorativen Kampagnenhintergrund, nicht die Produktfotos, Texte oder Bedienflächen. Bestehende Grenzen für reduzierte Bewegung, Hintergrund und Energie gelten weiterhin; keine Dauerschleife oder neue Animationsbibliothek.
- Kuratierte Pieces und Katalogzeilen haben gemeinsame native Rollen für Namen und Preise. Produktnamen werden vollständig umbrochen statt nach zwei Zeilen gekürzt. Beschreibungen bleiben bewusst kompakt. Begrenzte kuratierte Auswahl und bestehende Katalogseiten bleiben erhalten.
- Die Aktion „Farbe, Größe & Anzahl wählen“ stammt nun auf beiden Plattformen aus deutschen/englischen Ressourcen statt festem deutschen UI-Text. Andere Sprachen verwenden den vorhandenen Fallback.
- Androids Produktdetail ist keine zusätzlich eingerückte, abgerundete Dialogkarte mehr. Beide Details verwenden die vorhandene Shop-Lichtwelt; Android berücksichtigt Statusleiste und den bereits im Kaufbereich behandelten unteren Systemabstand.
- Galeriehöhe folgt der verfügbaren Breite zwischen 240 und 390 Punkten/dp. Große Schrift bzw. kompakte Höhe nutzt 240. iOS verwendet Dynamic-Type-/Size-Class-Signale, Android Schriftfaktor ab 1,5 bzw. Fensterhöhe unter 480dp. Diese nativen Schwellen sind keine pixelidentische Geometriegarantie.
- Galerie zeigt auf beiden Plattformen eine numerische Bildposition, eine separate Vollbildaktion mit mindestens 48 Punkten/dp und den 36er-Editorial-Produkttitel. Vorhandene räumliche Bühne und echte Produktbilder bleiben erhalten. Bilder werden vollständig eingepasst, nicht eingefärbt oder als erfundenes 3D-Modell dargestellt.
- Bekannter Detailpreis nutzt die 17er-Preis-/Aktionsrolle; fehlender aufgelöster Preis bleibt ein sekundärer Hinweis. Android erhält den existierenden `hasResolvedPrice`-Wert ausdrücklich als Darstellungsparameter, keine eigene Preisentscheidung.
- Kaufbereich nutzt lesbare gemeinsame Rollen für Auswahl, Einzelpreis und Gesamtbetrag. Bestehende Höhenbegrenzung, Scrollbarkeit, Fehler-/Erfolgsausgaben und Warenkorbaktionen bleiben erhalten.

## Bewusst unverändert

Farb-/Größenabgleich, verfügbare Varianten, Menge 1–10, Bild-URL-Auswahl, Größenratgeber, Session-/Antwortschutz, Kontoanforderungen, Kaufberechtigung, Währung/Rundung, Warenkorb, Checkout, Bestelljournal und serverseitige Preisautorität. Keine Firebase-Schreibvorgänge, echten Zahlungen, Streams oder Modellaufrufe.

Gemeinsame Gestaltung bedeutet hier gleiche Hierarchie, Rollen und Bildpolitik. SwiftUI-Seitenchrome und Compose-Dialog, native Schriftmetriken, Stepper und Accessibility-Schwellen bleiben plattformspezifisch. Keine vollständige App- oder Shop-1:1-Abnahme behauptet.

## Nachweise

- Neuer Quellguard `scripts/check_shop_visual_hierarchy.mjs`: gepaarte Galerietokens, adaptive Einbindung, Shop-Welt, ehrliche Preisrolle, Zähler/Vollbildziel, eingepasste Bilder, lesbare Katalognamen und lokalisierte Auswahlaktion. Das sind Quellverträge, keine Screenshot-/Gesten-/Sicherheitsbeweise.
- 79 registrierte Quellguards einschließlich Shop-Grenzen und Apple-Strings-/Plistprüfung erfolgreich. `git diff --check` sauber.
- Android Debug- und Release-Kotlin-Kompilation offline erfolgreich. Keine APK/AAB erzeugt oder installiert.
- Abschließender unsigned iOS-Debugbuild erfolgreich; kein Archiv/Export. Nur Kommandozeilen-Override 1.0.9/10061, keine Versionsdateiänderung in diesem Schritt. Unveränderter Toolhinweis: AppIntents-Metadatenextraktion mangels Framework-Abhängigkeit übersprungen.
- Keine neuen funktionalen Testläufe in diesem visuellen Schritt. Frühere Zustandstests sind separate ältere Evidenz und werden nicht als neue Shop-Abnahme ausgegeben.
- Protokolle: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/shop-visual-hierarchy/`.
- Geschützte 1.0.8/10060-Artefakte erneut mit SHA-256 abgeglichen: IPA `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`, AAB `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`; unverändert.

## Offene Abnahme

Nativ prüfen: Hell/Dunkel, lange Produktnamen und große Schrift, kleine/querformatige Fenster, Galerie-Swipe/Vollbild/Zoom/Rückkehr, Systemleisten/Keyboard, VoiceOver/TalkBack, Kontrast und Kaufbereich bei langen Sperrhinweisen. Echte Produktbilder und reduzierte Bewegung visuell prüfen. Der visuelle Eindruck und eine durchgängige reale Bestellung sind durch Kompilation nicht belegt. Keine Installation oder Liveprüfung für diese Abnahme vorgenommen.
