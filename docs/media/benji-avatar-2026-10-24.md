# Benji7: bestätigte Accountquelle

Owner bestätigt direkt `https://www.instagram.com/benji_4w/` als Account.
Öffentliches Profil-HTML erfolgreich abgerufen, kanonischen Account geprüft und dessen
Open-Graph-Profilbild lokal angesehen. Der zuvor genannte Nash-Reel-Thumbnail zeigt
hauptsächlich einen Kameramann und wurde ausdrücklich nicht als Benji7 übernommen.

Profilbild: 100×100 Pixel, JPEG, 3.348 Bytes,
SHA-256 `1b28d10738d513df906e54a7575bd0131aec3c08bf0e70c3743553749e909193`.
Keine generative Rekonstruktion, kein Hochskalieren und keine Farbkorrektur.
Nur vorläufiger Avatar, kein hochauflösendes Premium-Hero. Größere Darstellung kann weich sein.

`import_benji_profile_preview.mjs` ergänzt ausschließlich die fehlenden Bildfelder des
Collabo-Eintrags `produced-with-benji7` in `videographyHubMeta/publicConfig`.
Hashgebundener unveränderlicher Storage-Pfad, Create-only-Upload, öffentliche
Downloadprüfung und revisionsgebundener Firestore-Commit; vorhandene Bilder werden bewahrt.
Keine Artist-Page, Labelzuordnung, Rechte, Rollen oder anderen Collabo-Daten geändert.
Storage- und Abrufkosten sind nutzungsabhängig, nicht generell kostenlos.

Kein nativer Code geändert, keine neue Installation nötig. Darstellung nach erneutem
Laden der Collabos am Gerät noch nicht visuell bestätigt.

## Kazzal: anschließende Ergänzung

Dasselbe begrenzte Werkzeug unterstützt mit `--kazzal` ausschließlich den bereits
hinterlegten Account `https://www.instagram.com/kazzal_offiziell/` und Eintrag
`produced-with-kazzal`. Profil-Canonical geprüft, öffentliches Profilbild lokal
angesehen: 100×100, 3.899 Bytes, SHA-256
`498c3dd3f44a3405e04da2e64f2a55a610a535a547e701689fd6cb6facd75794`.
Als vorläufiges Bild in die bisher leeren Collabo-Bildfelder übernommen; Downloadhash
und Firestore-Rücklesung prüfen den Import, nicht die Darstellung am Gerät.
Keine vorhandenen Bilder überschrieben. Beide Einträge haben damit einen kleinen
Account-Avatar, aber noch keine hochwertigen großen Fotoflächen.

Zusätzlich C9082/4s, C9083/4s und C9077/4s aus dem eigenen Kazzal-Shooting visuell
verglichen. C9077/4s: stärkere frontale Low-Angle-Pose vor Architektur, keine störende
Kamera im Vordergrund; Rohmaterial noch flach, nicht farbkorrigiert und nicht veröffentlicht.
Kein Gesichtsabgleich mit fremden Personen, keine generative Rekonstruktion.
