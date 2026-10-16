# Bedienbarer Owner-Freigabeweg

## Varianten statt wiederholter Warnungen

Im Piece-Editor unter Varianten zeigt MerchVariantReleaseSection Anzahl aktiver
Varianten, prüft Basis-/Variantenkosten, Währung, positive Variantenpreise, Titel,
IDs/SKUs und gegebenenfalls positiven überwachten Bestand. Explizite Bestätigung
der realen Lieferfähigkeit kann alle Varianten im **Entwurf** aktivieren. Sperren
ebenfalls gesammelt möglich. Erst normal Speichern schreibt konto-/revisionsgeprüft.
Piece-/Kategoriesichtbarkeit und Storeflag bleiben unverändert. Kein Fakebestand,
keine automatisch behauptete Provider-Lieferprüfung oder Belegkostenverifikation.

Die lokale publicationDraft enthält jetzt auch den bearbeiteten Mindestbeitrag.
Neue Views reine Werte/Callbacks, keine direkten Datenbankzugriffe.

## Owner-Prüfbestätigung im Shop

Store-Steuerung enthält „Freigabe vor dem Öffnen“ mit drei bewusst nicht gesetzten
Checkboxen: Preise/Kosten/Versand, lieferfähige Größen/Farben und selbst geprüfter
Zahlungs-/Bestellablauf. Bestätigungsdialog ruft den existierenden Feature-ViewModel-
Serviceweg auf; Firestoreadapter schreibt launchCostsReviewed=true und Zeitstempel.
Rules bleiben Owner-Autorität. Kein isOpen/Produktflag dabei geändert.
Es handelt sich um eine **Owner-Erklärung**, nicht um einen technischen Testnachweis.
Die Checkboxen nur nach tatsächlich durchgeführter Prüfung setzen.

Schalter und Voraussetzungsmeldungen aus owner-store-switch-2026-10-16.md sind Teil
dieses Builds. Unbekannter Status geschlossen; Öffnen prüft Publikation und Config,
Schließen ohne Öffnungshürden. Vorhandene Stripe-Sessions werden nicht widerrufen.
Full-Zip weiterhin außerhalb der 15er-Startallowlist; keine automatische neue
Sortimentsfreigabe. Die UI bestätigt keine funktionale Checkout-/Erstattungsabnahme.

## Verifikation

Signierter iOS-Build erfolgreich: /tmp/skyos-owner-release-flow-device-20261016.log.
Shopguard und diff --check bestanden, keine Funktionstests. devicectl bestätigt
Installation von com.skydown.ios auf iPhone von Yang D. Nash, Exitcode 0;
keine Appdatenrücksetzung oder automatischer Appstart. Kein Serverrollout,
kein Gitcommit/Push, keine tatsächliche Owner-
Prüfbestätigung oder Shopöffnung durch den Agenten; Cloudflags unverändert.
