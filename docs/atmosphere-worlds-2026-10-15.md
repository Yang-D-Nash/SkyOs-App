# Wolken-/Lichtwelten: erstes natives Fundament

Ziel: gleiche Skydown-Identität, andere Atmosphäre je Kontext, getrennt für Hell/Dunkel.
Keine zufälligen Themewechsel, keine Bedeutung allein über Hintergrundfarbe kommunizieren.

Implementiert in iOS: `SkydownAtmosphereWorld` und `SkydownAtmosphereState` im bestehenden
Designmodul, native Canvas-Lichtfelder und proportionale Original-Logomaske. Vier weiche
Lichtfelder, ohne Blurfilter, Timer, Hintergrundvideo oder zusätzliche Cloudmedien.
Keine Aussage über gemessene GPU-/Akkukosten; diese sind auf Geräten noch zu prüfen.

| Welt | Lichtcharakter | Lage des Horizonts |
| --- | --- | --- |
| Home | kühles Himmelsblau | mittig oben |
| Musik | gedämpftes Indigo | tiefer |
| Video | kühles Stahllicht | oben |
| Shop | zurückhaltendes warmes Licht | tief |
| KI | kühles Cyan | mittig |
| Admin | ruhiges Schieferlicht | tief |

Dark/Light verwenden unterschiedliche Intensitäten über dem jeweiligen bestehenden Basis-Theme.
Loading reduziert die Lichtintensität; Failure verschiebt sie gedämpft ins Warme; Offline wird
entsättigter/grauer und schwächer. Success als zurückhaltender Grünton verfügbar. Das sind
dekorative Rollen, keine Zahlungsbestätigung, keine Fehlermeldung und kein Ladeindikator-Ersatz.

Aktuell angebunden: Hauptnavigation nach Tab, eigene Hintergründe von Home/Music/Shop. Home-
Ownerbriefing verwendet Loading/Failure. Success, Offline und Admin sind definierte Rollen,
noch nicht durchgängig an Featurezustände angebunden. Video/KI können eigene undurchsichtige
Flächen über dem Root-Hintergrund besitzen; vollständige sichtbare Integration ist noch offen.
Kein Anspruch, dass jeder Zustand der gesamten App bereits abgedeckt ist. Android unverändert.

Reduce Motion deaktiviert die expliziten Kontextübergänge. Reduce Transparency entfernt die
zusätzlichen Lichtfelder. Dekoration bleibt nicht interaktiv und für Screenreader verborgen.
Keine dauerhafte Animation: „dynamisch“ bedeutet hier Reaktion auf Kontext-/Zustandsänderungen.

Nächste Abnahme: Hell/Dunkel und große Schrift auf realem Gerät, Textkontrast auf jedem
Hintergrund, Schichtung ohne mehrfach gestapelte Backdrops, Renderkosten, OS-Themewechsel.
Erst danach stärkere Bewegung oder fotorealistische Wolken erwägen. Bestehende Figma-Studien
zeigen diese native Erweiterung noch nicht; das Tool-Limit besteht unverändert.
