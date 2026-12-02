# Produkt → Warenkorb: visuelle Kontinuität — 06.11.2026

## Umfang

Fortsetzung des [Shop-Gestaltungspasses](shop-visual-hierarchy-2026-11-06.md), lokal auf `main`. Warenkorb-Einstieg, Artikelzeilen, Mengenbedienung und Post-add-Feedback verwenden bestehende Skydown-Rollen und native Bedienelemente. Keine neue Bibliothek, Infrastruktur oder Animationsquelle. Kein Commit/Push, keine Installation, Veröffentlichung oder Liveänderung.

## Für Nutzer

- Warenkorb und Produktdetail verwenden dieselbe Shop-Lichtwelt. Der Warenkorb-Einstieg hat die gemeinsame Editorial-Titelrolle, Horizontnaht und ein dekoratives Taschensymbol. Keine zusätzliche Bildabfrage oder verzögerte Freigabe von Bedienelementen.
- iOS-Status-Badges belegen jetzt normalen Layoutplatz statt eines unteren Overlays über Titel/Untertitel. Sie wechseln bei fehlendem Platz in einen Stapel; Android lässt dieselben Angaben umbrechen. Anzahl, Kontostatus und bestehender Gesamtbetrag bleiben sichtbar.
- Artikelnamen werden auf iOS nicht mehr nach zwei Zeilen gekürzt. Größe/Farbe/Menge dürfen auf beiden Plattformen bei Platzmangel umbrechen bzw. untereinander stehen. Gesamtsumme und Identität werden bei schmalem Platz oder großer Schrift gestapelt, statt gegeneinander gedrückt.
- Mengenaktionen sind auf beiden Plattformen Minus-/Plus-Icons mit mindestens 48 Punkten/dp und sichtbarer Anzahl. iOS zeigt jetzt wie Android die vorhandenen Grenzen 1–10 als deaktivierte, gedimmte Aktion. Die Bestellberechtigung und Mengenvalidierung bleiben beim bisherigen Featureowner.
- Das iOS-Übergabeband zeigt den zuletzt hinzugefügten Produktnamen und die Variante ohne feste Zeilenkürzung. Android hat weiterhin keinen identischen Übergabestreifen; seine Artikelzeilen zeigen die Auswahl. Keine vollständige Rückwegparität daraus ableiten.
- „Im Warenkorb“ bedeutet weiterhin nur gesicherte Auswahl, keine Zahlung. Die bestehende begrenzte Lottie-Bestätigung und ihre Wiederholungssteuerung bleiben erhalten; Erfolgs-/Fehlertext nutzen auf beiden Plattformen dieselben lesbaren Rollen. Warenkorb bleibt primärer Folgeschritt, Weiterstöbern sekundär.
- Der bestehende iOS-Checkoutbalken erhält größere Hinweisschrift und die gemeinsame Preis-/Aktionsrolle. Keine neue Checkoutposition auf Android eingeführt.

## Für Entwickler

Darstellung bleibt in den vorhandenen funktionsbezogenen Präsentationsblöcken. Keine neuen Firebase-/Zahlungsaufrufe oder globale Zustandshelfer. Die Swift-Breitenmessung sitzt auf einer vollbreiten Artikelzeile, nicht auf dem jeweils intrinsisch schmalen inneren Layout; so entscheidet die verfügbare Fläche über den Stapel. Android verwendet `BoxWithConstraints` und `FlowRow`. Beide Artikelzeilen verwenden einen 340er-Platzschwellwert; Schriftgrößensignale bleiben nativ (iOS Accessibility-Dynamic-Type, Android Faktor 1,5).

Der neue Quellguard `scripts/check_cart_visual_continuity.mjs` prüft gezielt die Weltanbindung, nicht überlagernde Einstieg-Badges, anpassbare Variantenzeilen, Mengen-Zielgrößen/-Grenzen und Feedbackrollen. Er ist ein Strukturvertrag, kein Nachweis tatsächlicher Texte, Fokusführung, Screenshots oder Checkout-Sicherheit.

Unverändert: Warenkorbpersistenz, Account-/Sessiongenerationen, alte/verspätete Antwortabwehr, Variantenabgleich, eingefrorene Auswahl, Review-Snapshot, gespeicherte Bestellvorgänge, Checkout-Rückkehr, externe Zahlungsziele und Wiederaufnahme. Preis-, Steuer- und Versandberechnung sowie Server-Zahlungsautorität wurden nicht verändert. Keine Pauschalaussage über Modularität der großen Legacy-Cart-Roots.

## Für Product Owner

Dies ist ein begrenzter Darstellungs-/Bedienpass, keine neue Shopfreigabe oder Kostenanbindung. Kein neuer Firebase-Listener, Cloudjob, Medienupload oder Abonnement. Das ist keine Garantie für gesamte Betriebskosten oder Bestellfehlerfreiheit. Geschützte 1.0.8/10060-Store-Artefakte bleiben separat; lokale iOS-Kompilation nutzt ausschließlich Kommandozeilen-Overrides 1.0.9/10061, ohne neue Versionsdateiänderung.

## Verifikation

- 80 registrierte Quellguards einschließlich Shop-/Checkout-Grenzen sowie Apple-Strings-/Plistprüfung erfolgreich. `git diff --check` sauber.
- Android Debug-/Release-Kotlin offline erfolgreich; vollständiger unsigned iOS-Debugbuild erfolgreich. Kein Archiv/Export, keine APK/AAB oder Installation erzeugt. Der unveränderte Xcode-Toolhinweis zur fehlenden AppIntents-Frameworkabhängigkeit bleibt sichtbar.
- Geschützte 10060-Artefakte erneut per SHA-256 abgeglichen und unverändert: IPA `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`, AAB `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.
- Keine neuen Funktions-/Emulator-/Zahlungstests; keine echten Konten, Nachrichten, Bestellungen oder Modellaufrufe.
- Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/cart-visual-continuity/`.

## Offen

Native Sichtabnahme in Hell/Dunkel, kleiner/querer Fläche und großer Schrift; VoiceOver/TalkBack, Fokus-/Tastaturverhalten, Mengenänderung/Entfernen mit realer Persistenz und Checkout-Wiederaufnahme bleiben separat. Es wurde kein neues Gerät installiert oder ein realer Kauf durchgeführt.

Weiterhin sichtbare Plattformunterschiede: iOS hat den anliegenden Checkoutbalken und Übergabestreifen, Android eine spätere Checkoutsektion und zusätzliche Statuskarten. Die Reviewoberflächen zeigen teilweise unterschiedliche Detailtiefe und Reihenfolge. Gemeinsame Hierarchie/Artikelbedienung ist keine vollständige pixelidentische oder funktionale Shopabnahme. Diese Unterschiede nicht durch Entfernung wichtiger Informationen oder Zahlungsprüfungen verstecken.
