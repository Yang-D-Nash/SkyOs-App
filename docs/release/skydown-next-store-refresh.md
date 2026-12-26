# SKYDOWN · Storeauftritt für das nächste Update

Status: lokaler Entwurf für den [aktuellen Matrix-Stand](../skydown-platform-sync.md).
Kein neuer Kandidat signiert oder hochgeladen, keine Konsolenfelder geändert
und kein Bildsatz für den nächsten Build aufgenommen.

## Ein Stand für beide Stores

- [DE/EN-Entwurf](skydown-next-store-metadata.json): öffentlicher Name,
  Apple-Untertitel, Werbetext und Suchbegriffe, Google-Kurztext, Langtexte und vorläufige
  Versionshinweise. **SKYDOWN** ist der Produktname und der nächste Listing-Entwurf.
  Die öffentliche Apple-Seite zeigt aktuell „Skydown“ und Version 1.1.1.
  Die bestehenden App-Einträge,
  Paket- und Bundle-IDs bleiben bestehen. Die Beschreibung für
  Produktion wird nur verwendet, wenn der konkrete Kandidat diesen Anfrageweg
  tatsächlich anbietet. Godai-Hinweise nur nach Abnahme beider Plattformen.
- Vor Aufnahme und Upload Buildnummer, Commit, freigegebene Funktionen und
  Serverzustand für jede Plattform notieren. Aktuellen Status beider Konsolen
  prüfen. Google-Testspur und öffentlicher Produktionszugang sind getrennt.
  Der lokale Checkout konfiguriert derzeit `1.1.0 / 10062` für beide Plattformen;
  dieser Prüfstand bestimmt nicht die nächste Store-Buildnummer. Vor Festlegung
  der Nummern den neuesten vorhandenen Build pro Konsole abgleichen.
- Archivstände bleiben Historie. Kein alter Screenshot und keine alte
  Versionsnotiz werden automatisch als aktuell veröffentlicht.
- **Sprachabdeckung:** Der App Store listet zehn Binärsprachen. Das ist keine
  Freigabe für „vollständig in zehn Sprachen“. Listing-Texte und Bilder dieses
  Entwurfs sind DE/EN; die native Paketanfrage hat eine eigene Übersetzung, die am
  signierten Kandidaten geprüft werden muss. Maßgeblich sind [Audit](../localization-audit.md)
  und [Sprachfreigabe pro Kandidat](../localization-roadmap.md).

## Gewerbe, Marke und öffentliche Informationen

**SKYDOWN** ist der Produktname. Verkäufer-/Entwickleridentität und Händlerdaten
werden separat anhand der Bestätigung und der bereits verifizierten Angaben
geprüft. Keine Rechtsform, Umsatzsteuer-ID, Register- oder Kontaktdaten aus
Entwürfen ableiten. Keine privaten Daten oder Künstleridentitäten in
Marketingtexte, Testbilder oder dieses Repository übernehmen.

Die angekündigte USt-Angabe steht noch aus. Erst nach Eingang prüfen, welcher
amtliche Identifikator vorliegt und für welche vorgesehenen Felder er verwendet
werden soll. Keine Steuernummer als USt-IdNr. einsetzen; keine Änderungen an
Steuersätzen, bestehenden Rechnungen oder Zahlungsfreigaben aus diesem Entwurf ableiten.

- Apple: Verkäuferanzeige, Händlerstatus und öffentlich sichtbare Kontaktdaten
  in App Store Connect mit den belegten Daten abgleichen. [Apple: EU-Händlerangaben](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/)
- Google: öffentlichen Entwicklernamen, verifiziertes Profil und App-Support
  getrennt abgleichen. Keine Kontotypänderung im Zuge eines Listing-Updates
  voraussetzen. [Google: Entwicklerdaten aktuell halten](https://support.google.com/googleplay/android-developer/answer/13634888?hl=de)
- Öffentliche URLs für Support, Datenschutz und Impressum aus beiden Listings
  prüfen. App-Datenschutz, Datensicherheit, Altersangaben und Review-Hinweise je
  nach tatsächlichem Einsatz von Godai, Chat, Benachrichtigungen, Merch und Abos
  abgleichen. Keine Übernahme früherer Antworten ohne Prüfung.

## Neue Screenshot-Serie

Home → Musik/Künstler → Video → Produktion → Pieces. Godai als optionales
sechstes Motiv, wenn der konkrete Build und seine Freigaben es tragen. Pro Bild
eine Aussage; echte Bildschirmdarstellung bleibt lesbar und die UI wird nicht
nachgebaut. Merch zeigt nur verfügbare Varianten, keine Shopöffnung oder
Zahlungsfunktion suggerieren. Für Produktion nur Anfrage zeigen, keine Buchung.

Für iOS und Android getrennt nativ aufnehmen; pro Datei Sprache, Gerät/Größe,
Build und sichtbaren Zustand festhalten. Gerätegrößen und notwendige
Tabletvarianten in den Zielkonsolen abgleichen. Mit Szenen aus dem eigenen
freigegebenen Material und neutralen Demodaten arbeiten. Keine echten Chats,
Zahlungen, Adressen oder Owner-Ansichten.
[Apple-Auflösungen](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/)
· [Google-Vorschauelemente](https://support.google.com/googleplay/android-developer/answer/9866151?hl=de)

| Motiv | Sichtbarer Moment | Nicht verwenden |
|---|---|---|
| Home | Marken-Einstieg mit echtem Projektmotiv und sichtbarem Einstieg in die Inhalte | Splash, leerer Ladezustand, Debug- oder Owner-Schaltflächen |
| Musik/Künstler | Künstlerseite mit einem freigegebenen Bild sowie mindestens einem im Kandidaten zugeordneten Werk | Leere Register, erfundene Künstler oder fremde Bilder ohne Freigabe |
| Video | Kuratierte Videoauswahl mit einem tatsächlich zugeordneten Clip | Playerfehler oder Standbild, das ein nicht verfügbares Video bewirbt |
| Produktion | Paketdetail mit geprüftem „ab“-Preis, Umfang und Aktion „Anfragen“ | Abweichende Demo-Preise, personenbezogene Formulardaten oder Buchungsbestätigung |
| Pieces | Produktdetail mit freigegebenem Bild und sichtbarer Farb- oder Größenwahl | Checkout-Ansicht als Nachweis, wenn Verkauf oder Zahlung nicht freigegeben ist |
| Godai (optional) | Kurzer, synthetischer Textentwurf im Chat, ohne Personendaten | Echte Kundendaten, künstliche Modellgeschwindigkeit oder ungeprüfte Bildfunktion |

Für jede Aufnahme festhalten: `Motiv · Plattform · Sprache · Geräteklasse ·
Auflösung · Version/Build · Commit · Pfad · visuell geprüft`. Den Originallayer
unverändert sichern; DE/EN-Exportdateien mit gleicher Motiv-ID benennen.
Die bestehende ältere Capture-Suite ist für diesen Satz nicht freigegeben:
Sie setzt teilweise veraltete UI-Selektoren und andere Motive voraus, und ihre
Demos isolieren nicht alle Netzwerkzugriffe. Die gebündelten nativen Pakettexte
im englischen Kandidaten prüfen, bevor das englische Produktionsmotiv exportiert wird.
Für bereits laufende, isolierte
Simulatoren/Emulatoren lässt sich die vorbereitete Szene separat aufnehmen
(`scripts/capture_simulator_visual.sh` bzw. `adb -s <Emulator-ID> exec-out screencap -p`).
Das startet weder eine Test-Suite noch installiert es den Kandidaten.

## Freigabepunkte

Die [Nachweisdatei](skydown-next-store-evidence.json) führt Apple und Google
getrennt. `null` heißt „nicht nachgewiesen“. Für einen Bearbeitungsschritt nur
Datum und einen Verweis auf die private Prüfdokumentation übernehmen, keine
Anbieterwerte oder Zugangsdaten. Der Konsolenstand wird **vor** der
Kandidatenerstellung festgehalten. Für die Textfreigabe gehören der SHA-256 des
Listing-Entwurfs und beide Kandidaten-Fingerabdrücke zur Dokumentation.

```sh
node scripts/check_skydown_next_store.mjs
node scripts/check_skydown_next_store.mjs --require-ready
```

Der erste Befehl listet fehlende Nachweise. Der zweite liefert bei Lücken
Exitcode 2. Der Check bewertet die Vollständigkeit und Zuordnung der Angaben,
nicht deren Echtheit, die Bilddateien selbst oder den Livezustand in den
Stores. Keine der Optionen lädt etwas hoch oder erteilt eine Freigabe.

- [ ] Kandidat und sichtbare Funktionen je Plattform bestätigt.
- [ ] Anbieterinformationen einschließlich der noch ausstehenden USt-Angabe geprüft und für die vorgesehenen öffentlichen Stellen freigegeben.
- [ ] Links und Store-Erklärungen anhand des Kandidaten geprüft.
- [ ] Native Bildserie in DE/EN geprüft und dem Build zugeordnet.
- [ ] Textstand, Screens und Review-Hinweise im Store-Entwurf abgeglichen.
- [ ] Einreichung und Veröffentlichung separat freigegeben.
