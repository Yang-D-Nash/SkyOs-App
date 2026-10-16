# Video und gemeinsame Kopfleiste: Platz und Rückmeldung

## Umsetzung

- Kompakte iPhone-Kopfleiste: Warenkorb als direkte Aktion mit Mengenbadge statt doppeltem Einstellungszugang. Konto/Login/Einstellungen bleiben im vorhandenen Mehr-Menü. Reguläre iPad-/Desktopaktionen bleiben erhalten. Falls kein Warenkorbcallback existiert, keine tote Aktion anzeigen.
- Gemeinsame Menü-/Icon-/Profil-/Login-Touchflächen mindestens 44pt; bei Iconbuttons liegt die Mindestfläche auch im Buttonlabel, nicht nur außen. Artikelbadge visuell bis 99+, VoiceOver nennt die tatsächliche Artikelanzahl. Mehr-Menü ausdrücklich als „Konto und weitere Optionen“ benannt.
- Video-Rückweg und berechtigtes Hinzufügen nutzen den gemeinsamen Toolbarbaustein. Hinzufügen als plus mit zugänglichem Aktionsnamen statt enger YouTube-Textkapsel; während Upload deaktiviert. Bestehende Adminsichtbarkeit/Composerwege unverändert.
- Clipauswahl erhält dieselbe Tactile-Rückmeldung wie andere Markenaktionen und Auswahlhaptik. Bereits ausgewähltes Video erneut tippen löst keine erneute Auswahl-/Einklappaktion aus. Keine automatische Wiedergabe ergänzt.

## Grenzen

Noch kein kompletter Videoplayer-/Provideraudit. Admin-Composerschließen während Änderungen/Uploads bleibt gesondert zu prüfen. Keine Serverberechtigungen verändert oder publiziert. Warenkorb enthält lokal sichtbare Positionen; Anzeige beweist keine Checkoutbereitschaft. Neue deutsche Labels benötigen weitere Übersetzungen. Keine Testsuiten/Installation oder funktionale Abnahme. Kleine Displays, große Schrift, VoiceOver und lange Profilnamen brauchen Geräteprüfung.

Statische Screen-/Shopgrenzen und `git diff --check` erfolgreich. Finaler signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-video-session-toolbar-final-20261016.log`, `BUILD SUCCEEDED`). Keine funktionale/visuelle Abnahme. Arbeit auf main ohne Commit/Push.
