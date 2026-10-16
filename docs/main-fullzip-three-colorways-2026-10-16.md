# MAIN Full-Zip: drei Colorways

## Aktuellster Stand: tatsächlich gespeichert

Nach ausdrücklicher Aufforderung „mach und dann aufs Handy“ den noch unveränderten
0-EUR-/leere-Varianten-Entwurf gezielt in Firebase ergänzt. Wiederverwendbares eng
begrenztes Operatorskript scripts/prepare_main_fullzip.mjs nutzt den normalen
angemeldeten Firebase-CLI-Command-/Auth-/API-Transport, keine Browser-Sitzungsdaten
oder exportierten Tokens. Offizielle Firestore-Commit-API mit updateTime-Vorbedingung,
nur price/variants/updatedAt geändert, keine bestehenden Varianten überschrieben.

Zurückgelesen: 18 Varianten, Light Gray/Grey Blue/Red × XS/S/M/L/XL/2XL,
89,90 EUR Basis und jede Variante, dauerhafte eigene IDs/SKUs. Sichtbarkeit,
Verfügbarkeit und Verkaufsflags bleiben false, bestehende private Kosten unverändert.
Die manuelle Vorbereitungsaktion ist damit für diesen gespeicherten Entwurf nicht
mehr nötig und erscheint nicht mehr bei vorhandenen Varianten. Frühere Hinweise
„noch im Editor speichern“ unten sind historischer Vorbereitungsstand.

Full-Zip weiterhin **nicht** in der 15er-Checkout-Allowlist. Nicht als verkaufsfertig
bezeichnen; dessen Budget und Startscope getrennt abschließen. Keine Produktion/Zahlung.

Gesamter eigener Katalog maskiert gelesen: 17 Pieces, 149 Varianten, keine fehlende
und keine katalogübergreifend doppelte Varianten-SKU. Signierter Build erfolgreich
(/tmp/skyos-fullzip-live-skus-device-20261016.log), devicectl bestätigt Installation
com.skydown.ios auf Yangs iPhone. Keine Datenrücksetzung/Appstart, keine Funktionstests.

Betreiber hat Hellgrau/Light Gray, Graublau/Grey Blue und Rot/Red zu 89,90 EUR
bestätigt. Pink nicht übernehmen. Live-Entwurf zuvor maskiert gelesen: price=0,
variants leer, weiterhin gesperrt/ausgeblendet. Größentabelle XS/S/M/L/XL/2XL vorhanden.

Lokaler Farbplan entsprechend aktualisiert. Im Piece-Editor unter Varianten eine
gezielte Einmalaktion zum Vervollständigen: nur exakte eigene ID catalog-main-full-zip,
EUR, leerer Variantenbestand, nicht verfügbar/verkäuflich/sichtbar/archiviert.
Nutzt vorhandene gültige Größentabelle und bestehenden SKU-/ID-Generator; ergibt
18 stabile Farb-/Größenkombinationen. Alle Kundenpreise einschließlich Basis auf
89,90 EUR im Editor gesetzt. Neue Varianten bleiben nicht verkäuflich.
Keine anderen Produkte oder vorhandenen Varianten überschrieben; kein Autostock
und keine erfundenen Livebestände. Kosten/Freigabeflags unverändert.

Die Aktion ändert zunächst den lokalen Entwurf. Normaler Speichern-Button nutzt
bestehende konto-/revisionsgeschützte öffentliche/private Transaktion. Kein neuer
direkter IO-Pfad aus der View. Keine privaten Einkaufskosten ins Bundle eingebettet.
Signierter finaler Build erfolgreich (/tmp/skyos-fullzip-colorways-device-final-20261016.log),
devicectl bestätigt Installation von com.skydown.ios auf iPhone von Yang D. Nash.
Keine Datenrücksetzung/Deinstallation oder Appstart. Shopguard/diff-Prüfung bestanden.
Live-Firebasepreis und Varianten durch
diese Quelltextänderung allein noch nicht geschrieben. Der neue Full-Zip ist auch
noch nicht in der 15er-Startallowlist; vor Verkaufsfreigabe Budget/Startscope ergänzen.
Keine Zahlung, Produktion, Funktionstests oder Shopöffnung in dieser Runde.
