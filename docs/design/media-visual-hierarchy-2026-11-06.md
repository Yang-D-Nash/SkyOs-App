# Medienweg: Bildformat, Typografie und lesbare Aktionen

06.11.2026, lokal auf SSD/main. Gestalterische Fortsetzung des
[Erlebnis-Masterplans](skydown-experience-masterplan-2026-11-05.md), keine native
Screenshot-/Sichtabnahme und kein Abschluss der Gesamtmodernisierung.

## Konkrete Korrekturen

| Bereich | Vorheriger Bruch | Neue lokale Umsetzung |
| --- | --- | --- |
| Home-Musikeinstieg | iOS14,2-Punkt-Label gegen Android17-sp-Hauptaktion | gemeinsame17-Punkt/sp-Primäraktionsrolle, nativ skalierend |
| Musiktransport | iOS-Headline gegen Android16-sp-Listentitel | dieselbe Primäraktionsrolle wie Home; echte Transportzustände unverändert |
| Musik/Künstler/Film | Android-Titelkopien mit42/44-sp-Zeilenhöhe | eine benannte Syne-Editorialrolle mit bestehendem36-sp-Titel und44-sp-Zeilenhöhe; iOS behält seine bestehende native Editorialrolle |
| Credits/Releaseinfos | unterschiedliche kleine Standardstile | benannte Listenrollen16,2/12,8sp entsprechend vorhandenen iOS-Rollen; Release-Metadaten13,4 statt sehr kleiner Android-Labels |
| Videoclips und weitere Versionen | quadratische56er-Bilder wie Albumcover |96×54-Vorschau im16:9-Format, echte Songcover standardmäßig weiterhin quadratisch |
| Schmale Fläche/große Schrift | Vorschau, langer Text und Playglyph teilen eine enge Zeile | Bild und Text-/Aktionszeile stapeln sich; Titel und Metadaten wachsen ohne Zweizeilen-Cap oder Verkleinerung |
| Auswahlhinweis | Auswahl zusätzlich ausdrücklich im vorgelesenen Wert enthalten | sichtbare Check-/Textmarkierung bleibt; zugänglicher Auswahlzustand nutzt die native Semantik ohne doppelte explizite Kopie |

Der Clip bleibt ein einziger echter Button. Keine zusätzlichen Bild-/Play-/Auswahl-Hitflächen
mit konkurrierenden Aktionen. Die neue Stapelung hat auf beiden Plattformen eine300er-
Breitenschwelle und eine native Großschriftvariante; Dynamic-Type- und Android-Fontscale-
Stufen sind keine mathematisch identischen Bildschirmmessungen.

## Komponenten und Grenzen

`MusicArtworkThumbnail` erhält ein optionales Seitenverhältnis mit Standard1. Bestehende
Cover-Verbraucher bleiben quadratisch; Clip-Verbraucher geben16:9 an. Androids fokussierter
`MusicVideoThumbnail` übernimmt nur Bild/Fallback/Geometrie, nie den Klick oder einen Player.
Swift verwendet `AnyLayout`, damit die Childidentität beim Layoutwechsel erhalten werden kann.
Android verwendet die vorhandene responsive Compose-Struktur und den bestehenden Coil-Bildpfad.

Neue Schriftrollen erweitern die bestehenden nativen Typografiesysteme, keine Font-/Framework-
Migration. Syne-Dateien, echte Bildquellen und Skydown-Farbrollen bleiben unverändert.
„Gleiche Rolle“ bedeutet nicht identische Fontmetriken, Systemschrift oder Pixel auf beiden
Plattformen. Insbesondere iOS behält seine native dynamische Zeilenberechnung.

Keine Änderungen an Navigation, Varianten-/Filter-/Seitenzustand, Konto-/Lease-Prüfungen,
Wiedergabe oder gespeicherter Position. Kein neuer Beobachter, Upload, Modellaufruf,
Serverdienst oder kostenpflichtige Aktivierung. Darstellungsänderungen sind keine zugesagte
Ersparnis bestehender Bild-/Katalogabfragen.

## Tatsächliche Prüfung

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/media-visual-hierarchy/`.

- Android Debug-/Release-Kotlin erfolgreich kompiliert; vollständiger unsigned iOS-Debugbuild
  erfolgreich, nur im Prüfbefehl1.0.9/10061.
- Alle78 registrierten Quellguards sowie Apple-Strings-/Plistprüfung erfolgreich.
  Neue Prüfung schützt16:9-Geometrie, adaptive Varianten, Textumbruch und gemeinsame Rollen.
  Alte Quadratannahme im Clipguard durch neue konkrete Filmgeometrie ersetzt.
- Neuer Android-Bildbaustein hat ein50-Zeilen-Budget; vorhandene Limits nicht erhöht.
  Ungenutzte Imports der umgestellten Titel entfernt. `git diff --check` erfolgreich.
- Keine neuen funktionalen Tests in diesem reinen Gestaltungspass ausgeführt. Frühere
  Zustands-/Sessiontests sind getrennte, ältere Belege; nicht als neue UI-Abnahme ausgegeben.
- Nichtblockierender Xcode-Hinweis zur fehlenden AppIntents-Metadatenextraktion bleibt sichtbar.
- Gesicherte10060-IPA/AAB per SHA256 unverändert. Main lokal geändert, letzter Commit
  weiterhin `78b2a292`. Kein Commit/Push, Actions-Lauf, Installation oder Liveeingriff.

## Offen

Native Gegenüberstellung der gesamten Folge Home → Musik → Künstler → Video: echte lange
Titel, Hoch-/Querformat, Bildausfall, kleine Displays, große Schrift, Hell/Dunkel, VoiceOver/
TalkBack, Kontrast und Frametiming. Die geringere explizite Auswahlansage ist quellbasiert,
nicht auf Screenreadern abgehört. Ebenso ist die filmische Wirkung noch nicht visuell
freigegeben. Shop, Chat, KI und Einstellungen erhalten aus diesem Schritt keine behauptete
neue Gesamtfreigabe oder vollständige Plattformparität.
