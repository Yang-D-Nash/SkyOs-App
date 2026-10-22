# Normaler Android-Warenkorb: persistente Auswahl

## Quelltextänderung

`AppCartStore` bindet sich beim Appstart an Firebase Auth, trennt Gast- und
Kontenauswahl und speichert minimale Auswahlidentitäten bei Änderungen über
den bestehenden Keystore-/AES-GCM-/AtomicFile-Adapter im No-Backup-Verzeichnis.
Checkoutreferenzen und gewöhnliche Warenkörbe haben getrennte Dateischlüssel
und authentifizierte Verschlüsselungskontexte. Kein Kontakt-/Adress-/Preisfeld
und keine privaten Kosten werden in dieser Auswahl gespeichert.

Beim Start/Kontowechsel wird die sichtbare alte Auswahl entfernt. Gesicherte
Positionen werden vollständig aus servergelesenen Produkten rekonstruiert;
Variantenidentität, Größe/Farbe, positive aktuelle Preise, Währung, Sichtbarkeit,
Verkäuflichkeit und Bestand werden geprüft. Fehlende/ungültige Positionen werden
nicht still übersprungen. Die gesicherte Gesamtauswahl bleibt bei Fehler erhalten.

Gast → Anmeldung kombiniert vorhandene Auswahl nach Produkt-/Varianten-ID;
bei identischer Position wird die höhere Menge statt einer unbeabsichtigten
Summierung übernommen. Erst nach erfolgreicher Kontensicherung wird die
Gastsicherung geleert. Kontenauswahl A wird nicht nach B übertragen.

Ein Restore-Job ist generationsgebunden und bei Kontowechsel abgebrochen; späte
Antworten werden verworfen. Während Restore/ungeklärter Sicherung sind Mutationen
gesperrt. Speicherfehler bleiben sichtbar und verhindern Checkout. Wiederholen
oder bestätigtes Verwerfen ist in einer eigenen Warenkorbkarte erreichbar.
Verwerfen löscht keine Checkoutreferenz und storniert keine Bestellung.

## Nachweise und Grenzen

Release-Kotlin-Kompilierung und vollständige statische Prüfungen bestanden.
Keine Funktionssuiten, Installation, Livebestellung oder Firebaseänderung.

Noch erforderlich: Betreiberprüfung für Neustart/Offline/Keystorefehler,
Gastübernahme, Konto-/Listenerreihenfolge, Konto A→B→A, bereits gestarteten Checkout
und Speicherfehler nach Checkoutstart. Formularfelder werden noch nicht gesichert;
dies ist keine vollständige iOS-Resume-Parität. Synchrones lokales Verschlüsseln/
Schreiben liegt momentan im Storepfad und benötigt Leistungsabnahme; asynchrone
Optimierung darf die persist-before-request-Grenze nicht aufweichen.

Auswahl ausschließlich mit echten Varianten-IDs unterstützt. Historische Artikel
ohne stabile Katalogvariante benötigen erneute Auswahl statt unsicherer Migration.
Die Shop-/Checkout-Backendfreigabe bleibt ein separates Releasegate.
