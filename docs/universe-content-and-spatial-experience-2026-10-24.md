# Menschen, Werke und räumliches Erlebnis

## Auftrag und aktueller Nachweis

Die gesamte App soll ein zusammenhängendes Skydown-/22kydwn-Erlebnis bilden. Menschen, eigene Produktionen, Musik, Videos, Studioangebote und Merch dürfen nicht in isolierten Listen verschwinden. Ein Künstlername ist weder ein Produktionscredit noch ein Benutzerrecht.

Implementiert in diesem Paket: Kollabo-Profile zeigen auf iOS und Android zusätzlich eine aufklappbare Auswahl der geladenen YouTube-Arbeiten mit ausdrücklich gespeicherter Künstlerzuordnung. Titel öffnen die bestehende In-App-Route. Socialaktionen und hervorgehobener Einzellink bleiben bestehen. Die Zuordnung vergleicht getrimmte Namen ohne Groß-/Kleinschreibung; stabile Personen-IDs und Aliasprüfung sind weiterhin nötig. Es werden keine Titelheuristiken oder Kontorechte hinzugefügt. Dies deckt keine vollständigen Film-/Audio-/Storage-Portfolios ab.

Ein neues rein lesendes Inventarskript `scripts/audit_public_collaboration_graph.mjs` erfasst gespeicherte Kollabos, Socialreferenzen, explizite Videozuordnungen und Lücken. Es liest keine Konten, Bestellungen oder privaten Kosten und schreibt nichts in Firebase. Der aktuelle Lauf konnte die Konfiguration lesen, scheiterte aber beim öffentlichen Auflisten der Videos mit HTTP 403. Keine Vollständigkeitsbehauptung aus diesem abgebrochenen Lauf; keine Rulesänderung. Auch öffentliche YouTube-Abrufe waren teilweise gedrosselt. Die ältere Bestandsaufnahme ist kein Ersatz für einen aktuellen vollständigen Nachweis.

## Verbindlicher Inhaltsvertrag – noch umzusetzen

1. Personen mit stabiler ID, Anzeigename, ausdrücklich bestätigten Namensvarianten und optionalem zugeordnetem Konto. Blank bleibt Blank; Angelique und Lisa dürfen ohne belegte Rollen nicht zu Musik-Artists erklärt werden.
2. Öffentliche Social-/Kontaktziele mit Plattform, URL, Belegquelle, Prüfdatum und Status. Kein erratenes Handle, keine privaten Telefonnummern oder E-Mail-Adressen. Ein öffentliches Socialprofil ist keine Zusage persönlicher Erreichbarkeit.
3. Werke mit stabiler ID, Typ, Titel, Veröffentlichungsdatum, Artwork, Anbieterreferenzen und vorhandenen Song-/Videoverknüpfungen. Ein Werk kann mehrere Clips haben; ein Clip kann mehrere Beteiligte haben.
4. Credits als eigene Beziehung Person → Werk → Rolle (etwa Kamera, Regie, Schnitt, Produktion, Mix/Master, Performance), mit Beleg und Bestätigungsstatus. Insbesondere eigene Filmproduktion nicht aus dem Kanalnamen allein ableiten.
5. Ownerpflege mit Entwurf, Vorschau, Konflikthinweis, Veröffentlichung und Archivierung. Kollabo-Eintrag verleiht keinerlei Bearbeitungsrecht. Veröffentlichte Werke behalten ihre IDs bei Namensänderungen.
6. Wiederfinden über Person, Werktitel, Rolle, Kategorie und gemeinsame Projekte; Rückwege erhalten Auswahl und Position. Fehlende Links werden als redaktionelle Lücke geführt, nicht durch tote Nutzeraktionen kaschiert.

## Technische Verifikation dieses Pakets

Android-Release-Kotlin kompiliert erfolgreich; vollständiger unsignierter iOS-Debug-Build erfolgreich. Gerätefreie Qualitätsguards, Script-Syntax und Git-Whitespaceprüfung bestanden. Protokolle: `/tmp/skyos-collaboration-android-20261024.log`, `/tmp/skyos-collaboration-portfolio-ios-20261024.log`, `/tmp/skyos-collaboration-static-20261024.log`. Keine funktionale/visuelle Abnahme, Installation, Cloudmutation oder Storebereitstellung. Der 403-Inventurlauf ist ausdrücklich kein bestandener Datenabgleich.

## Räumliche Gestaltung für die gesamte App – Gestaltungsvertrag, nicht fertig implementiert

„Urban Cinema, Clear Control“ bleibt die Richtung. Ein gemeinsamer Raum statt beliebiger 3D-Effekte: zurückhaltende Licht-/Wolkentiefe im Hintergrund, reale Arbeiten auf der mittleren Ebene, scharfe ruhige Bedienflächen im Vordergrund. Keine permanente Videotextur und kein neuer 3D-Frameworkzwang.

| Bereich | Aufgabe im gemeinsamen Raum | Nutzbare Verbindung |
| --- | --- | --- |
| Home | Kuratierter Eingang mit einem dominanten Werk | Werk → Beteiligte → weitere Arbeiten |
| Musik | Cover-/Release-Fokus, sofort verständlicher Hörstart | Song → Video → Artist |
| Video/Film | Leinwand und kompakte Kapitel-/Kategorieauswahl | Film → belegte Produktionscredits |
| Menschen/Kollabos | Visuelle Personenidentität, Socials und Portfolio | Person → Werke → Mitwirkende |
| Studio | Klare Angebote statt bloßer Künstlerliste | Beispielarbeit → Leistung → Anfrage |
| Shop | Produkt im Vordergrund, eindeutige Farb-/Größenauswahl | Kollektion → Piece → Warenkorb |
| Chat | Vertraute Unterhaltung ohne inszenierte Lesefläche | Konto → Unterhaltung, nicht automatisch Künstlerkontakt |
| Settings/Owner | Ruhige Kontrollflächen, sichtbare Zustände | Pflegen → Vorschau → Bestätigung |

Bewegung verbindet Auswahl und Ziel, erklärt Ebenen und bestätigt Aktionen. Hintergrundtiefe bleibt optional; reduzierte Bewegung/Transparenz brauchen flache Alternativen. Große Schrift, Kontrast, Bedienziele, Hell/Dunkel und Leistung gehen vor Inszenierung. Keine Aussage zu 120 fps oder Energieverbrauch ohne Messung. Referenz zur weiteren visuellen Abnahme: [Apple HIG Motion](https://developer.apple.com/design/human-interface-guidelines/motion).

## Nächste vollständige Abnahmeschritte

- Authentifizierte rein lesende Kataloginventur mit Feldprojektion, bevor fehlende Personen/Links veröffentlicht werden; keine pauschale Veröffentlichung aus Internetfunden.
- Alle Personen einschließlich vorhandener Nicht-Musik-Mitwirkender gegen Werke und bestätigte Credits abgleichen; offene Rollen dem Owner gezielt vorlegen.
- Personen-/Creditvertrag in beiden Ownereditoren und Repositories einführen, bevor neue Felder live geschrieben werden.
- Gemeinsame Raum-/Lichttokens und wiederverwendbare Übergänge an echten nativen Screens umsetzen; Home, Musik, Video, Personen, Studio, Shop, Chat und Settings einzeln abnehmen.
- Keine Installation, Storeeinreichung oder Liveänderung aus diesem Auftrag ableiten. Keine funktionalen Tests in diesem Paket.
