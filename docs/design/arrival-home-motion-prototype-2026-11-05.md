# Paket B: nicht blockierender Auftakt — lokaler Prototyp

05.11.2026, nach [Kernaktionsinventur](reference-scenes-action-matrix-2026-11-05.md).
Keine Installation, Push, Store-/Backendänderung oder neue Medien-/KIaufrufe.
Noch keine visuelle Ownerfreigabe oder vollständige Wow-/Premiumabnahme.

## Bewegungsablauf

| Zeitpunkt / Ereignis | Dekoratives Motiv | Text und Bedienung |
| --- | --- | --- |
| Erster Aufbau | vorhandenes Bild/Fallback ist bereits vorhanden | alle vorhandenen Überschriften und Buttons sofort normal sichtbar |
| Erstes erlaubtes Auftreten | Motiv von1.045 auf1.0, Deckung0.65 auf1,680ms, Kurve0.17/0.92/0.26/1 | kein Positionswechsel, keine Sperre oder künstliche Ladephase |
| Danach | statisches Motiv; keine Wiederholungsschleife | normale Featurezustände bestimmen Bedienung |
| Reduzierte Bewegung / Energiesparen / Hintergrund | statischer Endzustand, kein erneuter Anlauf derselben Instanz | keine essenzielle Information verloren |
| Verlassen | bestehende Animation abgebrochen/abgeräumt | Navigation bleibt beim bisherigen Featureowner |

Vorheriger Ganzszenen-Fade aus SkydownOpeningStage entfernt. Neuer fokussierter
SkydownCinematicArrival-Modifier auf beiden Plattformen wird nur auf das dekorative
Arrivalfoto und den HomeCinemaBackdrop angewendet. Logo, Headline und Aktionen sind
Geschwister außerhalb des Effekts. Kein neuer Startup-State, Autoplay, Splash-Wartevertrag
oder zusätzlicher Klickbereich. Bild bleibt auf seinen vorhandenen Layoutbereich begrenzt.

SwiftUI verwendet Szene-/Powerbenachrichtigung, Reduce Motion und Reduce Transparency.
Compose nutzt die vorhandene energie-/lebenszyklusbewusste Motionenvironment und
Reduce-Motion-Auswertung. Plattformunterschiede bei Transparenzoptionen nicht verschwiegen.
Einmal pro View-/Compositioninstanz, nicht dauerhaft pro Konto gespeichert.

## Prüfung und Grenzen

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-05/arrival-masterplan-b/`.
Sourceguard prüft gleiche drei Tokens, dekorative Verdrahtung, einmaligen Ablauf,
Hintergrund-/Energieschranken und Abwesenheit von Verzögerung/IO/Endlosschleifen.
Bestehende Cinema-/Leseschutzprüfungen bleiben erhalten; alten Ganzszenen-Revealtoken
beidseitig entfernt, statt zwei widersprüchliche Zeitverträge zu behalten.

Abschluss: Android Debug/Release-Kotlin BUILD SUCCESSFUL, vollständiger unsigned iOS-
Debugbuild BUILD SUCCEEDED (nur im Prüfbefehl1.0.9/10061), statischer Gesamtlauf grün.
Diff-Whitespaceprüfung erfolgreich. Gesicherte10060-IPA/AAB unverändert nach Hashvergleich
mit dem vorher dokumentierten Stand. Keine Releaseartefakte erzeugt oder Storeversion geändert.
Keine neuen funktionalen oder Geräte-/Performance-/Screenreadertests ausgeführt. Die
Zustandsmatrix und Quellguards sind keine Laufzeitabnahme von Abbruch/Hintergrundwechsel.
Weitere gestalterische Entscheidung nach Sichtprüfung: Motiv-/Logoführung und lesbare
Hell/Dunkel-Komposition, bevor neue Effekte auf Musik/Video verteilt werden.
