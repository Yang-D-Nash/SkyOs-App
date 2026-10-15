# Gerätefeedback: Shop-Berechtigungen und YouTube

Nachtrag: Live-Ursache inzwischen bestätigt und gezielt korrigiert. In den alten Live-Regeln fehlten
merchCategories, merchandiseCosts und orderFinancials. Nach erneuter Anmeldung und expliziter
Betreiberfreigabe wurden ausschließlich diese drei Shop-Regeln ergänzt. Aktiver Stand exakt
zurückgelesen; Nachweise und Vorher-/Nachherquelle: `../ops/firebase/2026-10-15-shop-rules/README.md`.
Die nachfolgenden Abschnitte dokumentieren die vorherige Diagnose. Handy-Abnahme weiterhin beim Betreiber.

## Beobachtung des Betreibers

Shopverwaltung zeigt beim Öffnen bereits einen Permissions-Fehler, bevor ein Produkt gespeichert
oder Bild hochgeladen wird. YouTube-Video spielt in der installierten App nicht ab. Kein genauer
YouTube-Fehlercode oder Video-Link liegt vor; deshalb keine Behauptung einer vollständig bewiesenen Ursache.

## Shop

Der Admin startet vier Serverlistener: merchandise, merchCategories, merchandiseCosts und
orderFinancials. Bisher mündeten alle Lesefehler im selben generischen Popup. Lokal erlauben die
Rules Owner-Lesezugriff, private Kosten bleiben nichtöffentlich. Der lokale Projektname und das
iOS-Konfigurationsprojekt stimmen überein: skydown-a6add. Live-Regeln sind nicht geprüft: lesender
Rules-API-Zugriff mit vorhandenem CLI-Token wurde mit HTTP 401 abgewiesen. Keine Tokens ausgegeben,
keine Rollen oder Regeln verändert. Nicht aus der UI-Owneranzeige auf Serverrechte schließen.

Änderung: Inline-Lesefehler je Datenquelle, verständliche Permission-Erklärung und explizites
Neuladen der Listener. Fehlende Finanzberechtigung allein sperrt nicht mehr die Bereichsauswahl;
Produktbearbeitung bleibt bei unvollständigen Produkt-/Kategorie-/Kostendaten geschlossen.
Die tatsächliche Permission-Ursache (Rules, Owneridentität oder App Check) bleibt live zu bestimmen.
Erneute Firebase-Anmeldung und gesonderte Deploymentfreigabe sind vor einer Regeländerung erforderlich.

## YouTube

Die bestehende WKWebView setzte Referer und Origin auf youtube.com und identifizierte die App damit
nicht korrekt. Googles offizielle Vorgabe verlangt bei direktem WebView-Embed den HTTPS-Referer mit
der registrierten App-ID:
https://developers.google.com/youtube/terms/required-minimum-functionality#embedded-player-api-client-identity

Änderung: Referer aus Bundle-ID (https://com.skydown.ios), kein erfundener YouTube-Origin-Header.
Gemeinsame Embed-Surface aus dem großen VideoHubView in eine eigene Datei ausgelagert; merkt sich
die angeforderte URL, damit Redirects nicht bei jedem SwiftUI-Update neu laden. Nutzeraktion für
Wiedergabe erforderlich; WebView stoppt beim Entfernen. YouTube-Ansicht bekommt Reloadaktion,
WebView-Netz-/Prozessfehlertext und Hinweis zum vorhandenen externen YouTube-Button, keine Playeroverlays.
Ein WebView-Ladeabschluss ist keine Wiedergabebestätigung; iframe-interne Providerfehler, Alters-,
Region-, Privat- und Einbettungsbeschränkungen werden nicht umgangen und bleiben manuell abzuprüfen.

## Nachweise

iOS-Gerätebuild erfolgreich: `/tmp/skyos-iphone-20261015.QGZGEM/shop-youtube-fix-build.log`.
Signaturprüfung, drei statische Architekturprüfungen und diff whitespace erfolgreich. Keine Tests,
kein automatisches Abspielen, keine Firebase-Schreiboperation oder Cloud-Veröffentlichung.
Installationsausgang siehe Hygieneprotokoll. Android wurde nicht verändert.
