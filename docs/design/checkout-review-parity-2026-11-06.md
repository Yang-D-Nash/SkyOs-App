# Bestellübersicht vor dem Checkout — 06.11.2026

Fortsetzung: [Bestätigungsphase und Statusprüfung](review-submission-state-2026-11-06.md) hält inzwischen auch Androids Review während des Aufrufs offen und ergänzt iOS-Quellgleichheit. Die folgenden Verifikationszahlen und zeitlichen Unterschiede beschreiben den vorherigen lokalen Gestaltungsschritt, nicht den neueren Gesamtnachweis.

## Ziel und tatsächlicher Umfang

Fortsetzung von [Shop](shop-visual-hierarchy-2026-11-06.md) und [Warenkorb](cart-visual-continuity-2026-11-06.md), nur lokal auf `main`. Die native Bestellübersicht erhält eine gemeinsame lesbare Struktur: Auswahl → Kontakt → Lieferadresse → Zahlart → Gesamtbetrag → Hinweis → Hauptaktion → zurück zum Warenkorb. Kein neuer Zahlungsablauf, Serveraufruf oder Kauf.

## Für Nutzer

- Android zeigt eine eigene Shop-Lichtwelt statt eines engen Alert-Dialogs. Beide Ansichten sind scrollbar, ohne zusätzliche Bilddownloads oder dekorative Animation über Zahlungs-/Kontaktangaben.
- Auf iOS werden Kontakt, Lieferadresse und Zahlart jetzt ebenfalls vor der Bestätigung sichtbar; die Daten stammen aus den vorhandenen Formwerten. Kopieren von Kontakt-/Adressangaben ist nativ möglich.
- Auf beiden Plattformen zeigt jede Artikelzeile den vollständigen Produktnamen, Menge, Größe, vorhandene Farbe und Zeilensumme. Keine Zweizeilen-Kürzung der Identität. Einzelne Farbangaben werden nur für die Anzeige außen getrimmt, nicht im Warenkorb verändert.
- Statt nur drei Artikeln mit einem nicht auflösbaren Resthinweis auf iOS oder der vollständig untereinander ausgeschriebenen Reviewliste auf Android: drei Zeilen pro expliziter Seite, vorhandene Vor-/Zurück-Bedienelemente, alle gelieferten Artikel erreichbar. Eine Seite wechselt weder die Kaufselektion noch den Gesamtbetrag.
- „Zurück zum Warenkorb“ benennt den Rückweg, statt eines mehrdeutigen „Fertig“. Schließen/System-Zurück und der benannte Rückweg verwenden den vorhandenen Abbruchcallback, keinen Lösch-/Neuinitialisierungspfad.
- Die Hauptaktion unterscheidet den folgenden Zahlungsschritt von der direkten Bestellbestätigung. Vorhandene 0-EUR-/Zahlart-Präsentationsentscheidungen werden auch auf Android aus der angezeigten Reviewquelle abgeleitet; die bisherige Weiterleitung/Übermittlung im Controller bleibt unverändert.
- Eigene DE-/EN-Ressourcen ersetzen fest eingebauten deutschen Reviewtext. Native Schrift-/Touchrollen, ruhige Leseflächen, gemeinsame Sektionsreihenfolge und Horizontnaht werden wiederverwendet.

## Für Entwickler

`CartCheckoutConfirmSheet.swift` und `CartCheckoutReviewDialog.kt` komponieren Werte und Callbacks. Neue `CartCheckoutReviewItems`-Blätter besitzen nur lokale Seitenauswahl. iOS bindet die begrenzte Seite an `SkydownPageControls`; Android verwendet denselben bestehenden nativen Baustein. Seitenzahl wird bei jeder Darstellung an die aktuelle Liste begrenzt, bei geänderter Zeilenidentität beginnt die Ansicht auf Seite 1. Keine dauerhafte Seitenspeicherung, Catalog-/Firebaseabfrage oder globale neue State-Maschine.

Kotlin nutzt die native 18,5er-Sektionsrolle entsprechend Swift `AppTypography.sectionHeadline`, getrennt von 17er-Preis/Hauptaktion und 16,2er-Produktname. Reine Darstellung: bestehende Zeilensumme als Einheitspreis × Menge und EUR-Formatierung; kein Repricing, Rabatt, Versand- oder Steuerentscheid in den neuen Modulen. Der bestehende EUR-Warenkorbvertrag wurde nicht zu Mehrwährungsunterstützung erweitert.

Androids Reviewquelle bleibt sein vorhandener festgehaltener `PendingCartReview`-Quellstand. iOS übergibt weiterhin aktuelle Werte aus dem vorhandenen Cart-/Formowner; dieser Schritt führt keinen neuen unveränderlichen Snapshot oder eine gleichartige serverseitige Reservierung ein. Die bisherigen Session-/Quell-/Submitprüfungen und Abbruch-/Wiederaufnahmewege bleiben erhalten. Neue Seiten und bessere Copy sind kein Nachweis, dass parallele Katalog-/Kontowechsel sicher funktionieren.

Gezielte Quellgrenzen: neue Swift-/Kotlin-Artikelblätter maximal 80/100 Zeilen; bestehende Reviewlimits 200/100 bleiben unverändert. Der neue Guard `scripts/check_checkout_review_presentation.mjs` prüft Reihenfolge, vollständige Variantenidentität, Dreierfenster/Begrenzung, native Seitenkontrollen, explizite Rückwege und die Trennung von Anzeige und Transport. Der ältere Checkoutguard folgt nun dem ausgelagerten Artikelblatt statt des bisherigen festen Dreier-Previews; seine Session-/Recovery-/Submitprüfungen bleiben bestehen.

## Für Product Owner

Keine neue Freigabe, Cloud-/Storekonfiguration, Bibliothek, KI-Nutzung oder Firebase-Datenquelle. Keine Zahlung wird durch eine Gestaltung oder einen lokalen Callback als bestätigt dargestellt. Der Zahlungsstatus bleibt unabhängig und serverbestimmt. Der Text ist keine rechtliche Freigabe des Gesamtcheckouts; kommerzielle/funktionale Abnahme bleibt separat.

Alles bleibt lokal und uncommitted. Keine Installation, GitHub Actions, Veröffentlichung oder Liveänderung. Build 10060 wird nicht ersetzt; lokale unsigned iOS-Kompilation nutzt ausschließlich die Kommandozeilenwerte 1.0.9/10061.

## Verifikation

- 81 registrierte Quellguards einschließlich Checkout-/Session-/Recoverygrenzen sowie Apple-Strings-/Plistprüfung erfolgreich; `git diff --check` sauber. Kein bestehendes Root-/Modul-Zeilenlimit erhöht.
- Android Debug-/Release-Kotlin offline und vollständiger unsigned iOS-Debugbuild erfolgreich. Unveränderter Xcode-Hinweis: AppIntents-Metadatenextraktion mangels Frameworkabhängigkeit übersprungen. Keine APK/AAB, kein Archiv/Export erzeugt.
- Geschützte 10060-Artefakte erneut per SHA-256 abgeglichen und unverändert: IPA `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`, AAB `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.
- Keine neuen Funktions-/Emulator-/Zahlungstests in diesem Gestaltungsschritt. Keine echten Konten, Bestellungen, Nachrichten, Modellaufrufe oder Cloudänderungen.
- Protokolle: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/checkout-review-parity/`.

## Offene Unterschiede und Abnahme

Native Prüfung von langen Varianten-/Adresswerten, kleiner/querer Fläche, großer Schrift, VoiceOver/TalkBack, Tastatur beim Öffnen, Seitenwechsel und Rückkehr sowie geänderter Quelle/Account während der Übersicht bleibt offen. Quellguards und Kompilation ersetzen diese Prüfungen nicht.

Nach Bestätigen bleibt das bisherige Verhalten verschieden: iOS wartet in der Übersicht und sperrt bei `isSubmitting` die Aktionen; Android schließt die Review vor dem bestehenden asynchronen Submit und zeigt dessen Fortschritt im Cart. Die Bestell-/Checkoutbestätigung ist damit in Inhalt und Darstellung angeglichen, aber nicht vollständig im zeitlichen Ablauf. Keine pixelidentische oder vollständige Shop-/Releaseabnahme behauptet. Ältere Berichte bleiben zeitbezogen; fehlende iOS-Varianten/Kontaktdetails und das Android-Alertformat sind mit diesem lokalen Schritt überholt.
