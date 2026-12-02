# Store-Refresh · Skydown x 22 / 22kydwn · 27.11.2026

**Arbeitsstand: neue Texte und Bildfolge vorbereitet, keine neuen Screenshotdateien aufgenommen. Nicht uploadbereit.**
Dieses Paket ersetzt die alten Store-Entwürfe als redaktionelle Arbeitsgrundlage,
nicht einen freigegebenen Release. Apple-Name bleibt **Skydown x 22**, App-/Play-Name
**22kydwn**. Keine eigenmächtige Umbenennung; „SkyOS“ ist intern und kein neuer Storetitel.

## Inhalt

- `metadata.json`: deutsche und englische Titel, Kurztexte, Beschreibung und Update-Entwürfe.
  Google-Beschreibung/-Notizen beziehen sich auf dieselbe Sprache, ohne die Apple-EULA zu übernehmen.
  Chat/KI/Studio-Zusätze sind separat gesperrte Entwürfe, nicht automatisch Teil des Uploadtexts.
- `screenshots.json`: gemeinsame Dramaturgie für acht mögliche Frames; fünf Kernmotive,
  drei optionale, erst nach echter Kandidatenabnahme. DE/EN-Headlines und Google-Alt-Texte.
- `inventory.json`: lokal generierter Bestand alter Bilder, nicht deren Inhalts-/Releasefreigabe.
- `exports/`: aus den validierten Texten lokal generierte Copy/Paste-Dateien für beide Stores.
  Nicht automatisch hochgeladen; Namen/Bildmaterial/Features am tatsächlichen Kandidaten prüfen.

## Gestaltung

Filmischer Eintritt, dann schnell verständliche Inhalte: Home → Musik/Künstler → Video →
Pieces → gegebenenfalls Chat/KI/Studio → Konto/Hilfe. Eigene Fotografie und Musik tragen
die Welt; keine generischen Neon-Badges, frei erfundenen 3D-Oberflächen oder generierten
App-Screens. Sichtbare echte native UI dominiert. Kurztexte erklären statt alle Funktionen
auf ein Bild zu pressen. Ein Motiv, eine Aussage; zusammenhängende Lichtführung und
gleichwertige Android-/iOS-Komposition, aber native Aufnahmen jeder Plattform.

Authentische Benutzeransichten, keine Owner-/Kostenboards, echten Chats oder Adressen.
Keine abgeschnittenen Überschriften. Chat und KI nur mit freigegebenen synthetischen
Beispielen, ohne echte Sendungen oder Modellaufrufe. Keine falschen Zustellhäkchen.
Gesperrte Shop-/Abozustände nicht durch Bildretusche als verkaufsbereit darstellen.

## Bildaufnahme und Formate

Vor jeder Aufnahme den freigegebenen Quellstand, Version, Build, Plattform, Sprache,
Gerät und erreichbare Funktionen festhalten. Der aktuelle Projektstand verwendet weiterhin
1.0.8/10060; keine neue Kandidatenidentität in diesem Paket erfunden oder gesetzt.
Original-10060-Pakete bleiben unverändert. Kein neues UI-Test-/Simulator-/Geräteprogramm
in diesem Schritt ausgeführt oder installiert.

- Apple: geplantes primäres iPhone-Format 1206 × 2622, PNG ohne Alphakanal; tatsächlichen
  passenden Slot in Connect prüfen. Bei iPad-Unterstützung eigener 13-Zoll-Nachweis;
  keine Hochskalierung von Telefonbildern als Tablet-Aufnahme.
- Google: geplantes Telefonformat 1080 × 1920, PNG ohne Alphakanal. Fünf bis acht Bilder
  je nach freigegebenen optionalen Motiven, nicht als vollständig unverändert übernommene iOS-UI.
- Kein erneutes Strecken oder bloßes Umbenennen alter Aufnahmen. Statusbar bereinigen durch
  kontrollierte Aufnahme; keine Funktionsbestandteile überdecken oder UI-Funktionen erfinden.
- Alten Bestand behalten. Die angesehenen Home-Dateien zeigen noch „SkyOS“, veraltete
  Owner-/Systemtexte und unterschiedliche Kompositionen; nicht als neuer Appstand verwenden.

## Ablauf bis zum Store

1. Releaseumfang und Kandidatenidentität prüfen; Zahlungs-/Servergates separat schließen
   oder den nicht freigegebenen Umfang ausdrücklich aus dem Kandidaten nehmen.
2. Frische native Bildschirmaufnahmen auf beiden Plattformen gesondert freigeben. Bei
   Simulator-/Emulatorinstallation und UI-Tests Umfang bestätigen; kein Handy überschreiben.
3. Nur erforderliche, berechtigte Funktionen aufnehmen. Rohbilder und Herkunft behalten,
   anschließend ggf. kurze Marken-Overlays, ohne native Inhalte zu verändern.
4. Pro Aufnahme `captures` mit Plattformformat, Locale, Motiv-ID, relativer Datei,
   SHA256 und Capture-Herkunft füllen. Manuellen Inhalts-/Datenschutz-/Markenreview abschließen.
5. Texte/Screens anhand des tatsächlichen freigegebenen Kandidaten prüfen. Alter Screenshot-
   Audit ist kein Aktualitätsnachweis; Größen/Hash allein beweisen keine echte UI.
6. Erst danach gezielter Upload in vorhandene Storeentwürfe; Review-Einreichung und
   öffentliche Veröffentlichung bleiben separate Freigaben. Google-Grafiken wirken laut
   Anbieter auch in Test-Tracks, daher nicht unbemerkt austauschen.

Lokaler Check/Export ohne Netzwerk, Upload oder Installation:

```sh
node scripts/prepare_store_refresh.mjs
node scripts/prepare_store_refresh.mjs --require-ready
```

Der normale Modus erzeugt Texte und Inventur, meldet fehlende Aufnahmen ehrlich.
`--require-ready` verweigert bei fehlenden Gate-/Kandidaten-/Bildnachweisen die Freigabe.
Kein CI-/Fastlane-/Storetransport wird hinzugefügt oder ausgeführt.

## Verifizierte Quellen und Grenzen

Die [öffentliche Apple-Seite](https://apps.apple.com/us/app/skydown-x-22/id6761268946)
zeigte bei dieser Prüfung Version 1.0.6. Das ist keine frische Prüfung der angemeldeten
Connect-Entwürfe, verfügbaren Buildnummern oder Reviewzustände. Google-Konsole nicht geöffnet.
Keine pauschale Paritäts-, Laufzeit-, Kosten-, Rechts- oder Zahlungsfreigabe.

- [Apple: Screenshotgrößen und Pflichtslots](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/).
- [Apple: zutreffende Metadaten und echte App-Nutzung, Abschnitt 2.3](https://developer.apple.com/app-store/review/guidelines/#accurate-metadata).
- [Google: Vorschauelemente, Formate und Anforderungen](https://support.google.com/googleplay/android-developer/answer/9866151?hl=de).

Die Quellen wurden am 27.11.2026 gelesen. Vor Upload erneut auf passende Gerätetypen,
Sprachen, Altersangaben, Datenschutzlabels, Kauf-/Abohinweise und aktuelle Anforderungen prüfen.
