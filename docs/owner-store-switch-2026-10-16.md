# Owner: bewusst öffnen / jederzeit schließen

## Lokaler iOS-Quelltext

MerchStoreStatus.default und fehlendes isOpen jetzt geschlossen statt offen.
ViewModel zeigt bei Statusfehler ebenfalls geschlossen; konkrete Fehler statt
unbelegtem „Shop bleibt sichtbar“. Doppelte gleichzeitige Schalteraktion gesperrt.

Vor Öffnen lokale Vorprüfung auf mindestens ein sichtbares, verfügbares, nicht
archiviertes eigenes Piece mit positivem Preis und mindestens einer verkäuflichen
Variante (bzw. Basisartikel ohne Varianten). Keine automatische Änderung an Pieces,
Varianten, Kategorien oder privater Kalkulation.

Firestore-Adapter öffnet in Transaktion nur bei expliziter launchCostsReviewed=true,
bekanntem DE-/Stripe-Scope, verbundenem/aktiviertem Stripe, aktiviertem Kosten-/
Margenschutz und ausdrücklich vorhandenen gültigen DE-Erst-/Zusatzversand-, Gebühren-
und Mindestbeitragsansätzen. Fehlermeldungen benennen konkrete fehlende Voraussetzung.
Alle Configreads vor Schreiboperation; Konto-/Ownerrechte bleiben durch Rules nötig.
Lokale Katalogvorprüfung ist keine atomare serverseitige Katalog-/Liefergarantie.

Schließen schreibt direkt isOpen=false, ohne die Öffnungsvoraussetzungen zu fordern.
Private Kostenfreigabe nicht automatisch gesetzt, keine Zahlungsabnahme fingiert.
Der Owner kann damit nicht versehentlich nur einen optisch offenen leeren Shop
bekommen, während das bekannte serverseitige Kostengate noch blockiert.

## Unveränderte Grenzen

Diese iOS-Vorprüfung ersetzt nicht die bestehende serverseitige Checkoutprüfung oder
einen serverautorisierten Öffnungs-Callable. Direkte Owner-Console-Mutationen bleiben
möglich. Kein manipulationssicherer Vollnachweis durch den UI-Schalter behauptet.
Bereits erzeugte Stripe-Checkout-Sessions werden durch das bloße Storeflag nicht
automatisch widerrufen; neue Bestellannahme und bestehende Zahlungen unterscheiden.
Für einen vollständigen Notstopp alter Sessions braucht es einen eigenen Lifecycle-
Prozess, keine pauschale Löschung oder falsche Erfolgsmeldung.

Live unverändert: Shop geschlossen, Kostenfreigabe false, Varianten nicht aktiv.
Neu vorbereiteter Full-Zip weiterhin außerhalb der 15er-Liste, bis Budget/Scope
bewusst ergänzt werden. Keine Zahlung, Produktion, Cloudmutation oder Installation.
Keine Funktionstests auf Betreiberwunsch. Finaler iOS-Debugbuild ohne Signierung
erfolgreich (/tmp/skyos-store-open-readiness-final-20261016.log), Shopguard und
git diff --check bestanden. Noch nicht auf dem iPhone installiert.
