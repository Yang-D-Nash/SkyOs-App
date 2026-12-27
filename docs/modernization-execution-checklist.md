# Modernisierung: verbindliche Umsetzungsliste

## SKYDOWN · Website/App-Abgleich

- [x] Sichtbare Markenlabels, App-Name, Standardtexte und lokaler Store-Entwurf aktualisiert. ZweiZwei bleibt der Musikbereich.
- [x] Filmstreifen und offizielle Webziele in den nativen Home-Kapiteln; keine zusätzlichen Firebase-Abfragen.
- [x] [Quellen, Plattformgrenzen und nächste Abnahme](skydown-platform-sync.md) dokumentiert.
- [ ] Auf beiden Plattformen Filmwahl, Browser-Rückkehr, große Schrift, reduzierte Bewegung und Rechtstexte am nächsten Kandidaten abnehmen.
- [x] Hauptdomain in beiden Paketparsern erkannt und lokal im Android-Manifest ausschließlich für `/paket/` ergänzt.
- [ ] Android-Verifizierung am signierten Gerät belegen; selektive iOS-AASA und Entitlement separat abstimmen und abnehmen.
- [x] Artist-Besuch von der Musikauswahl getrennt; sichtbare Suchseite und Videofilter beim Rückweg erhalten. Wiedergabe-Rückweg über geprüfte Quellidentität und begrenzte Positionssicherung.
- [ ] Musik → Artist → Video → zurück auf iOS und Android mit gezielten Gerätefällen abnehmen.
- [x] Paketentwurf beim Rückweg behalten, Paketwechsel bestätigen und Merch-Zwischensumme vom Checkout-Gesamtpreis trennen.
- [ ] Paket- und Merch-Rückwege auf beiden Plattformen mit Tastatur, großer Schrift und geänderten Katalogoptionen am Gerät abnehmen.
- [x] Godai-Entwürfe nach Gespräch getrennt und provisorische Fehlversuche vom Verlauf getrennt; Nutzerchat wiederholt mit derselben Sende-ID je Gespräch.
- [ ] Chat-Zustellrennen und Godai-Stoppen/Wiederholen auf beiden Geräten abnehmen. Vor Änderungen an Modell oder Gateway die Zeit bis zum ersten Text und die Serverphasen separat messen.
- [x] [Sprachabgleich](localization-audit.md) für Profil-Rückmeldungen, Versand-/Warenkorbzustände und Supportformular in zehn Sprachen; statischer Abgleich inklusive Screenreader-Labels und Platzhalter.
- [x] Zweiter Sprachdurchgang: Kontolöschhinweise, Zahlungs-/Bestellprüfstatus und Lade-/Leer-/Wiederholzustände im Supportpostfach und im Verlauf in allen zehn Sprachressourcen.
- [x] Dritter Sprachdurchgang: externe Fehler in Chat, Support, Chatbetrieb, Godai-/Agent-Antworten und Mitteilungspostfach auf App-Texte abgebildet; Supportdetails, Mitteilungsfilter und Screenreader-Zustände sprachlich angeglichen.
- [x] Vierter Sprachdurchgang: externe Checkout- und Medienfehler in zehn Sprachen; unbestätigter Start, Rückkehr und lokale Sicherung ohne neue Zahlungslogik, Browserfehler und YouTube-/Katalogzustände.
- [x] Fünfter Sprachdurchgang: Home-Sync und Chatansage, Musikfehler und Katalogfilter samt Pluralen, Benachrichtigungseinstellungen, Settings-Übersicht und Referenzfoto-Hinweise in zehn Sprachen.
- [x] Sechster Sprachdurchgang: sämtliche fehlenden DE-/EN-Referenzschlüssel in den zehn nativen Ressourcen geschlossen; Chat-Suche, Absender und Medien-/Profil-Labels nachgezogen, lokalisierter Checkout-Standard bleibt Versandzone DE.
- [ ] Sprach- und Screenreader-Abnahme am Kandidaten: tatsächliche Ansagen, Fokus, Textlängen, noch fest verdrahtete Texte und externe Anbieteroberflächen.
- [x] GitHub-Einstieg und private Sicherheitsmeldungen dokumentiert; feste Screenreader-Texte für Co-Writer, Code und Merch-Bilder nachgezogen. Zehn-Sprachen-Audit erfolgreich; kein neuer Build.
- [x] Statisches Gate: KI-Kostenreservierung folgt dem ausgelagerten Text-Callable bis zur atomaren Buchung; Chat-Composer (iOS und Android) und KI-Hauptansicht (iOS) liegen wieder unter ihren unveränderten Zeilenlimits. [Prüfumfang und Grenzen](ci.md#local-source-hygiene--26-december-2026).

## Synchronisierung nach 1.1.0

- [x] Videopakete für iOS, Android und Backend bytegleich abgeglichen (Katalogstand 19.12.2026).
- [x] [Projektübersicht](README.md) mit Website, Godai, Versionsprüfung und Store-Nachweisen verknüpft.
- [ ] Nächsten signierten Kandidaten je Plattform mit den Konsolen abgleichen und die offenen Laufzeitnachweise ergänzen.
- [ ] Produktionsanfrage über Website-Link und native Auswahl mit demselben Paket auf beiden Plattformen abnehmen.






## Kompiliernachweis SKYDOWN Deep — 03.12.2026 00:28

- [x] Android `:androidApp:compileDebugKotlin` BUILD SUCCESSFUL (29 s) mit allen Änderungen bis 00:22 (Reel-Navigation, Schnitt, Kamera-HUD, Einstieg, Bildfarbe, Schriften, Shotlist). Aufruf auf diesem Mac: `JAVA_HOME="$HOME/.gradle/jdks/jetbrains_s_r_o_-21-aarch64-os_x.2/jbrsdk_jcef-21.0.10-osx-aarch64-b1163.110/Contents/Home"` plus `-Dorg.gradle.java.installations.paths="$JAVA_HOME"`, weil `scripts/gradle_local_ssd.sh` `rg` voraussetzt (nicht im Login-PATH) und Gradle mit SSD-Cache `~/.gradle/jdks` nicht selbst findet; Android Studio bringt JBR 25 mit.
- [x] iOS: Läufe im Simulator bis 00:16 ohne Fehler; Einstieg vom Owner per Screenshot abgenommen („gut top“).
- [ ] iOS-Lauf nach Künstler/Shotlist/Video-HUD (ab 00:18) noch nicht bestätigt.

## SKYDOWN Deep — Schritt 1: Fundament — 02.12.2026

Referenz: Design-Prototyp „SKYDOWN Deep“ (Claude-Design-Canvas), freigegeben vom Owner als Richtung.
- [x] Marken-Schriften wie im Angebotsbuch auf beiden Plattformen: Bodoni Moda (SKYBodoni-DisplayBold/-DisplayItalic/-Mid) und Barlow Condensed (SemiBold/Bold), identische Dateien iOS `Resources/Fonts/SKY*` und Android `res/font/sky_*`; Lizenzen `docs/fonts/bodoni-moda|barlow-condensed/OFL.txt`, Herkunft `docs/fonts/SKYDOWN-DEEP-FONTS.txt`.
- [x] Typorollen: Display-Rollen (Regular–Bold) → Bodoni; ExtraBold bleibt gemeinsames Syne-Posterface der Home-Eröffnung (check_film_entry/cinema). Eyebrows → Barlow Condensed 14/13.
- [x] Filmkorn: statische Kachel `SkydownFilmGrain` (iOS-Asset) / `skydown_film_grain` (Android), Overlay 10 % dunkel / 6 % hell, aus bei erhöhtem Kontrast/reduzierter Transparenz (iOS); keine Animation.
- [x] Logo-Farben: Akzent hell #2E4A6B / dunkel #9FB8CF, Nachtbasis dunkel #04060B, Container angepasst; Kontrast- und Paritätsvertrag grün. Welt-Keylights unverändert (Vertrag).
- [x] Vorher in dieser Sitzung: Raumlicht deutlich verstärkt, größere Titel (Editorial 46, Section 31, Card 22); `check_media_visual_hierarchy` auf lineHeight 52 nachgezogen.
- [ ] iOS-Build und Android-Kompilierung; gerenderte Abnahme hell/dunkel.
- [x] Schritt 2: Reel-Navigation. iOS `SkydownReelNavigation.swift` ersetzt auf dem iPhone die System-Tab-Leiste (`safeAreaInset`, iPad/Mac behalten die System-Leiste, im AI-Tab weiter ausgeblendet); Android `SkydownReelNavigation.kt` ersetzt das schwebende Dock (`SkydownFloatingBottomDock` bleibt vorerst ungenutzt im Code), Test-Tags `bottomDock.<route>` erhalten. Harter Schnitt mit Letterbox-Balken bei Weltwechsel (`skydownCutTransition` / `SkydownCutTransition`), aus bei „Bewegung reduzieren“, ohne Touch-Abfang. Tabs mit Tab-/Auswahl-Semantik.
- [ ] Schritt 2 bauen und auf Gerät prüfen (VoiceOver/TalkBack, große Schrift, Gesten-Leiste Android).
- [x] Schritt 3a Home: Eröffnungsbühne 440→580 (Breitenfaktor 1.12→1.5), Headline in Bodoni Display (iOS `cinemaEntryTitle` .bold, Android `sky_bodoni_display_bold`), max. 60, Laufweite −1 %; neues Kamera-HUD (`SkydownCameraHUD.swift/.kt`: Sucher-Ecken, REC, „4K · S-LOG3“, dekorativ, ohne Timer). `check_cinema_contract` auf die neue Android-Schrift nachgezogen; Syne-Datei-Parität (`check_film_entry`) unverändert.
- [x] Schritt 3b Einstieg nach Prototyp (Owner-Screenshot 00:13 → „gut top“): immer Nacht (Logo-Farben, Filmkorn), Skyline-Mark mittig, Slate-Tagline, „Eintreten“-Pille, Direktwege als Textlinks; alle Einstiege erreichbar. Neue Keys `launch.arrival.tagline/enter` (de/en; Android `arrival_tagline/enter`). Bodoni-Instanzen neu (opsz 18/14, straffe Zeilenmetrik), Glow ohne Kanten, Architekturlicht und dunkles Keylight zurückgenommen.
- [x] Schritt 3c Künstler: Meta-Zeile als Slate (Barlow, Versalien) zusätzlich zu Vollbild-Hero und Bildfarbe.
- [x] Schritt 3d Paket-Shotlist: Gruppen als Slate-Label, Pakete nummeriert „SH 01…“, Name/Preis in Bodoni, ruhige Panels (iOS/Android).
- [ ] Schritt 3e Drop mit Countdown: wartet auf echtes Drop-Datum/Produkt aus dem Shop-Datenmodell (keine erfundenen Daten).

## Künstlerseite: Vollbild-Hero mit Bildfarbe — 02.12.2026 (Referenz Apple Music)

- [x] Portrait-Bühne beider Plattformen: Foto 460→560, Lesestart 360→470 (groß: 200→230), Ausblendung 0.52/0.80→0.58/0.92, Seitenfeder 0.04→0.01; Film-Seitenfeder 0.03→0.01. Cinema-Vertrag (Lesefläche ≤ 25 % Bilddeckung) grün.
- [x] Neu `SkydownImageTint` (iOS `Utilities/Design/SkydownImageTint.swift`, Android `ui/component/SkydownImageTint.kt`): Durchschnittsfarbe des Künstlerfotos färbt die Seite unter dem Hero; Dunkelmodus begrenzt Helligkeit (max. Kanal 0.45) für Textkontrast, aus bei erhöhtem Kontrast (iOS), ohne Animation bei „Bewegung reduzieren“. Rein dekorativ; Fehler/Ladeabbruch lassen die Weltfarben stehen.
- [x] `VideoCatalogBrowser.kt`: eigene Kategorie-Zeile auf eine Zeile verdichtet (186→182). Das Budget von 180 Zeilen (`check_video_catalog_alias_search`) bleibt durch die vorhandene Player-Messung um 2 Zeilen überschritten.
- [ ] Bekannte rote statische Checks, die nicht aus diesem Durchgang stammen: `check_experience_scenes` (erwartet `video.id`, Code nutzt `current.id`), `check_skydown_lottie_assets` (State-Panel-Ladeindikator), `check_apple_sandbox_*` (Umgebung).
- [ ] iOS-Build (⌘B/⌘R) und Android-Kompilierung für `SkydownImageTint` ausstehend; gerenderte Abnahme hell/dunkel.

## Globale Oberflächen-Steigerung — 02.12.2026

- [x] Raumlicht auf beiden Plattformen synchron verstärkt (`SkydownAtmosphereLighting`): darkKey 0.40→0.50, lightKey 0.18→0.22, darkRim 0.12→0.18, lightRim 0.08→0.10, darkPerspective 0.18→0.22. Vordergrund-Abdunklung unverändert, damit Lesbarkeit hinter Inhalten gleich bleibt.
- [x] Cinematic-Panels (iOS `SkydownPanelSurface`, Android `skydownPanelSurface`): stärkere obere Lichtkante, kräftigeres Akzent-Keylight, hellere Rand-Lichtkante. Lesefläche bleibt opak.
- [x] Quiet-Panels: opake Fläche plus weiche Lichtkante oben statt flacher Fläche; iOS flach bei erhöhtem Kontrast/reduzierter Transparenz.
- [x] Statische Checks grün (spatial colour contract, refined brand surfaces, platform design parity, settings boundaries, action interactions, screen components, cinema, workspaces, media discovery).
- [ ] Gerenderte Abnahme hell/dunkel auf beiden Plattformen; Werte sind nach Code gewählt, nicht nach Screenshot verifiziert.
- [ ] Android noch nicht kompiliert; iOS nach dieser Änderung neu bauen (⌘B).

## Eingaben, Rückweg und Fehlerzustände — 02.12.2026, lokal, Folgedurchgang

- [x] Android-Paketanfrage: Route, gewähltes Paket, alle Formularfelder, Prüfschritt und Hinweisblock überstehen jetzt das Drehen. Eine bereits bestätigte Anfrage bleibt nach dem Drehen als „Anfrage gesendet“ sichtbar (nur für dasselbe Konto), damit nicht versehentlich doppelt gesendet wird. Kontowechsel leert weiterhin alles.
- [x] Android-Paketanfrage: Die System-Zurück-Geste geht innerhalb des Blatts einen Schritt zurück (Prüfen → Formular → Paketübersicht, Eingaben bleiben) statt das Blatt samt Entwurf zu schließen. Während des Sendens und nach der Bestätigung greift das normale Schließen.
- [x] Paketkatalog-Ladefehler auf beiden Plattformen als Fehler-Statuspanel mit klarer Aussage („Es wurde nichts gesendet“) statt unformatiertem Text.
- [x] Android-Direktchat: Geöffnete Nachrichtensuche, Suchtext und markierter Treffer überstehen das Drehen, weiter getrennt pro Unterhaltung. iOS hält dies bereits im View-Zustand.
- [x] Statisch grün: `git diff --check`, Chat-Boundaries, Chat-/Support-Copy, Media-Discovery, Music-Reference-Flow, Screen-Components, Plattform-Parität, Cinema.
- [ ] Hinweis: Beim Suchen nach Chat-Checks wurden versehentlich `scripts/activate_chat_realtime.mjs` und `scripts/activate_owner_confirmed_chat.mjs` ohne Argumente gestartet. Beide brechen nachweislich an der Argumentprüfung vor jedem Netzwerkzugriff ab und schreiben ohne `--apply` nichts; die Prüf-VM hat keinen Firebase-Login. Keine Liveänderung.
- [x] Android-Paketanfrage: Anfrage-ID und die dafür gesendeten Angaben überstehen das Drehen (nur dasselbe Konto). Ein durch Drehen abgebrochener Sendevorgang zeigt „Senden unterbrochen“; erneutes Senden derselben Angaben nutzt dieselbe ID, der Server (`project_inquiry`-Transaktion, Fingerprint) antwortet mit der bestehenden Quittung ohne zweite Benachrichtigung. Geänderte Angaben erhalten eine neue ID.
- [x] iOS-Paketanfrage: `onDisappear` leerte Entwurf, Prüfschritt und Quittung auch beim Tabwechsel; eine laufende Sendung hätte danach eine neue Anfrage-ID erhalten. Jetzt hört `onDisappear` nur auf zu beobachten; beim Wiedererscheinen bleiben Entwurf, Anfrage-ID und Quittung für dasselbe Konto erhalten, ein anderes Konto leert alles. Beim Verlassen (Pop) verwirft SwiftUI View und Store wie bisher. Android entspricht dem (Blatt ist modal, Drehen abgesichert).
- [x] iOS-Build mit allen Änderungen dieses Durchgangs: Xcode auf dem Mac, Schema `Skydown App`, Ziel iPhone 18 Pro Simulator, 02.12.2026 23:10 „Build succeeded, No issues“ (95,8 s). Vorher scheiterte die Paketauflösung an einem veralteten lokalen Lottie-Cache (`Couldn't get revision '4.6.1^{commit}'`; Tag 4.6.1 = `f4db77d` existiert upstream); behoben durch Löschen von `~/Library/Caches/org.swift.swiftpm/repositories/lottie-ios-*`, keine Projektänderung.
- [ ] Befund ohne Änderung: Betreiberformulare `MerchCategoryMaintenance` und `ChatOperationsScreen` verlieren Eingaben beim Drehen; Chat-Betrieb leert bewusst bei Rechtewechsel. Nur nach Produktentscheidung anpassen.
- [ ] Offen: Android-Kompilierung auf dem Mac (`scripts/gradle_local_ssd.sh :androidApp:compileDebugKotlin`), praktische Prüfung von Drehen/Zurück-Geste im Paketblatt (inkl. Predictive Back) und eines während des Drehens laufenden Sendevorgangs gegen den Emulator. Kein Commit, Push, keine Installation.

## Videokatalog / Rückweg und erhaltene Ergebnisseiten — 02.12.2026, lokal

- [x] Player-Sprung im Code geprüft. Android misst den Player-Anker im Katalog-Item, bevor die Clipliste einklappt; die Liste liegt unterhalb des Players, der Offset bleibt beim Einklappen gültig. Filter und Schriftgröße oberhalb werden bei jeder Platzierung neu gemessen. iOS springt zum eigenen Player-Anker. Kein weiterer Codefehler belegt.
- [x] Android: Die Video-Ergebnisseite blieb bisher nicht erhalten, wenn das Katalog-Item aus dem Bild gescrollt, das Gerät gedreht oder der Screen neu betreten wurde, weil ein `LaunchedEffect` bei jedem Eintritt auf Seite 1 zurücksetzte. Neuer Baustein `SkydownResetOnRealChange` setzt nur bei echter Filteränderung zurück. Die Seitenbegrenzung greift nur noch bei geladenem Katalog.
- [x] Dasselbe Muster auf Android übertragen: Künstlerliste in Musik (Rückweg Künstler → Musik), Shop-Stücke, Profil-Galerie. iOS behält diese Seiten bereits über `onChange`; keine iOS-Änderung nötig.
- [x] Veralteten Mediencheck (`check_media_discovery_direction.mjs`, Stand 05.11.) auf den gewollten Vertrag gezogen: Erneutes Antippen der Kategorie öffnet die Liste ohne Seitenreset; Android-Seite bleibt beim Wiedereintritt erhalten.
- [x] Statisch grün: `git diff --check`, Media-Discovery-, Music-Reference-Flow-, Shop-Boundary-, Shop-Selection-, Screen-Component-, Workspace-, Film-Entry-, Editorial-, Cinema- und Plattform-Paritätscheck.
- [ ] **Android-Kompilierung in diesem Durchgang nicht gelaufen**: Die Prüfumgebung war eine Linux-VM ohne macOS-JDK 21 und Android-SDK. Vor Abnahme `bash scripts/gradle_local_ssd.sh :androidApp:compileDebugKotlin --no-daemon --max-workers=2 --console=plain` auf dem Mac ausführen.
- [ ] Praktisch offen auf beiden Plattformen: tatsächliche Scrollposition bei kleiner Höhe und großer Schrift, Fokusführung, Wiedergabeposition nach Künstler → zurück, Verhalten bei während der Ansicht entfernter Quelle. Kein Push, keine Installation, keine Liveänderung, kein Commit.

## Street Set / gemeinsamer SKYDOWN-Spielstand — 28.11.2026

- [x] Firestore-Quelle bindet ein einzelnes Karriere-Dokument an die bestehende Konto-ID. Die Regel prüft erlaubte Felder, Wertebereiche und die nächste Revision. Account-Lebenszyklus und bestehender Schreibmodus gelten auch für diesen Pfad.
- [x] Isolierte Street-Set-Regel auf Basis der aktiven Firestore-Quelle bereitgestellt. Die Rules-API hat die Quelle ohne Diagnose akzeptiert und die veröffentlichte Ruleset-ID `14fc42e1-cc15-49db-98c1-1c9a07646682` bestätigt. Die Veröffentlichung umfasst den Street-Set-Block.
- [x] Signierten Street-Set-Build auf Yangs iPhone installiert und App-Registrierung bestätigt.
- [ ] Der Gerätewechsel mit einem echten SKYDOWN-Konto bleibt zur Bedienerabnahme offen.

## Gradle-Arbeitsweg / Chat, Support und Studio — 27.11.2026, Folgedurchgang

- [x] [Projektbezogener SSD-Launcher und Screenpolitur](design/gradle-and-screen-polish-2026-11-27.md): eigener Gradle-/Projekt-/Tempcache, frischer funktionierender Configuration-Cache-Keystore, Foojay aufgelöst; fehlende gepinnte Abhängigkeiten werden ergänzt. Keine Plugins entfernt, alte Caches nicht gelöscht.
- [x] 24 DE/EN-Ressourcen für Chat und Support auf beiden Plattformen abgeglichen; Studio ohne leere Fotofläche bei fehlendem Bild, gemeinsame Cinema-Typografie/Lichtkante; Statussymbol- und Textgeometrie angeglichen.
- [x] Zwölf gezielte Quellguards, sechs Swift-Syntaxprüfungen, String-/XML-/Bashsyntax und Whitespaceprüfung erfolgreich; 17 Layouttokens und 20 Farbrollen abgeglichen. Keine native Sicht-/Funktionsabnahme daraus ableiten.
- [x] Android-Debug-Kompilierung 5:25 min erfolgreich, Offline-Wiederholung 40 s erfolgreich, identischer Offline-Folgelauf 13 s mit wiederverwendetem Configuration Cache erfolgreich. SDK-XML-Warnung bleibt offen; kein SDK-/Versionsupgrade.
- [x] Vollständiger Quellrunner: 102 eindeutige Quellprüfungen und alle zehn Apple-Stringdateien/Privacy-Manifest syntaktisch gültig. 10060-Original-IPA/AAB erneut SHA-256-identisch; `main`/`78b2a292`, kein Commit, Push oder Livewrite.
- [ ] iOS-Vollbuild, native Sicht-/Funktionsprüfung und übrige individuelle Screenabnahmen weiter offen. Keine Appinstallation, echten Nachrichten, Käufe oder Modellaufrufe.

## Apppolitur mit laufenden Kataloguploads — 27.11.2026, lokal

- [x] Gemeinsame Statuskarten: Aktionen über volle Panelbreite, kein leerer Beschreibungstext, vorhandene Ladesperren und große Schrift erhalten; iOS-/Android-Außenabstand auf vorhandenen Paneltoken ausgerichtet.
- [x] Bilddarstellung: iOS-Musikthumbnail und kuratierte Shopbilder unterscheiden Laden/Bild/Fallback; Android-Musikbilder als fokussierte gemeinsame Präsentation in Künstlerleiste, Songzeile, Fokuswerk und Videovorschau verdrahtet. Reduzierte Bewegung zeigt statischen Ladehinweis. Keine neuen Bilddateien oder Katalogschreibvorgänge.
- [x] Veralteten Betreibernamen in der lokalen Impressumsdokumentation an vorhandene native Quellen angeglichen; Dokument nicht länger als Nachweis veröffentlichter Angaben bezeichnet.
- [x] Neun gezielte Quellguards, Syntax der drei bearbeiteten Swiftdateien und Whitespaceprüfung erfolgreich. Vier gebündelte Fotos und drei Logos bytegleich zwischen Plattformen; ZweiZwei-Logo abweichend, nicht überschrieben.
- [ ] Android-Kompilierung nicht bestätigt: zuerst Wrapper-/Configuration-Cache-Probleme, anschließend mit vorhandener Laufzeit und deaktiviertem Configuration Cache am offline fehlenden Foojay-Plugin 1.0.0 gescheitert. Keine echte Funktions-/Sichtabnahme aus Quellguards ableiten.
- [ ] [Gesamtumfang und offene Abnahmen](design/app-polish-content-refresh-2026-11-27.md): aktuelle Uploads werden nicht blockiert/überschrieben; vollständige Bildschirmabnahme, frische Screenshots, rechtliche Bestätigung und Releasegates bleiben offen. Keine Installation, kein Push, keine Liveänderung oder neue Releaseidentität.

## Storeauftritt — 27.11.2026, lokale Vorbereitung

- [x] [Store-Refresh vorbereitet](release/store-refresh-2026-11-27.md): 20 DE/EN-Copydateien, acht Bildmotive samt Alt-Texten, 35 alte Bilddateien inventarisiert. Alte 1.0.5-/SkyOS-Unterlagen als historisch gekennzeichnet. Zeichen-/Strukturprüfung und blockierender Bereitschaftsguard vorhanden.
- [ ] 0 frische Screenshots; Aufnahme, aktuelle Marken-Grafiken, Kandidaten-/Datenschutz-/Altersreview und frische Konsolenprüfung offen. Kein Upload, Build, UI-Test, Installation oder Storewrite. Version/Build 10060 unverändert.

## Zahlungsflows — 22.11.2026, im isolierten Lab geprüft

- [x] [34 Emulatorfälle bestanden](release/local-payment-flows-2026-11-22.md): Checkout-Recovery (5), Kaufsperren (7), atomarer Zahlungsabgleich (14), simulierte Google-RTDN-/ACK-Flows (8), keine übersprungenen Fälle. Daten-/Rechte-Smoke ebenfalls erneut erfolgreich.
- [x] Automatische Cloud-Metadatenerkennung nur im Lab deaktiviert; vollständiger Abschlusslauf ohne MetadataLookup-Warnung. Netzprofile, Rules, Backendfingerprint und Originalpakete 10060 unverändert. Eigener Emulator beendet.
- [ ] 37 echte Anbieterfälle bleiben unverändert `not_run`. Lokale Teilaspekt-Nachweise sind keine Anbieter-/Geräte-/Cloudfreigabe. Kein Deployment, Push, Kauf oder Installation.

## Release/Zahlungen — 09.11.2026, ausschließlich lokal erneut geprüft

- [x] 342 gezielte Zahlungsfälle und 86 lokale Sandboxclient-Zustands-/Speicherfälle bestanden; Netzwerk für Testprozesse gesperrt, keine echten Belege, Käufe, Konten oder Serveraufrufe. [Aktueller Nachweis und Grenzen](release/local-payment-recheck-2026-11-09.md).
- [x] Vier fokussierte Quellguards, Syntax von 139 Backendmodulen und Offline-Rolloutvertrag erfolgreich; Runtimefingerprint vor/nach Node-Prüfblock identisch. 10060-Original-IPA/AAB SHA256-identisch.
- [x] [Lokale Prüfung unter Node 22.23.4](release/local-payment-node22-2026-11-09.md): dieselben 342 Zahlungsfälle, vier Quellprüfungen und 139 Syntaxprüfungen bestanden. Portable Laufzeit nur auf Yotta; kein Systemwechsel. 10060-Pakete unverändert.
- [x] [Isoliertes Zahlungslab auf Yotta vorbereitet](release/local-payment-provider-lab-2026-11-09.md): 37 Fälle unverändert offen, lokale Prüfreferenzen und nicht sendende Sinks, Firestore-Start und Loopback-Listener geprüft. Kein dauerhafter Prozess.
- [x] [Lokaler Firestore-Daten-/Rechte-Smoke bestanden](release/local-payment-firestore-smoke-2026-11-09.md): Kaltstart der vollständigen Rules separat abgewartet, Netzprofile unverändert; synthetische Daten lesbar im erlaubten Umfang, sieben Operationen verweigert, Zustände nach Schreibversuchen unverändert. Kein laufender Emulator.
- [ ] Echte Anbieterfälle 0/37, isolierte Testumgebung, Cloud-Runtime-Abnahme und kompatibler Serverrollout weiter offen. Kein Gesamt-GO, kein neuer nativer Build, keine Installation, kein Push und keine Liveänderung.

## Sandboxaktionen — 08.11.2026, Sperrdarstellung lokal überarbeitet

- [x] Drei Aktionen mit gemeinsamer Schloss-/Text-/Sperrgrunddarstellung, neutralen Farben, ausdrücklichem Abschnittshinweis und Accessibility-Wert umgesetzt. Ursprüngliche Deaktivierungsbedingungen, Dialog und Kauf-/Speicherlogik unverändert. [Änderung und Grenzen](release/apple-sandbox-disabled-actions-2026-11-08.md).
- [x] Sourceguard erweitert/grün, unsignierter arm64-iOS-Build mit null Compiler-/Analyzerwarnungen erfolgreich; neues Binarykaufgate weiterhin konstant false, Run/Ablauf leer, Käufer NO. Alter Signierungscheckpoint weist neue Quellen erwartungsgemäß zurück; nicht gelockert. Originales signiertes Bundle und 10060-IPA/AAB hashidentisch.
- [ ] Neue Darstellung noch nicht gerendert/auf Gerät/mit VoiceOver abgenommen. Nash behält den alten installierten Client; keine Installation, Kauf, Signierung, Deployment oder Push. Spätere Signierungs-/Gerätefreigabe gesondert erforderlich.

## Nash-Sandbox — 08.11.2026, untere Aktionen und Kaltstart geprüft

- [x] Unveränderten gesperrten Client erneut bestätigt; nur dessen Prozess 56760 beendet und Abwesenheit geprüft, erfolgreichen Wiederstart mit neuer PID 56768 belegt. Kein Reinstall/Löschen. Stabiler Screenshot zeigt unteren Sperrstatus und alle drei Aktionen; Owner bestätigt nach Antippen alle ohne Wirkung. [Fortgesetzter Gerätenachweis](release/apple-sandbox-sealed-device-check-2026-11-08.md).
- [x] Hintergrundrückkehr getrennt vom Kaltstart manuell durch Owner bestätigt: Home ohne Wegwischen, wieder geöffnet; Käufer-Schalter aus, drei Buttons wirkungslos, Sperrstatus erhalten. Angefragter gesperrter Prüfungsumfang abgeschlossen, keine allgemeine Lifecycle-/Accessibility-/Anbieterabnahme.
- [ ] UX-Fund: technisch gesperrte Aktionen wirken optisch noch aktiv (weiße Schrift/blaue Icons). Unter diesem Prüfauftrag nicht verändert.
- [x] 10060-Original-IPA/AAB erneut hashidentisch. Kein Kauf, Accountwechsel, Löschen, Restore, Aktivieren, Deployment, Commit/Push oder Actions. Backupabbild bleibt geschlossen. Ältere offene Unterbutton-Befunde nachfolgend historisch.

## Nash-Sandbox — 08.11.2026, gesperrten Client auf Nash gestartet

- [x] Nach ausdrücklicher Installations-/Startfreigabe und akzeptiertem Datenrestrisiko unverändertes gepinntes Artefakt genau einmal installiert: `Skydown Sandbox Lab` 0.0.1 (1), gleiche Bundle-ID ersetzt normale Appzuordnung. Keine separate Deinstallation/Datenlöschung. Vorherige Appbaseline 1.0.6 (10058), 10060-Originale unverändert.
- [x] Lokalen CLI-Parserfehler bei leerer Umgebungsangabe ohne Neuinstallation korrigiert; echter Start erfolgreich. Screenshot auf Nash bestätigt Titel/Sperrhinweis/Initialstatus und ausgeschalteten Käufer-Schalter. [Gerätenachweis und präzise Sichtprüfungsgrenzen](release/apple-sandbox-sealed-device-check-2026-11-08.md).
- [ ] Untere Aktionsbuttons/Scrollen/Lifecycle/Bedienbarkeit nicht vollständig auf dem Gerät geprüft. Kein Sandboxlogin, Produktabruf, Kauf, Beleg oder Providercheck. Rückkehr zur normalen App und spätere Kaufabnahme separat; keine Wiederherstellung, Cloudaktivierung, Deployment oder Push. Nachfolgende fehlende Installationsfreigaben sind historische Vorbereitungsstände.

## Nash-Sandbox — 08.11.2026, nächster gesperrter Geräteschritt vorbereitet

- [x] Exaktes Nash erneut nur lesend: normale App unverändert 1.0.6 (10058), signierter Testclient unverändert/kaufgesperrt, 10060-Originalartefakte bytegleich. Drei eigene Schlüsselbundeinträge nur per Metadaten gefunden; keine Passwortpayloads. Backupabbild bleibt geschlossen. Öffentlicher DE-Lookup bestätigt normale App 1.0.6/0 EUR, keinen Build-/Restorebeweis.
- [x] [Konkreter Ablauf für gesperrte Sichtprüfung, Rückweg und spätere getrennte Kaufphase](release/apple-sandbox-next-device-step-2026-11-08.md) vorbereitet. Gleiche Bundle-ID kann normale App ersetzen; keine Deinstallation/Zurücksetzung als Fehlerausweg. Vorhandene Backupbelege nicht mit den unbekannten Feldern des reinen Geräteinspectors verwechseln.
- [ ] Ownerentscheidung zu verbleibenden Datenrisiken und separate Installation-/Startfreigabe fehlen. Kein Gerätelauf, Kauf, Aktivieren, Deployment, Commit/Push oder Actions. Keine Wiederherstellung verlangt oder automatisch eingeplant. Build 10060 bleibt geschützt; Gesamtanbieterabnahme offen.

## Nash-Sicherung — 08.11.2026, verschlüsselt auf Yotta abgeschlossen

- [x] Nach eigener macOS-Freigabe Zugriff wirksam; Originalordner frisch leer, als `Backup.before-Yotta-2026-11-08` erhalten. Zielvolume APFS/AES-CBC/256 Bit geöffnet, Speicher geprüft, globalen Backup-Symlink ausschließlich auf das gemountete Ziel gesetzt und vor Start validiert. Eigenes Finderbackupkennwort separat im Schlüsselbund gespeichert; keine Passwortwerte ausgegeben.
- [x] Finder-Verschlüsselung eingeschaltet und genau einmal bestätigt; neues Verzeichnis gehört zum exakten Nash, Finder meldet laufendes Backup. Erste Statusmetadaten `IsFullBackup: true`, `SnapshotState: uploading`; alter Ordner bleibt leer. [Aktueller Ablauf und Schutzgrenzen](release/apple-sandbox-backup-run-2026-11-08.md).
- [x] Abschluss nachgewiesen: `SnapshotState: finished`, Manifest verschlüsselt/BackupKeyBag vorhanden, Gerätezuordnung passend; Finder zeigt Nash mit Schloss und „Heute, 00:33“. Rund 23,7 GiB auf Yotta. Finales `IsFullBackup: false` unverändert dokumentiert, keine Vollabdeckung/Wiederherstellbarkeit behauptet. Zusätzliche Archivierung nicht bestätigt, keine Backupdateien manuell umbenannt.
- [x] Sicher beendet: Finder ohne Backupfortschritt, Verwaltung geschlossen, eigener Wachhalteprozess beendet, ausschließlich Backupabbild ohne Force ausgehängt. Arbeitsabbild/Yotta bleiben verbunden; Original-10060-IPA/AAB-Hashes unverändert. Keine Installation, Wiederherstellung, Veröffentlichung oder Push.
- [ ] Wiederherstellungs-/Appdatenabnahme und unabhängige Kennwortwiederherstellung bleiben offen. Kein Installations-GO. Globaler Backup-Symlink bleibt bestehen und benötigt für künftige Backups Yotta samt entsperrtem Backupabbild. Keine Appinstallation/Wiederherstellung, Käufe, Server-/Storeänderung oder Push; Build 10060 bleibt geschützt. Nachfolgende Stände historisch.

## Nash-Sicherung — 08.11.2026, Durchführung freigegeben, macOS-Zugriff offen

- [x] Owner hat globale Finder-Backup-Pfadumstellung auf die verschlüsselte Yotta-Ablage und anschließende verschlüsselte Nash-Sicherung ausdrücklich bestätigt; bisherigen Ordner erhalten. Keine Appinstallation oder Wiederherstellung. Exaktes Nash verfügbar per USB, Yotta/Abbild vorhanden. [Fortsetzungsstand](release/apple-sandbox-backup-run-2026-11-08.md).
- [ ] MobileSync-Ordnerauflistung weiterhin EPERM. Host ist ChatGPT.app; Owner wählt eigene Festplattenvollzugriffsfreigabe oder manuelle Finder-Einrichtung. Keine Berechtigung umgangen/gesetzt, keine Ordner-/Pfadänderung oder Sicherung gestartet. Backup bleibt unbewiesen; 10060, Installation, Kauf, Aktivierung, Deployment und Push bleiben außerhalb. Nachfolgende Stände historisch.

## Nash: Rückweg und Backup-Ablage — 07.11.2026, kein iPhonebackup

- [x] Regulären App-Rückweg frisch belegt: Apple-Lookup DE/US 1.0.6, deutscher Preis 0 EUR; veröffentlichte Connect-Version Ready for Distribution bindet tatsächlich Build 10058. 10060 bleibt Pending Developer Release, nichts veröffentlicht. [Aktueller Befund und sichere Fortsetzung](release/apple-sandbox-backup-resolution-2026-11-07.md).
- [x] Nach USB-Verbindung durch Owner normale Finder-Metadaten geprüft: 0 lokale Backupzeilen, Verschlüsselung aus, ca. 101 GB Telefonbelegung versus 42 GiB frei am Mac. Keine privaten Backupinhalte/Datenschutzumgehung; keine Sicherung gestartet.
- [x] Nach separater Freigabe nur verschlüsselte Yotta-Ablage erstellt: Sparsebundle/APFS, maximal 256 GiB, zunächst ca. 157 MiB, eigenes Kennwort im Mac-Schlüsselbund. Geöffnet, leeres Backupziel/0700 und vorbereitenden Marker geprüft, anschließend nur eigenes Abbild sauber ausgehängt. Keine MobileSync-Verknüpfung oder Finder-Einstellungsänderung.
- [ ] Noch kein iPhonebackup, keine gesicherte Datenrückkehr. Zielanbindung, Finder-Verschlüsselung/Passwortwiederauffindbarkeit, expliziter Backupstart und vollständiger Snapshot bleiben separat. Owner hat Telefon abgezogen; danach keine Geräteabfrage. Keine Installation/Käufe/Server-/Storeänderung/Push, 10060 unverändert; NO-GO für Appersetzung. Folgende Einträge historisch.

## Nash-Geräteabnahme — 07.11.2026, vorbereitet, Datenerhalt offen

- [x] Exaktes Nash nur lesend geprüft: iPhone 16 Pro / iOS 27.0.1, vorhandene App **1.0.6 (10058)**, nicht 10060. Container nicht zugänglich; kein Kopieren oder Ersetzen als Zugriffstrick. Signierter gesperrter Testclient hat gleiche Bundle-ID. [Befund, Backup-/Rückwegplan und Abnahmegrenzen](release/apple-sandbox-device-preparation-2026-11-07.md).
- [x] Nur lesenden Geräte-Preflight und nicht freigegebene Vorlage vorbereitet: Signatur/Gate/Artefakt, exaktes Gerät, Ziel-Appbaseline und 10060-Hashes prüfen; kein Install-/Backup-/Restoremodus. macOS verweigert Backupauflistung (EPERM), nicht umgangen. Backupbestand/Datum/Verschlüsselung unbekannt, kein leerer Bestand behauptet.
- [ ] Aktuelle verschlüsselte Sicherung, passende Kapazität/Passwortablage, App-/Keychainabdeckung und glaubwürdiger Rückweg zur normalen App fehlen als Nachweis. Keine Installation oder Geräteabnahmefreigabe; kein Backup erstellt, keine Daten/Accounts/Settings verändert. 10060 unverändert, Quellenfingerprints gleich. NO-GO für Appersetzung auf Nash; nachfolgende Einträge historisch.

## Isolierter Sandboxclient — 07.11.2026, development-signiert und weiterhin gesperrt

- [x] Separaten arm64-Debugclient auf Yotta mit vorhandener Developmentidentität und lokalem Xcode-verwaltetem Profil signiert; keine Provisionierungsupdates, neuen Profile oder Projektänderungen. Erfolgreicher Build mit null Compilerfehler/-warnungen. Frühere unsignierte bzw. wegen Profilmodus fehlgeschlagene Läufe erhalten. [Artefakt und exakte Prüfnachweise](release/apple-sandbox-client-signed-sealed-2026-11-07.md).
- [x] Strenge Deep-Signaturprüfung und Apple-Anker/Leaf-Pinning erfolgreich; alle drei Binärdateien einzeln geprüft. Eingebettetes Profil/Zertifikat/Team/Nash-Einschluss und genau vier tatsächliche Entitlements abgeglichen. Signierter Arm64-Gategetter konstant false; Run/Ablauf leer, Käufer NO. Neuer nur lesender Artefaktinspector, keine Funktionssuite.
- [ ] Keine Installation, Appausführung, Sandbox-/Kauf-/Geräteabnahme oder Freigabe. Vertrags-/Portalstatus, Testgerät/Datenerhalt und weitere Entscheidungen separat; gleiche Bundle-ID kann normale App ersetzen. Kein Kauf, Aktivieren, Deployment, Commit oder Push. Original-10060 und Quellenfingerprints unverändert; Gesamtstand weiter NO-GO. Folgende Einträge sind historische Stände.

## Eigener Sandboxkäufer und Signierung — 07.11.2026, vorbereitet

- [x] Nach delegierter Adresswahl genau einen eigenen Sandboxkäufer „Skydown Sandbox“ / Deutschland angelegt; exakten eigenen Alias über Listen-GET und sichtbare Zeile nach Reload bestätigt. Passwort neu im lokalen Mac-Schlüsselbund gespeichert/rückgelesen, kein Passwortwert in Chat/Git/Dateien. Keine bestehenden Konten oder Historien geändert. [Befund und sichere Zuordnung](release/apple-sandbox-account-signing-2026-11-07.md).
- [x] Bestehende gültige Development-Identität, Team-OU, explizites Profil, enthaltenes Zertifikat und Nash-iPhone abgeglichen. Separate minimale Konfiguration/Entitlements auf Yotta von Xcode eingelesen und gegen Profil geprüft; Signierung NO, Kaufgate aus, keine Runfreigabe, keine Projekteinstellung geändert.
- [ ] Apple zeigt erneut Vertragshinweis; Account Holder muss Status/Zustimmung selbst prüfen. Online-Capability-/Signaturabnahme, gesonderte Signierungs-/Geräte-/Datenerhalt-/Installations-/Kauffreigaben und echter Beleg fehlen weiterhin. Keine Käufe, signierten Clients, Installation, Aktivierung, Deployment, Commit oder Push. Original-10060 und Quellenfingerprints unverändert; Gesamtstand NO-GO. Folgende Stände historisch.

## Isolierter StoreKit-Testclient — 07.11.2026, lokale Zustands-/Speicherprüfung

- [x] Echte Ablauf-/Codec-/Speicherregeln über schmale Ports prüfbar gemacht; elf fokussierte Module. App-Einstieg verdrahtet ausschließlich die realen, weiterhin gesperrten Geräteadapter. Testfakes/Runner gehören nicht zum App-Target. [Nachweis und Abnahmegrenzen](release/apple-sandbox-client-local-tests-2026-11-07.md).
- [x] 86 synthetische Fälle grün: 31 Policy, 35 Workflow, 14 Speicherfake, sechs temporäre SSD-Dateifälle. Zeitfenster nach wartenden Checks abgesichert; falsches Produkt, Fremdbeleg, Doppeltippen, Pending/Timeout und verspätete Antworten geschlossen behandeln. 64 parallele Fake-Reservierungen / 16 konkurrierende Dateischreiber geprüft.
- [x] Drei erneute gesperrte arm64-Builds erfolgreich, jeweils null Compilerfehler/-warnungen. Direkte Frameworklinkage, Artefaktplists und Signierungszustand geprüft. Haupt-App/Backendfingerprint und Original-10060-IPA/AAB unverändert.
- [ ] Keine echte Apple-/Keychain-/iOS-Data-Protection-/Geräte-/Crashabnahme. Eigener Käufer und weitere Signierungs-/Installations-/Kauffreigaben fehlen. Keine Appausführung, Käufe, Aktivierung, Deployment, Installation, Commit, Push oder Actions. Gesamtstand weiter NO-GO. Folgende Einträge sind historische Stände.

## Isolierter StoreKit-Testclient — 07.11.2026, lokal implementiert/kompiliert

- [x] Separates Build-only-Xcodeprojekt mit sechs fokussierten Swiftmodulen, ein Target/null Pakete, keine Produktions-/Firebase-/Genkit-/Transportreferenz. Standard-Bundle-ID getrennt, Codesigning aus, keine Launch-/Test-/Archive-Aktion oder aktive private Freigabe. [Implementierung, Schutzverträge und Grenzen](release/apple-sandbox-client-2026-11-07.md).
- [x] Geschlossener Compiler-/Run-/Sandbox-/Kontotoken-/Storefrontvertrag, ausdrücklicher Einmalversuch mit Keychain-CAS vor StoreKit, kontextgebundene Wiederaufnahme, geschützter lokaler Beleg mit Readback vor Abschluss. Kein Reset, Teilen, Logging, Upload oder automatischer Startzugriff. Das ist implementiert, noch nicht funktional/auf Gerät bewiesen.
- [x] Finaler Simulator-Debug-/iPhone-Debug-/iPhone-Releasebuild arm64 erfolgreich, jeweils 0 Compilerfehler/-warnungen. Artefaktplists geschlossen, nur Apple-/eigene Linkage; iPhone unsigniert, Simulator nur Linker-Ad-hoc ohne Team. Source-/Projektguard erfolgreich; generischer Xcode-Zielmetadatenhinweis bleibt. Frühere Compilefehler korrigiert, fehlgeschlagene Nachweise erhalten.
- [ ] Eigene lokale Zustands-/Adaptertests und tatsächliche Keychain-/Dateischutz-/Unterbrechungs-/StoreKitabnahme separat freigeben. Noch kein Käufer, Signing-/Installations-/Kaufauftrag oder Beleg. App nie gestartet, 0 Käufe/Cloudwrites/Secretreads/Deployment/Installation/Commit/Push/Actions. Haupt-App/Backendfingerprint und Original-10060 unverändert; Gesamtstand NO-GO.

## Kontrollierter Apple-Sandbox-Testkauf — 07.11.2026, nur vorbereitet

- [x] Apple-Primärquellen und angemeldete Konsole frisch geprüft: TestFlight 10060 sichtbar, zwei Monatsprodukte Approved, aktuelle Level Creator 1/Studio 2 nur dokumentiert. Sandboxkontenansicht nicht belastbar gerendert, Bestand nicht als leer ausgegeben. [Konkreter Konto-/Beleg-/Isolationsplan](release/apple-sandbox-purchase-preparation-2026-11-07.md).
- [x] Kaufgate weiterhin HTTP 404, iOS-Sync unverändert/ungebunden. Aktuelle iOS-Quelle reserviert vor StoreKit auf dem Server und synchronisiert danach; daher kein normaler Appkauf als angeblich isolierter Test. Separater Firebase-freier Belegclient vorgeschlagen, noch nicht implementiert, keine Installation/Apple-/Firebasekontoanlage.
- [x] Unsicheren Reviewbootstrap mit festem Passwort auch in HEAD und globalen Runtime-/Profilwrites erkannt, nicht ausgeführt oder als Testkonto wiederverwendet. Credentialrotation/gezielte Bereinigung bleiben gesonderter Sicherheitsauftrag; keine Passwortwerte im neuen Bericht.
- [ ] Eigene unbenutzte Testadresse, sichere Ablage, separater Client und dessen Prüf-/Installations-/Kauf-/Belegsicherungsfreigaben fehlen. Ein-Kauf-Vorlage bleibt false/null; 0 Käufe/Belege/Statusaufrufe/Secretreads/Cloudwrites, Build 10060 unverändert. Kein Aktivieren/Deployment/Commit/Push/Actions; NO-GO für Ausführung und Gesamtstand.

## Eigener Appleanker und bedingter Einmal-Lesecheck — 07.11.2026

- [x] Nach Freigabe nur das kanonische eigene Ownerkonto exakt aufgelöst: verifiziert/nicht gesperrt, Profilmail passend und Rolle owner. Eigenes Profil/Canonical und feste Paymentkonfiguration maskiert gelesen; keine Appletransaktionsreferenz/Umgebung oder Apple-Proofbindung. [Befund und präziser Suchumfang](release/apple-owner-anchor-check-2026-11-07.md).
- [x] Eigene serverseitige `entitlementEvents` mit Apple-Providerfilter, Feldprojektion und Limit 10 geprüft: HTTP 200, 0 Treffer. Keine fremden Konten-/Kaufbestände durchsucht; kein Secretpayload, JWT, Apple-Statusrequest oder Cloudwrite.
- [ ] Einmaliger echter Lesecheck ausdrücklich bedingt freigegeben, aber **blockiert: kein eigener verifizierter Appleanker in den geprüften Quellen**. Kein falsches passed und keine geratene/fremde ID. Anderes konkretes eigenes Testkonto mit bestehendem Beleg bestätigen oder separaten kontrollierten Sandbox-Kaufweg freigeben; jetzt kein Kauf/Installation/Deployment/Aktivierung/Push. Build 10060 unverändert.

## Eigene Apple-Runtimeidentität — 07.11.2026, gezielt eingerichtet, nicht zugewiesen

- [x] Nach gesonderter Freigabe `skyos-apple-status` und eigene Vier-Rechte-Rolle angelegt; bedingter Grant nur für Firestore `(default)` und Secret-Accessor nur an `APPLE_STATUS_CREDENTIALS`. Keine Lösch-/Query-/KI-/Storage-/Adminrechte, keine Servicekontoschlüssel. [Quellbegründung, tatsächliche Einrichtung und Abnahmegrenzen](release/apple-dedicated-runtime-2026-11-07.md).
- [x] Policies mit Etag/Version 3 ergänzt und zurückgelesen; alle bisherigen Bindings und Auditkonfiguration erhalten, altes gemeinsames Runtimekonto unverändert. Neue Identität keiner regionalen Funktion zugewiesen; Live-Sync und Secretversion 1 unverändert, Anwendung weiterhin deaktiviert.
- [x] Leere, ausdrücklich nicht freigegebene [Ein-GET-Prüfvorlage](release/apple-provider-readcheck.request.template.json) vorbereitet. Operator besitzt bereits ActAs, nicht GetAccessToken; keine Impersonation/Rechteumgehung. Keine Secretpayloads, Applebelege oder Kundenbestände gelesen, kein Funktionstestlauf.
- [ ] Effektive Secret-/Firestorezugriffsabnahme, Coldstart/App Check/Node 22, eigener Transaktionsanker/Umgebung, echte Anbieterprüfung und spätere gezielte Quellverdrahtung/Aktivierung/Bereitstellung bleiben offen. NO-GO, kein Deployment/Installation/Commit/Push/Actions; Original-Build 10060 unverändert. Folgende älteren Einträge sind historische Prüfstände.

## Apple-Runtimezugriff und Aktivierungsfolge — 07.11.2026, nur lesend/vorbereitet

- [x] Funktions- und Cloud-Run-Identität/Revision frisch abgeglichen. Secretpolicy ohne Bindings, acht direkte Projektrollen samt vollständigen Rollendefinitionen ohne Payloadzugriff; kein Projektparent, keine indirekten/öffentlichen Projektbindings beobachtet. [Befund und konkreter Aktivierungs-/Anbieterplan](release/apple-runtime-access-2026-11-07.md).
- [x] Effektiver IAM-Troubleshooter liefert HTTP 403 / `SERVICE_DISABLED`, keine Zugriffsentscheidung; weder aktiviert noch durch Impersonation umgangen. Keine Runtime-Payloadabnahme behauptet. Regionale Inventur: 75 von 76 Functions teilen diese Identität; deshalb keine automatische gemeinsame Secretfreigabe.
- [x] Eigene Apple-Runtime als Empfehlung, Secret-spezifischen Minimalrechte-/Etagplan, isolierten echten Ein-GET-Lesecheck und spätere Aktivierungs-/Rücknahmefolge vorbereitet. Keine Rechte oder API aktiviert, kein Secretpayload/Applebeleg gelesen, Version 1/Livefunktion/Original-10060 unverändert.
- [ ] Identitätsentscheidung und exakte Abhängigkeiten/Rechte, freigegebener Transaktionsanker/Umgebung, echter Runtime-/Providercheck und separater Aktivierungs-/Rolloutentscheid fehlen weiterhin. 37 Anbieterfälle nicht ausgeführt; NO-GO. Kein Commit, Gitpush, Installation oder Deployment.

## Apple-IAP-Schlüssel und Statussecret — 07.11.2026, gezielt eingerichtet

- [x] Nach ausdrücklicher Freigabe genau einen IAP-Schlüssel erstellt und einmalig heruntergeladen; EC-P-256-/PKCS8- und lokale Signaturprüfung erfolgreich. Private Sicherung außerhalb von Git auf Yotta, Rechte 0700/0600; danach nur die überflüssige Download-Kopie entfernt. Keine Schlüsselwerte oder Tokens ausgegeben. [Einrichtung und Grenzen](release/apple-iap-secret-provisioning-2026-11-07.md).
- [x] `APPLE_STATUS_CREDENTIALS` in `skydown-a6add` neu mit genau Version 1 gespeichert und bytegleich zurückgelesen. Anwendungsfreigabe **`enabled: false`**, echte lokale Sperrprüfung erfolgreich. Keine IAM-/Scope-/Budgetänderung, keine Anbieteranfrage oder neue funktionale Suite.
- [x] Funktionsmetadaten danach unverändert: letzte Änderung 13.10., Node 22, maximal 20, noch keine Secretbindung. Runtimefingerprint und Original-10060-Artefakte unverändert; kein Deployment, Installation, Commit oder Gitpush.
- [ ] Runtimezugriff, gesonderte Aktivierungs-/Rolloutfreigabe und echte Anbieterabnahme bleiben offen; Gesamtstand weiter NO-GO. Nachfolgende Read-only-Befunde sind der historische Zustand **vor** dieser genehmigten Einrichtung.

## Apple-Zugänge, Rechte und Anbieter-Vorabprüfung — 07.11.2026, lesend

- [x] Angemeldete Apple-Konsole tatsächlich geprüft: Zielapp sichtbar, Account-Holder-Label, Connect-Team-Key `Active (1)`, dedizierte IAP-Keyseite `Active (0)` und freigeschaltete Generate-Schaltfläche. Nicht betätigt, nichts erstellt/heruntergeladen/widerrufen. [Befund und konkrete Abnahmestufen](release/apple-provider-preflight-2026-11-07.md).
- [x] Cloudmetadaten/IAM und fünf feste iOS-Konfigurationsfelder frisch gelesen: Statussecret HTTP 404, keine Livebindung, vorhandener Sync `ACTIVE`/Node 22 mit Maximalinstanzen 20 statt lokal 3, breite direkte Editorrolle. Zwei Monatskennungen vorhanden, Jahreskennungen leer. Kein Payloadzugriff, kein effektives Secretrecht behauptet und nichts geändert.
- [x] Nach gesonderter Freigabe vorhandenes Yotta-Arbeitsabbild wieder eingebunden. Runtimefingerprint unverändert; begrenzte statische Checks und Original-10060-Hashes erneut bestätigt. Nur Dokumentation ergänzt, keine neuen Funktionstests oder Anbieterfälle.
- [ ] Damals fehlten IAP-Key und Serversecret; im obenstehenden Nachfolger genehmigt angelegt, jedoch deaktiviert und ungebunden. Echter Status-API-/Kauf-/Restore-/Widerrufsnachweis sowie Runtime-/Test-/Kostenfreigabe weiter offen. Kein Deployment, Gitpush, Installation oder Änderung von Build 10060.

## Authentifizierte Apple-Statusquelle — 07.11.2026, lokal

- [x] Authentifizierten Reader im tatsächlichen Root verdrahtet: lazy `APPLE_STATUS_CREDENTIALS`, nur am iOS-Synccallable gebunden, strikter App-/Umgebungs-/Zweck-/P-256-Vertrag, neue ES256-JWTs mit fünf Minuten TTL. Keine Credentialsuche, Client-/Finance-/Belegfallback oder neue SDK-Abhängigkeit. [Vertrag und Nachweise](release/apple-status-auth-source-2026-11-07.md).
- [x] 53 Authfälle innerhalb von 122 Applefällen und 342 lokalen Zahlungsfällen bestanden; 101 Quellguards und Syntax von 139 Modulen grün. Drei ältere VM-Mocks für den neuen Secrethandle nachgeführt; ursprünglicher Fehllauf erhalten. Nur temporäre Testschlüssel und simulierte Anbieterantworten, keine echten Secret-/Provider-/Emulatoraufrufe.
- [ ] Lokale Bindungslücke geschlossen, echte Secret-/Rechte-/Revisions-/Kosten-/Reviewfreigabe und Anbieterabnahme weiter offen. Rolloutmanifest v2 enthält nur die zusätzliche Secretreferenz am bestehenden Ziel, keine Bereitstellungsfreigabe. Hintergrundwiderruf und Node-22-Cloudabnahme separat. Keine Installation, Gitpush, Liveänderung, Budgeterhöhung oder Änderung von Build 10060.

## Apple: aktueller Status, Ablauf und Widerrufe — 06.11.2026, lokal

- [x] Injizierten aktuellen Statusvertrag vor dem atomaren Store verdrahtet: gepinnte Transaktions-/Renewalprüfung, UID-/Produkt-/Umgebungsbindung, Status 1–5, Grace ohne erfundene bezahlte KI-Laufzeit, Frische-/Race-/Wiederholungsschutz. Alte Clientbelege sind keine aktuelle Statusquelle. [Vertrag und Grenzen](release/apple-current-status-2026-11-06.md).
- [x] 81 gezielte Applefälle, enthalten in 301 lokalen Zahlungsfällen, erfolgreich; 101 Quellguards und Syntax von 137 Produktionsmodulen grün. Nur simulierte API-/Positivsignaturen und Speicherdaten, echte Offline-Negativverifikation, keine neuen Emulator- oder Provideraufrufe. Node 24 lokal, nicht Node-22-Cloudabnahme.
- [ ] Harte Rolloutsperre: authentifizierter Reader im Root absichtlich ungebunden, kein Receipt-Fallback. Vor Deployment von `syncIosAiSubscriptionStatus` Credentials/Rechte, Quelle, Review-/Sandboxpolitik, echte Anbieterabnahme und Hintergrundwiderrufs-/Frischekonzept klären. Keine Installation, Push, Liveänderung, Budgeterhöhung oder Änderung von Build 10060.

## Stripe-Periodenadapter und API-Payloads — 06.11.2026, lokal

- [x] SDKfreien Adapter für alte Subscription-Level- und neue Item-Level-Perioden integriert; einzelne Position/Produktbindung, API-Marker, widersprüchliche/partielle Daten und Checkout ohne Laufzeit streng behandeln. Alte Periodenextraktion im Composition Root entfernt. [Vertrag und Nachweise](release/stripe-period-adapter-2026-11-06.md).
- [x] 77 gezielte Stripefälle, enthalten in 232 lokalen Zahlungsfällen, erfolgreich; 100 Quellguards und Syntax von 133 Produktionsmodulen grün. Nur synthetische Snapshots/Speicheradapter, keine erneuten Emulatorfälle oder Anbieteraufrufe. Lokaler Node 24.21.0 ist keine Node-22-Cloudabnahme.
- [ ] Kombiniertes Stripe-Releasegate bleibt bis zu tatsächlichem Endpoint-/API-Abgleich und echter isolierter Anbieterabnahme offen; ebenso Apple-Statuspolitik und weitere Releasegates. Keine Installation, Gitpush, Liveänderung, Preis-/Budgetänderung oder Änderung von Build 10060.

## Kompatibler Serverrollout und Anbieter-Abnahme — 06.11.2026, nur vorbereitet

- [x] Zehn Funktionsziele in vier abhängigen Gruppen festgehalten, einschließlich bestehender Sync-/Webhook-/Löschpfade; Voraussetzungen, Verkaufspause ohne Aussperren offener Zahlungen, Rücknahme und Abbruchkriterien beschrieben. [Rollout-Arbeitsfolge](release/compatible-server-rollout-runbook-2026-11-06.md).
- [x] Offline-Prüfer für Exportoptionen, begrenzten Zielumfang und lokalen Runtime-Fingerprint ergänzt. Kein Applymodus, SDKstart, Secretinhalt, Providerkontakt oder automatischer Freigabeentscheid.
- [x] 37 konkrete Anbieter-/Betriebsfälle mit erwarteten Invarianten und leerer Nachweisvorlage vorbereitet. [Apple / Google / Stripe](release/payment-provider-acceptance-2026-11-06.md). **0 echte Anbieterfälle ausgeführt**; lokale Tests aus dem vorherigen Checkpoint nicht erneut als Anbieterabnahme gezählt.
- [ ] 13 Freigabe-/Nachweisgates bleiben offen. Insbesondere isoliertes Testziel, tatsächliche Stripe-API-/Periodenkompatibilität, aktueller Apple-Status, Altclientverträglichkeit, Runtime-/Angebotskonfiguration und verantwortliche Kosten-/Rechnungs-/Kandidatenfreigabe nachweisen. Kein Deployment, Installation, Gitpush, Budgetanstieg oder Eingriff in Build 10060; weiterhin NO-GO.

## Serverkompatibilität und Zahlungsflows — 06.11.2026, lokal

- [x] Apple-/Stripe-Aboübernahme auf gemeinsame atomare Profil-/Canonical-/Ereignis-/Admissionwrites umgestellt; frische Kontorechte, Anbieter-/Beleg-/Produktbindung und Wiederholung prüfen. Leerer Clientbeleg ist kein Widerruf. Unbezahlter Stripeabschluss bleibt ausstehend.
- [x] Merch-Webhookzustand einschließlich Session/Betrag/Währung/Finanzbeleg im Commit prüfen; späte/parallel eintreffende Ereignisse, einmalige Bestandsfreigabe und Reparaturfälle abgesichert. Native Syncs erhalten explizites SDK-App-Check-Enforcement. [Vertrag und Grenzen](release/payment-compatibility-2026-11-06.md).
- [x] 162 lokale Nodefälle, 34 Firestore-Emulatorfälle, 100 Quellguards und Syntax von 132 Modulen grün. Ausschließlich Fakebelege/-anbieter und Demo-Firestore. Frühere pauschale 99-Guard-Aussagen für Endpoint-/Handbuchpass korrigiert; fehlerhafte Logs bleiben unverändert erhalten.
- [ ] Reale App-Check-/Store-/Webhook-/Ablauf-/Widerrufs-/Umgebungsabnahme, kompatibler gezielt freigegebener Serverrollout, Rechts-/Rechnungs- und neuer Kandidatencheckpoint bleiben offen. Kein Commit/Push, Installation, Livewrite, Budgetanstieg oder Änderung von Build 10060.

## Unternehmensdokumentation und Handbücher — 06.11.2026, lokal

- [x] Sieben neue PDF-Ausgaben aus gepflegten Markdownquellen: App-/KI-Nutzung DE/EN, Entwicklung, Owner/Betrieb und Kosten DE; 58 Seiten mit Inhaltsverzeichnis, Lesezeichen und Unicode-Schriften. Öffentliche und interne Zielgruppen getrennt. [Bücher und Sprachen](handbooks/README.md).
- [x] Quellen-/Ausgabehashes, Kapitel-/Text-/Befehlvollständigkeit und Seitengeometrie geprüft; alle Seiten gerendert und in Übersichten gesichtet, Inhalts-/Technikdetail geprüft. Whitespace erfolgreich; ursprünglicher statischer Formatguardfehler ist im obenstehenden Zahlungsnachfolger behoben, nicht rückwirkend als grün gewertet. [Prüfumfang und Grenzen](handbooks/verification-2026-11-06.md).
- [x] Dokumentationseinstiege aktualisiert, überholte Shopify-Verweise in Plattformanleitungen bereinigt und JDK-/JVM-Ziel getrennt. [Unternehmens-Releaseakte](release/company-release-dossier-2026-11-06.md) benennt Nachweise, Zuständigkeiten und offene Freigabegates.
- [ ] Öffentliche Buchweitergabe mit tatsächlichem Releasekandidaten abgleichen. Neue App bleibt NO-GO bis zu kompatiblem Serverrollout, Angebots-/Rechts-/Zahlungsabnahme und signiertem Kandidaten. Keine Installation, Gitpush, Liveänderung oder Budgeterhöhung; 10060-Artefakte unverändert.

## Compilerabschluss und drei Server-Einstiege — 06.11.2026, nur lokal

- [x] Beide unnötigen Safe-Calls nach dem Null-/Disposalguard entfernt. Frisches kombiniertes Androidgate grün: Detekt, 475 JVM-Tests in 92 Suiten, Lint, Testquellen und Sharedkompilierung. Keine Kotlinhinweise im Lauf, separater SDK-XML-v3/v4-Toolinghinweis bleibt.
- [x] Vorhandene Exporte `aiSubscriptionPurchaseGate`, `startMerchCheckoutV2`, `recoverMerchCheckoutRequest` lokal geprüft; Abo-Gate erhält explizit 60 Sekunden Timeout. Testbarer Checkout-Providerport hat weiterhin denselben Produktionsstandardadapter. Keine Änderung von Preisen, Limits, Modellen oder Liveflags.
- [x] 87 lokale Nodefälle und 20 Firestore-Emulatorfälle grün, einschließlich tatsächlicher Exportverdrahtung, paralleler Starts, verlorener Providerantwort, unveränderlicher Wiederholung, Abschluss-/Löschrennen und privater Rules. Nur Demo-/Speicherdaten und Fakeprovider; keine echte Zahlung oder App-Check-Tokenabnahme. [Vertrag, Prüfkommandos und gestufte Freigabegates](release/commerce-endpoint-preparation-2026-11-06.md).
- [ ] Kompatiblen Serverrollout separat freigeben: drei neue Namen allein reichen ohne geprüfte bestehende Apple-/Google-/Webhook-/Löschpfade nicht. Produktkennungen/Anbieterkonfiguration, signierter Kandidat und reale Abnahme bleiben offen. Kein Push, Installation, Deployment oder Budgetanstieg; Build 10060 unverändert.

## Lokale Hygiene und WebView-Lint — 06.11.2026

- [x] 72 ursprüngliche Detektfunde bereinigt: 62 Sternchenimporte ersetzt, sechs klare Kontrollflüsse, vier fokussierte Validierungs-/Quittungspfade. Keine Regeln abgeschaltet, Fehler ignoriert oder Sicherheits-/Finanzprüfungen entfernt. [Änderungen und Nachweise](release/local-hygiene-lint-2026-11-06.md).
- [x] Neun Lintwarnungen im stabilen separaten Lauf beseitigt: Bridge-Featurechecks direkt am APIaufruf, exakte Rendererinstanz entfernen/zerstören, doppelte/späte Freigaben sperren, sichtbarer Fehler statt automatischem Neuladen. Drei zusätzliche Compilerhinweise bereinigt.
- [x] 475 lokale JVM-Tests in 92 Testsuiten, Detekt, native Android-/Testquellen-/Sharedkompilierung und 99 Quellguards erfolgreich. Kein echter Rendererabsturz, Stream, Firebase-/Modellaufruf oder Geräte-/Cloudabnahme.
- [x] Kombiniertes Abschlussgate nach letzter Callbackabsicherung und anschließender Compilerbereinigung erfolgreich. Drei Serverendpunkte aus vorheriger Liveinventur und signierter Releasecheckpoint bleiben separate Freigabepunkte. Keine Installation, Push, Liveänderung oder Budgeterhöhung; Build 10060 unverändert.

## Tatsächliche Releaseprüfung — 06.11.2026: NO-GO

- [x] 76 Livefunktionen read-only inventarisiert; native Pflichtendpunkte `aiSubscriptionPurchaseGate`, `startMerchCheckoutV2`, `recoverMerchCheckoutRequest` fehlen. Vier feste Konfigurationen maskiert gelesen: Paid-Policy und Monatsledger fehlen, Android-/Jahreskennungen nicht vollständig. Keine echten Funktions-/Modell-/Kaufaufrufe oder Livewrites. [Befunde und Freigabereihenfolge](release/release-readiness-2026-11-06.md).
- [x] Releaseidentität geprüft und lokalen Änderungsstand separat auf SSD gesichert; bisheriger Gitcheckpoint bleibt `78b2a292`, kein Commit/Push. 10060-IPA-/AAB-Hashes unverändert.
- [x] Neu gefundenen Android-Lintfehler beim Bestätigungstext im Warenkorb lokal auf Compose-Ressourcen umgestellt. 23 gezielte Warenkorbtests und 98 Quellguards erfolgreich; separate Lint-/Testquellen-/Sharedkompilierung grün, neun WebView-Warnungen bleiben offen. Preis-/Zahlungsberechnung unverändert.
- [x] Ursprünglich fehlgeschlagenes Androidgate im oben verlinkten Hygienenachfolger behoben: 72 Detektfunde und neun Lintwarnungen bereinigt, kombiniertes lokales Gate grün. Keine Kauf-/Recovery-Sicherheit für einen Legacy-Fallback entfernt.
- [ ] Abgestimmter Releaseumfang, gesondert autorisierter kompatibler Serverrollout, Kandidatenabnahme und neue signierte Releasepakete bleiben offen. Lokale Hygiene abgeschlossen, keine Veröffentlichung beauftragt/ausgeführt.

## Owner-Nettoerlösprüfung — Android/iOS lokal vorbereitet 06.11.2026

- [x] Gleicher Apple-Poolprüfablauf mit begrenzter Berichtsliste, getrennten Nettowerten/Reserven/Belegungen, Produktdetails, zwei Erklärungen und nativer Rückfrage. Keine editierbaren Finanzbeträge oder Kundengutschrift. Standardadapter bleiben aus. [Vertrag, UI-/Kostenumfang und Grenzen](design/owner-net-review-2026-11-06.md).
- [x] Konto-/Generationsbindung, Doppeltippsperre, zeitlich abgelaufener Prüfstand, unklarer Schreibausgang und passende Serverbestätigung getrennt. Privater vorbereiteter App-Check-/Ownerhandler delegiert an atomare Freigabe; kein Functionexport, Polling oder Rollout.
- [x] 244 lokale Nodefälle, 61 Emulatorfälle, 26 Swift-Assertions, sechs JVM-Tests und beide nativen Debugkompilierungen erfolgreich. 98 Quellguards, Syntax von 126 Backendmodulen und Whitespaceprüfung ohne Befund. Build-10060-Hashes unverändert.
- [ ] Reale Netto-/Policyabnahme, sichere Callable-/Transportanbindung und ausdrückliche Aktivierung bleiben erforderlich. Geräte-/Cloudabnahme, Google-Erlösoberfläche und vollständige Sprachabdeckung sind nicht aus dieser lokalen Apple-Vorbereitung abzuleiten. Kein Budget erhöht, Commit/Push, Installation oder Livewrite.

## Apple-Nettoallokation — lokal vorbereiteter Vertrag 06.11.2026

- [x] Standardmäßig ausgeschaltete Ownerfreigabe mit exakten Berichts-/Allokations-/KI-Policyhashes, getrenntem Berichts-/Produktsaldo und globalen Fiskalquellenclaims implementiert. Gemeinsame Finanzierung statt erfundener Kundenerlöse; keine Änderung des Betreiberbudgets. [Vertrag und Grenzen](design/apple-net-allocation-contract-2026-11-06.md).
- [x] Kauf-/Periodenbindung, atomare Saldenbelegung/Guthaben/Belege/Anfragejournale, Wiederholungsschutz ohne Auffüllung und prüfpflichtige Teilzustände. Berichtskorrekturen sperren auch weitere finanzierte KI-Annahmen; bereits finanzierte Jahreslaufzeiten verlieren durch reines Quellenalter kein Guthaben.
- [x] 234 lokale Nodefälle, 57 Firestore-Emulatorfälle, 97 Quellguards und Syntax von 123 Produktionsmodulen erfolgreich. Build-10060-IPA-/AAB-Hashes unverändert. Kein echter Anbieter-/Modellaufruf oder Livewrite.
- [ ] Reale Vendor-/Produkt-/Reportabnahme, konkrete genehmigte Policies/Reserven, ausdrückliche Entscheidung für Poolfinanzierung, Aufbewahrung/Refundabstimmung und gesicherte Aufrufanbindung bleiben vor Livefreigabe erforderlich. Kein Commit/Push, keine Installation oder Bereitstellung.

## Echte Apple-/Google-Nettoquellen — lokale Vorbereitung 06.11.2026

- [x] Offizielle Finance-/Orderformate geprüft; standardmäßig ausgeschaltete, injizierte Importwege mit explizitem gemeinschaftlichem API-Tageskontingent und privaten Operationsjournalen implementiert. Keine neue Cloud-/Storefreigabe. [Quellen, Abläufe und Grenzen](design/store-net-revenue-preparation-2026-11-06.md).
- [x] Google: Anbieter-Netto statt Brutto/Prozentsatz, Konto-/Token-/Produkt-/Periodenbindung und frischer Recordervergleich; Wiederholungsschutz, Refundsperre ohne erfundene Netto-Null. Apple: authentifizierten begrenzten gzip-/TSV-Download, produktspezifische private Berichtsablage und revisionsgebundene Prüffälle vorbereitet.
- [x] 208 lokale Nodefälle, 45 Firestore-Emulatorfälle, 96 Quellguards und Syntaxprüfung von 117 Backendmodulen erfolgreich. Whitespaceprüfung ohne Befund; 10060-IPA-/AAB-Hashes unverändert. Keine echten Anbieter-/Konto-/Modellanfragen oder Livewrites.
- [ ] Reale Credentials/Rechte, aktive sichere Aufrufanbindung, tatsächliche Anbieter-/Auszahlungsabnahme und Aufbewahrung bleiben gesondert. Apples aggregierte Berichte enthalten keine sichere Einzelkundenattribution: keine automatische Kundengutschrift ohne zusätzlichen geprüften Allokationsvertrag. Betreiberbudget und Build 10060 unverändert; keine Installation/Pushs/Livewrites.

## Getrennte KI-Finanzierung und atomare Annahme — 06.11.2026

- [x] Neue standardmäßig ausgeschaltete Quellenaufteilung implementiert: unveränderter Betreiber-/Team-Textpool versus private echte Nettoerlösfinanzierung, ohne Paid→Betreiber-Fallback. Bestätigte Rollen-/Plankontexte, Schema-2-Monats-/Laufzeitgrenzen und geprüfte Reservevorgaben bleiben erforderlich. [Vertrag, Umfang und Grenzen](design/ai-funded-pools-atomic-admission-2026-11-06.md).
- [x] Zweite eigenständige Textreservierung aus dem Generationseinstieg entfernt; vorbereitete Text-/Paid-/Finanzierungs-/Anfragereservierung wird mit vorhandenen Tages-/Globalzählern gemeinsam geschrieben. Abgelehnte/später fehlgeschlagene Writes verbrauchen nicht schon vorher Kundenkontingente. Erlösroute belastet nicht den Betreiber-Burnzähler.
- [x] Interner Nettoimport-Speicheradapter, eindeutige globale Kauf- **und Finanzzeilenclaims**, Refundsperre, dauerhafte Anfrageannahmen und private Rules lokal implementiert. Kein öffentlicher Top-up und kein echter Reportimport angeschlossen. Betreiberlimits unverändert.
- [x] 175 lokale Nodefälle, 51 Firestore-Emulatorfälle, 95 Quellguards und Syntaxprüfung von 107 Produktions-Backendmodulen erfolgreich. Whitespaceprüfung ohne Befund; 10060-IPA-/AAB-Hashes unverändert. Kein neuer App-Build, Modellaufruf oder Livewrite.
- [ ] Reale authentifizierte Nettoerlös-/Refundanbindung, aktuelle genehmigte Preis-/Reserve-/Leistungswerte, Migration/Aufbewahrung und tatsächliche Cloud-/Storeabnahme bleiben vor Aktivierung erforderlich. Keine Flags, Konten, Preise oder Livebestände verändert; kein Commit/Push oder Installation.

## Abo-Wirtschaftlichkeit und tatsächliche Konfiguration — 06.11.2026

- [x] Vier feste Firebase-Konfigurations-/Aggregatpfade authentifiziert mit Feldmasken gelesen: iOS-Monatskennungen vorhanden; Android-/Jahreskennungen leer; Paid-Policy und November-Textbudgetdatensatz fehlen (404), keine angenommenen Nullkosten. [Quellen, Kalkulation und Entscheidungen](design/ai-subscription-economics-review-2026-11-06.md).
- [x] Offizielle Modell-/Storequellen und lokale Kosten-/Gewichtungsgrenzen abgeglichen: gemeinsamer 2-€-Pool erlaubt im Quellvertrag höchstens 66 Textläufe insgesamt, nicht je Kunde; getrennte Reservierungstransaktionen können angenommene Kundenbudgets vor globalem Stopp belasten. Historische Applepreise/Erlöse und unbestätigte Szenarien klar getrennt.
- [ ] Keine neuen bezahlten Kontingente freigeben, bevor Finanzierung des Paid-Pools, gemeinsame Annahme/Kompensation, aktuelle eigene Storeproceeds und verständliche Leistungsanzeige bestätigt sind. Keine Preise, Limits, Cloudflags oder Kundenverträge geändert; keine Installation/Pushs/Livewrites.

## KI-Budgetvertrag für Monats- und Jahresabos — 06.11.2026

- [x] Schema-2-Vertrag mit verifizierter bezahlter Laufzeit, festem Konto-Monatsanker, gleichzeitigen Monats-/Laufzeitgrenzen und privaten festgeschriebenen Bedingungen implementiert. Kein Jahresbudget vorziehen, keine Verbrauchsnullung bei Plan-/Anbieterwechsel, keine automatische Schema-1-Migration. [Vertrag, Kosten und Grenzen](design/paid-ai-monthly-annual-contract-2026-11-06.md).
- [x] Signierten Apple-Preis-/Zeitraumnachweis und optionalen Google-Bestellabgleich lokal verdrahtet. Fehlende Kostendaten blockieren KI-Reservierung, nicht die sonst gültige Google-Kaufbestätigung; späteres Nachweisergänzen setzt keine individuellen Kontolimits zurück. RTDN reserviert konservativ vier API-Aufrufe je Versuch.
- [x] 148 lokale Nodefälle, 34 Firestore-Emulatorfälle, 94 Quellguards und Syntaxprüfung von 104 Backendmodulen erfolgreich. Whitespaceprüfung ohne Befund; 10060-IPA-/AAB-Hashes unverändert. Kein neuer App-Build, Commit/Push, echte Provideranfrage oder Livewrite.
- [ ] Keine Aktivierung: echte genehmigte Preis-/Netto-/Modellwerte, native Kundeninformation, Bestandsmigration, `orders.get`-Rechte und reale Store-/Cloud-/Refundabnahme bleiben gesonderte Betriebsgates. Build 10060 und Livekonfiguration bleiben unverändert.

## Google-Play-Abgleich bei geschlossener App — 06.11.2026

- [x] Standardmäßig nicht exportierten RTDN-Worker mit privatem Kontohashindex, Paket-/Quellenprüfung, APIverifiziertem Status, Deduplikation, gefencetem Lease, begrenzten Versuchen und expliziter API-Tagesreservierung lokal vorbereitet. Keine Cloudressource aktiviert. [Vertrag und Grenzen](design/google-play-rtdn-preparation-2026-11-06.md).
- [x] Nativer Android-Abgleich und RTDN verwenden denselben atomaren Profil-/Canonical-/Admission-Schreibweg; unbekannte Google-Zustände/SKU-Ausweichpfade entfernt. Kein erfundener KI-Budgetzeitraum, keine Abo-/KI-Preisänderung. Private Regeln, Prüfliste und Löschbereinigung vorbereitet.
- [x] 119 lokale Backendfälle, 24 Firestore-Emulatorfälle, 93 Quellguards und Syntaxprüfung von 99 Backendmodulen erfolgreich. Whitespaceprüfung ohne Befund; 10060-IPA-/AAB-Hashes unverändert. Keine neuen nativen Builds, echten Provideraufrufe oder GitHub Actions.
- [ ] Live-IAM-/Topic-/Play-Einrichtung, Legacy-Migration, betriebliche Review-/Wiederholungsfähigkeit, genehmigte reale Paid-AI-Preiskontingente und echte Store-/Cloudabnahme bleiben vor Aktivierung zwingend. Der Periodenvertrag ist im Folgecheckpoint oben lokal umgesetzt, nicht aktiviert. [Spätere Aktivierungscheckliste](release/google-play-rtdn-activation-runbook.md). Ohne Installation, Gitpush, Geräte-Push, Deployment oder Liveänderung.

## Pending und Wiederaufnahme nativer Abokäufe — 06.11.2026

- [x] Zentraler Android-Play-Listener bleibt nach Schließen der Kaufansicht aktiv; Vordergrund/Neustart und spätere Storeereignisse führen in einen gemeinsamen Wiederaufnahmepfad. iOS sammelt aktuelle/unfertige StoreKit-Belege und gleicht bei Vordergrundrückkehr ab. [Vertrag, Kosten und Grenzen](design/pending-membership-recovery-2026-11-06.md).
- [x] Native Statuspanels in KI-/Agent-Membership und persönlichen Membership-Einstellungen, neuer „Kaufstatus prüfen“-Rückweg, readonly eigene Serverprojektion, kein automatisches Neu-Bezahlen/Stornieren/Leeren. Scope-Leases, Event-Nachlauf und kurzer verifizierter Cache separat lokal prüfbar.
- [x] 44 Recovery- und 94 + 47 Swift-Regressionsassertions, 28 Android-JVM-, 63 lokale Node- und 16 Emulatorfälle bestanden. Android Debug/Release, unsigned iOS-Debugbuild, 92 Quellguards und 89 Backendmodul-Syntaxprüfungen erfolgreich; 10060-Exporthashes unverändert.
- [ ] Server-Rollout, echte Store-/Prozessabbruchabnahme, Legacy-Migration und Support-Reconciliation bleiben offen. Serverseitige Verarbeitung bei dauerhaft geschlossener App/Play-RTDN ist nicht neu aktiviert. Keine Installation, Pushs oder Liveänderungen.

## Jahresangebote und gemeinsame Kaufzulassung — 06.11.2026

- [x] iOS-Monat/Jahr in Bot/Agent und Einstellungen, echte Perioden/Storepreise, gemeinsame Apple-Abo-Gruppe; Android-Laufzeitwahl bei Konfigurationsupdates erhalten. Jahreskennungen in beiden Owner-Editoren, keine mehrdeutige Plan-/Periodenzuordnung. Keine Storepreise oder Livekonfiguration geändert.
- [x] Neue verpflichtende, kontogebundene Kaufzulassung vor beiden nativen Bezahldialogen; gemeinsame transaktionale Reservierung für Apple/Play/Stripe, konservative Profil-/Canonical-Prüfung, keine Freigabe bei Timeout. Stripe-Idempotenz, passende verifizierte Abschlussereignisse, private Rules und operationsgebundene Löschbereinigung lokal verdrahtet.
- [x] Tatsächlicher nativer Receipt-Katalog von Neuverkaufsschalter getrennt; bestehende bezahlte Belege bleiben bei Verkaufspause abgleichbar. Pure Tests und Emulatorkonkurrenz getrennt von nativer Kompilierung; [Vertrag, Nachweise und Grenzen](design/annual-subscription-admission-2026-11-06.md).
- [x] 94 + 47 Swift-Assertions, 17 Android-JVM-Tests, 61 lokale Backendfälle, 15 Emulatorfälle; Android Debug/Release, unsigned iOS-Debugbuild, 91 Quellguards und 88 Produktionsmodul-Syntaxprüfungen bestanden. 10060-Exports unverändert gehasht. Keine Store-Kaufabnahme daraus abgeleitet.
- [ ] Gezielter späterer Backend-/Rules-Rollout, echte Store-Sandboxabnahme, 10060-/Legacy-Play-Migration und geprüftes Support-Reconciliation-Werkzeug bleiben Release-Gates. Externe Käufe/alte Clients/manipulierte Abbruchmeldungen sind keine pauschal verhinderbaren Doppelabos. Kein Push, Installation oder Liveänderung in diesem Durchgang.

## Katalog- und native Abo-Flows — 06.11.2026

- [x] Neue Pieces auf Android schließen erst nach ausdrücklichem passendem Receipt, Entwurf/ID bleiben bei Fehlern erhalten. iOS-Bildupload gegen veralteten Owner-/Bildkontext geschützt; vorhandene Zahlenprüfung wiederverwendet. [Umfang und Grenzen](design/catalog-membership-flows-2026-11-06.md).
- [x] Canonical Creator/Studio, ausdrückliche Neuverkaufsfreigabe, exakte Laufzeit/Storepreise ohne Fallback, getrennte Pending-/Abbruch-/Serverzustände, bewusster Preis-Retry und Storeverwaltung. Native Tickets/Sync-Window verhindern Doppelstart und alte Kontextantworten.
- [x] Lokale Serverpräambeln erlauben verifizierten nativen Wiederabgleich unabhängig vom Neuverkaufsflag; neue Google-Kontobindung vor Acknowledge/Freigabe, fehlende Legacy-Bindung führt zur Prüfung. Keine Liveänderung. Migration von Build 10060 ist ein ausdrückliches Release-Gate.
- [x] 64 Swift-Assertions, 43 Android-JVM-Tests, 53 lokale Backend-Testfälle und 17 Emulatorfälle erfolgreich; keine echten Konten, Käufe oder Provideranfragen.
- [x] Android Debug-/Release-Kotlin, unsigned iOS-Debugbuild, 90 Quellguards und Whitespaceprüfung erfolgreich; 10060-IPA-/AAB-Hashes unverändert. Uncommitted auf main ohne Push, Installation oder Deployment; keine GitHub Actions.
- [ ] Legacy-/Store-/Geräteabnahme, providerübergreifende Migration und vollständige Katalogpublikation/Archiv-Recovery bleiben offen. Jahresauswahl/gemeinsame Kaufzulassung und native Pending-Wiederaufnahme lokal in den Folgeabschnitten oben ergänzt; keine vollständige 1:1- oder Rolloutfreigabe.

## Storeproduktkennungen und Kategorieverweise — 06.11.2026

- [x] Fokussierten Android-Kennungseditor ergänzt und iOS auf denselben Entwurfs-/Serverstand-/Konfliktablauf umgestellt. Jahres-/unbekannte Konfiguration bleibt erhalten; allgemeine iOS-Zahlungswrites ändern nicht länger Abokennungen. [Umfang, Kosten und Grenzen](design/store-category-parity-2026-11-06.md).
- [x] Kategorie-Zuordnungen als geladene Momentaufnahme, bestätigtes Soft-Hide/Restore, vollständige Lesegates und unveränderte Entwurfsbestätigung angeglichen. Alten iOS-Löschpfad entfernt; lokal vorbereitete Rules blockieren physische Kategorielöschung und fehlende/unerlaubte Produktzuordnungen.
- [x] Lokale Speicher-/Zustandsprüfungen: 43 Swift-Assertions, 37 Android-JVM-Tests, 17 Emulator-Regel-/Transaktionstests erfolgreich. Keine echten Konten, Produkte, Zahlungen oder Serveraufrufe.
- [x] Android Debug-/Release-Kotlin, unsigned iOS-Debugbuild, 89 Quellguards und Whitespaceprüfung erfolgreich; geschützte 10060-IPA-/AAB-Hashes unverändert. Weiterhin uncommitted lokal ohne Push, Installation oder Liveänderung.
- [ ] Separater Rules-Rollout mit Altclient-/Admin-SDK-Kompatibilitätsprüfung sowie native Bedien-/Accessibility-/Mehrgeräteabnahme offen. Kein allgemeiner Katalog-CRUD-, Storeprodukt- oder Kaufabnahmenachweis.

## Katalog, Konten und Kontingente — 06.11.2026

- [x] Shop-/Account-Welten weiter angeglichen: Horizont/Workspaceheader, optionale private Basiskosten, gezielt aufklappbare Kontoeditoren, klarer Profilstand/Entwurf sowie gemeinsame benannte Rollen-/Kontingent-/Limitfelder. [Umfang und Grenzen](design/catalog-account-world-2026-11-06.md).
- [x] Strikte Limits 1–100.000, keine stillen Invalid-Fallback-Writes; gültige Team-/bezahlte Kontingente erhalten, kein Kauf/keine Abo-Kündigung durch Rollenpflege. Erste Androidkomposition setzt keine individuellen Werte zurück. Bestehende Backend-Entitlement-/Claimschecks bleiben erhalten.
- [x] Öffnungsgebundene Kategorie-Bild-/Speicherantworten; Kontoentwurf trägt ursprüngliche Profilrevision, neuere Stände werden nur ausdrücklich und bestätigt übernommen. Draftfelder bleiben beim Einklappen erhalten.
- [x] Autorisierte lokale Prüfung: Swift: 152 Assertions plus tatsächliche Rollen-/Membership-Stores, Android: 32 JVM-Tests, Backend: 17 Memory-Tests erfolgreich. Keine echten Konten, Produkte, Preise, Uploads oder Zahlungen.
- [x] Android Debug-/Release-Kotlin, unsigned iOS-Debugbuild, 88 Quellguards und Whitespaceprüfung erfolgreich; geschützte 10060-IPA-/AAB-Hashes unverändert. Weiterhin uncommitted lokal auf main ohne Commit/Push, Installation oder Liveänderung. Native Erstöffnungs-/Übernahmeeffekte sind nicht durch UI-Tests belegt.
- [ ] Native Darstellung/Ereignisreihenfolge/Accessibility/Picker sowie echte SDK-/Rules-/Mehrgeräteabnahme offen. Separate Android-Storeprodukt-Konfiguration und Katalog-Referenz-/CRUD-Lücken sind nicht als vollständig erledigt markiert.

## Moderation und Support — 06.11.2026

- [x] Gemeinsame Skydown-Arbeitswelt: Header/Horizont, lesbare Report-/Supportkarten, vollständige Anliegen aufklappbar und Aktualisieren am Support-Einstieg. Unbekannte Zustände sind keine Freigabe für Ticketaktionen. [Umfang und Grenzen](design/moderation-support-world-2026-11-06.md).
- [x] Moderationsbestätigung an Meldung/Revision/Zugriff/Begründung gebunden und vor Dispatch verbraucht; bestätigter Write bleibt von fehlgeschlagenem Folgeabruf unterscheidbar. Supportnachrichten/Moderationsnotizen erhalten einen kontext- und textgebundenen Discard-Rückweg.
- [x] Autorisierte lokale Tests: Swift293 Policyassertions, tatsächliche Moderations-/Supportstores gegen Speichertransporte; Android15 gezielte JVM-Tests einschließlich Doppeltippen, spätem Ergebnis, Unicode, unklarem Write, Konto-/Rechtewechsel und Rückkehr während Read erfolgreich.
- [x] 87 Quellguards und Whitespaceprüfung, Android Debug-/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich. 10060-IPA-/AAB-Hashes unverändert. Weiterhin uncommitted lokal auf main ohne Push, Installation oder Liveänderung.
- [ ] Native Darstellung/Accessibility/Tastatur/Dialoge/Gesten sowie echte Rules-/Backend-/Mehrgeräte-Abnahme offen. Keine dauerhafte Autosave- oder neue Live-Support-/Pushzusage.

## Weitere Adminflows: Zahlungsprüfung und Projektprotokolle — 06.11.2026

- [x] Beide rein lesenden Owneransichten an die Administration-Lichtwelt angeglichen: ruhige Datensatzkarten, klare Live-/Test-/Unbekannt-Kennung, vollständige kopierbare Referenzen über explizite Details. [Umfang und Grenzen](design/admin-records-world-2026-11-06.md).
- [x] Geladene Suche auf beiden Plattformen vereinheitlicht, sechs Datensätze pro UI-Seite, erhaltene Disclosures bei Filterwechsel und begrenzte Fenster nach abgeschlossenen Ladevorgängen. Keine Cloudabfrage durch Aufklappen/Suche/Seitenwechsel; bestehendes 100er-Serverpaging unverändert.
- [x] Autorisierte lokale Prüfung: 16 gemeinsame Suchvektoren, Swift177 Assertions und Android3 gezielte JVM-Tests erfolgreich. Nur erfundene lokale Werte, kein Firebase-/Provider-/Kontozugriff.
- [x] 86 Quellguards, Whitespaceprüfung, Android Debug-/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich. 10060-IPA-/AAB-Hashes unverändert. Weiterhin uncommitted lokal auf main, ohne Push, Installation oder Liveänderung.
- [ ] Native Darstellung/Accessibility/Tastatur, echte Account-/SDK-Abnahme und weitere Adminblöcke (Moderation/Support, Katalog, Rollen/Abos) bleiben separat offen.

## Owner-Bestellpflege und Versand — 06.11.2026

- [x] Gemeinsame Abwicklungsreihenfolge: Kontext/gespeicherter Stand/Entwurf, Bearbeitung, Versand, Kundenvorschau, optionale private Kosten, Bestätigung und optionale Protokolle. Shop-Horizont/Workspaceheader/Tokens statt zusätzlicher Dekoration. [Umfang und Grenzen](design/owner-fulfillment-world-2026-11-06.md).
- [x] Verwaltungsaktion innerhalb der passenden Bestellkarte; bestehende Rechte-/Zahlungs-/Provider-/ID-Gates erhalten. Typisierte Android-Rückmeldung und ausgeblendete alte Erfolgsmeldung bei neuen Entwürfen. Keine neue Produktion, Zahlung oder Nachsendung.
- [x] Autorisierte lokale Speicherprüfungen: Swift589 Orientierungsassertions und tatsächlicher Store gegen Speicheradapter; Android18 gezielte JVM-Tests inklusive verspäteter Antworten, unklarer Speicherung, Versandvalidierung und Kontextwechseln erfolgreich.
- [x] Android Debug-/Release-Kotlin, unsigned iOS-Debugbuild, 85 Quellguards und Whitespaceprüfung erfolgreich. 10060-IPA-/AAB-Hashes unverändert; nur lokal auf main, ohne Commit/Push, Installation oder Liveänderung.
- [ ] Native Sicht-/Tastatur-/Großschrift-/Accessibility-/Navigationsabnahme offen; kein Pixelidentitäts- oder vollständiger Backend-/Listenparitätsnachweis.

## Bestellübersicht und Bestelldetails — 06.11.2026

- [x] Skydown-Orders-Einstieg mit transparentem Originallogo, gemeinsamer Titelrolle/Horizontnaht; kompakte Karten mit getrennten Zahlungs-/Versandfakten und ausdrücklich geöffneten vollständigen Details. Tracking direkt erreichbar, vorhandene HTTPS-/Ownergates erhalten. [Details und Grenzen](design/orders-world-2026-11-06.md).
- [x] Beide Plattformen: sechs geladene Bestellungen pro Seite, ID-basierter Detailzustand, eindeutig geladener Benachrichtigungsfokus ohne erneutes Springen; neuer UI-Scope bei Kontowechsel. Neue native Summary-/Itemblätter und ausgelagerter Android-Card statt mehr Featurelogik im Screen.
- [x] Autorisierte Speicherprüfungen: 8 gemeinsame Szenarien/46 Übergänge, Swift325 Assertions, Android4 gezielte JVM-Tests erfolgreich. Keine echten Bestellungen, Firebase-/Provider-/Trackingaufrufe oder Konten.
- [x] 84 Quellguards, Android Debug/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich. Limits im iOS-Orderroot/Card verschärft, 10060-IPA/AAB unverändert. Lokal auf main ohne Commit/Push, Installation, Export oder Liveänderungen.
- [ ] Native Sicht-/Scroll-/Disclosure-/Sprach-/Accountwechsel-/Benachrichtigungs-/Trackingabnahme offen. UI-Seiten sind keine Datenbankpagination oder Rechnungseinsparung; keine pixelidentische Gesamtapp-Abnahme.

## Rückkehr- und Wiederaufnahmeoberflächen — 06.11.2026

- [x] Gemeinsamer rein darstellender Recoveryheader und Quietflächen für Checkout und gesicherte Direktanfrage; klare Priorität von Status/Restore, bestehendem Checkout und Bestellungen vor bestätigungspflichtigem Cleanup. [Details und Grenzen](design/recovery-presentation-2026-11-06.md).
- [x] Android-Aktivität von Auth-/Aktionssperre getrennt, kein falscher Spinner bei fehlender Anmeldung. Direktanfrage/Bestätigungswarnung DE/EN angeglichen; ursprüngliche Vorgangs-ID und vorhandene Session-/Speicher-/Resumeprüfungen erhalten.
- [x] 83 Quellguards, Android Debug/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich. Keine neuen Funktionstests, keine zusätzlichen automatischen Abfragen; 10060-IPA/AAB-Hashes unverändert. Nur lokal ohne Commit/Push, Installation oder Liveeingriff.
- [ ] Native Browser-/E-Mail-/Gesten-/Sprach-/Speicher-/Accountwechsel-/Zahlungsabnahme offen. Kartenlayout und Rollen ersetzen keine Status-/Journal-/Providerverifikation.

## Bestätigen und unklarer Ausgang — 06.11.2026

- [x] SDK-freie native Review-Zulassung: synchroner einmaliger Start, kontext-/kennungsgleicher Abschluss, alte/doppelte Antworten abgewiesen. Android hält die Übersicht während des Aufrufs offen; Schließen/Bestätigung sind währenddessen gesperrt. [Details und Grenzen](design/review-submission-state-2026-11-06.md).
- [x] Bestehender Pendingakzent nur während Vorbereitung, keine falsche Prozent-/Zahlungsbestätigung. Bei Fehler/unklarem Ausgang kein direkter Retry, Rückweg zur bestehenden Statusprüfung; iOS-Anzeige ab Tipp stabil, große Präsentation und Quellgleichheitsprüfung vor Dispatch.
- [x] Autorisierte lokale Prüfungen: 7 gemeinsame Szenarien/47 Übergänge, Swift299 Assertions, Android8 gezielte JVM-Tests erfolgreich. Keine echten Konten, Nachrichten, Bestellungen, Firebase-/Provider-/Modellaufrufe.
- [x] 82 Quellguards, Android Debug/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich; 10060-IPA/AAB-Hashes unverändert. Nur lokal auf main, kein Commit/Push, Installation, Export oder Liveeingriff.
- [ ] Native Gesten-/Hintergrund-/SDK-Cancellation-/Accountwechsel-/Zahlungsabnahme bleibt offen. UI-Zulassung ersetzt keine serverseitige Idempotenz; die vor dem Tipp sichtbare Snapshot-Lebensdauer bleibt nativ unterschiedlich.

## Native Bestellübersicht vor Checkout — 06.11.2026

- [x] Android-Alert durch eigene Shop-Lichtwelt ersetzt; gemeinsame Reihenfolge Auswahl/Kontakt/Adresse/Zahlart/Gesamtbetrag/Hauptaktion/Rückweg. iOS zeigt jetzt ebenfalls Kontakt-/Adress-/Zahlartwerte. [Details und Grenzen](design/checkout-review-parity-2026-11-06.md).
- [x] Neue kleine `CartCheckoutReviewItems`-Blätter auf beiden Plattformen: vollständige Menge/Größe/Farbe/Name/Zeilensumme, alle Zeilen über explizite Dreierseiten erreichbar, bei Listenänderung begrenzt. Vorhandene Seitenkontrollen und Tokens statt neuer Bibliothek.
- [x] DE-/EN-Texte, eindeutiges „Zurück zum Warenkorb“, Zahlungsschritt vs. direkte Bestätigung klar benannt. Vorhandene Submit-/Session-/Zahlungsautorität bleibt beim Featureowner, keine neuen IO-Pfade.
- [x] 81 Quellguards, Android Debug/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich. Keine neuen Funktionstests; 10060-IPA/AAB-Hashes unverändert, nur lokal ohne Commit/Push, Installation oder Liveänderungen.
- [ ] Native Sicht-/Gesten-/Kontowechsel-/Checkoutabnahme offen. Der Submit-Fortschritt und die Review-Snapshot-Lebensdauer sind weiterhin nicht vollständig plattformgleich.

## Warenkorb-Gestaltung und Post-add-Feedback — 06.11.2026

- [x] Warenkorb an Shop-Lichtwelt und gemeinsame Editorialrolle angeschlossen; iOS-Einstieg-Badges ohne Textoverlay, beide Plattformen mit umbruchfähigem Status. [Umfang und offene Unterschiede](design/cart-visual-continuity-2026-11-06.md).
- [x] Artikel-/Variantenzeilen reagieren auf verfügbare Breite/große Schrift, gemeinsame Namen-/Preisrollen, mindestens 48er-Mengenaktionen und sichtbare Grenzen 1–10. Bestehende Mengenvalidierung, Persistenz, Bestell-/Checkoutautorität unverändert.
- [x] Erfolgs-/Fehlertexte beim Hinzufügen gemeinsam lesbarer; vorhandene begrenzte Lottie-Bestätigung und primärer Warenkorbrückweg erhalten. Kein Zahlungserfolg aus lokalem Hinzufügen abgeleitet.
- [x] 80 Quellguards, Android Debug/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich. Keine neuen Funktionstests, 10060-IPA/AAB-Hashes unverändert; nur lokal auf main ohne Commit/Push, Installation oder Liveänderungen.
- [ ] Native Sicht-/Gesten-/Screenreader-/Zahlungsabnahme bleibt offen; Checkoutsektion und Review-Detailtiefe sind noch nicht vollständig plattformgleich.

## Shop-Gestaltung und Produktansichten — 06.11.2026

- [x] Shop-Einstieg mit gemeinsamer Titelrolle/Horizontnaht und begrenztem Kampagnen-Motivzug; kuratierte Pieces/Katalogzeilen mit lesbaren, nicht zweizeilig gekürzten Namen und gemeinsamem Preisstil. Auswahlaktion DE/EN lokalisiert. [Umfang und Grenzen](design/shop-visual-hierarchy-2026-11-06.md).
- [x] Produktdetails nutzen die Shop-Lichtwelt statt zusätzlichem Android-Dialograhmen; adaptive 240–390er-Galerie, numerische Bildposition, mindestens 48er-Vollbildziel, gemeinsame Produkttitel-/Preis-/Kaufbereichsrollen. Echte Produktbilder bleiben vollständig eingepasst und ungefärbt; Varianten-/Preis-/Bestelllogik unverändert.
- [x] 79 Quellguards, Android Debug/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich, keine neuen Funktionstests. 10060-IPA/AAB-Hashes unverändert; lokal auf main, kein Commit/Push, Installation oder Liveeingriff.
- [ ] Native Sicht-/Gesten-/Systemleisten-/Screenreader-/Performanceabnahme offen. Keine pixelidentische Shop- oder Gesamtapp-Abnahme behauptet.

## Zusammenhängender Medien-Gestaltungspass — 06.11.2026

- [x] Home- und Musik-Hauptaktionen auf gemeinsame17er-Rolle gebracht; Androids Musik-/Künstler-/Videotitel nutzen eine Editorialrolle statt einzelner42/44er-Kopien. Credits/Release-Metadaten angeglichen. [Details](design/media-visual-hierarchy-2026-11-06.md).
- [x] Clip-Vorschauen96×54 statt quadratisch, adaptive Bild-/Textstapelung bei schmaler Fläche/großer Schrift, keine Zweizeilen-Abschneidung der Clipmetadaten. Cover bleiben standardmäßig quadratisch; ein Klickziel je Clip und echte Auswahlsemantik bleiben.
- [x]78 Quellguards, Android Debug/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich; keine neuen Funktionstests.10060-IPA/AAB unverändert, nur lokal ohne Commit/Push, Installation oder Liveänderungen.
- [ ] Native Sicht-/Screenreader-/Kontrast-/Performanceabnahme offen. Keine pixelidentische Gesamtheit, fertige Wowwirkung oder Übertragung auf sämtliche übrigen Bereiche behauptet.

## Verbindlicher Erlebnis-Masterplan — 05.11.2026

- [x] C2/D-Playerzustände lokal angeglichen: Pendingakzent nur bei echtem Laden, ruhiges Slow-/Fehlerfeedback, klare Recovery und kundengerechter ungültiger Link. Android-Playeridentität zusätzlich kontogebunden; beide Slowfristen kontextgeprüft. [Belege und Grenzen](design/player-load-states-2026-11-05.md).
- [x] Swift-Status18/Session231 Assertions, Android8 gezielte JVM-Tests, Wrapper339 Assertions erfolgreich.77 Quellguards und beide nativen Builds grün;10060-IPA/AAB unverändert. Keine Installation, Push, Actions oder Liveänderung.
- [ ] Native Player-/Netzwerk-/Kontowechsel-/Gesture-/Screenreader-/Sichtabnahme weiterhin offen; Quellfences und Speichertests sind kein vollständiger Dialog-/Providerbeleg.
- [x] C2-Fortsetzung lokal: weitere Videoversionen in3er-Seiten statt wachsender Liste, gewählten Clip beim Aufklappen sichtbar machen, optionaler „Auswahl anzeigen“-Rückweg ohne Wiedergabe. iOS-Fenster oberhalb der Pane behalten, Android-Saver/Seitenkontrollen angeglichen. [Details und Grenzen](design/related-video-window-2026-11-05.md).
- [x] Gemeinsame9 Szenarien/34 Übergänge: Swift173 Policy-/8 Binding-Assertions, ergänzte Präsentationsprüfung50 Assertions, Android8 gezielte JVM-Tests erfolgreich.76 Quellguards, Android Debug/Release-Kotlin und unsigned iOS-Debugbuild grün;10060-IPA/AAB unverändert. Keine Installation, Push oder Liveänderung.
- [ ] Native Sicht-/Gesture-/Screenreader-/Restore-/Performanceabnahme dieser Seitenauswahl offen; kein Nachweis kleinerer Firebaseabfragen oder appweiter Fertigstellung.
- [x] C2 lokal: Artist → Video → zurück mit Film-vor-Text, Herkunftskünstler, benanntem Capture-Rückweg und erhaltener/markierter exakter Videoauswahl über beide Pane. Fehlende/ersetzte Quellen nicht still neu gewählt; vorhandene RAM-Positionssicherung weitergenutzt. [Details](design/artist-video-return-scene-2026-11-05.md).
- [x] Autorisierte lokale Prüfungen: Swift Präsentation48/Workspace295/YouTube231/Activity135 Assertions, Android22 gezielte JVM-Tests, gemeinsamer Wrapper339 Assertions erfolgreich.75 Quellguards und beide nativen Builds grün. Keine Streams, Installation, Push, Cloud-/Storeänderung;10060-Artefakte unverändert.
- [ ] C2 native Gesten-/Provider-/Zugänglichkeits-/Performance- und Sichtabnahme bleibt offen. RAM-Checkpoint ist kein dauerhafter oder framegenauer geräteübergreifender Verlauf.
- [x] B/C1 lokal fortgeführt: Einstieglogo oben verankert, doppelte Horizontdekoration entfernt; Home-Künstlerlink vollflächig; Musik-Künstlerweg vor klar getrenntem Spotifyweg. Motivzug auf dekorative Musik-/Künstler-/WorldHero-Fotos übertragen, nicht auf Katalog-/Playerzustand. [Details und Grenzen](design/music-scene-hierarchy-2026-11-05.md).
- [x] Finaler Android-Debug/Release-Kotlinbuild und vollständiger unsigned iOS-Debugbuild erfolgreich;74 Quellguards und Strings-/Plistprüfung grün. Keine neuen Funktionstests.10060-Artefakte unverändert, lokal auf main ohne Commit/Push, Installation oder Liveänderung.
- [ ] B/C1/C2 native Sicht-/Zugänglichkeits-/Performanceabnahme offen; C2 lokal inzwischen umgesetzt. Keine gesamte Plattformparität oder appweite Fertigstellung aus den Schritten abgeleitet.
- [x] A-Kerninventur der fünf Szenen/Hauptaktionen quellenbasiert dokumentiert; [Matrix](design/reference-scenes-action-matrix-2026-11-05.md). Native Vollinventur/Randdialoge und visuelle Abnahme bleiben offen.
- [x] B-Prototyp lokal: Ganzszenen-Fade entfernt, gemeinsamer einmaliger680ms-Motivzug nur auf Arrivalfoto/Homehintergrund; Text/Buttons bleiben sofort sichtbar. Keine neue Navigation, Player oder Cloudquelle. [Bewegungsvertrag](design/arrival-home-motion-prototype-2026-11-05.md).
- [ ] B/C1 visuell bestätigen; C1-Hierarchie ist jetzt lokal umgesetzt, nicht gerätebasiert abgenommen. Keine globale Zustandserledigung oder Wowfreigabe behauptet.

- [x] [Masterplan](design/skydown-experience-masterplan-2026-11-05.md) festgehalten: A Bestandsaufnahme, B Auftakt, C Medienablauf, D Interaktionssystem, E gesamte App, F Abnahme/Hygiene. Ergebnisse und Gates statt weiterer pauschaler Effektpässe.
- [ ] A: tatsächliche Szenen-/Aktionsmatrix der fünf Referenzscreens vollständig erfassen.
- [ ] B: unverwechselbaren Arrival-/Homeauftakt sichtbar abstimmen, einschließlich Bewegung und Zugänglichkeit.
- [ ] C/D: Medienablauf und echte Zustandsverträge auf beiden Plattformen umsetzen und im vereinbarten Rahmen prüfen.
- [ ] E/F: restliche fünf Produktabläufe übertragen, Parität/Native-/Performanceabnahmen und Releaseumfang abschließen.
- [x] Plan ist keine Implementationserledigung. Kein neuer Build, Funktionstest, Installation, Push oder Store-/Servereingriff in diesem Planungsschritt.

## Nächstes Update: filmischer Referenzablauf — lokal 05.11.2026

- [x] Einstieg/Home/Musik/Künstler/Video mit gemeinsamer nativer Lichtkante verbunden; Home DE/EN kompaktere Zweizeilen-Headline, spätere gezielte Belichtung statt früher Dunkel-/Farbfläche. Fototokens rollenbezogen angepasst, bestehende Leseschutzgrenzen weiter geprüft.
- [x] Beide Plattformen kompiliert (Android Debug/Release-Kotlin, unsigned iOS-Debug), statische Verdrahtungs-/Token-/Ressourcenprüfungen grün. Nur Präsentation; Navigation/Player-/Auswahlzustände unverändert. [Belege und Grenzen](design/cinematic-reference-pass-2026-11-05.md).
- [x] Gesicherte IPA/AAB von10060 per Hash unverändert; keine Installation, Releaseartefakterzeugung, Store-/Liveänderung oder Push. iOS-Prüfbefehl lokal mit1.0.9/10061, Projektversionsdateien nicht weiter verändert.
- [ ] Echte native Bild-/Motion-/Kontrast-/Performanceabnahme offen; erster Gestaltungspass, keine vollständige 1:1- oder Premiumfreigabe behauptet.

## Lokale Store-Updatevorbereitung — 05.11.2026

- [x] Nach ausdrücklicher Veröffentlichungsfreigabe genehmigten Google-Alpha10060/1.0.8 als exakt eine Änderung veröffentlicht. Direkter Trackreadback: aktiv, für ausgewählte Tester verfügbar. Keine Androidproduktion/Testeränderung/Actions. Apple erneut Login erforderlich, dort nichts veröffentlicht.

- [x] Google-Alpha1.0.8/build10060 nach separater Autorisierung zur Überprüfung gesendet; exakt eine Änderung bestätigt. Konsole: Änderungen, die überprüft werden, automatische Vorabprüfungen laufen. Verwaltete Veröffentlichung bereits aktiviert und unverändert, nichts öffentlich freigegeben/produktiv ausgerollt. Keine Actions; Symbolwarnung bleibt dokumentiert.

- [x] Native Symbolwarnung fachlich untersucht: acht vorab gestrippte AndroidX-SOs ohne Debugdaten, bytegleich mit Upload. FULL-Sammelkonfiguration für Zukunft ergänzt, Gradlekonfiguration grün; kein Dummy-Symbolupload oder Ersatzbinary10060.
- [ ] Warnung in bestehendem10060 bleibt: passende Herstellersymbole fehlen. Playvorschau erneut nur eine Warnung, keine angezeigte Blockade. [Belege und Grenzen](release/native-symbol-warning-10060.md). Keine Einreichung/Veröffentlichung/Actions.

- [x] Google-Play-Uploadzertifikat heruntergeladen und exakt mit signierter AAB abgeglichen. Neuer Entwurf im bestehenden Alpha-Track, da kein alter offen war; 10060/1.0.8 hochgeladen, verarbeitet und gespeichert. Nach Reload/Trackreadback Entwurf, aktiver10058 unverändert.
- [x] Playvorschau geprüft: eine Warnung zu fehlenden nativen Debug-Symbolen, keine angezeigten blockierenden Fehler oder verlorenen Geräte. DE-Notizen gespeichert; EN nach Reload nicht erhalten, keine zusätzliche Lokalisierung behauptet. Keine abschließende Vorschau-Bestätigung, Revieweinsendung, Rollout oder Veröffentlichung. Aktuell3/12 Tester; Details im Kandidatenbericht.

- [x] Nach ausdrücklicher Einreichungsfreigabe 1.0.8/build10060 zur Review gesendet. Konsole bestätigt Waiting for Review, 1 Item Submitted, Draft Submissions (0), weiterhin MANUAL. Keine Veröffentlichung; öffentliche 1.0.6 unverändert.

- [x] Nach separater Autorisierung alte wartende 1.0.7-Freigabe zurückgenommen und durch gespeicherten 1.0.8-Entwurf mit Build10060 ersetzt. Nach Reload: Prepare for Submission, MANUAL, Save deaktiviert, Add for Review aktiv. DE-Update-/Prüfertext aktuell, bestehende Zugänge/Kontakte beibehalten. Noch keine Revieweinreichung oder öffentliche Freigabe.

- [x] Separat autorisierter Applebinaryupload 1.0.8/10060 erfolgreich; Paket wird laut Uploader verarbeitet. Keine Review, Veröffentlichung oder Console-Buildzuordnung. Kein Actions-Lauf.
- [x] Vorhandenen Android-Uploadkey samt Konfiguration gefunden, geschützt außerhalb Git gesichert; Zertifikat entspricht altem lokalem AAB. Play-Konsolenabgleich separat. R8-Fehler im Video-Composeblock gezielt behoben, signierter Build erneut gestartet.
- [x] Signierter optimierter Android-Releasebuild erfolgreich: AAB/APK 1.0.8/10060, R8mapping, Versions-/APK-Signaturprüfung und Hashes gesichert. AAB-jarsignerwarnungen dokumentiert; Playvalidierung/Zertifikatsabgleich und Upload weiterhin separat.

- [x] GitHubcheckpoint `78b2a292` als Basis; neuer lokaler Kandidat 1.0.8/10060 auf beiden Plattformen, keine Wiederverwendung des dokumentierten Appleuploads 10059. Storeverfügbarkeit noch nicht live verifiziert.
- [x] Update-Texte DE/EN, Freigabepunkte und Runbook vorbereitet. Kein Upload, Review, Veröffentlichung oder GitHub-Actions-Lauf.
- [x] iOS-Releasearchiv und lokale Distributions-IPA 1.0.8/10060 erstellt; Signatur, Identität, Produktions-Push-/Apple-Sign-In-Entitlements und Hash geprüft. Android-Release-Kotlin, Identitäts- und Quellprüfungen grün; keine neuen Funktionstests oder Geräteabnahme.
- [x] Ursprünglichen Signierungsblocker durch Fund und geschützte Wiederverwendung des vorhandenen Keys aufgelöst; kein Debugsignatur-Bypass oder Ersatzkey. Play-Zertifikatsabgleich und Upload separat. [Kandidat und Blocker](release/update-1.0.8-10060.md).
- [ ] Tatsächlichen Server-/Altclientkompatibilitätsstand, Nativeabnahme und Storeangaben vor späterem Upload bestätigen. Lokale Clients sind keine Deploymentbestätigung.

## Gesamtdiff-Hygiene und Updatevorbereitung — lokal 05.11.2026

- [x] Gesamten Änderungsbestand inventarisiert, einschließlich neuer Einzeldateien; keine pauschale Git-/Datenbereinigung. Unversioniert bedeutet nicht auf GitHub gesichert.
- [x] Nachweislich tote private Orderstatushilfe entfernt; Recoveryguard meldet Erfolg erst nach allen Assertions. Architektur-/Moduldokumentation aktualisiert.
- [x] Quellguards/Ressourcensyntax und Diffprüfung grün; Struktur-/Dateigrößen-/Konfliktmarker-/begrenzte Schlüsselsuche durchgeführt. Keine vollständige manuelle oder Securityabnahme behauptet.
- [ ] Releaseumfang, Native-/SDKabnahme, Altclientmigration/Rollout, Lokalisierung und Assetlizenzen separat abschließen. [Aktueller Hygienebericht und Freigabereihenfolge](preupdate-hygiene-2026-11-05.md).
- [x] Kein Commit, Push, Installation, Live-/Storeänderung oder kostenpflichtige Aktivierung in diesem Pass.

## Bestellflow-Abschlussprüfpass — lokal 05.11.2026

- [x] Normalen Direktstart auf beiden Plattformen vor Warenkorbabschluss an tatsächliches Journal und passende Serverquittung binden; Abbruchschutz ergänzen. SDK-freie Quittungsprüfung mit falschem/leeren Resultat und ersetztem/fehlendem Intent getestet.
- [x] iOS-Bestellliste an Sitzung und Ladegeneration binden; alte Antworten/Listener nach Refresh, Logout und A→B→A verwerfen, alte Kontodaten leeren. Tatsächliches ViewModel mit Testports geprüft.
- [x] Android 29 lokale Tests und Debug/Release-Kotlin; Swift Recovery-/Speicherprüfungen und unsigned Build; 20 Node-Tests und Quellprüfungen. [Prüfumfang, Belege und Grenzen](design/order-flow-final-local-2026-11-05.md).
- [ ] Native/SDK-/Crash-/Provider-/Firestore-Konkurrenzabnahme und Altclientmigration weiterhin vor Freigabe separat. Kein Installieren, Push, Deployment oder echte Zahlung.

## Sichtbare Wiederaufnahme gesicherter Direktbestellungen — lokal 05.11.2026

- [x] Android/iOS Warenkorb zeigt eigene Skydown-Karte mit ursprünglichen Artikeln/gesicherten Angaben und ausdrücklicher Bestätigung vor erneutem Senden. Gespeicherter Inhalt/ID statt aktueller Formulardaten; Fortsetzen kann die ursprüngliche Anfrage annehmen, ist keine Zahlungsbestätigung. Lokales Neuladen und Orders-Weg separat.
- [x] Neue normale Direkt-/Hosted-Starts bei bekanntem Direktpending blockiert. Leerer oder eindeutig derselbe Warenkorb darf abgeschlossen werden; andere Auswahl bleibt unangetastet. Unlesbare Sicherung und Timeout sind sichtbare geschützte Zustände ohne neue ID.
- [x] Fokussierte Datenadapter, iOS-Payloadpolicy und beidseitige Admissionpolicy; eingefrorene Owner-/Request-/Anmeldeepoch, Android zusätzlich Cart-Epoche. Alte Dialoge/ABABA-Antworten entwertet. Nach Antwort tatsächliches Gerätejournal und abgeleitete Order-ID erneut geprüft, vor Cartpersistenz und Journalfreigabe.
- [x] Lokal Swift 24 Auswahl-/Admissionprüfungen, Android neun JVMtests in drei Klassen, zehn Node-Regressionsprüfungen; beide nativen Kompilierungen und 71 Quellguards/Ressourcensyntax sowie Diffprüfung grün. [Belege und genaue Grenzen](design/direct-order-recovery-ui-2026-11-05.md).
- [ ] Echte native/SDK-/Speicher-/Crash-/Firestore-Emulatorabnahme und vollständige ViewModel-End-to-End-Prüfung separat. Neue Recovery-Copy zunächst deutsch. Altclientmigration und geordneter Rollout weiterhin vor Release erforderlich; keine gesamte App freigegeben.
- [x] Nur lokal Yotta/main, HEAD `4e619d36`, uncommittet. Keine Installation, Push, Liveänderung, echten Konten/Bestellungen oder bezahlte Aktivierung. Frühere Zwischenstandspunkte zur fehlenden Oberfläche sind durch diesen gezielten Pass ersetzt.

## Direktbestellung: kontrollierter Abschluss und Bereinigung — lokal 05.11.2026

- [x] Beide tatsächlichen Direktbestellflows persistieren zuerst den leeren Warenkorb und prüfen anschließend den Accountkontext, bevor das native Journal freigegeben wird. Die Abschlussadapter vergleichen die zurückgegebene Order-ID mit der aus Owner und gesicherter Request-ID abgeleiteten Server-ID; eine alte/fremde Quittung darf kein neues Journal löschen.
- [x] Swift-/Kotlin-Journalverträge prüfen passende Owner-/Requestidentität, bestätigten Cartabschluss und unveränderten Journalstand vor dem Entfernen. Schreib-/Löschfehler halten den Vorgang geschützt. Nach bestätigter Freigabe kann dieselbe Auswahl bewusst eine neue ID erhalten.
- [x] Bestätigte Kontolöschung ruft nun gezielte native Journalbereinigung auf (iOS-Keychain bzw. Android-verschlüsselter No-Backup-Eintrag). Fehler werden weitergegeben, ohne das Sign-out des tatsächlich gelöschten Kontos oder die bestehende iOS-Löschbenachrichtigung zu überspringen. Fremde neu angemeldete Konten werden nicht ausgeloggt.
- [x] Bestehende autorisierte Server-Löschtransaktion bereinigt zusätzlich die ownergebundenen `merchDirectOrderRequests`. Bestellungen, Finanzhistorie und fremde Referenzen bleiben erhalten. Kein neuer öffentlicher Löschendpunkt.
- [x] Gezielt lokal geprüft: tatsächlicher Swift-Journalvertrag inklusive fehlerhaftem Cartabschluss, falscher Request-ID, fehlgeschlagenem Entfernen, Retry/neuer ID und Ownerisolation; drei Kotlin-Journaltests; zehn Node-Policy-/Handler-/Cleanup-Tests mit Speicheradaptern. Native Debug-Kompilierungen erfolgreich. Kein echter Geräte-Neustart, Keychain-/Keystore-/Firestore-Emulator- oder kompletter ViewModel-End-to-End-Nachweis daraus abgeleitet.
- [ ] Weiter getrennt: Wiederaufnahmeoberfläche für den vollständig gesicherten Direktbestellinhalt, Migration bestehender veröffentlichter Clients ohne ID-Feld, reale Geräte-/SDK-/Crashabnahme und vollständige Regression. Dieser lokale Abschluss ist keine Store-/Server-Releasefreigabe. Die nachfolgenden Zwischenstandseinträge sind historisch, soweit hier ersetzt.
- [x] Main bleibt lokal uncommittet bei `4e619d36`; keine Installation, Push, Liveänderung oder tatsächlichen Konto-/Bestelldaten gelöscht. Belege unter `IDE/CI-2026-11-04/direct-order-journal/release-*` (Arbeitsbeginn vor Datumswechsel).

## Direktbestellung: Idempotenzverdrahtung in Arbeit — lokal 04.11.2026

- [x] Native Journal-Verträge auf Swift/Kotlin ergänzt: persist-before-send, gleiche ID bei gleichem ungeklärtem Inhalt, Konfliktsperre bei geändertem Inhalt und Ownertrennung. Swift-Vertrag mit serialisierendem Speicheradapter nach Neuerzeugung der Journalinstanz lokal geprüft.
- [x] Journalmodule jetzt im tatsächlichen `submitMerchOrder`-Transport beider Plattformen integriert: iOS gerätegebundene nicht synchronisierte Keychain mit prozessweitem Reservierungslock; Android bestehender verschlüsselter No-Backup-Speicher mit global synchronisierter Reservierung. Beide senden die gespeicherte `directOrderRequestID` erst nach erfolgreichem Speichern. Fehler/Timeout/Antwort löschen den Intent nicht. Geänderter ungeklärter Inhalt bleibt gesperrt.
- [x] iOS vollständiger unsigned Debugbuild und Android Debug-Kompilierung erfolgreich; zwei gezielte Kotlin-Journaltests und tatsächliche Swift-Journalprüfung mit Speicheradaptern erfolgreich. Neuerzeugung der Journalinstanz/retry, Kontoisolation, Inhaltskonflikt und fehlgeschlagener Save geprüft. Kein tatsächlicher Geräte-/OS-Neustart oder echter Keychain-/Keystore-Test behauptet. Belege `IDE/CI-2026-11-04/direct-order-journal/`.
- [ ] Noch offen: explizite Bestätigung/Freigabe des Journals erst nach dauerhaft verarbeitetem Erfolg, Wiederaufnahmeoberfläche für gesicherten Inhalt, Account-Deletion-Bereinigung der neuen Geräte-/Serverrecords und echte Emulator-/Plattformabnahme. Aktuell bleibt das Journal bewusst auch nach Erfolg erhalten: gleicher Inhalt wird derselben Bestellung zugeordnet, abweichender neuer Inhalt bleibt gesperrt. Deshalb noch keine Releasefreigabe.
- [x] Separater direkter Serverhandler lokal verdrahtet. Stabile ownergebundene Order-ID und Intent-Fingerprint; bestehender Request wird vor erneuter Normalisierung aufgelöst. Die vorhandene Order-/Finanz-/Inventartransaktion erhält die Requestzuordnung im selben Commit.
- [x] Node-Syntaxprüfungen und acht lokale Policy-/Handlertests erfolgreich: 20 parallele identische Aufrufe, verlorene Antwort mit Wiederholung, veränderte Inhalte bei gleicher ID sowie Kontoisolation. Der injizierte Speicheradapter serialisiert Transaktionen; dies ist ausdrücklich kein Firestore-Emulator-/Crashnachweis und kein nativer Neustarttest.
- [ ] Die lokalen neuen Clients liefern das neue ID-Feld; bestehende veröffentlichte Versionen noch nicht. Den Serverzwischenstand NICHT allein deployen. Migration, Freigabe-/Bereinigungs- und vollständige Regressionstests bleiben notwendig.
- [x] Keine Installation, Push, Liveänderung oder echten Bestellungen. Main bleibt uncommittet.

## Warenkorb und Checkout-Rückkehr: geschützte Auswahl — lokal 04.11.2026

- [x] iOS-Formular/Sheets pro Auth-Epoche gekeyt; synchroner Accountvertrag im Cartowner und erneute Prüfung vor/nach Providerantworten und reentranten Geräte-Ladevorgängen. Pending/Prüfen/Start/Speicherblock sperren Auswahlmutationen. Alte Kontowirkungen öffnen keine URL/Mail oder Erfolgsanzeige.
- [x] Neuer RecordStore persistiert vor Veröffentlichung mit Generation/Owner/Write-ID-Gates; Reserve/Attach/Finish/Restore/Discard folgen dem Vertrag. Alte/cancelled Antworten veröffentlichen keine Quittung; lesende Statusprüfung bleibt bei Sicherungsproblemen nutzbar. Bestehender ResumeStore-Deckel 240 unverändert.
- [x] Android-Return korreliert komplette Order-/Sessionreferenz vor Serverread. Check/Resume/Restore/Discard/Close/Orders getrennt und kontextgebunden. Terminal-unbezahlt stellt nichts automatisch wieder her. Reserve leert nur nach bestätigter Cartpersistenz; Restore persistiert vor Pending-Abschluss vor Publish, identischer Retry statt Doppelmerge/fremder Überschreibung.
- [x] Android App-Epoche zusätzlich zur Cart-Lease/UID bis in Commit/Busy-Finally, Cancellation vor Ergebniswirkung; bestätigte Zahlung von lokaler Sicherungsstörung unterschieden. Tatsächliche verkäufliche Variante beim Katalogrestore geprüft. Review vor beiden Startpfaden; eingefrorene Androidquelle vor tatsächlichem Start erneut geprüft.
- [x] iOS-Bestätigungsansicht sinnvoll extrahiert (154/200), Cart-Root wieder 1657/1800 statt Limitanhebung. Bestehende Skydown-Tokens/ruhige Finanzflächen/native Controls, keine neue Motion-Runtime. 18 gezielte DE-/EN-Keys angeglichen.
- [x] Lokal: Swift Store/Recovery 275 Assertions, Return/Parser 53 inklusive 17 gepaarter Vektoren je Status; bestehende Commerce-Regressionsprüfungen grün. Android 28 Tests in sechs Klassen ohne Fehler/Skips. Beide nativen Kompilierungen, 70 Quellguards, Ressourcensyntax und Diffprüfung grün. [Nachweise und Abnahmegrenzen](design/skydown-cart-checkout-return-2026-11-04.md).
- [ ] Releasepunkt: direkter Nicht-Hosted-Bestellpfad noch ohne durchgängige persistente Request-/Backend-Idempotenz; Timeout/Retry kann doppelte Anfragen erzeugen. Vor Release separat absichern oder bewusst deaktivieren. Kein Fake-Provider-/Geräte-/Voll-ViewModel-E2E-Nachweis; iOS-Live-/Android-Snapshotreview und Restorepreisquellen weiter unterschiedlich.
- [x] Ausschließlich lokal Yotta/main, HEAD `4e619d36`, uncommittet. Keine Installation, Commit/Push, Cloud-/Rules-/Storeänderung, echten Konten/Zahlungen oder bezahlte Aktivierung. Keine Release-/Fehlerfrei-/ganze-App-1:1-Freigabe.

## Shop → Produkt → Variante: Auswahl- und Quellenparität — lokal 04.11.2026

- [x] Gepaarte SDK-freie Optionsregeln mit tatsächlichen Varianten, kanonischer Label-Retention und verfügbarkeitsneutraler Vorschau. Keine Ersatzfarbe bei Aktualisierung; weiterhin passende Größe/Menge behalten, erste iOS-Auswahl nicht mehr durch nil-ID-Gleichheit übersprungen.
- [x] Aktuelles eindeutiges sichtbares Produkt statt Öffnungssnapshot auf beiden Seiten. Entfernt/mehrdeutig/versteckt erhält erklärende Rückwegkarte statt alten Preis oder Android-Auto-Dismiss. Tatsächliche Produktquelle/Sichtbarkeit und Anmeldeepoch vor Addition und Erfolgsfeedback; vorhandene Speicherautorität bleibt.
- [x] Gleiche-Farbe-/Exact-Size-Bildpriorität, HTTPS ohne Zugangsdaten, Dedupe/maximal acht Bilder und ausdrücklicher generischer Fallback. Vorhandene Skydown-Bühne, Auswahl-/Zoom-/endliche Feedbackbausteine wiederverwendet; kein neues Animationspaket oder künstliches 3D-Produkt.
- [x] KMP lehnt wie iOS globale leere/doppelte Varianten-IDs ab. Preis-/Währungswechsel bei bestehender gleicher Warenkorbvariante blockiert statt stiller Neuberechnung oder altem Mergepreis; klare Nachricht/Warenkorbweg. Mengenbereich und endliche Multiplikation inklusive Merge abgesichert.
- [x] 39 gemeinsame Fixturefälle, Swift 192 Assertions; bestehende tatsächliche Swift-Resume-Speicherregression grün. Android 28 Tests in 6 Klassen plus KMP 7 bestehende Resolver-/Auth-Hosttests ohne Fehler/Skips. Android Debug-/Release-Kotlin/Ressourcen und vollständiger unsigned iOS-Debugbuild erfolgreich. Alle 69 Quellguards, Apple-Ressourcensyntax und Diffprüfung grün. [Nachweise und verbleibende Grenzen](design/skydown-shop-product-selection-2026-11-04.md).
- [ ] Native Darstellung/Scroll/Zoom/Sheets/Accessibility, Prozesswiederherstellung, echte Anbieter/Käufe und Energie separat. Keine gesamte App als 1:1 oder fehlerfrei abgenommen, kein neuer Gesamt-Detekt-Nachweis. Weitere Screenpässe bleiben im Gesamtplan offen.
- [x] Nur lokal Yotta/main, HEAD `4e619d36`, uncommittet. Keine Installation, Commit/Push, Live-/Cloud-/Rules-/Storeänderung, echten Konten/Zahlungen oder bezahlte Aktivierung. Keine Katalogdaten, Bestellreferenzen oder bestehenden Warenkorbpreise zurückgesetzt.

## Künstlerkatalog: Songs-/Videoauswahl und echter Zustand — lokal 04.11.2026

- [x] Innere Künstlerkatalogstruktur beidseitig angeglichen: Songs/Videos, zunächst Songs, aktuelle Fokusarbeit, vier Songzeilen und +6/Weniger. Alte ungenutzte Künstler-Spotlight-/Top-Songkarten entfernt, bestehender Musik-Haupteinstieg bewusst unverändert.
- [x] Präsentationszustand oberhalb der ausgewählten Teilansicht: Suche, Format, Kategorie und Listenfenster bleiben bei Bereichswechsel erhalten. Stabile Seite plus Anmeldesitzung/Generation setzt neuen Kontext zurück; keine Cloud-/Neustart-/Mehrgeräte-Persistenz behauptet. Native schmale/große Schriftauswahl ohne unsichtbaren zweiten Playerbaum.
- [x] Tatsächlicher iOS-Tracksowner unterscheidet Anfang/unsettled, erfolgreich leer und Fehler. Stale/cancelled Antworten dürfen keine neue Anfrage abschließen. Android-Retry nutzt vorhandenen Ladevorgang mit Sofort-Busy statt neuer Datenquelle.
- [x] Aktuell geladene eindeutige Trackquelle vor Vorschau/Original/Videoübergabe; kein gelöschter Playbackcachetrack als Katalogfokus. Originalfokus nur validiertes HTTPS oder echte Spotify-Track-ID. Alte Sitzungsaktionen vor Medienwirkungen und iOS-Modalzuweisung abgewiesen; unabhängig gefundener Content-Guard-Unterschied behoben.
- [x] Genehmigte lokale Prüfungen: gemeinsame Workspace-Fixture mit 7 Szenarien/41 Übergängen und 295 Swift-Assertions; tatsächlicher iOS-ViewModel mit 6 Szenarien/32 Assertions; Präsentation/Fokus 31, aktueller Track/Handoff 51 und Previewregression 9 Szenarien/94 Übergänge/312 Assertions. Android 42/42 JVMtests in 5 Klassen ohne Fehler/Skips, Debug-/Release-Kotlin und Ressourcen grün. Vollständiger unsigned iOS-Debugbuild nach letztem Kontextfix erfolgreich. [Nachweise und Grenzen](design/skydown-artist-catalog-workspace-2026-11-04.md).
- [x] Alle 68 registrierten Quellguards, Apple-Ressourcensyntax und Diff-Whitespace grün. Verschobener Video-Content statt altem Wrapperbody geprüft; neuer Workspacevertrag mit gemeinsamen Fixtureinputs, DE-/EN-Schlüsseln und beidseitigen adaptiven Auswahlzweigen. Komponentenlimits gezielt ergänzt, bestehende Limits nicht erhöht. Begrenzter unabhängiger Quellenreview nach Content-Kontextkorrektur ohne weiteren konkreten P1/P2-Befund.
- [ ] Native Darstellung, Gesten/Sheets, SavedState-/Prozessneustart, VoiceOver/TalkBack, echte Provider, Framepacing und Energie separat; keine gesamte App als identisch/fertig abgenommen. Frühere gesamte Detektbefunde nicht erneut abgenommen; SDK-/AppIntents-Toolinghinweise nicht als behoben ausgegeben. Chat-Erststartlatenz weiterhin separat.
- [x] Ausschließlich lokal Yotta/main, HEAD `4e619d36`, uncommittet; keine Installation, Commit/Push, Cloud-/Rules-/Storeänderung, echten Streams/Konten/Zahlungen oder bezahlte Aktivierung. Keine neue Lottie-/Rive-Datei oder Abhängigkeit, kein erweitertes Release-/Exportrecht.

## Musik → Künstler → Studio → Video: selbstsprechender Medienpass — lokal 04.11.2026

- [x] Gewählter Künstler bleibt neben tatsächlichen Song-/Kollabo-Credits sichtbar; Künstlerwahl erklärt ihren Zweck. Play/Pause/Retry bleiben große Aktionssymbole, tatsächliche Aktivität läuft über vorhandene feste Präsentationspolicy statt Spinner über winziger Pause.
- [x] Responsive Künstleridentität und endliche Lichtakzente; sichtbarer nativer „Songs & Videos entdecken“-Button beidseitig. Androids versteckter Identitätstap entfernt, iOS-Scrollziel am tatsächlichen Werkbereich; keine neue Wiedergabe oder Katalogquelle.
- [x] Studio-Profilwahl adaptiv, Fotozone bei großer Schrift kompakter, Services erklären Details. Titel und gelieferter Preis getrennt lesbar; offene Details mit Lichtkante, keine Buchungs-/Zahlungsbehauptung.
- [x] Angeglichene Kategorieauswahl mit Video-Weltfarbe, lesbaren Namen und Auswahlmarke; geladene Zahlen von Treffern getrennt. Reales Filtern und erneute aktuelle Kategorie öffnen Ergebnisliste, erhalten Film/Player. Fehlende gespeicherte Filter nicht als „Alle“ etikettiert; aktiver Songpicker auch ohne Optionsliste gezielt rücksetzbar.
- [x] Focused native CategoryChoice-/CatalogSummary-/StudioServiceRow-Leaves und Budgets ergänzt. DE-/EN-Anweisungen angeglichen; bestehende Provider-/Alias-/Positions-/Rückkehr-/Konto- und Entwurfsverträge behalten. [Paketnachweis](design/skydown-media-discovery-direction-2026-11-04.md), [Screenplan](design/skydown-screen-direction-2026-11-04.md).
- [x] Vollständiger unsigned iOS-Debugbuild nach letzter Korrektur erfolgreich. Android Debug-/Release-Kotlin, beide Ressourcen und Unit-Testquellen offline kompiliert; keine Testausführung. Alle 67 Quellguards, Apple-Ressourcensyntax und `git diff --check` grün. SSD-Belege `IDE/CI-2026-11-04/media-self-explanatory/`.
- [ ] Native Gesten/Schrift/Scroll/Keyboard/VoiceOver/TalkBack/Provider/Framepacing/Energie separat. Innere Künstlerkatalogkomposition noch unterschiedlich; keine gesamte App als visuell 1:1 abgenommen. Gesamt-Detekt mit zuletzt 28 bestehenden Befunden nicht erneut ausgeführt; SDK-XML-/AppIntents-Hinweise weiterhin sichtbar.
- [x] Ausschließlich lokal Yotta/main, HEAD `4e619d36`, uncommittet. Keine Installation, Commit/Push, Live-/Cloud-/Rules-/Storeänderung, echten Streams/Konten/Modell-/Zahlungsaufrufe oder bezahlte Aktivierung. Rive unverändert Debug-Home-Pilot, keine Release-/Exportfreigabe.

## Selbstsprechende Skydown-Welt: Start und gemeinsamer Gestaltungsvertrag — lokal 04.11.2026

- [x] Erneute Primärquellenrecherche und tatsächliche Screeninventur in einem [20-Gruppen-Plan](design/skydown-screen-direction-2026-11-04.md) zusammengeführt. Jede Gruppe hat einen weiteren Abnahmevertrag; nicht als gesamte App fertig oder 1:1 abgenommen bezeichnet.
- [x] OS-Startfläche Hell/Dunkel auf beiden Seiten abgestimmt, ohne zusätzliche Activity oder Wartebedingung. App-Einstieg mit kompakteren beschrifteten Zielen; Intro optional, fehlende lokale Datei mit Hinweis. Unterbrechung führt sicher zum Einstieg statt eingefrorener Szene/Auto-Resume.
- [x] Home-Ziele und Capture-Aktionen mit kurzen Zweckbeschreibungen, verständlicher Navigation-/Erstellen-Unterscheidung und schmaler/großer Textdarstellung ohne Schrumpfen/Abschneiden. Neue fokussierte native Leaves mit bestehenden Tokens und Callbacks.
- [x] Acht Bereichssymbole ergänzen lesbare Überschriften; editorialer einmaliger Horizon-Lottie-Auftritt, Workspace-Licht bleibt statisch. Bestehende Reduce-Motion-/Low-Power-/Sichtbarkeitsgates unverändert; kein erfundener Ladefortschritt oder Erfolg.
- [x] Neun Ownerbereichstitel/-erklärungen DE/EN beidseitig abgestimmt; stabile gespeicherte iOS-Rohwerte/Android-Routen unverändert. KI-Modi verständlicher beschriftet, keine Ausführungs-/Budget-/Rechteänderung.
- [x] Vollständiger unsigned iOS-Debugbuild erfolgreich; Android Debug-/Release-Kotlin, Ressourcen und Unit-Testquellen kompiliert. Funktionale Tests nicht ausgeführt. Neuer statischer Weltvertrag, bestehende Quellguards, Ressourcensyntax und Whitespaceprüfung geprüft. Nachweise auf SSD unter `IDE/CI-2026-11-04/self-explanatory-world/`.
- [ ] Gesamt-Detekt nicht grün: 28 bestehende Befunde in Künstler-/KI-Titelpfaden und Testimports; keine Suppression/Limiterhöhung vorgenommen. Anfangsversuch ohne SDK-Umgebung gescheitert, mit dokumentiertem vorhandenen SDK offline erfolgreich kompiliert. Keine neu installierte Toolchain.
- [ ] Native Darstellung, Touch/Keyboard, VoiceOver/TalkBack, OS-Unterbrechungen und Energie/Framepacing separat; weitere Screen-Detailpässe gemäß Plan. Chat-Erststartlatenz weiterhin separat zu messen, nicht durch eine Animation behoben.
- [x] Nur lokal Yotta/main, HEAD `4e619d36`, uncommittet. Keine Installation, Commit/Push, Live-/Rules-/Server-/Storeänderung oder bezahlte Aktivierung. Rive bleibt Debug-Pilot; kein Release-/Export-/Nullkostenversprechen.

## Separat beauftragte Nash-Installation — 04.11.2026

- [x] Aktuellen lokalen main-Stand 1.0.7 (10059) gerätebezogen signiert gebaut; strenge tiefe Signaturprüfung und `devicectl`-Installation von `com.skydown.ios` auf iPhone von Yang D. Nash erfolgreich. [Installationsbeleg](yang-iphone-installation-2026-10-16.md).
- [x] Keine Deinstallation/Datenrücksetzung oder Appstart, kein Commit/Push und keine Live-/Rules-/Storeveröffentlichung. Die untenstehenden „ohne Installation“-Angaben beschreiben die ursprünglichen lokalen Umsetzungspakete; diese spätere ausdrückliche Installation ersetzt keine Geräteabnahme.

## Musik/Video: Hintergrund und Audiofokus — lokal 04.11.2026

- [x] iOS gemeinsamer Vordergrundgrant mit nativem Inaktiv-/Hintergrundsignal und Scene/Application-AND+State-Veto; Entzug vor Pause, keine eigene Play-Aktion bei Rückkehr, veraltete/reentrante Aktivierungen begrenzt. Android RESUMED/ON_PAUSE mit direkter Ereigniszustellung statt nur UI-StateFlow.
- [x] Musik-/native Fokuslistener prüfen Versuch/Quelle/Livezustand und pausieren vor bzw. nach sicherer Positionsmeldung selbst. Alte Seek-/KVO-/Fokus-/Fehlerereignisse und entsorgte Player greifen keinen neuen Versuch an. AVKit-Direktsteuerung und ausstehender Restore folgen dem nativen Owner.
- [x] Hörbare Home-, Katalog-/Reel-/Original-, explizite Künstler-, Agent-Audio/-Video- und Intro-Wege erfasst. Home behält Position statt Reset0; Agentmedien sind kontogebunden; Intro/initiales Erscheinen einmalig, Wiederkehr kein neuer Start. Stumme Ambientvideos getrennt, keine neuen Cloud- oder Paketpfade.
- [x] Android Debug-/Release-Kotlin und 111/111 JVMtests in 22 Klassen grün. Vollständiger unsigned iOS-Debugbuild erfolgreich; Swift-Lifecycle36, Video62, Audio23, Home9, Agent13 und Intro17 Assertions, YouTube135/30/JS339 Regressionen bestanden. 65 Quellguards/Ressourcensyntax und Diffprüfung sauber; [Nachweise](design/skydown-media-background-focus-2026-11-04.md).
- [ ] Echte Telefon-/Bluetooth-/Kopfhörer-/OS-/AVKit-/Media3-/WebView-Zustellung, vollständige SavedState-/Mehrfenster-/Geräte-/Performanceabnahme separat; keine gesamte App als1:1/releasefertig erklärt. Kein garantierter Prozess-/Mehrgeräte-Restore.
- [x] Nur lokal Yotta/main, uncommittet; keine Installation, Push, Live-/Rules-/Storeänderung oder bezahlte Aktivierung. Keine echten Streams, Fokusanforderungen, Konten, Nachrichten, Käufe oder Modelle im Test; Remote-CI ungeprüft.

## Android: native Videos und Reels übernehmen Medien — lokal 04.11.2026

- [x] Inline, Reel und direktes Originalvideo an den vorhandenen YouTube-/Musik-Arbiter gebunden. Neuer fokussierter Listener sichert vor Pause, übernimmt bereits Buffering-Absicht, aber keine pausierte/IDLE-/Fehlerauswahl. Globale Playerfactory und stumme Dekoration unverändert.
- [x] Konto-/Werk-/Quellkontext, getrennte Compose-Callbackzellen und geschlossene Handles begrenzen alte Ereignisse; ausstehende Pause verhindert Rückübernahme und Hidden-Schleifen. Sichtbarkeits-/Fokusrückkehr startet nichts. Eigene Account-Cleanup-Effekte auch für Home-Originalansichten, Play-/Pause-Anzeige aus aktuellen Fakten statt alten Callbacks.
- [x] Quellposition synchron vor neuer Checkpoint-Lease capturen; Inline → Reel → Original → Rückkehr, Video ↔ Musik und Video ↔ YouTube lokal geprüft. Zehn neue tatsächliche Listener- und fünf neue Speicherintegrationstests, keine echten Player/Streams.
- [x] Android Debug-/Release-Kotlin und 85/85 JVMtests in 19 Klassen erfolgreich, keine Fehler/Skips. Unveränderter iOS-Referenzmanager35 und Activity/Koordinator135 Assertions erneut grün; alle 65 Quellguards/Ressourcensyntax und Diffprüfung bestanden. [Paketnachweis und Grenzen](design/skydown-native-media-takeover-2026-11-04.md).
- [ ] Echte Media3-/Compose-/OS-Fokus-/Decoder-/Seek-/Gesten-/Performance-/Geräteabnahme separat. Generische fremde Browserinhalte nicht automatisch vollständig erfasst; keine ganze App als 1:1/releasefertig abgenommen.
- [x] Nur lokal Yotta/main, uncommittet; keine Installation, Push, Live-/Rules-/Storeänderung, neuen Cloudoperationen, Pakete oder bezahlten Aktivierungen. iOS-Produktionscode unverändert, kein neuer iOS-Appbuild in diesem Android-Paket.

## YouTube: Medienübernahme und späte Ereignisse — lokal 04.11.2026

- [x] Fremdclip-Rückkehr ohne erneutes Play bewahrt den ursprünglichen Checkpoint; Duplicate Ready verändert laufende Wiedergabe nicht. Gemeinsamer JS-Pause-Intent unterdrückt Playing/Buffering/Timer bis zur tatsächlich beobachteten Pause, einschließlich synchroner Rückrufe.
- [x] SDK-freie Activity auf beiden Plattformen: Playing-Kanten statt Besitzübernahme bei jeder Zeitprobe, korrelierte Pause-Barriere und begrenzter manueller Erholungsweg. Android YouTube und Musik-Preview teilen einen fokussierten Arbiter; globale Factory/native Videos unverändert.
- [x] iOS-Navigation/Origin-Prüfung an den tatsächlichen WKNavigation-Versuch gebunden; alte Fehler, Reports und Inline-Reloads konto-/lease-/versuchsfest. Vor JS gesetzte Unsichtbarkeit/Pause beim sicheren Handshake nachholen. Bestehende Coordinatorgrenze 250 Zeilen erhalten.
- [x] iOS unsigned Debugbuild und Android Debug-/Release-Kotlin + Assetmerge grün. 70/70 gezielte JVMtests in 17 Klassen, Swift-Activity135/Checkpoint231/Document44/nativeVideo35/nativeNavigation30 und JS339 Assertions erfolgreich. Sechs gemeinsame neue Szenarien/36 Übergänge; alle 65 Quellguards, Ressourcensyntax und gebaute Assetidentität bestätigt. [Details und weitere Nachweise](design/skydown-youtube-media-lifecycle-2026-11-04.md).
- [ ] Echte WK-/WebView-/Provider-/Audiofocus-/Gesten-/Accessibility-/Performanceabnahme separat; Android native Video/Reel/Original-Scopes nicht zusätzlich an neuen Arbiter angeschlossen. Keine vollständige Cross-Player-/App-1:1-Freigabe.
- [x] Nur lokal Yotta/main, keine Installation, Commit/Push, Cloud-/Rules-/Storeänderung oder neue Abhängigkeit/bezahlte Aktivierung. Keine Firebase-Positionswrites.

## YouTube-Player: Schließen und Wiederöffnen — lokal 04.11.2026

- [x] Offizielle IFrame-Zeitabfrage und stilles Cueing; höchstens zwölf kontogebundene Video-ID-Checkpoints im RAM, kein Play beim Wiederöffnen. Ready/Startup-Pause/Fehler löschen keinen Stand; tatsächliches Ende speichert Neustart0. Fremde Clips überschreiben nie die ursprüngliche Zeit.
- [x] Gemeinsame Sheets und erkannte YouTube-Inline-/Home-/Video-Flächen verwenden den dedizierten Host; Fremdanbieter bleiben ohne neue Bridge. Native Origin/Mainframe/View/Token/Sequenz, atomare Accountlebensdauer, strikter Decoder, schwacher WK-Handler und sicherer Android-WebMessageListener statt JavascriptInterface.
- [x] Capture/Pause vor Close/Reload/externen Aktionen mit 300-ms-Abbruchweg; Teardown/Swipe behält letzte bestätigte Probe statt erfundenem0. Spätes Close an ursprüngliche Lease gebunden, alte Konto-/Reload-Antworten entwertet. Hidden/Foreground ohne Play, Renderer-/Unsupportedfehler sichtbar und manuell behebbar.
- [x] YouTube-Endcards/Related-Clips bedienbar, tracked=false schreibt keine fremde Zeit. Nutzeraktivierte HTTPS-Links verlassen die privilegierte Ansicht; kein fremder Zielinhalt erhält Bridge-Zugriff. Nonce/JSON abgesichert, keine Stream-Extraktion.
- [x] iOS unsigned Debugbuild, Android Debug-/Release-Kotlin + Assetmerge erfolgreich. 86/86 JVMtests in 19 Klassen, gemeinsame acht Szenarien/110 Übergänge, Swift231/JS183/Dokument44 Assertions grün. Alle 65 Quellguards, Ressourcensyntax, gebaute Assetchecks und Diffprüfung bestanden; [Nachweise](design/skydown-youtube-resume-2026-11-04.md).
- [ ] Reale WK-/WebView-/Origin/Referer/CSP-/YouTube-/Ads-/Region-/Keyframe-/Gesten-/Accessibility-/Performanceabnahme separat. Kein framegenauer Schlusszeitpunkt, App-Neustart-/Mehrgeräte-Restore oder ganze App als 1:1 behauptet.
- [x] Nur lokal Yotta/main; kein Commit/Push, Installation, Server-/Rules-/Storeänderung. Keine Firebase-Positionswrites oder bezahlte Aktivierung. Nur offizielle AndroidX-WebKit1.18.0-Buildabhängigkeit von Google Maven ergänzt; finale Prüfung wieder offline.

## Songs ↔ Videos: eigene Position und Quellenübergabe — lokal 04.11.2026

- [x] Previewposition getrennt vom flüchtigen Playerwert halten; required retains-Port vor Resume. Fehlgeschlagen bleibt bei Video-/Hintergrundwechsel fehlgeschlagen, gleiches Werk rekonstruiert erst bei Play seinen gesicherten Stand. Metadatenrefresh aktualisiert das DTO ohne Quellenreset; andere Quelle/Provider/Konto startet nicht mit alter Zeit.
- [x] Swift-Nativetransport aus Videoroot extrahiert; Inline/Reel/kataloggebundene Originalansicht borgen denselben aktuellen Owner. Ein Checkpoint, ausstehender Seek-Zielwert und Item-/Versuchtickets schützen alte Seek-/Fehler-/End-/Schließen-Antworten. Android natives Werk/URL/Epoch/Token, Capture vor Release, keine konkurrierende Root-Übernahme während des Covers.
- [x] Native Unterbrechung/Ausgabeverlust pausiert, Fokus-/Vordergrundrückkehr spielt nicht automatisch. Android nur drei berührte Scopes statt globaler Factoryänderung; Silent-Player unverändert. Quellenwechsel/Ende/Entfernung klar von unsicherem Laden getrennt.
- [x] Related-Aktionen an aktuellen Quellsong und Clip-ID/URL gebunden, frischer Titel statt altem Zeilenlabel. Auch eingefrorene Reel-/Inline-Aktionen prüfen die tatsächliche aktuelle Quelle/Rechte vor Mutation oder Play. Kein Ersatzsong/-video und kein Pause bei abgewiesenem Alt-Tap.
- [x] Vollständiger unsigned iOS-Debugbuild und Android Debug-/Release-Kotlin grün. 74/74 JVMtests in 14 Klassen; gemeinsame neun Szenarien/94 Übergänge, Swift 312 Sessionassertions, 44 Policy-/Linkassertions und 35 Assertions des echten Managers mit Speicher-Playern. Vorherige Rückweg-/Sessionregressionen, alle 64 Quellguards, Ressourcensyntax und Diffprüfung erfolgreich; [Nachweise und Grenzen](design/skydown-song-video-handoff-2026-11-04.md).
- [ ] YouTube-Wiederaufnahme inzwischen im Folgepaket oben implementiert/lokal geprüft; echte SDK-/Provider-/Geräteabnahme bleibt offen. Positionen externer Apps und unbestätigte Schlussmillisekunden nicht zugesichert. Keine vollständige App-Parität/Detekt-/Remote-CI-Freigabe.
- [x] Nur lokal auf Yotta/main, keine Installation, Commit/Push, Live-/Rules-/Storeänderung oder bezahlte Aktivierung. Keine Firebase-Positionswrites oder neuen Poller; bestehende Provider-/Medienzugriffe bleiben kostenrelevant.

## Videosuche, Künstler und Songs: erhaltene Rückwege — lokal 04.11.2026

- [x] Tatsächliche Video-Credits beidseitig über eindeutige aktuelle Seiten-ID öffnen; gleiche Namen mit Originalcredit unterscheiden, unbekannte/mehrdeutige Credits ohne falsche Ersatznavigation. Artistansicht über bestehendem Browser statt neuem globalem Tab.
- [x] Suchtext, Filter, Ergebnisfenster und Quellvideo erhalten; Kontokontext/alte Close-/Retry-Antworten begrenzen. iOS-Pending-Dismiss separat, Reset ohne wartenden UIKit-Callback. Vorhandene Editor-Verlassen-Abfrage bleibt zuständig.
- [x] Öffnen/Rückkehr pausiert ohne Auto-Play. Eng begrenzte Artist-Previewfreigabe statt breiter Root-Allowlist; neuer Artist-Film nur nach Play, beidseitig nicht stumm/einmalig. Katalogauswahl an ID statt Anzeigename, Twin-Ziele getrennt.
- [x] Öffentlichen abspielbaren Videostand als Snapshot teilen; kein zweiter Default-Videodienst/Listener im neuen Artist-Einstieg. Retry am bestehenden Quellenbesitzer. Keine neuen Backend-/Schema-/Rules-/Modellpfade.
- [x] Vollständiger unsigned iOS-Debugbuild, Android Debug-/Release-Kotlin, 53/53 gezielte JVMfälle in neun Klassen, Swift-Produktionspolicies mit gemeinsamer 43-Übergang-/fünf-Gate-Fixture und echte Swift-Previewsession mit 23 Assertions erfolgreich. Katalog-/Rename-/Suchregressionen, alle 63 Quellguards, Ressourcensyntax und Diffprüfung grün; [Paketnachweis](design/skydown-media-return-paths-2026-11-04.md).
- [ ] Native Back-/Sheet-/Gesten-/IME-/Accessibility-/Playback-/Performanceabnahme separat; kein Erhalt der alten nativen Playerposition über jeden ausdrücklichen Medienwechsel garantiert. Keine vollständige App-Parität/Remote-CI/Detekt-Freigabe.
- [x] Nur lokal auf Yotta/main, keine Installation, Commit/Push oder Liveänderung. Kein neuer bezahlter Dienst; vorhandene Artist-Song-/Provider-/Bildzugriffe sind kein Nullkostenversprechen.

## Globale Videosuche mit erhaltenen Künstlernamen — lokal 04.11.2026

- [x] Gepaarter lokaler Aliasindex: ursprüngliche/zwischenzeitliche/aktuelle Namen nur über eindeutige Credits erweitern. Rohtext und ausdrückliche Credits getrennt; keine willkürliche Attribution bei gleichem Namen.
- [x] Stabile Künstlerauswahl mit aktuellem Label, deduplizierten Seitenoptionen und erhaltener fehlender Auswahl statt falschem „Alle“. Alle Such-/Filterdimensionen UND; Unicode-Trennzeichen/Interpunktion gepaart.
- [x] Bestehende öffentliche Artistbeobachtung wiederverwenden, sichere Aliasse pro Snapshot vorberechnen; Swift-Inlineeditor gegen Registryrefresh geschützt. Query/Filmauswahl/Player unverändert, Pagination nur begrenzt.
- [x] Vollständiger unsigned iOS-Debugbuild, Android Debug-/Release-Kotlin, 15/15 gezielte JUnitfälle, beidseitig dieselben neun Szenarien/45 Such-/zwölf Auswahlfälle und Swift-Snapshot-/Katalogregressionen erfolgreich. Alle62 Quellguards, Apple-Ressourcensyntax und Diffprüfung bestanden; [Nachweise](design/skydown-global-video-alias-search-2026-11-04.md). Kein vollständiger Detekt-/Remote-CI-Erfolg behauptet.
- [ ] Geräte-/Picker-/Gesten-/IME-/Accessibility-/Performanceabnahme und reale Providerverfügbarkeit bleiben separat. Ganze App nicht als vollständig 1:1 abgenommen.
- [x] Nur lokal auf Yotta/main, keine Installation, Commit/Push, Live-/Rules-/Cloud-/Storeänderung oder bezahlte Aktivierung. Keine neuen Abfragen/Provideraufrufe; gemeinsame Testfixture als Gradle-Testinput erfasst.

## Künstlernamen und erhaltene Medienidentität — lokal 04.11.2026

- [x] Neuer Renamepfad behält tatsächliche Dokument-ID/rohen Slug. Begrenzte öffentliche `catalogArtistNames`-History trennt neuen Anzeigenamen von bisherigen Credits und ursprünglichem Providerlookup; keine Massenumschreibung von Songs/Videos/Release-/Provider-IDs.
- [x] Native Resolver/Kataloge werden mit History verdrahtet: echte Seiten statt alter Seedduplikate, eindeutige Creditauflösung statt erster Namensähnlichkeit. Rohstand-CAS, Kontokontext und Entwurfssicherung bleiben bestehen.
- [x] Lokale optionale Schema-/Ruleserweiterung vorbereitet: Ownerhistory append-only, zugewiesene Editoren können sie nicht hinzufügen/entfernen/ändern. Kein produktiver Rulesrollout; erste Verwendung des neuen Felds braucht später passende Rules und Appauslieferung.
- [x] Vollständiger unsigned iOS-Debugbuild, Android Debug-/Release-Kotlin, 36/36 gezielte JVMtests, Swift-Identitäts-/Driver-/Medien-/Katalogregressionen, 7/7 lokale Nodefälle, 5/5 dedizierte Firestore-Emulatorfälle und alle61 Quellguards bestanden. [Paketnachweis](design/skydown-artist-rename-links-2026-11-04.md) enthält Protokolle und Grenzen, kein vollständiges Detekt/Remote-CI behauptet.
- [ ] Native/Provider-/Mehrgeräteabnahme, globale Video-Alias-Volltextsuche und Reparatur bereits früher verlorener Zuordnungen ohne belegten Ursprungsnamen bleiben getrennt offen. Veröffentlichtes Verhalten braucht später passende Rules und native Auslieferung.
- [x] Ausschließlich lokal auf Yotta/main; keine Installation, Commit/Push, Liveänderung, echte Daten-/Provider-/Modellabfrage oder bezahlte Aktivierung. Zusätzlicher begrenzter Kollisionsread und SDK-Retries sind keine Eurodeckelgarantie.

## Künstler-Schreibwege und Bestellprotokolle — lokal 04.11.2026

- [x] Künstler anlegen/speichern/entfernen mit erfasstem Ursprungskontext, bestätigten asynchronen Ergebnissen und klarer gegenseitiger Save/Delete-Sperre. Benannte native Entfernung bestätigt nur den gespeicherten Seitenstand; Defaultprofil-/Medien-/Kontogrenze erklärt. Receipt- und spätere Snapshotversion verhindern, dass ein altes Ergebnis eine neu geladene Seite sperrt.
- [x] Beide Artist-Reader erhalten echte Dokument-IDs, ephemere Fullraw-Baselines und Timestamp-Nanosekunden. Fokussierte Mutationdriver/Firestoreadapter für gemeinsame CAS-Transaktion von Quelle/Ziel/NICMA-Spiegel: Create-if-absent, Konflikt statt Zielüberschreiben, compare-before-delete, konvergentes No-write. Keine neuen Schemafelder, Rules oder Cloudfunktionen.
- [x] Bestellpflege beidseitig: Primaryack gibt UI frei; Historie/Zustellprotokoll unabhängig und separat aktualisierbar ohne Draft-/Revisionsersatz. Anfrage-/Revisions-/Konto-Fences vor alter Denial-Auswertung und im `finally`; aktuelle Denials invalidieren weiterhin. Unbestätigter Write verlangt Reload, keine automatische Nachbestellung/Wiederholung.
- [x] Swift-Produktionsstore/-Driver/-Lease/Typed-Encoder und UIpolicies mit Speicherports/Auth-Shim bestanden. Android38/38 gezielte JVM-Fälle in sieben Klassen ohne Fehler/Skips, Debug-/Release-Kotlin und vollständiger unsigned iOS-Debugbuild erfolgreich. Alle61 lokale Quellguards, Apple-Ressourcensyntax und Diffprüfung bestanden. [Gesamtmatrix/Nachweise](design/SKYDOWN_WHOLE_APP_DELIVERY_2026-11-01.md) aktualisiert.
- [x] Keine bestehenden Limits erhöht; neue fokussierte Modulgrenzen und gezielter Mutationsguard. Settingsroots5676/5700 und5919/5945 bleiben Legacyarbeit. Kein vollständiges Detekt/Remote-CI als grün ausgegeben.
- [ ] Native Gesten/IME/Alerts/Accessibility und echte SDK-/Rules-/Mehrgeräteabnahme separat. Song-/Video-/Creditreferenzen bei Umbenennen, permanente Entfernung kanonischer Seedprofile, Legacy-Zeitfelder und Unicode-Namenseinheit bleiben eigene Pakete; keine volle1:1-/Gesamtfertigfreigabe.
- [x] Nur lokal auf Yotta/main. Kein Commit/Push, Installation, Live-/Store-/Rulesänderung, echter Datensatzwrite oder bezahlte Aktivierung. Zusätzliche Transaktions-/manuelle Prüfreads und SDK-Retries im späteren Betrieb transparent benannt, kein garantierter Eurodeckel.

## Arbeitsräume und Owner-Rückwege — lokal 04.11.2026

- [x] Mitteilungsstore/-ViewModel und Zielrouten an Account/Epoch/Generation gebunden. Lesestatusfehler lässt ein autorisiertes Ziel nach sichtbarem Hinweis einmalig öffnen; kein falsches Read. Android-Filter/Kategorien bleiben beim Zielrückweg, konkrete Start-Event-ID wird nicht wieder geöffnet. Rückkehrzustand nur in aktueller UID/Epoch; Dispose/Logout leert Private State.
- [x] Artist-Metadaten: Dirty-Felder bei Refresh erhalten, saubere Felder einzeln nachführen; awaited Save mit synchronem Pending, erfasstem Ursprungskontext und unbestätigter Fehlerrückmeldung. Stabile View-ID statt wechselnder Editorliste. Fokussierte Policies/Saveable-Leaf; Settingswurzeln5699/5919 unter bestehenden5700/5945. Neuanlage und Cloudtitel-WIP nicht verändert.
- [x] Bestellpflege: iOS-Initialload nicht auf Wiedererscheinen/Draftloss wiederholt; explizites Neu laden bleibt. Android-Verwerfen einmalig an aktuelle Bestellung/Editor-Epoch gebunden, kein nil-Doppeltap-Fallthrough; dauerhafter Schließen-Knopf und IME-Abschluss. Keine Finanz-/Status-/Serveränderung.
- [x] Studio-Anfrage: Workspaceauftakt, Pflichtfeld-/Readinesshinweise und optionaler Fehler-Surface-Slot im Swift-Premiuminput; native Tastaturführung/Android-IME-Abstand. Gleiches vorhandenes Server-E-Mail-Muster inklusive expliziter Whitespace-Menge. Aktuelle Android-Cancellation gibt Busy frei, erhält Eingaben und erzeugt weder Erfolg noch automatischen Retry.
- [x] Fünf gezielte Swift-Prüfgruppen mit Produktionspolicy/-Store und Speicheradaptern bestanden. Android30/30 Fälle in fünf ausgewählten Klassen ohne Fehler/Skips, Debug-/Release-Kotlin und vollständiger unsigned iOS-Debugbuild erfolgreich. Alle60 Quellguards, Apple-Ressourcensyntax und Diffprüfung bestanden. [Gesamtmatrix/Belege](design/SKYDOWN_WHOLE_APP_DELIVERY_2026-11-01.md) ergänzt; keine vollständige Detekt-/Remote-CI-Aussage.
- [ ] Native Geometrie/Alert/Sheet/Return/Keyboard/Accessibility/Rendering weiter offen. Bestehende Rename-/Delete-/Mehrgeräte-/Unicode-Namensgrenzen und Androids historien-/zustellstatusbezogener Refresh ohne Draftverlust bleiben gesondert. Keine ganze App als1:1 fertig abgenommen.
- [x] Nur lokal auf Yotta/main; kein Commit/Push, Installation, Server-/Rules-/Storeänderung oder bezahlte Aktivierung. Keine echten Accounts, Nachrichten, Käufe oder Modellaufrufe.

## Zusammenhängende Übergänge und Auswahl — lokal 04.11.2026

- [x] Globale Szenen-/Routenanimationen aus den großen Swift-/Androidwurzeln extrahiert. Swift mit strukturiertem Task und Revisionsticket statt verspäteter unstrukturierter Einblendung; Android-Pop schließt die aktuelle Unteransicht statt den Elternkontext neu zu präsentieren. Reduzierte Bewegung ohne Fade/Slide im neuen Navigationspfad. Auswahl, Backstack und Entwürfe nicht durch Dekor neu erstellt.
- [x] Filmwahl beidseitig auch erneut antippbar und mit Haptik nur bei neuer Auswahl; Android pausiert den gleichen Film nicht. Metadaten/aufklappbare Notizen unter den Player verlegt, Steuerelemente nicht mehr mit Text überlagert. Bestehende Auswahl-/Filter-/Playerautorität erhalten.
- [x] Android-Merchaktion aus dem Scrollende in einen festen Value-only-Footer verlegt; beide Plattformen jetzt mit begrenztem, separat scrollbar gehaltenem Kaufbereich. Tatsächliche Auswahl/Menge/Stückpreis/Summe und Sperrgrund; unbekannte Variante ohne konkreten Ersatzpreis. Kein neuer Kauf-/Zahlungsweg, keine Preis-/Bestandsänderung.
- [x] Supportfelder erklären Pflicht/UTF-16-Überlänge und nächste Eingabe, Close löst Tastaturfokus, Entwurfshinweis korrekt auf Übersicht begrenzt. Android-Profilfelder während eigenem Speichern wie iOS gesperrt. Neue Komponentenlimits ohne Erhöhung bestehender Ratchets; [zentrale Dokumentation](design/SKYDOWN_WHOLE_APP_DELIVERY_2026-11-01.md) ergänzt.
- [x] Gezielte Swift-Produktionspolicy-/Medien-/Katalog-/Support-Speicherprüfungen bestanden; Android 54/54 ausgewählte JVM-Fälle in acht Klassen ohne Fehler/Skips, Debug-/Release-Kotlin erfolgreich. Nur simulierte Daten, keine echten Konten, Nachrichten, Käufe oder Serverzugriffe.
- [x] Finaler vollständiger unsigned iOS-Debugbuild sowie alle 60 Quellguards, Apple-Ressourcensyntax und Diffprüfung nach letzter Viewportänderung bestanden; Nachweise `IDE/CI-2026-11-04/connected-transitions`. Bestehender AppIntents-Metadatenhinweis nicht blockierend; kein vollständiger Detekt-/Remote-CI-Erfolg behauptet.
- [ ] Native Geometrie/Gesten/Accessibility/Keyboard/Frame-/Providerabnahme bleiben getrennt offen; keine vollständige 1:1-Fertigfreigabe.
- [x] Ausschließlich lokal auf Yotta/main. Kein Commit/Push, Installation, Store-/Server-/Rules-Rollout oder bezahlte Aktivierung. Vorhandener Cloudtitel-WIP und reale Kosten-/Briefingquelle nicht als erledigt erklärt.

## Appweiter Zusammenhang: Medien, Pieces, Werkzeuge und Betrieb — 04.11.2026

- [x] [Zentrale Gesamtmatrix aktualisiert](design/SKYDOWN_WHOLE_APP_DELIVERY_2026-11-01.md): acht Produktpakete einschließlich unverändertem akzeptierten Home/Rive, tatsächlicher Änderungen, Nutzer-/Entwickler-/Ownerperspektive und offener Abnahmen. Keine weitere reine Chat-/Motion-Fertigmeldung als Gesamtabschluss.
- [x] Gemeinsame Editorial-/Workspace-Rollen mit vier neuen gepaarten Layout-/Typografietokens; Defaulteditorial bleibt. Workspaceheader, Settingskonto, verwaltetes Konto und Ownerübersicht nutzen kompakte Arbeitskontexte. Keine neue globale Effektlage, Schrift, Daueranimation oder API.
- [x] Musik/Video/Studio in sechs öffentlichen Präsentationsdateien angeglichen: Artistcredit erhalten, externer Provider klar nachrangig, Film ohne Android-Betriebszähler, CMS erhalten, vollständige Studiobiografie gezielt aufklappbar. Shop in vier Dateien: unverfälschte Katalogbilder, eindeutiger Varianten-Einstieg, ruhige echte Name-/Preis-Hierarchie; Kauf-/Auswahl-/Zoomverträge unverändert.
- [x] Verständliche DE/EN-Settings-/Agent-Bezeichnungen, statussemantische statt übersetzungsabhängige Farbwahl, keine pauschale Memoryfrist, ehrliche Anbieter-/Aboanzeige. Android-Accountheader als Value-only-Leaf extrahiert, Settingsroot5906 unter5945; Utilitymaterial gezielt Quiet statt globalem Defaultwechsel.
- [x] Vollständiger unsigned iOS-Debugbuild, Android Debug-/Release-Kotlin und 60 Quellguards/Apple-Ressourcensyntax sowie Diffprüfung erfolgreich. Keine neuen funktionalen Suiten, Installation, Commit/Push oder Server-/Rules-/Storeänderung. Rive/Home und der vorherige Chatpass erhalten.
- [ ] Alle acht Reisen bleiben an nativer Sicht-/Interaktions-/Provider-/Kostenabnahme offen. Keine vollständige 1:1-/Fertigfreigabe. Android-Abostatus-Datenparität, weitere Sprachen, Bestell-/Billing-/Briefingaktualität, übrige Ownerpfade und bestehender Cloudtitel-WIP gesondert weiterführen.

## Nutzerchat: Ladepfad und vertraute Messengeroberfläche — 04.11.2026

- [x] iOS-Öffnungsreihenfolge korrigiert: kein reservierter Conversation-Scope ohne Nachrichtentoken. Initiale Nachrichten kommen beidseitig nur einmal über Live; explizites Aktualisieren/ältere Seiten bleiben erhalten. Gleicher Login verwendet lazy RAM-Arbeitsbereich über Haupt-/Benachrichtigungseinstieg, kein neues Netzwerkprefetching. [Bericht und Grenzen](design/skydown-chat-messenger-startup-2026-11-04.md).
- [x] UID plus Login-Epoch/Generation binden Besitz und Anzeige; synchrone iOS-Kontoereignisse, dauerhafte Stilllegung ersetzter Stores, geschützte Prepare-/Factory-Übergänge und chat-ID-gebundene Timeline/Suche. Android genau ein Child-ViewModelStore und getrennte Sichtbarkeitstoken statt wechselnder Routenmodelle.
- [x] Vertraute Messengerstruktur beidseitig: Gespräche/Suche zuerst, Info/Hilfe separat, kompakte Blasen mit Uhrzeit/echtem Serverhaken und Langdruckaktionen, schlanke Eingabe statt verschachteltem Panel/ständiger Hilfe. Gesunde Verbindung ohne Dauerbanner; Anfragen, Support, Verwaltung, Teilen und Datenschutz weiterhin erreichbar. Rive/Home bewusst unverändert.
- [x] Produktions-Swiftstore-/Workspace-Speichertests und 21/21 gezielte Android-JVM-Fälle bestanden; vollständiger unsigned iOS-Debugbuild, Android Debug-/Release-Kotlin sowie 60 Quellguards/Ressourcensyntax und Diffprüfung erfolgreich. Keine Installation, Commit/Push, Server-/Rules-/Storeänderung oder bezahlte Aktivierung dieses nachfolgenden Passes.
- [ ] Tatsächliche Geräte-Ladezeit, Native-Gesten/Keyboard/Accessibility/Rendering und Pixelparität noch nicht abgenommen. Erster Profileinstieg benötigt weiterhin echte Server-/App-Checkantwort; kein garantierter Instantstart. Offline-Cache/-Outbox, weiter entkoppelte Inbox-Lebensdauer und bestehende separate Cloudtitel-WIP-Punkte bleiben offen.

## Gerätewunsch nach Rive-Pilot — 04.11.2026

- [x] Aktuellen iOS-Debugstand 1.0.7 (10059) auf ausdrücklichen Wunsch vollständig signiert gebaut und auf „iPhone von Yang D. Nash“ installiert (`com.skydown.ios`, devicectl Exit 0). Kein Deinstallieren, Datenreset oder Appstart. Rive-Debugpilot enthalten, Assethash im Appbundle unverändert. [Installationsnachweis](yang-iphone-installation-2026-10-16.md).
- [x] iOS-Compileblocker der begonnenen Titelpipeline geschlossen: Combine-Import, awaited UI, synchron erfasster Entwurf, Pflicht-Session-/Epoch-Fence, Bestätigung nur nach Receipt, neuere Texte erhalten; bekannte Konflikt-Receipts nur feldweise angezeigt. Fehlende Pendinggates ergänzt. Keine echte Umbenennung oder KI-Anfrage ausgeführt.
- [x] Finaler Gerätebuild und strikte Signaturprüfung erfolgreich; alle 60 lokalen Quellguards plus Apple-Ressourcensyntax und Diffprüfung bestanden. Kein Commit/Push, Server-/Rules-/Store-Rollout oder bezahlte Aktivierung.
- [ ] Keine native visuelle/Mehrgeräte-/Accessibility-/GPU-/Energieabnahme. Cloudtitel bleiben teilweise WIP: Androidpipeline noch unverdrahtet, Android-Detekt dort offen; Echo-/Future-Client-Time-Härtung, Konflikt-Rebase und begrenzte Receipt-Aufbewahrung separat offen. Build/Installation sind keine funktionale Cloudfreigabe. Die nachfolgenden Nichtinstallations-/Compileblockerangaben beschreiben den ursprünglichen Pilotzeitpunkt.

## Kostenloser lokaler Rive-Home-Pilot — 04.11.2026

- [x] Echte eigene Rive-Lichtgrafik mit drei nativen Boolzuständen, sechs ruhenden Posen und 180/240-ms-Reaktion. Identische 1.519-Byte-Datei beidseitig; Source/Manifest gepflegt, Offline-CLI ohne Login/Abo/Publish. [Details für Nutzer, Entwickler und Owner](design/skydown-rive-home-pilot-2026-11-04.md).
- [x] Native Home-Fotos, Logos, Leseschutz, Hitflächen und Aktionen bleiben; Rive nur dekorativ darunter. Debugpilot aktiv, Releaseansicht aus; Androidruntime ausschließlich Debug. Offscreen/Hintergrund/Reduce Motion/Energiesparen mit tatsächlicher Pause bzw. nativem Fallback, keine zusätzlichen Gesten/Timer oder Ladeblocker. Späte erste Android-Montage und abgebrochene iOS-Vorbereitung abgesichert.
- [x] Acht gerenderte Rive-Zustände plus zwei Rückkehrfolgen, echter Apple-SDK-Datei-/Bindingcheck unter macOS, vier isolierte iOS-SDK-Typchecks, Swiftpolicy 64 Kombinationen und Android 4/4 JVM-Tests (inklusive 32 Gates) erfolgreich. Android Debug-/Release-Kotlin, Ressourcen-/Asset-Merge und Nativbibliotheks-Merge geprüft. Keine Geräteinstallation oder vollständige native Renderingabnahme.
- [x] Fokussierte Komponenten-/Asset-/Lifecycleguards ergänzt, bestehende Limits nicht erhöht; MIT-Lizenzen gebündelt, neue Pins auf Apple6.29.0/AndroidDebug11.16.0. Keine übrigen SDK-Versionen beim Apple-Resolve verändert. Kein Commit/Push, Cloud-/Store-/Regel- oder reales Kontenereignis.
- [ ] Gesamte App bleibt durch den begonnenen Cloudtitel-Umbau nicht build-/releasebereit: ein Conversation-Quellguard und Android-Detekt dort weiterhin rot, iOS-Rename-UI noch unverdrahtet. Erneuter unsigned iOS-Build kopiert Rive-Ressourcen korrekt, stoppt aktuell am fehlenden `AnyCancellable`-Typ im Cloudtitel-ViewModel. Native visuelle/Accessibility-/GPU-/Energieabnahme und belastbarer Enginevergleich offen. Frühere grüne Gesamtbuilds gelten nicht für diesen Zwischenstand.

## Aktueller Zwischenstand: Cloudtitel und Motion-Auswahl — 04.11.2026

- [ ] Cloudtitel-Umbau **begonnen, für vorgelagerte Rive/dotLottie-Recherche eingefroren und noch nicht buildbereit**. iOS-UI verwendet alte Rename-Signatur, Android-Titelpipeline noch unverdrahtet; keine neue Build-/E2E-Freigabe. [Wiederaufnahme und konkrete Risiken](design/skydown-ai-title-cloud-wip-2026-11-04.md).
- [x] Swift-Draftpolicy gegen Cacheecho und Edit-ABA erweitert und lokal geprüft; zehn gezielte Rulesfälle ausschließlich im lokalen Demo-Emulator bestanden. Keine echte Cloudbestätigung oder native Adapterabnahme daraus abgeleitet.
- [x] [Rive/dotLottie/native Motion verglichen](design/skydown-motion-engine-evaluation-2026-11-04.md), aktuelle kostenlose Rive-Exporte mit Vorspann und kostenpflichtige brandingfreie Autorenpläne getrennt geprüft. Keine Rive-/dotLottie-Abhängigkeit oder kostenpflichtige Aktivierung vorgenommen.
- [ ] Abschluss der Cloudpipeline steht aus; Rive-Pilot ist inzwischen separat freigegeben und oben dokumentiert. Die grünen Nachweise der folgenden abgeschlossenen Chat-/KI-Runde beziehen sich ausdrücklich auf den vorherigen Stand.

## Chat-/KI-Aktionen und Lottie-Orientierung — lokal 04.11.2026

- [x] Geladene Chatübersicht unterscheidet laufenden Vorgang, Fehler, Suchtreffer und leere Ansicht; lokale Suche/Compose/Clear bewusst begrenzt. Kleine modegebundene Pending-/Attention-/Guidance-Slots statt globaler Leerbehauptung oder Abfrage pro Suchzeichen. [Details und Grenzen](design/skydown-chat-ki-actions-2026-11-04.md).
- [x] Neue Anfrage und Kontaktstatus nutzen vorhandene Skydown-Materialien und stabile Cues mit expliziter Busy-/Empfänger-/Dismissabsicherung. Live-Verbindung erklärt nur die App-Verbindung, keine fremde Präsenz/Zustellung; bei großer Schrift stapelbar. iOS-Conversation aus dem Inbox-Root fokussiert herausgelöst, Timeline-/Store-Ownership erhalten. Meldefeldgrenze wie Android in UTF-16.
- [x] Alle vier KI-/Agent-ViewModels sichern Umbenennen/Löschen mit Busy-/geladenem Ziel ab; Öffnen prüft frische lokale Metadaten und schließt den Browser nur bei angenommener Auswahl. Löschbestätigungen auf beiden Plattformen an Kontoepoch plus Session-ID gebunden und beim Bestätigen erneut geprüft. Kein neuer Provider-/Store-/Cloudvertrag.
- [x] Titelentwurf überlebt Metadatenupdates und abgelehnte lokale Aktionen; Kontextwechsel verwirft private Altentwürfe. Android-SavedInstanceState bleibt mit schema-/typgeprüftem Saver erhalten. Rename-Feedback bestätigt ausschließlich die aktuelle Ansicht, keinen dauerhaften Speicher-/Syncerfolg und keine Erfolgsanimation.
- [x] Swift-Inboxpolicy acht Kombinationen plus Retry-/Aktionsfolge, Empfängergrenzen, KI-Kontext-/Entwurfsfolgen und Lottiepolicy 64 Kombinationen bestanden. Android 41/41 gezielte JVM-Tests in neun Klassen ohne Fehler/Skips; vollständiger unsigned iOS-Debugbuild, abschließender Android-Kotlin/Ressourcen/Asset-Merge/Detekt-Lauf, 59 Quellguards plus Apple-Ressourcensyntax und Diffprüfung erfolgreich. Zwei neue Kotlinhinweise vor Abschluss bereinigt. Belege SSD/IDE/CI-2026-11-04/chat-ki-actions.
- [x] Sechs vorhandene lokale Assets und Runtimes unverändert, keine neue Abhängigkeit, kostenpflichtige Aktivierung, automatische Lese-/Modellanfrage oder echte Mutation. Unabhängiger Quellreview einbezogen; bestehende Komponentenlimits nicht erhöht.
- [ ] Native Dialog-/Keyboard-/SavedState-/Accessibility-/Rendering-/Energie-/Mehrgeräteabnahme sowie Cloud-Speicherbestätigung, weitere History-/Unicode-Parität bleiben separat. Kein Commit/Push, Installation, Store- oder Liveänderung; keine ganze App als 1:1 fertig abgenommen.

## Verlauf, Suche und Support-Rückwege — lokal 04.11.2026

- [x] KI-/Agent-Verlaufsauswahl auf beiden Plattformen: lokale Titelsuche, Achterfenster, stabile IDs und kontextgebundene Suche/Seite/Scrollposition. Android zusätzlich scrollbar/IME-sicher mit eigenem Fertig-Header. Keine neue Netzpaginierung oder automatische History-/KI-Anfrage; [Details und Grenzen](design/skydown-conversation-navigation-2026-11-04.md).
- [x] Nutzerchat-Suche mit getrenntem Clear/Close und 48-Punkte-Aktionen; Fehlertext ungekürzt. Android voller Text in begrenzter Scrollfläche und vollständigem Dialog, ohne Nachrichtenindizes umzubauen. Finite Attention-/Guidance-Rückmeldung statt Schleifen bei jedem Suchzeichen.
- [x] Supportfeedback und iOS-History-Feedback unterscheiden aktives Laden von altem Fehler. Neutraler Vorgangshinweis und konkrete Erholungsanweisung vermeiden falschen Write-Fehlschlag nach bereits bestätigtem Senden. Vorhandene Texte, Entwürfe und manuelle Aktionen erhalten.
- [x] Gefundene Support-Zustandsabweichung korrigiert: Android entzieht altes Transcript, Cursor und Sendefreigabe nach Fehler/Cancellation kontextgebunden, iOS entzieht zusätzlich alten Cursor. Mehrdeutiger Send behält Retry-ID; drei Androidregressionen und zusätzliches Swift-Speicherszenario ergänzt.
- [x] Android-Agent-Löschen über beide Zugänge nun ausdrücklich bestätigt und an aktuelle Kontorevision/Session gebunden; Rename-Editor auf Android wie iOS nicht mehr direkt nach Dispatch geschlossen. Keine echte Löschung/Umbenennung ausgeführt oder native Dialogabnahme behauptet.
- [x] Swift fünf Sessionfenstergruppen und sechs Support-Speicherszenarien bestanden; Android 34/34 gezielte Tests in fünf Klassen ohne Fehler/Skips. Vollständiger unsigned iOS-Debugbuild, abschließender Android-Kotlin/Ressourcen/Asset-Merge/Detekt-Lauf, 59 Quellguards plus Apple-Ressourcensyntax und Diffprüfung erfolgreich. Logs SSD/IDE/CI-2026-11-04/conversation-history.
- [ ] Native Extremgrößen/Keyboard/Scroll/Dialog/Accessibility sowie Backend-History-/vollständige Unicode-Parität bleiben offen. Kein Commit/Push, Installation, Store- oder Liveänderung.

## Chat-/KI-Motion als Skydown-Welt — lokal 04.11.2026

- [x] Nutzerchat auf beiden Plattformen: echte Lade-/Fehler-/Leerstates mit Pending/Attention/Guidance; stabiler Sendeslot, bestehende Eligibility-/Fokus-/Entwurfsregeln erhalten. Gleiche zurückhaltende Nachrichten-Lichtschichten und kurze Such-/Readiness-Reaktion, keine Nachrichten-Stagger oder erfundene Typing-/Zustell-/Onlinesignale. [Details und Grenzen](design/skydown-conversation-motion-2026-11-04.md).
- [x] KI-/Agent-Status als fokussierte kompakte native Leaves mit 28×20-Cueslot. Nur redundante neutrale Arbeitsdetails optional klappbar; Warnungen, Kosten-/Auftragshinweise und Fehler vollständig sichtbar. Echte Phasenidentität setzt Disclosure zurück; keine KI-Erfolgsaussage aus dekorativem Cue.
- [x] Reply-Aktivität auf beiden Plattformen rein zustandsgebunden: echter Stream ohne Text animiert, Teiltext ruhig mit Unvollständigkeitshinweis, gespeicherter Progress ohne Streamflag statisch. iOS-Agent-Folgeaktionsgruppen wie Android erst nach Ende des Streams verfügbar. Keine Streaming-/Server-/Modellzustände umgeschrieben.
- [x] Swift-Reply- und Notice-Produktionspolicies mit je 16 Kombinationen und Folgefällen erfolgreich. Android 27/27 gezielte Tests in fünf Klassen, keine Fehler/Skips; nur Speicheradapter/virtuelle Zeit. Vollständiger unsigned iOS-Debugbuild, Android-Kotlin/Ressourcen/Asset-Merge/Detekt, 58 Quellguards plus Apple-Ressourcensyntax und Diffprüfung erfolgreich.
- [x] Bestehende sechs lokale Assets und gepinnte Runtimes wiederverwendet, keine neue kostenpflichtige Aktivierung, Abfrage, Nachricht, Modellanfrage oder Hintergrundaufgabe. Neue Leaf-/Policybudgets ohne Erhöhung bestehender Limits; unabhängiger Quellreview einbezogen. Belege SSD/IDE/CI-2026-11-04/conversation-motion.
- [ ] Native Rendering-/Kontrast-/Accessibility-/Energie-/Tastatur-/Lifecycleabnahme bleibt offen. Keine Installation, Commit/Push oder Live-/Storeänderung, kein gemessener Chat-Latenzgewinn behauptet.

## Lottie-Folgepass: Lichttiefe und konsistente Transport-/Erfolgsmomente — lokal 04.11.2026

- [x] Horizon mit tiefer Reflexion und endlichem Lichtzug erweitert; Einstieg nutzt Fotobühne statt Mini-Lichtfeld, Home erhält fokussierte Brand-Signatur. Nur abstraktes Horizon-Artwork darf horizontal strecken; Logos/Schrift/Statuszeichen bleiben proportional. Keine zusätzliche Zeile, Eintrittswartezeit oder dauerhafte dekorative Schleife. [Details und Grenzen](design/skydown-lottie-motion-flows-2026-11-04.md).
- [x] Musik-Mini-Player auf beiden Plattformen: feste 28×20-Statusfläche für echte Wiedergabe/Laden/Fehler bzw. statische Pause, kanonische reine Darstellungspriorität, reservierte Statushöhe ohne äußeren Größenlauf. Redundantes Android-Warteargument samt drei Aufrufen entfernt, Session und Medienauthority unverändert. Fokuskomponenten und 120-Zeilen-Rowbudgets erhalten.
- [x] Restauriertes/initiales Warenkorb-Added bleibt über eine reine UI-Policy statisch; neue lokal beobachtete Erfolgsfolge darf animieren, auch ohne sichtbaren Adding-Frame. Keine Producer-/Persistenz-/Serveränderung und keine erfundene Ereignis-ID. Native Root-/Sheetreihenfolge sowie möglicher zusätzlicher 10-Punkte-Leerabstand auf iOS bleiben eine eigene Abnahme.
- [x] 35/35 gezielte Androidtests in vier Klassen bestanden, ohne Fehler/Skips; Swift-Musikpolicy (16 Kombinationen, Folge und Aktionssymbole), Warenkorb-/Playbackfolgen und Lottiepolicy (64 Kombinationen) bestanden. Vollständiger unsigned iOS-Debugbuild, Android-Kotlin/Ressourcen/Asset-Merge/Detekt und 58 Quellguards plus Apple-Ressourcensyntax erfolgreich.
- [x] Alle sechs iOS-/Android-Ressourcen samt Runtime-Lizenztexten im erzeugten Bundle/Archiv bestätigt. Artwork 21.617 Bytes/Plattform, weiterhin unter 24 KiB; keine neue Abhängigkeit oder kostenpflichtige Aktivierung. Unabhängiger Quellreview einbezogen, Logs SSD/IDE/CI-2026-11-04/lottie-followup.
- [ ] Native visuelle/Lifecycle-/Accessibility-/Framepacing-/Energieabnahme bleibt offen; keine ganze App als 1:1 abgenommen behauptet. Kein Commit/Push, Installation oder Live-/Storeänderung.

## Lottie-Motionpass und gezielte Flowkontrolle — lokal 04.11.2026

- [x] Auf Wunsch auf den Lottie-Zusammenhang fokussiert, keine weitere breite Funktionsmodernisierung. Einstieg, Musik, Chat, KI, Warenkorb und optionale Tour in einer [Motion-/Flowmatrix](design/skydown-lottie-motion-flows-2026-11-04.md) mit tatsächlicher Bedeutung, Rückwegen und Grenzen dokumentiert.
- [x] Stabile 28×20-Musikslots ohne Textsprung oder unsichtbaren Player; ruhiger Attention-Cue bei bestehenden Chat-/KI-/Warenkorbfehlern. Texte, Wiederholen, Auswahl und Aktionen bleiben unmittelbar nutzbar; keine fingierte Zahlung, Zustellung, Präsenz oder Fortschrittszahl.
- [x] Gleiche reine Playbackpolicy für Sichtbarkeit, Vordergrund, Reduce Motion/Energiesparen und endlichen Verbrauch. Pausierte Loops behalten ihre Phase; endliche statische Cues spielen später nicht überraschend ab. Unabhängiger Review fand zusätzlich einen iOS-Teilzyklus-Resume-Bug; vollständiger Schleifenbereich statt `currentProgress` als Untergrenze korrigiert.
- [x] Swift-Produktionspolicy: 64 Kombinationen plus Lebenszyklusfolgen bestanden; Android: 7/7 gezielte JVM-Tests einschließlich 64 Kombinationen, keine Fehler/Skips. Android-Kotlin/Ressourcen/Asset-Merge/Detekt und 58 Quellguards plus Apple-Ressourcensyntax erfolgreich. Das sind keine nativen Player-/GPUtests.
- [x] Vollständiger unsigned iOS-Debugbuild nach dem Resume-Fix erfolgreich; AppIntents-Hinweis bleibt nicht-blockierend. Belege und verbleibende native Grenzen in der Motionmatrix, keine signierte Release-/Geräteabnahme behauptet.
- [x] Sechs eigene bytegleiche Vektorassets, zusammen 19.553 Bytes/Plattform, samt nativen Fallbacks und gebündelten Runtime-Lizenzen. Ressourcen im iOS-Bundle und verlinkten Android-Archiv geprüft. Keine zusätzliche Abhängigkeit, Remoteanimation oder kostenpflichtige LottieFiles-Aktivierung.
- [ ] Native Rendering-/Accessibility-/Energieabnahme und echte Provider-/Mehrgerätefälle bleiben separat. Warenkorbbestätigung kann bei kompletter View-Neumontage erneut spielen; Verbrauch ist montierungs-, nicht dauerhaft ereignisgebunden. Keine Installation, Commit/Push oder Liveänderung dieses Schritts.

## Appweiter Flow-Audit mit freigegebenen lokalen Tests — 03.–04.11.2026

- [x] Acht Produktbereiche in einer ehrlichen [Flow-/Nachweismatrix](quality/whole-app-flow-audit-2026-11-04.md) erfasst: Einstieg/Tour, Musik/Video, Shop/Checkout, Chat/Support, KI/Productivity, Studio, Konto und Ownerbetrieb. Quellprüfung, Speichertests, Emulator und native/providerseitige Abnahme ausdrücklich getrennt; keine pauschale 1:1-/Vollabnahme behauptet.
- [x] Konkrete Korrekturen: Android-Warenkorb während Checkout/Recovery eingefroren; bestätigte Supportwrites von fehlgeschlagenen Folgelesevorgängen getrennt; verspätete Task-/Notizergebnisse kontogebunden; iOS-Erstellformulare behalten Fehlerentwürfe und neuere Texte; Studio-Anfragen/Segmentauswahl gegen alte Antworten abgesichert; aktiver Android-Consent-Save samt Entwurf getrennt abgesichert; Tour-Leseposition geklemmt und Android-Reduce-Motion-Fade beseitigt.
- [x] 61 lokale Firestore-Emulatorfälle bestanden: Rollen/Benachrichtigungen 28, KI-Budget/Reservierung 12, Echtzeit-Chat/Abwicklung 21. Nur `demo-*`-Datenbanken auf localhost, simulierte Claims-/Modell-/Push-Anbieter; kein produktiver Firebase-/Providerzugriff. Zusätzlich 18 reine Backendfälle für Checkout/Abwicklung bestanden.
- [x] Native Swift-Speicherprüfungen für Support/Chat/TaskStore, Rollen/Membership, Profil, Checkout/Warenkorb, Medien/Katalog und Studio bestanden; Compile-Shims nicht als Firebase-Auth-/Keychain-/Gerätebeweis ausgegeben. Tour-Leseposition: acht zusätzliche Swift-Assertions. Vollständiger unsigned iOS-Debugbuild erfolgreich.
- [x] Abschließender koordinierter Androidlauf: 151/151 Tests in 25 gezielt ausgewählten Klassen, keine Fehler/Skips; Kotlin, Ressourcen und Detekt erfolgreich. Der erste Lauf (149/150 bestanden) fand eine veraltete Erwartung ohne den bereits gewollten NICMA-Eintrag; nur Test korrigiert und zusätzlichen Alias-/Identitätsfall ergänzt, produktiver Künstlerkatalog unverändert. Alle 58 Quellguards, Apple-Ressourcensyntax und Diffprüfung erfolgreich; Logs und Grenzen in der Flowmatrix.
- [ ] Native Gesten/Accessibility/Offline-/Mehrgeräte-/Provider-/Kauf-/Restoreabnahme sowie weitere Legacy-Settings-/Ownerpfade bleiben offen. Keine Installation, Commit/Push, Storeveröffentlichung oder Liveänderungen dieses Passes; bisherige Lottie-Arbeit erhalten.

## Lottie-Folgepass: KI, Warenkorb und optionale Tour — lokal 03.11.2026

- [x] Bestehende KI-/Agent-Arbeitsphasen nutzen den Pending-Cue über einen optionalen Darstellungs-Slot. Standardindikatoren aller anderen Statuspanels bleiben erhalten. Fehler/Sperre/Freigabe-/Reconnect-Warten/Abschluss bleiben semantisch unverändert; keine fingierte Erfolgsaussage.
- [x] Einmalige lokale Warenkorb-Bestätigung ersetzt nur das alte Häkchen nach tatsächlichem Hinzufügen. Bezahlt wird weiterhin erst im Checkout; Fehler, Aktionen und Entwürfe unverändert.
- [x] Tourheader erhält einen kleinen, pro Schritt/Session einmaligen Orientierungshinweis und Bestätigung nur im bestehenden Tour-Endzustand. Keine neue globale Leiste, Feldüberdeckung, automatische Navigation oder echte KI-/Workflow-Ausführung.
- [x] Zwei weitere eigene Vektorassets mit ruhiger Fehlerrückfallebene auf beiden Plattformen: insgesamt fünf identische Dateien mit 17.220 Bytes pro Plattform. Keine zusätzlichen Abhängigkeiten, Cloudabrufe oder kostenpflichtigen Dienste. [Details und Grenzen](design/skydown-lottie-pilot-2026-11-03.md).
- [x] Vollständiger iOS-Debugbuild ohne Codesign, Android-Debug-Kotlin/Ressourcen/Asset-Merge/Detekt und vollständiger Quellrunner mit 58 Checks erfolgreich. Fünf Dateien im iOS-Bundle und verlinkten Android-Ressourcen bytegleich zum Quellstand bestätigt; Lizenztexte auf beiden Seiten mitgeliefert. AppIntents-Hinweis bleibt nicht-blockierend. Belege `lottie-extension-*` auf SSD/IDE/CI-2026-11-03.
- [ ] Native visuelle/Accessibility-/Energieabnahme bleibt getrennt. Keine funktionalen Tests, Installation, Commit/Push oder Liveänderung dieses Folgepasses.

## Lottie-Pilot: Einstieg, Musik und Nutzerchat — lokal 03.11.2026

- [x] Drei eigene monochrome Vektor-Cues auf beiden Plattformen gebündelt: Licht-Horizont hinter dem bestehenden Logo ohne zusätzliche Einstiegslänge, Signal nur bei echter Wiedergabe, Pending nur bei bestehendem Sende-/Verbindungszustand. Keine erfundene Tipp-/Zustellanzeige, keine zusätzliche Navigation oder Wartezeit.
- [x] Fokussierte SwiftUI-/Compose-Adapter mit bestehenden Farbtokens, Ruheposition bei reduzierter Bewegung/Energiesparmodus, Vordergrund-/Viewport-Gates und statischem Fehlerfallback. Identische Assets (13.444 Bytes/Plattform), gepinnte Apache-2.0-Runtimes und mitgelieferter Lizenztext. Keine LottieFiles-Dienste, Remote-Assets oder neuen Firebase-/Modellaufrufe.
- [x] Ressourcen-/Quellvertrag, bestehende gezielte Motion-/Medien-/Shop-/Chat-/Designguards, Xcode-Projektsyntax und Diffprüfung erfolgreich. Details und Grenzen: [Lottie-Pilot](design/skydown-lottie-pilot-2026-11-03.md).
- [x] Android-Debug-Kotlin, verlinkte Ressourcen und Detekt nach den finalen Änderungen erfolgreich; vollständiger gerätefreier Quellrunner mit 58 eindeutigen Checks erfolgreich. Bestehende SDK-XML-v3/v4-Warnung bleibt. Swift-Syntax separat geparst; alle drei iOS-JSON-Dateien im lokalen Bundle bytegleich bestätigt. Keine bestehenden Paketversionen außer der neu aufgenommenen Lottie-Abhängigkeit geändert.
- [x] Vollständiger iOS-Debugbuild für generisches Gerät ohne Codesign erfolgreich; Lottie 4.6.1 im Lockfile, drei JSON-Ressourcen im erzeugten Bundle bestätigt. Die AppIntents-Metadatenwarnung ohne Frameworkabhängigkeit ist keine Buildblockade. Lokale Belege unter SSD/IDE/CI-2026-11-03; keine Remote-CI-Aussage.
- [ ] Funktionale Geräte-/Rendering-/Energie-/Accessibility-Abnahme bleibt getrennt. Shop-/KI-/Onboarding-Cues sind nicht Teil dieses Piloten. Keine funktionalen Tests, Installation, Commit/Push oder Liveänderung dieses Schritts.

## Apple-Revieweinreichung - 01.11.2026

- [x] Nach Owner-Fortsetzungsauftrag 1.0.7/10059 mit manueller Veröffentlichung erneut geprüft, für Review hinzugefügt und genau eine iOS-Version eingereicht. App Store Connect bestätigt `Waiting for Review`, `1 Item Submitted`, keine offenen Draft Submissions und weiterhin `MANUAL` release.
- [ ] Apple-Prüfergebnis und spätere öffentliche Veröffentlichung stehen aus. Keine Installation, Live-/Serveränderung oder Google-Play-Einreichung dieses Schritts.

## Apple-Upload nach erneuerter Anmeldung - 01.11.2026

- [x] Xcode-Authentifizierung vom Owner erneuert; Upload des vorhandenen geprüften Archivs 1.0.7/10059 erfolgreich. TestFlight-Rücklesung bestätigt `Processing`, 22:40 Europe/Berlin. Vorheriger Anmeldeblocker gelöst; fünf Vendor-dSYM-Warnungen separat dokumentiert, nicht mit fehlgeschlagenem Binärupload verwechselt.
- [x] Nach TestFlight-Status `Ready to Submit` Build 10059 dem 1.0.7-Entwurf zugeordnet und gespeichert. Erneutes Laden bestätigt Build/Version, deutsche Updatehinweise und `MANUAL` release. Versionsstatus `Prepare for Submission`; keine Review, Veröffentlichung, Installation oder Cloudänderung ausgelöst.

## Hygiene, Git-Sicherung und Apple-Vorbereitung - 01.11.2026

- [x] Gesamten Settings-/Admin-/Entwurfsschutzstand einschließlich neuer Module und Tests gemeinsam als `9569e7cf` auf main gesichert und regulär über bestehende SSH-Verbindung gepusht. Erneut ausdrücklich freigegebener `[skip ci]`, keine kostenpflichtige Aktivierung. Lokale/Remote-SHA nach Fetch identisch, keine Actions-Läufe beobachtet; Remote-CI nicht grün behauptet.
- [x] Frische statische Hygiene-/Diff-/Identitätsprüfung erfolgreich; 23 neue Dateien mit gezielter Credential-/Artefaktprüfung ohne Fund. Extra EOF-Leerzeile entfernt. Keine breite Daten-/Cachelöschung, kein vollständiger Secretsaudit behauptet.
- [x] Releasearchiv und endgültiger Distributionsexport für 1.0.7/10059 erstellt. Gültige tiefe/strikte Signatur, bestehende Distributionidentität, Produktion-Push, Apple Sign-In und Keychain geprüft. Zwischenexport ohne Fähigkeiten explizit verworfen, nie hochgeladen. Signierexperimente im Projekt exakt rückgängig; kein neuer Schlüssel.
- [x] Apple 1.0.7-Entwurf angelegt, deutsche Updatehinweise gespeichert und manuelle Veröffentlichung bestätigt; 1.0.6 unberührt. Details/Hash/Artefakte im Store-Runbook.
- [ ] Upload blockiert durch fehlenden App-Store-Connect-Zugriff in Xcode Accounts (Team F3BNLG6L7P). Owner muss Anmeldung erneuern. Kein erfolgreicher Upload, keine Buildzuordnung, Review, Veröffentlichung, Installation oder Server-/Google-Play-Änderung behauptet.

## Künstler-Erstellen: bestätigte Speicherung und Entwurfsschutz - lokal 01.11.2026

- [x] Beide Create-UIs warten auf einen async/suspend-Erfolg statt den Namen nach einem Fire-and-forget-Aufruf zu leeren. Der bestehende Namensentwurf bleibt bei Fehlern erhalten; ein während der Anfrage geänderter Folgetext wird auch bei Erfolg nicht gelöscht. Ladezustand und erneutes Absenden gesperrt; keine automatische Wiederholung.
- [x] Fokussierte SDK-/UI-freie `ArtistCreationAttempt`-Policies in Swift/Kotlin für Start-/Löschentscheidung. Android-Erstellen aus dem bestehenden Künstlereditor in eigenes Modul getrennt; iOS-Ownerhinweis ebenfalls als vorhandene Token-/Textdarstellung ausgelagert. Die Größenlimits bleiben erhalten.
- [x] iOS bindet die Anfrage an Ownerrevision/UID und die View an denselben Kontext; beim Verlassen wird der UI-Auftrag beendet. Android nutzt bestehende Session-Leases, kontextgebundene Drafts und View-Coroutines. Alte Antworten dürfen keine Bestätigung im neuen Konto erzeugen. Diese lokalen Gates ersetzen keine serverseitige Autorisierung.
- [x] Explizit freigegebene lokale Policytests: acht Swift-Assertions sowie eine gezielte Android-JUnit-Methode mit acht Assertions erfolgreich (Fehler, Busy-/Doppeltippgate, bestätigter Erfolg, geänderter Text, ungültiger Kontext, Leertext und Längenbegrenzung). Keine echten Konten, Serveraufrufe oder Künstlerseiten. Das sind Policy-/Speichertests, keine vollständigen nativen Konto-/Navigationstests.
- [x] Abschließende native iOS-Debugkompilierung und Android-Kotlin/Detekt samt gefiltertem JUnit-Lauf erfolgreich; vollständige statische Strecke und Diffprüfung bestanden. Belege `artist-create-{ios,android,static}.log` und Android-Test-XML; Swift-Lokalprogramm unter SSD/IDE/CI-2026-11-01/artist-create-tests. Keine Funktion wurde live aufgerufen.
- [ ] Native Tastatur-/Navigations-/Offline- und A→B→A-Abnahme bleibt separat. Kein Schutzversprechen bei Appbeendigung oder verlorenem Gerät; es handelt sich nicht um eine neue dauerhafte Entwurfsdatenbank. Kein Commit/Push, keine Installation oder Liveänderung.

## Settings-Modularisierung: Künstler, Navigation und Kontingente - lokal 01.11.2026

- [x] Android-Künstlerpflege und Erstellen in ein fokussiertes Editormodul ausgelagert; bestehende `rememberSaveable`-Schlüssel und Speicher-/Löschcallbacks erhalten. Rollenbeschriftungen werden explizit vom Aufrufer geliefert, keine dateiprivate Hilfsfunktion global freigegeben. Der Compiler fand diese Abhängigkeit im Zwischenlauf; anschließende Prüfung ist maßgeblich.
- [x] Android-Adminbereiche samt bisheriger Schlüsselauflösung und Navigationsflächen gebündelt; Darstellungswahl mit Auswahlindikator getrennt. Zustände und Aufrufer bleiben bestehen, keine zweite Navigation oder neue Datenanbindung.
- [x] iOS-Kontingent-Auswahl als `SettingsQuotaPlanSelection` ausgelagert: Binding an den vorhandenen Entwurf, Beschriftungsfunktionen vom Editor, bestehende Darstellungszweige und Creator-/Studio-Auswahl erhalten. Kein Kauf oder serverseitiger Kontingentwrite durch die Auswahl.
- [x] Neun unbenutzte Android-Imports entfernt; neue Budgets 80/120/220/280 Zeilen und Wurzellimits 5700 iOS / 5945 Android. Vorhandene Tokens/Controls statt neuer paralleler Komponentenbibliothek.
- [x] iOS-Debugbuild für generisches Gerät, Android-Debug-Kotlin/Detekt, vollständige statische Strecke und Diffprüfung erfolgreich. Neue native Dateien zusätzlich auf nachlaufende Leerzeichen geprüft, ohne Befund. Belege `settings-batch-{ios,android,static}.log` auf SSD/IDE/CI-2026-11-01. Keine funktionale Abnahme daraus abgeleitet.
- [x] Damaliger Befund zum sofort geleerten Künstlernamen im Folgepass oben gezielt behoben; native Navigation/Offlinefälle bleiben eigene Abnahme. Die frühere Auslagerung selbst hatte diesen Fehler noch nicht korrigiert.
- [ ] Große Wurzeln, Rechte-/Kontowechsel, Entwurfsfehler und native Accessibility weiter prüfen. Keine funktionalen Tests, Livewrites, Installation oder Commit/Push dieses Schritts.

## Settings-Modularisierung: Adminfunktionen und Owner-Einstieg - lokal 01.11.2026

- [x] Zuweisbare Musik-/Video-/Profilfunktionen als native `SettingsAdminCapabilities` ausgelagert. iOS verwendet Bindings, Android Werte/Callbacks; Entwürfe und Rollenbedingungen bleiben in ihren bisherigen Nutzereditoren. Bestehende Toggle-Komponenten und Beschriftungen erhalten.
- [x] Android-Owner-Kommandozentrale samt internem Signalbutton als fokussiertes Darstellungsmodul herausgelöst. Boolean-/Status-/Aktionsparameter unverändert; keine zusätzlichen Listener, Rollenprüfungen, Speicherpfade oder eigenen Zustand eingeführt.
- [x] Drei verwaiste Android-Imports entfernt. Neue Komponenten mit 60/70/230-Zeilenbudgets und Schichtgrenzen geprüft; Wurzellimits auf 5745 iOS / 6405 Android nachgezogen.
- [x] iOS-Debugbuild für generisches Gerät sowie Android-Debug-Kotlin und Detekt erfolgreich; vollständige statische Strecke und Diffprüfung bestanden. Belege `settings-admin-{ios,android,static}.log` auf SSD/IDE/CI-2026-11-01. Keine funktionale Rechtewechsel-/Entwurfs-/Geräteabnahme daraus abgeleitet.
- [ ] Weitere Settings-/Adminbereiche und funktionale Abnahme bleiben offen. Keine funktionalen Tests, Rollenwrites, Zahlungen, Installation, Commit/Push oder Liveänderung dieses Schritts.

## Settings-Modularisierung: Zahlungskarten und Controls - lokal 01.11.2026

- [x] Android-Anbieter-, Stripekonfigurations- und Banküberweisungskarten in drei fokussierte Module ausgelagert, entsprechend der bereits getrennten iOS-Darstellung. Schalter und Status-Badges als featureeigene Komponenten herausgelöst. Bestehende Werte, Sperrbedingungen, Passwortmaskierung und Callbacks unverändert; keine neuen IO-/Loggingpfade oder Zahlungsautorität.
- [x] iOS-Owner-Konsolenauswahl zu den vorhandenen Präsentationszielen verschoben; Fälle/IDs und Stateeigentümer bleiben unverändert. Keine Rollenumstellung und keine Speicherung durch diese Auslagerung.
- [x] Neue Module mit 90-170-Zeilenbudgets und gezielten Transport-/Logginggrenzen abgesichert; Wurzellimits auf 5765 iOS / 6590 Android nachgezogen. Sechs verwaiste Android-Imports entfernt; Delegatoperator-Imports beibehalten.
- [x] iOS-Debugbuild für generisches Gerät sowie Android-Debug-Kotlin und Detekt erfolgreich; vollständige statische Strecke und Diffprüfung bestanden. Belege `settings-payments-{ios,android,static}.log` auf SSD/IDE/CI-2026-11-01. Keine funktionale Zahlungs-/Kontowechsel-/Geräteabnahme daraus abgeleitet.
- [ ] Weitere Settings-/Adminmodule und funktionale Abnahme bleiben offen. Keine funktionalen Tests, echten Zahlungen, Zugangsdatenänderungen, Installation oder Commit/Push dieses Schritts.

## Settings-Modularisierung: Auswahlflächen und Präsentationsziele - lokal 01.11.2026

- [x] Android-Segment-/Auswahlflächen nach `SettingsSelectionSurfaces.kt` ausgelagert. Bestehende Farben, Tokens, Auswahlbedingungen, Content-Slots und Callbacks beibehalten; keine lokale Zustandskopie oder neue Datenzugriffe. Zwei verwaiste Imports entfernt.
- [x] iOS-Sheet-/Bildeditor-Ziele einschließlich unveränderter IDs nach `SettingsPresentationRoute.swift` ausgelagert. Aktive Auswahl, Sheetaufbau, Berechtigungen und Entwürfe bleiben in ihren bestehenden Zustands-/Aufruferpfaden.
- [x] Modulbudgets von 140 / 80 Zeilen ergänzt und Wurzellimits auf 5775 iOS / 7070 Android nachgezogen. Kein rein kosmetischer Dateischnitt als vollständige Settingsarchitektur ausgegeben.
- [x] iOS-Debugbuild für generisches Gerät und Android-Debug-Kotlin/Detekt erfolgreich; vollständige statische Strecke und Diffprüfung bestanden. Belege: `settings-selection-{ios,android,static}.log` auf SSD/IDE/CI-2026-11-01. Keine Funktions-/Geräte-/Accessibilityabnahme daraus abgeleitet.
- [ ] Weitere Settings- und Adminbereiche bleiben auszulagern. Keine funktionalen Tests, Installation, Commit/Push oder Liveänderung dieses Schritts.

## Settings-Modularisierung: Eingaben und Tastatur - lokal 01.11.2026

- [x] Beide bisherigen Android-Settingsfeld-Wrapper nach `SettingsInputFields.kt` ausgelagert. Bestehende Designsystem-Felder, Parameter, Fehler-/Sperrzustände, Tastaturaktionen und Fokusverhalten bleiben erhalten. Keine Datenzugriffe oder neuen Formularzustände in der Komponente.
- [x] iOS-Tastaturaktion als `SettingsKeyboard.dismiss()` bei den vorhandenen Eingabeadaptern gebündelt; alle drei bisherigen Aufrufe umgestellt. Kein neues automatisches Fokussieren oder Einblenden der Tastatur.
- [x] Fünf verwaiste Android-Imports entfernt. Größen-/Schichtguard für das neue Eingabemodul ergänzt (120 Zeilen); Wurzellimits auf 5830 iOS / 7165 Android nachgezogen. Aktuell rund 5826 / 7160 Zeilen; die großen Wurzeln bleiben weitere Arbeit.
- [x] iOS-Debugbuild für generisches Gerät, Android-Debug-Kotlin und Detekt erfolgreich. Vollständige statische Strecke und Diffprüfung erfolgreich; Belege `settings-input-{ios,android,static}.log` auf SSD/IDE/CI-2026-11-01. Keine funktionale Tastatur-/Geräteabnahme damit behauptet.
- [ ] Weitere Settings- und Adminbereiche bleiben auszulagern. Kein funktionaler Test, Commit, Push, Installation oder Liveänderung dieses lokalen Folgepasses.

## Settings-Modularisierung: Rollenübersicht - lokal 01.11.2026

- [x] Rollenübersicht auf iOS und Android aus den großen Settingswurzeln in fokussierte Präsentationskomponenten ausgelagert. Komponenten erhalten nur Titel-/Beschreibungseinträge; Rollenregeln, Berechtigungen und Bearbeitungszustand bleiben außerhalb. Bestehende Karten, Typografie und Layout-Tokens wiederverwendet, keine neue UI-Bibliothek oder Firebasezugriffe.
- [x] Größen-/Schichtprüfung ergänzt: iOS-Komponente maximal 60, Android maximal 80 Zeilen; Settingswurzeln auf 5840 bzw. 7250 Zeilen begrenzt. Diese Obergrenzen verhindern Rückwachstum, sind kein Beleg vollständiger Modularisierung.
- [x] Lokale iOS-Debugkompilierung für generisches Gerät sowie Android-Debug-Kotlin und Detekt erfolgreich; vollständiger statischer Prüflauf und Diffprüfung ebenfalls erfolgreich. Belege: `settings-modular-{ios,android,static}.log` unter SSD/IDE/CI-2026-11-01. Keine funktionalen Tests ausgeführt; keine Geräte-, Rechtewechsel- oder visuelle Abnahme damit behauptet.
- [ ] Weitere Settingsbereiche schrittweise auslagern. Dieser Schritt ist lokal und uncommittiert; kein Push, keine Installation und keine Liveänderung.

## Dokumentation und vollständige Git-Sicherung - 01.11.2026

- [x] Aktuelle README und Dokumentationsnavigation von veralteten August-Builds/aktiver Shopify-Darstellung bereinigt. Quellidentität 1.0.7 (10059) auf beiden Plattformen mit Projektdateien abgeglichen, keine aktuelle Storeversion erfunden.
- [x] Gesamtstand für Nutzer, Entwicklung und Product Owner mit konkreten Nachweisen, offenen Risiken und getrennten Git-/Installations-/Server-/Storefreigaben angelegt: `docs/project-status-2026-11-01.md`. Nutzer-/Owneranleitungen, Architektur und CI auf den dokumentierten lokalen Stand aktualisiert; historische Berichte bleiben datiert.
- [x] Vier PDF-Handbücher lokal neu erzeugt, jeweils fünf Seiten. Alle 20 gerenderten Seiten visuell gesichtet; Text-/Datumsprüfung erfolgreich. Generator und kanonische FAQ-Quelle nachvollziehbar, keine Livekonten oder Cloudaufrufe. 123 lokale Verweise der sieben aktuellen Einstiegsdokumente überprüft, kein fehlendes Ziel.
- [x] Unabhängige Commitumfangsprüfung: keine gefundenen Schlüssel-/Dienstkontomarker oder Buildarchive im geprüften Sichtbereich; kein vollständiges Historien-/Secretsaudit behauptet. Neue Helfer und Android-Ressourcenaliase müssen zusammen mit ihren Aufrufern in den Snapshot.
- [x] Veraltetes Logo-Wartungsskript an Ressourcenaliase angepasst: erzeugt keine entfernten Legacy-/Round-PNG-Duplikate mehr. Nur Shellsyntax geprüft, Generator nicht ausgeführt und keine weiteren Bilder verändert.
- [x] Statischen Gesamtlauf nach Dokumentationsarbeit erneut erfolgreich ausgeführt (`documentation-static.log` auf SSD/IDE/CI-2026-11-01), keine neuen funktionalen Tests oder Installation. Frühere native Kompilierbelege gelten für den unveränderten Appquellstand.
- [x] Vollständigen lokalen Snapshot einschließlich neuer Module und Ressourcenaliase auf `main` gebildet; Arbeitsbaum danach sauber. Im anschließenden Auftrag hat der Owner den einmaligen Push mit `[skip ci]` ausdrücklich freigegeben, damit dieser Push keine GitHub-Actions-Läufe auslöst. Workflows und Abrechnungseinstellungen bleiben unverändert. Remote-CI bleibt ungeprüft, nicht grün; Push-Ergebnis und identische lokale/Remote-Commit-ID separat zurücklesen.

## Sorgfältige Codehygiene vor Update — lokal 01.11.2026

- [x] Nach Referenz-/Previewprüfung 31 verwaiste private Android-UI-/Beschriftungsfunktionen, wirkungslose Effekt-/Parameterverdrahtung sowie private iOS-Altansichten, ungelesene Merch-Strings und Home-Signalhelfer bereinigt. 97 unbenutzte Android-Imports entfernt; keine beabsichtigten Funktionswege oder Nutzer-/Clouddaten gelöscht. Bei Kontrollkompilierung erkannte lebende iOS-Navigations-Extension exakt wiederhergestellt.
- [x] Alle elf konkreten Android-App-Code-Lintbefunde ohne Suppressionen bereinigt. Frischer vollständiger Lintbericht: 0 Befunde. SDK-Metadatenhinweis getrennt dokumentiert, SDK-Dateien/Versionen nicht manipuliert.
- [x] Gemeinsamen statischen Prüflauf um FAQ-/Kostenpolicy-/Reminder-Guards auf 57 eindeutige Checks erweitert; Schutz gegen doppelte Registrierung. Musik-Photoprüfung auf tatsächlich verwendete Stage/Renderer-Kette statt toter Heroansicht ausgerichtet.
- [x] Lokales Preflight-CLI: sichere Hilfe-/Argumentbehandlung, expliziter test-/installationsfreier `--static-only`-Modus, optionaler SSD-Gradlewrapper und vollständig benannte Android-Kompilierziele. Backend-Paket und Repo teilen einen deploybar mitgelieferten Syntaxchecker für 80 Produktionsmodule; nicht als ESLint oder funktionale Backendabnahme bezeichnet.
- [x] Readiness-Diagnose klassifiziert nur 404 als fehlend; Auth-/Netz-/Serverfehler bleiben unbekannt und maskiert. Kein Live-Read ausgeführt. `.p8`-Schlüssel vorsorglich von Git ausgeschlossen; gezielte Artefakt-/Schlüsselmarker- und Locale-Doppelkeyprüfung dokumentiert, keine vollständige Secrets-/Übersetzungsabnahme behauptet.
- [x] iOS-Build, erweiterter Android-Lint-/Detekt-/App-/Testquellen-/Shared-Kompilierlauf, 57 statische Guards, Backendsyntax, Ressourcen-/Shell-/Diffprüfungen erfolgreich (`preupdate-hygiene-*` auf SSD/IDE/CI-2026-11-01). Keine funktionalen Tests, echten Modell-/Zahlungsaufrufe, Installationen, Git-Pushs oder Deployments.
- [ ] Funktions-/Sicherheits-/native Abnahme, SDK-Toolinghinweis, große Legacywurzeln, Agent-Kontingent-UX und verbleibende Lokalisierung gesondert behandeln. Keine umfassende Releasefreigabe aus statischen Befunden ableiten.
- [x] Im anschließenden Dokumentations-/Sicherungsauftrag bestehende Änderungen und neue Module gemeinsam in den vollständigen Snapshot aufgenommen. Der ursprüngliche Hygieneauftrag selbst hat weiterhin keinen Commit oder Push ausgeführt; die spätere Git-Sicherung ist oben getrennt dokumentiert.

Nachweise und klare Nutzer-/Entwickler-/Owner-Abgrenzung: [Hygieneprotokoll vor Update](preupdate-hygiene-2026-11-01.md).

## Folgepass Studio/KI/Konto/Bildinspektion — lokal 01.11.2026

- [x] Studio-Kontakte vor den Serviceleistungen; Titel/Preise bleiben sichtbar, Details einzeln aufklappbar. Lange Biografie mit explizitem Mehr/Weniger. Bestehende Kontakt-/YouTube-, Preis- und Ownerpfade unverändert.
- [x] KI: Senden/Stoppen an gleicher Stelle, nächster Entwurf während Streaming möglich; Optionen während Request gesperrt. Breites Eingabefeld bei schmaler Ansicht/großer Schrift, wahrer Hinweis auf den Neuchat-Pfad des erweiterten Editors. Bestehender Kosten-/Sitzungsschutz erhalten, kein Modellaufruf durch die Prüfung.
- [x] Einstellungen: App-Bar-Bereichsmenü, Kontextkopf und gezieltes Scroll-Reveal einschließlich Wiederwahl. Rückkehr behält gewählten Rootbereich. Unabhängig erkannter Android-Kontowechsel-/Scrollfehler korrigiert: Reset an Sitzungsgeneration gebunden; Rootwechsel zum Anfang, bewusste Bereichsauswahl zum Inhalt.
- [x] Merch: echte Zoomprozentanzeige, Verkleinern/Vergrößern/Reset mit Grenzzuständen; Vor-/Zurück-Bilder außerhalb der Zoomfläche, begrenzte Bewegung und Bildrückgabe an Android-Produktgalerie. Helle Beschriftungen auf dunklem Galerierahmen, fehlende Bilder verständlich, keine aktiven Zoomaktionen auf ungeladenem Android-Bild. Keine simulierten Produktansichten oder zusätzlichen Mediendienste.
- [x] Neue lokalisierte Texte in zehn Sprachen und fokussierte Control-/Kontextmodule mit Größenbudgets. Neuer `check_interaction_ux.mjs` für erhaltene Stop-/Kontext-/Galeriepfade; bestehende Schutzprüfungen nicht abgeschwächt.
- [x] Lokale iOS-/Android-Kompilierung, Detekt und statischer Gesamtlauf erfolgreich (`interaction-ux-ios.log`, `interaction-ux-android.log`, `interaction-ux-static.log` unter SSD/IDE/CI-2026-11-01). Uncommittiert auf `main`, keine Installation, kein Git-Push oder Liveänderung dieses Folgepasses.
- [ ] Native Geräte-/Gesten-/Tastatur-/A→B-Laufzeitabnahme und visuelle Gegenüberstellung weiterhin offen. Keine neuen funktionalen Tests ausgeführt; Codeprüfung ist kein Nachweis identischer Pixel oder Fehlerfreiheit.

Details und Nutzer-/Entwickler-/Betriebsgrenzen: [Consumer-Spatial-UX, Folgepass](design/CONSUMER_SPATIAL_UX_2026-11-01.md#folgepass-klare-nächste-schritte-und-bildinspektion).

## Geräteübergabe: neue Ansichten und Merch-Zoom — 01.11.2026

- [x] Auf ausdrücklichen Wunsch den aktuellen iOS-Stand für „iPhone von Yang D. Nash“ gebaut und installiert: `com.skydown.ios`, Debug `1.0.7 (10059)`. Geräte-Build erfolgreich (`immersive-ux-nash-build.log`).
- [x] Inkrementelle Asset-Ressourcensignatur mit der unveränderten vorhandenen Development-Identität erneuert; Kennung/Entitlements erhalten. Anschließende strenge Signaturprüfung erfolgreich, Installation und Appstart von `devicectl` bestätigt. Keine App-/Datenlöschung.
- [x] Enthält die neuen Home-/Studio-/KI-/Kontoansichten und die Merch-Bildinspektion. Kein Git-Push, Storeupload, Serverdeployment oder Testkauf.
- [ ] Nutzerabnahme am Gerät: neue Einstiege, Kontobereiche, KI-Optionen sowie Pinch/Doppeltippen/Reset und normales Blättern im Merch-Vollbild. Installations-/Startbestätigung ersetzt diese Prüfung nicht.

## Räumliche Consumer-UX: Home, Studio, Merch, KI und Konto — lokal 01.11.2026

- [x] Home-Erfassung als kurze beschriftete Iconaktionen; Bereichszähler mit eigenen Symbolen und kürzeren Namen. Bestehende Composer-/Manager- und Speicherpfade bleiben unverändert. Keine reine Icon-Ratestruktur für wichtige Funktionen.
- [x] Studiozugang auf beiden Plattformen oberhalb des Künstler-/Musikbereichs. Foto-/Lichtbühne mit statischer Perspektive, getrennten Produktionscredits, kompaktem Profilumschalter und klaren unveränderten Servicepreisen statt weiterer Preisboxen.
- [x] Produktbilder in räumlicher Merch-Bühne mit Bodenschatten und endlichem 280-ms-Lichtwechsel bei Bildauswahl. Motiv-/Farbpixel unverändert; Auswahl, Preise, Warenkorb und Checkout nicht umprogrammiert.
- [x] Bildinspektion im bestehenden Vollbildviewer: Zoom 1–4×, begrenzte Bewegung, Doppeltippen/Reset und zugängliche separate Aktionen. Originalgröße gibt Blättern frei; Bild-/Seiten-/Größenwechsel setzt Zoom zurück. Keine 3D-Modelle, zusätzlichen Downloads oder kostenpflichtigen Effektdienste eingeführt.
- [x] KI Chat-first: kompakte Modus-/Workflowauswahl, kleine Chatoptionen/Hilfe, optionale Startideen. Tatsächliche Tarif-/Nutzungsdetails bleiben erreichbar; Ausnahmehinweise bleiben beim Composer sichtbar. Mitgliedschaftsintent und Usage-Sheet synchron gegen geänderte UUID/Kontorevision/UID/Sitzungsgeneration abgesichert, Löschbestätigungen conversation-/sitzungsgebunden. Keine neuen Preise, Modellaufrufe oder Budgetquellen.
- [x] Einstellungen in Profil/Abo/Mitteilungen/Darstellung/Hilfe gegliedert. Kontoverwaltung optional, laufende Kontofunktionen und Fehler erkennbar, Ownerwerkzeuge unter Administration. Vorhandene Bestätigungen, Rechte, Sitzungswechsel und übrige Ziele erhalten.
- [x] Neue Texte in zehn Ressourcensprachen, neue Komponenten mit fokussierten Größenbudgets. Guards folgen den tatsächlich neuen Studio-/Workflowkomponenten; neuer Consumer-UX-Strukturguard prüft u. a. weiter erreichbare Nutzungsdetails, Kontextbindung und begrenzte Bildtransformation.
- [x] Lokale iOS-/Android-Kompilierung und Detekt erfolgreich; gerätefreier statischer Gesamtlauf erfolgreich (`immersive-ux-*` auf der SSD unter IDE/CI-2026-11-01). Keine neuen funktionalen Tests ausgeführt. Kein Commit, Git-Push, Storeupload, Deployment oder Installation dieses Pakets.
- [ ] Native visuelle Gegenüberstellung, große Schrift/Fokus/Tastatur, echte Kontowechsel, Zoom vs. Paging/Rotation und Performance abnehmen. Quellcode-/Compilerbefunde sind keine Funktions- oder Sicherheitsgarantie.
- [ ] Gruppenchats als getrenntes Server-/Regel-/Moderations-/Kostenpaket umsetzen; nicht in den bestehenden Zweierchat hineinschalten. Echtes Produkt-3D benötigt geeignetes Material und ist nicht durch die optische Bühne ersetzt.

Umfang, Quellen, erhaltene Wege und Grenzen: [Consumer-Spatial-UX-Protokoll](design/CONSUMER_SPATIAL_UX_2026-11-01.md).

## Geräteinstallation auf ausdrücklichen Wunsch — 01.11.2026

- [x] Aktuellen Stand mit der kompakten Home-Struktur für das verbundene „iPhone von Yang D. Nash“ gebaut. Lokale Debugversion `1.0.7 (10059)`, Bundle `com.skydown.ios`.
- [x] Zusätzliche Signaturprüfung erkannte eine veraltete Asset-Ressourcensignatur im inkrementellen Buildprodukt. App mit derselben vorhandenen Apple-Development-Identität unter Erhalt von Kennung und Entitlements neu signiert; anschließendes `codesign --verify --deep --strict` erfolgreich. Keine Projekt-/Berechtigungsänderung oder neue Provisionierung.
- [x] Korrigiertes Buildprodukt über `devicectl` installiert und Start vom Gerät bestätigt. Keine vorherige App-/Datenlöschung, kein Git-Push, Storeupload oder Serverdeployment.
- [ ] Native visuelle und funktionale Abnahme durch den Nutzer. Erfolgreicher Installations-/Startbefehl ist keine vollständige UI-, Laufzeit- oder Sicherheitsprüfung.

## Kompakte filmische Home-Struktur — lokal 01.11.2026

- [x] Gleiche Informationsfolge in SwiftUI und Compose: filmischer Einstieg mit primärer Musikaktion und eindeutig zugeordnetem Artist, direkte Film-/Pieces-/Studiozugänge, eine auswählbare Medienzone, Chat, kompakter persönlicher Bereich sowie optional Welt/Projekte. Doppelte Utility-Zielkarten und zweite Hero-Zielreihe entfernt; vorhandene Service-/Projekt- und Social-Inhalte bleiben erreichbar.
- [x] Bühnenminimum breitenabhängig zwischen 320 und 440 statt bisher 560 Punkten, mit inhaltlichem Wachstum bei großer Schrift. Getrennten Übergangsspalt entfernt; vorhandenes Originalmotiv, transparentes Logo und Licht-Backdrop bleiben. Keine neuen Mediendownloads, Bibliotheken, Hintergrundtimer oder Anbieter.
- [x] Musik-/Filmwechsel zeigt jeweils eine vorhandene Medienkarte, nicht beide übereinander. Verdeckte Inline-Videowiedergabe wird gestoppt; vorhandene Musiksession bleibt über ihre Transportfläche erreichbar. Rückfallnavigation wählt zuerst die passende Medienansicht und adressiert den vorhandenen Medienabschnitt. Keine neue Playerautorität oder automatische Wiedergabe.
- [x] Workspace-/Welt-Auswahl an die Sitzung gebunden. Normale Home zeigt keine langen Aufgabenlisten; Speicher-/Synchronisationsfehler und laufendes Ownerbriefing bleiben sichtbar. Erfolgreiches Briefing öffnet den Bereich, der anschließend wieder geschlossen werden kann. Neutrale Bereichsbeschreibung statt unbelegter Null-Zähler während initialem Laden.
- [x] Unabhängiger Source-Gegencheck: Musik läuft nach Wiederaufnahme im Film-Bereich bei Rückkehr zu Musik auf beiden Plattformen weiter; verstecktes Inlinevideo wird gestoppt. Künstler-/Sociallinks sind auf beiden Plattformen separat aufklappbar, behalten ihre Auswahl beim Schließen des Weltbereichs und setzen sie bei Sitzungswechsel zurück. Dies ist Codeprüfung, keine ausgeführte Interaktionsprüfung.
- [x] Funktionen erhalten: Musik/Film/Künstler, Shop/Warenkorb, Studio, Projektentwurf, Services/Markengeschichte/Künstlerlinks, Chat, Profil/Einstellungen/Anmeldung, KI-/Workflowzugang, drei Erfassungsformulare und Manager sowie Private-/Team-Briefing mit bisherigen Rechte-/Sitzungsprüfungen. Keine Änderungen an Backend, Zahlungslogik oder Berechtigungen.
- [x] Neue Beschriftungen in allen zehn vorhandenen Ressourcensprachen; fokussierte Präsentationsmodule und zusätzlicher Strukturguard. Bestehende Guards auf die tatsächlichen neuen Zielkomponenten umgestellt, Geometrieabgleich um `sceneWidthScale` ergänzt; Größenbudgets nicht angehoben.
- [x] Lokaler iOS-Build, Android-Kotlin-Kompilierung, Detekt und gesamter gerätefreier statischer Prüflauf erfolgreich (`home-recompose-ios.log`, `home-recompose-android.log`, `home-recompose-static.log` unter SSD/IDE/CI-2026-11-01). `main`, uncommittete lokale Änderungen; kein Git-Push, Deployment oder Installation.
- [ ] Native visuelle Gegenüberstellung, Geräte-Performance, tatsächliche Rückkehr-/Sitzungs-/Tastaturinteraktion und funktionale Abnahme. Keine neuen funktionalen Tests ohne erneute scoped Zustimmung. Zwei bis drei Bildschirmhöhen bleiben Layoutziel, kein gemessenes Ergebnis.

## Home neu priorisiert und Bestellansicht lokal weiter angeglichen — 01.11.2026

- [x] Erneute Recherche und codebezogene Home-Diagnose: [Umbauplan](design/HOME_CINEMATIC_REPLAN_2026-11-01.md). Konkrete Dramaturgie, weniger gestapelte Bereiche, erhaltene Funktionen, Rollenwege, Bewegungs-/Materialregeln und überprüfbare Abnahmeziele. Herstellerprinzipien von eigenen Designentscheidungen getrennt; kein erfundener 2027-Standard.
- [ ] Neue Home-Komposition umsetzen und visuell vergleichen. Recherche und Plan sind keine fertige Neugestaltung.
- [x] Vorher begonnenes Kundenbestellungs-Paket: Android klappt technische Provider-/Zahlungsreferenzen wie iOS separat auf; Zahlungs-/Versandstatus und Tracking bleiben außerhalb. Ruhige Bestellfläche, adaptiv umbrochene und auswählbare Werte; iOS-Metadaten ohne unnötigen Spacer in der Großschriftanordnung. Neue Detailbeschriftung in zehn Ressourcensprachen.
- [x] Lokaler iOS-Build, Android-Kotlin-Kompilierung, Detekt und gerätefreie statische Prüfungen erfolgreich (`customer-orders-*`). Keine neuen Funktionstests, echten Bestellungen, Installationen, Serveränderungen oder Git-Pushs. Noch keine native visuelle oder Laufzeitabnahme.

## Versandpflege: gleiche Arbeitsführung und getrennte Kundenvorschau — lokal 01.11.2026

- [x] Native Status- und Versanddienstleisterauswahl über dieselbe benannte Editorfamilie. Erlaubte Stufen stammen weiterhin aus den bestehenden Statusregeln (`store.statusChoices`/`choices(saved)`), nicht aus einer neuen UI-Liste. Unbekannte aktuelle Werte bleiben als Bestand erkennbar, statt automatisch ersetzt zu werden. Keine neue Abwicklung oder gespeicherte Statusänderung.
- [x] Android-Eingaben nutzen gemeinsame ruhige Felder statt älterer Standard-Outlines. Passende ASCII-/Dezimal-/URL-Tastaturen für Referenz, Kosten und Tracking. Beide Plattformen schließen die Tastatur vor Dokumentieren und vor dem bestehenden Neulade-/Verwerfschritt. Geldvalidierung, Revisionskonflikte, Private-Cost-Speicherung und Busy-/Rechtegates unverändert.
- [x] Kundenvorschau auf beiden Plattformen auf Quiet-Lesefläche. Sie erhält weiterhin ausschließlich Statusdarstellung und Trackingnummer, keine internen Kosten oder Lieferantenreferenzen. Beschreibung trennt Entwurf und mögliche Benachrichtigung nach bestätigtem Speichern; keine neue Zahlungs-, Versand- oder Zustellbestätigung.
- [x] **Prüfstatus:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Komplette statische Strecke mit erweiterten Auswahl-/Vorschauverträgen sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/fulfillment-ui-{ios,android,static}.log`. Keine echten Bestellungen gelesen/geändert, keine Produktions-/Versand-/Benachrichtigungsaktion. Keine funktionalen Status-/Kosten-/Konflikt-, Tastatur-, Screenreader- oder Geräteprüfungen. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Liveänderung.

## Mitteilungszentrale: gemeinsame Auswahl und Kategorien — lokal 01.11.2026

- [x] Beide nativen Verläufe nutzen die gemeinsame benannte Filterauswahl statt unterschiedlicher Menüflächen. Filterwerte und rein lokale Filterung geladener Einträge bleiben unverändert; keine neue Datenabfrage beim Filtern. Fehler verwenden die gemeinsame Error-Statusfläche statt eines aus dem Chat geliehenen Hinweises.
- [x] Android-Präferenzzeilen sind mindestens 48 dp hoch und als gesamte Switch-Zeile bedienbar. Nur eine Toggle-Aktion; vorhandene Loaded-/Busy-Gates bleiben erhalten. Kategorie-Klappbewegung auf denselben 200-ms-Statusrhythmus wie iOS gebracht, mit vorhandener Reduce-Motion-Behandlung.
- **Unverändert:** Präferenzentwurf/Speichern/Verwerfen, Systemberechtigungswege, Serverfreigabe, Lesemarkierungen, Paging und Zielnavigation. Keine Änderung als gelesen markiert, keine Mitteilung versandt und keine Berechtigung angefordert. Ungelesenzahl bleibt eine Zahl innerhalb geladener Einträge, kein globaler Gesamtzähler.
- [x] **Prüfstatus:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Komplette statische Strecke inklusive erweiterten Inbox-Quellverträgen sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/inbox-ui-{ios,android,static}.log`. Keine funktionalen Präferenz-/Kontowechsel-/Navigations-, Screenreader- oder Geräteprüfungen. Keine Push-/Zustellzusage und kein vollständiger Pixelabgleich. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Liveänderungen.

## Bereichsübergreifende Lichtsignatur — lokal 01.11.2026

- [x] Gemeinsame WorldSectionHeader auf beiden Plattformen mit gerichteter 44er-Lichtmarke statt kurzer flacher Linie. Bestehende Bereichspaletten bleiben Eigentümer der Farbe; Musik, Film, Shop, Kommunikation und Administration werden nicht auf dieselbe Farbe gesetzt. Kleine Textschattierung nur in dunklen Ansichten; keine neue Karte oder geschlossene Hintergrundplatte um den Orientierungskopf.
- [x] Wechsel der Bereichsfarbe nutzt auf der Dekormarke den vorhandenen 240-ms-Kontextrhythmus. Keine Animation auf dem gesamten Header-/Aktionsbaum und keine neue Interaktion auf nicht bedienbaren Überschriften. Bei reduzierter Bewegung unmittelbare Farbübergabe. Native Überschriftensemantik, Umbruch und bestehende IDs bleiben erhalten.
- [x] Gemeinsame Android-Druckreaktion, CTA-Chrome und Premium-Iconaktion nutzen einen eigenen `skydownPressTween` mit denselben 160 ms und Kontrollpunkten wie SwiftUIs vorhandene Micro-/Press-Interaktion. Allgemeine Bildschirm-/Exit-Kurven bleiben unverändert; ebenso Klick-/Drag-off-Verarbeitung, Haptik und Freigaben. Vorhandene Reduce-Motion-Gates bleiben vor dem Spec aktiv.
- **Reichweite/Grenzen:** Gemeinsame Kopfkomponente wird u. a. von Chat, Support, Einstellungen, Mitteilungen, KI/Agent und Workspace-/Ownerköpfen genutzt. Das ist kein Nachweis, dass jeder Screen diese Komponente verwendet oder bereits denselben nativen Look hat. Keine neue Gesamtkomposition, individuelle Bildregie oder gemessene Kontrast-/GPU-/Screenreaderabnahme. Bestehende Aktionskomponenten behalten ihre eigenen Press-States; keine neue Gesture-/Netzwerk-/Playerlogik.
- [x] **Prüfstatus:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Komplette statische Qualitätsstrecke mit erweiterten Geometrie-/Pressverträgen sowie `git diff --check` bestanden. Die bisherige Kartensperre bleibt für den äußeren Header bestehen, reine Titelschattierung ist gezielt zugelassen. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/world-headers-{ios,android,static}.log`. Keine neuen funktionalen oder Geräteprüfungen. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Liveänderungen.

## Filmischer Einstieg: berührungsgebundene Lichtreaktion — lokal 01.11.2026

- [x] Home-Poster reagiert über den vorhandenen nativen Button-/Pressed-Zustand: warme und kühle Lichtquelle werden beim Berühren stärker und gehen beim Loslassen zurück. Neue Intensitäten auf beiden Plattformen gepaart (warm 0,32 → 0,48; kühl 0,22 → 0,32). Bestehender Schutzverlauf für weiße Schrift unverändert. Kein neuer Filter auf Originaldateien und kein Motivtausch.
- [x] Poster-Druckfeedback und Richtungsanzeige nutzen eine explizit gleiche 160-ms-Kurve (0,17/0,92/0,26/1). Android ersetzt die zusätzliche Standard-Ripplefläche des Posters durch Licht-/Opacityfeedback, entsprechend dem iOS-Stil. Bei reduzierter Bewegung keine zusätzliche Interpolation; kein Zoom oder Kameraschwenk. Eingabe-/Drag-off-/Tastatur-/Accessibilityaktivierung bleiben beim nativen Button; keine neue Geste.
- [x] Kleine native Press-Styles bleiben bei den Home-Materialindikatoren statt weiterer Logik in der Szenenwurzel. Keine Mindestwartezeit, Schleife, Medieninstanz, Bildquelle, Datenabfrage oder Zahlung. Navigation startet unabhängig von einer laufenden dekorativen Rückmeldung.
- [x] **Prüfung:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Komplette statische Strecke mit gepaarten Licht-/Pressparametern und nativer Signalverdrahtung sowie `git diff --check` bestanden. Komponentenbudgets unverändert. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/cinema-touch-{ios,android,static}.log`.
- **Grenzen:** Das ist ein interaktiver Finish-Pass, keine neue Gesamtkomposition, echte 3D-Szene, Fotogradierung oder fertige „Hollywood“-Abnahme. Sichtbare Stärke, reale Press-/Scrollgesten, Kontrast und Framezeiten sind nativ zu beurteilen; keine neuen funktionalen oder Gerätetests. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Liveänderung.

## Video-Katalogzuordnung: ruhige Arbeitsfläche und benannte Auswahl — lokal 01.11.2026

- [x] Die gemeinsame Video-Metadatenpflege nutzt auf beiden Plattformen Quiet-Arbeitsflächen statt filmischer Standardflächen. Android-Klappzustand folgt dem gleichen bestehenden 200-ms-Statusrhythmus wie iOS; reduzierte Bewegung bleibt berücksichtigt. Gleiche UI-Kennung `video.catalog.editor` für gezielte spätere Sichtprüfung.
- [x] Leere Song-Auswahlbeschriftungen vermieden: iOS verwendet bei fehlendem Songtitel den vorhandenen Videotitel, anschließend die bestehende Song-ID; Android behält seinen Videotitel-Fallback und ergänzt die ID für ebenfalls leere Videotitel. Nur Darstellung: keine neuen Werke oder Artistzuordnungen erfunden und kein Videotitel als Songtitel gespeichert. iOS baut die Videotitel-Zuordnung einmal je Berechnung auf, statt pro Song den gesamten Katalog erneut zu durchsuchen.
- **Unverändert:** Song-ID-/Titel-/Artist-Entwurf und drei Auswahlfelder; Aufheben entfernt nur die Zuordnungs-ID. Speichern bleibt im übergeordneten Videoeditor. Keine Artist-Kontorechte, Uploads, Streams, Datenmigration oder Serveränderung.
- [x] **Prüfstatus:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Gesamte statische Strecke mit erweitertem Videoeditor-Quellvertrag sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/video-editor-ui-{ios,android,static}.log`. Keine neue funktionale Auswahl-/Editor-, Sprach-, Screenreader- oder Geräteabnahme. Nicht mit vollständiger Künstler-/Videoverwaltung oder Pixelparität gleichsetzen. Lokal auf Yotta/main, ohne Installation oder Commit/Push.

## Kategorie-/Produktpflege: Eingabe und Bildvorschau — lokal 01.11.2026

- [x] **Kategorien:** Android-Sichtbarkeit als ganze mindestens 48 dp hohe Switch-Zeile mit nur einer Toggle-Aktion; vorhandene Busy- und Referenzschutzgates unverändert. Slug erhält ASCII-Tastatur, Sortierung eine Zahlentastatur mit Fertig-Aktion. Tastatur schließt vor Fotoauswahl und Speicherübergabe. iOS schließt Eingabe vor Kategorie-Speichern ebenfalls. Kein automatischer Upload-/Speicherversuch ausgeführt.
- [x] **Bildvorschau:** Kategoriepreview auf beiden Plattformen mit 180 hohen, passend abgerundeten Vorschauflächen; iOS erhält den korrekten Bildtyp als zugängliche Beschriftung statt des festen „Produktbild“-Labels. Bestehende Produktvorschauen behalten ihren Standardwert. Keine neuen Bilder, Downloads oder Änderungen an Medien-/Uploadadaptern.
- [x] **Produkt-/Preisänderung:** iOS-Produkteditor und Android-Preiseditor beenden Eingabe vor der bestehenden Speicheraktion. Betragsvalidierung, Bestände, private Kosten, bestätigter Abschluss und Konflikt-/Verwerfgates unverändert. Keine Preisberechnung oder fachliche Veröffentlichung geändert.
- **Bekannte Paritätsgrenzen:** iOS-Kategorie-/Produkt-Stepper begrenzt Sortierung derzeit auf 10.000, Android-Kategorieformular auf 100.000. Nicht pauschal angeglichen, ohne den vollständigen Speicher-/Serververtrag zu klären. Android-Ausblenden bestehender sichtbarer Kategorien bleibt bis zur sicheren Referenzprüfung gesperrt; diese Grenze wurde nicht für optische Gleichheit entfernt. Vollständige Produkt-/Varianten-/Finanzparität bleibt offen.
- [x] **Prüfung:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Gesamte statische Strecke einschließlich erweitertem Kategorie-Quellvertrag sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/category-ui-{ios,android,static}.log`. Keine funktionalen Kategorie-, Upload-, Preis-, Rollen- oder Geräteprüfungen. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Liveänderung.

## Moderation: stabiler Kontext und nachvollziehbares Prüfen — lokal 01.11.2026

- [x] **Übersicht:** Der Workspace-Kontext bleibt auf beiden Plattformen sichtbar, wenn Meldungen eintreffen. Android nutzt wie iOS eine native segmentierte Einzelauswahl für offen/bearbeitet statt zweier Filterchips. Geladener Umfang, Filterlogik, Paging und Lade-/Fehlergates bleiben unverändert.
- [x] **Übermittelte Ausschnitte:** Gleiche Quiet-Leseflächen mit bestehender Sprecherzuordnung, auswählbarem Nachrichtentext und Metadaten. Android ergänzt das schon geladene Meldungsdatum sowie vorhandene Nachrichtenzeiten und beachtet die Geräte-Zeitdarstellung; Werte ≤ 0 werden nicht als künstliches 1970-Datum ausgegeben. Kein Zugriff auf zusätzliche/private Chatverläufe oder neue Datenabfrage.
- [x] **Entscheidung:** iOS erhält die gemeinsame primäre Abschlussaktion. Beide Plattformen schließen die Tastatur vor der Bestätigung. Androids letzte Bestätigung benennt wie iOS die tatsächliche Folge (Chatkonto sperren/Abschließen) statt eines unklaren „Bestätigen“; die Sperraktion bleibt erkennbar destruktiv. Bestehende Begründungsgrenzen, Rechte-/Revisionsprüfungen und resolve-Befehle unverändert. Keine Moderationsaktion ausgeführt.
- [x] **Prüfstatus:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Komplette statische Strecke einschließlich erweitertem Quellvertrag für Übersicht, Leseflächen und Bestätigung sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/moderation-ui-{ios,android,static}.log`. Keine erneute funktionale Moderations-/Kontosperr-, Screenreader-, Datums-/Zeitzonen- oder Geräteabnahme. Kein Pixelparitätsbeleg. Lokal auf Yotta/main, ohne Installation, Commit/Push, echte Meldungen oder Liveänderungen.

## Support und Chatbetrieb: Formular-/Arbeitsflächenfamilie — lokal 01.11.2026

- [x] **Chatbetrieb:** Beide Plattformen erhalten denselben Workspace-Kontext in der Administration-Lichtwelt, gemeinsame lesbare Zahlen-/Begründungsfelder und eine klare primäre Speicheraktion. Android-Zahlenfelder verwenden Zahlentastatur mit Fertig-Aktion; Speichern, Pausieren und Neuladen schließen die Tastatur. iOS nutzt die vorhandenen fokussierten Feldwerkzeuge und beendet Eingabe vor diesen Aktionen ebenfalls. Pause bleibt ausdrücklich bestätigungspflichtig; Android stellt sie passend zu iOS als Warn-/Destruktivaktion dar. Abfragen, Parsing der Tagesgrenzen, Model-/Servicebefehle und fachliche Bestätigung unverändert.
- [x] **Supportanfrage:** Beide Senden-Buttons zeigen die vorhandene Busy-Phase und schließen die Tastatur vor Übergabe an das bestehende Feature. Android-Liveanfrage nutzt eine gesamte, mindestens 48 dp hohe Switch-Zeile mit genau einer Toggle-Aktion statt eines kleinen separaten Schalters. Keine automatische Anfrage, Anwesenheits- oder Sofortantwortzusage.
- [x] **Gesprächszusammenfassung:** Android erhält dieselbe Quiet-Flächenrolle und den vorhandenen 200-ms-Statusrhythmus. Lokaler Klapp-/Scrollzustand ist durch `.id(item.id)` beziehungsweise `key(selected.id)` an die konkrete Anfrage gebunden; Nachrichteneingabe und bestehender Verlauf werden dabei nicht neu erstellt. Das ist Quellverdrahtung, kein nativer Anfragewechseltest.
- [x] **UTF-16-Vertrag:** SDK-freie `ChatDraftEligibility`-Modelle werden von den tatsächlichen Support-/Chatbetriebsformularen verwendet. Supportgrenzen bleiben 120/2000 UTF-16-Einheiten; Begründung bleibt 300 wie im bestehenden JS-Serververtrag. iOS bisheriger Graphemzähler für die Begründung korrigiert; beide Editoren zeigen Grenze/Fehler an, ohne Eingaben abzuschneiden. Keine Änderung serverseitiger Kontingente oder Rechte.
- [x] **Freigegebene Prüfung:** Fünf gezielte Android-Validierungstests (null Fehler/übersprungene Fälle) und ausführbare Swift-Prüfung bestanden: inklusive Grenzen, Emojis/UTF-16, Leerzeichen sowie Busy-/wieder verfügbare Eingabe. Kein Speicherdienst oder Request-Controller wurde dabei ausgeführt. Android-Kotlin-Kompilierung und `detektAll`, iOS-Debugbuild für generisches Gerät (Exit 0), komplette statische Strecke sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/chat-ops-ui-{android,ios,static}.log` und `chat-draft-swift.log` im selben Ordner. Anfragewechsel bisher nur über Quellverträge geprüft, nicht per Geräte-/Emulatortest. Keine End-to-End-, Screenreader-, Tastatur- oder Pixelparitätsabnahme.
- **Arbeitsgrenze:** Lokal auf Yotta/main, ohne Installation, Commit/Push, echte Nachrichten, Supportanfragen, Serveraufrufe oder Liveänderungen. Admin-/Supporttexte enthalten weiterhin Legacy-Deutsch; keine vollständige Internationalisierung behauptet. Weitere Screens und die vollständige Gesamt-UX-Abnahme bleiben offen.

## Owner-Prüfübersichten und Preis-Speicherzustand — lokal 01.11.2026

- [x] **Zahlungsprüfung und Projektbenachrichtigungen:** Beide nativen Owner-Übersichten nutzen gemeinsame Arbeits-/Statuskomponenten statt einzelner Spinner beziehungsweise bloß roter Fehlersätze. Aktualisieren bleibt eine explizite, während des vorhandenen Ladevorgangs gesperrte Aktion mit Ladeanzeige. Der bereits vorhandene serverlesende Transport und seine Seiten-/Kontogrenzen wurden nicht umgeschrieben.
- [x] **Filter/Suche:** Zahlungsumgebung auf beiden Plattformen über die gemeinsame benannte Auswahl; Android-Suche über das gemeinsame Eingabefeld. Fehlender Android-Filtertitel in zehn Sprachen sowie die acht bislang fehlenden iOS-Titel ergänzt und in den Sprachpaar-Quellvertrag aufgenommen. Das ist keine vollständige Übersetzung aller Legacy-Ownertexte. Such-/Filterwerte bleiben lokale Sicht auf geladene Referenzen, keine neue Serverabfrage beim Tippen. iOS behält seine native `.searchable`-Integration; keine Behauptung identischer Systemsteuerung.
- [x] **Preiseditor Android:** Der bestehende bestätigungspflichtige Save-Pfad erhält am Button eine echte Ladephase (`busy` mit geladenem Preisfenster); initiales Laden ohne Fenster wird nicht als Speichern etikettiert. Modell, Betragsvalidierung, atomarer Preis-/Kostenwrite und Konflikt-/Schließgates unverändert. Das ist keine neue Funktionsparität des gesamten Finanzbereichs.
- **Sicherheit/Umfang:** Prüfübersichten bleiben nur lesend. Kein Status wird als Rückerstattung, Reconciliation, Zahlung oder Mailzustellung umgedeutet. Keine neuen Queries, automatischen Wiederholungen, Versandaktionen oder Kostenfreigaben. Bestehende Legacy-IO-Platzierung und vollständige Owner-UX-/Rückwegabnahme bleiben offen.
- [x] **Prüfstatus:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Gesamte statische Qualitätsstrecke mit erweitertem Sprachpaar- und gezieltem Owner-Präsentationsvertrag sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/owner-review-ui-{ios,android,static}.log`. Keine echten Finanz-/Kontodaten gelesen, keine funktionalen Tests oder Geräteinteraktionen. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Liveänderungen.

## Profil und Editor-Auswahl: zusammenhängende Arbeitsflächen — lokal 01.11.2026

- [x] **Profil:** Auf beiden Plattformen gehören Bearbeiten, Profilfoto und Galerie nun zu einer abgerundeten Quiet-Arbeitsfläche statt einer flachen rechteckigen Hintergrundplatte. Primäre/sekundäre Aktionen bleiben unterscheidbar und an ihre vorhandenen Freigaben gebunden. Entfernen erscheint nur bei einem nichtleeren Bildverweis; iOS berücksichtigt zusätzlich das vorhandene `hasAvatar`-Signal. Die explizite kontextgebundene Bestätigung und erneute Prüfung im Profilfeature bleiben erhalten. Keine tatsächliche Profil-/Bildänderung ausgeführt.
- [x] **Auswahlfamilie:** Gleicher ruhiger Flächencharakter und lesbare Arbeitsbeschriftungen für native Editor-Auswahl. Unbekannte gespeicherte Werte bleiben sichtbar und erhalten; Android bietet sie jetzt wie iOS auch als markierten Bestandseintrag im Menü an. Keine automatische erste Auswahl. Erneutes Wählen des aktuellen Eintrags löst keinen Änderungscallback aus; iOS prüft zusätzlich den Enabled-Umgebungswert und bekannte IDs.
- [x] **Android-Menükontext:** Optionen-/Label-/Wert-/Freigabewechsel schließen das transiente Menü. Ein noch eintreffender Auswahlcallback prüft aktuelle Freigabe, Wert und Optionen, bevor ein neuer bekannter Wert an das vorhandene Feature übergeben wird. Das ist eine UI-Sicherung, keine allgemeine Kontowechsel- oder Berechtigungsautorität; deren Prüfungen bleiben beim Feature/Server. Native iOS-Menüpräsentation bleibt beim System.
- [x] **Prüfung:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Gesamte statische Qualitätsstrecke mit erweiterten Profil-/Auswahlverträgen sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/profile-choice-{ios,android,static}.log`.
- **Grenzen:** Keine neue Speicherung, Rollen-/Preiskalkulation oder Datenmigration. Keine funktionale Menü-/Tastatur-/Screenreader-/Profilprüfung und kein Pixelvergleich. Dieses Paket verbessert eine wiederverwendete Arbeitsflächenfamilie, nicht alle acht Reisen vollständig. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Liveänderungen.

## Appweite Komponentenqualität: Arbeitsflächen und verständliche Zustände — lokal 01.11.2026

- [x] **Nicht nur ein Screen:** Gemeinsame Android-Eingabe-/Statuskomponenten und native iOS-Feld-/Statuskomponenten überarbeitet. Quellsuche vor Änderung: Android-Eingaben in 29 UI-Dateien inklusive Definition, Android-Statuspanels in 26, iOS-Statuspanels in 36 View-Dateien. Das sind Quellreichweiten, keine gezählten oder abgenommenen Screens.
- [x] **Lesbare Formhierarchie:** Eigener Android-Labelstil (15 sp, 20 sp Zeilenhöhe, semibold) statt kompaktem redaktionellen Metatext; ruhende Beschriftungen klarer hervorgehoben. Fokus-/Fehlerkontur und Label wechseln mit bestehenden 160-ms-Tokens, ohne Verzögerung der Eingabe. Bei reduzierter Bewegung sofortige Werte. Benutzerdefinierte Labelslots bleiben in Verantwortung der Aufrufer. iOS-Feldfehler bekommen einen bedingten Accessibilityhinweis, ohne vorhandene Hinweise bei fehlerfreien Feldern zu überschreiben; Fehleraufbau nutzt vorhandenen Micro-Token.
- [x] **Status und Aktion getrennt:** Neutrale Android-Hinweise standardmäßig Info statt allgemeiner KI-Funken; ausdrücklich gewählte Fachsymbole bleiben möglich. Statusfarben/Symbole bleiben eigene Bedeutungsträger. Die Hauptaktion erhält auf beiden Plattformen die Markenfarbe; Android nun als gefüllte, breite Standardaktion statt kleinem Outline-Button. Lade-/Rechte-/Fachgates unverändert, keine neue Aktion oder Erfolgsannahme.
- [x] **Zehn Sprachen:** Fünf gemeinsame Zustandslabels für Information, Erfolg, Warnung, Fehler und Laden in beiden Ressourcenfamilien ergänzt; hartcodierte deutsche Zustandsbeschreibungen entfernt. Dekorative Statusindikatoren im Panel nicht nochmals separat vorgelesen; iOS-Container erhält getrennt zugängliche Kinder statt einer zusammengeführten Schaltfläche. Diese Quellenänderung ist keine native Screenreaderabnahme.
- **Recherche:** [Apple Accessibility-Container](https://developer.apple.com/documentation/swiftui/view/accessibilityelement%28children%3A%29/) und [Compose-Semantik](https://developer.android.com/develop/ui/compose/accessibility/semantics) für Gruppierung und Zustands-/Fehlerinformation abgeglichen. Keine psychologischen Leistungs- oder Kontrastzertifizierungsversprechen.
- [x] **Prüfung:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Komplette statische Qualitätsstrecke inklusive zehn Sprachpaaren und erweiterten Feld-/Feedbackverträgen sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/shared-quality-{ios,android,static}.log`. Keine funktionalen Tests oder Geräteinteraktionen ausgeführt.
- **Restumfang:** Quellverträge prüfen Ressourcen und Kontur-/Statusverdrahtung, nicht reales Verhalten. Keine neue vollständige Sichtung der acht Reisen, Kontrast-/GPU-/Tastatur-/Screenreaderprüfung oder Pixelparität. Legacytexte, echte Zustell-/Checkoutfälle und iOS-Aufgaben-/Notiz-Wiederholungs-IDs bleiben offen. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Liveänderung.

## Medien-/Shopzustände: gemeinsamer Bewegungsrhythmus — lokal 01.11.2026

- [x] **Medien:** Hörprobenzeilen wechseln ihre Statushöhe mit dem bestehenden 200-ms-Statusrhythmus. Beim aktiven Player besitzt die äußere Leiste die Größenanimation, die innere Zeile animiert ihren Aufbau nicht zusätzlich. Androids bisheriges Stoppsymbol während des Ladens durch Pause ersetzt, entsprechend der bestehenden Aktion und iOS-Darstellung. Bei reduzierter Bewegung bleibt die Aktion mit lesbarem Status erhalten, ohne laufenden Spinner. Keine neue automatische Wiedergabe, Pause/Resume-Policy oder Änderung der Auswahl.
- [x] **Shop:** Bestehenden Android-Detailfuß auf denselben Statusrhythmus abgestimmt, statt eine weitere animierte Feedbackhülle darüberzulegen. Der gemeinsame Compose-Größenspec unterstützt eine ausdrücklich gewählte Dauer; andere Aufrufer behalten den bisherigen Default. iOS berücksichtigt reduzierte Bewegung ohne zusätzliche Statusanimation und vermeidet Überblendung der aktionsführenden Erfolgs-/Fehlerzweige. Erfolgszustand bleibt eine bestätigte Warenkorbaufnahme, keine Zahlung.
- **Unverändert/offen:** Künstler-/Track-/Videokontext, Farbe/Größe/Anzahl, Warenkorb-Persistenz, Checkout und Rückwegsteuerung wurden in diesem Präsentationspaket nicht umgeschrieben. Ihre vollständige Wiederaufnahme-/Gestenabnahme ist damit nicht erneut bewiesen. Kein neuer Video-Detailübergang oder Vollständigkeits-/Pixelparitätsbeleg. Native Bewegungswirkung, Kontrast, Touch-/Screenreaderverhalten und Performance offen.
- [x] **Prüfstatus:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Ergänzter Medien-/Shop-Quellvertrag, gesamte statische Strecke und `git diff --check` bestanden. Die UI-Dateibudgets bleiben unverändert. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/media-shop-motion-{ios,android,static}.log`. Keine funktionalen Tests, Streams, Käufe, Installation, Commit/Push oder Liveänderungen. Lokal auf Yotta/main.

## Tabkontext: gezielte Übergänge und ausgewählte Zustände — lokal 01.11.2026

- [x] **Android:** Dock-Auswahlfläche blendet über den bestehenden 240-ms-Token ein/aus; auch die vorhandene Rahmenanimation darf vollständig auslaufen, statt beim Abwählen sofort transparent gesetzt zu werden. `selectableGroup`/`selectable` mit `Role.Tab` melden Auswahlzustände an Hilfstechnologien. Bestehende Druckreaktion, Routenfunktion und Inhaltszustände bleiben erhalten; keine zweite Klickverarbeitung. Bei reduzierter Bewegung sofortige Zustandsübernahme.
- [x] **iOS:** Vorhandene Tab-Kontextanimation auf die Atmosphäre begrenzt, statt über den gesamten App-Teilbaum auf Formulare, Listen und Navigation zu wirken. Die native TabView-Auswahl bleibt Eigentümer der Navigation; kein `.id`-Reset oder künstliches Warten bei Lichtwechseln. Bei reduzierter Bewegung keine zusätzliche Atmosphärenanimation.
- **Grenzen:** Kein neues Navigationssystem und kein Beleg identischer nativer Tabdarstellung. Native iOS-Tabbar und Android-Dock bleiben unterschiedlich implementiert. Screenreader-, Rückweg-, Tastatur- und Bildratenabnahme offen. Keine neuen Datentransporte, Listener, Timer, Firebasefreigaben oder Gebührenkonfiguration.
- [x] **Prüfung:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Komplette statische Qualitätsstrecke einschließlich neuem Tab-Quellvertrag sowie `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/tab-context-{ios,android,static}.log`. Keine neuen funktionalen oder Geräteprüfungen ausgeführt. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Liveänderungen. Medien-/Merchübergaben bleiben eigene nachfolgende Pakete.

## Home: gerichtete Lichttiefe — lokal 01.11.2026

- [x] Erster visueller Teilpass: vorhandene Home-Fotografie erhält rechts oben warmes Gegenlicht und links kühles Streiflicht, jeweils als native radiale Verläufe unter dem bestehenden Schutzverlauf für weiße Schrift. Kein neuer Bildkasten, Motivtausch, neuer Downloadpfad, Timer, Spieler oder dauerlaufender Effekt. Die Quelle verwendet dieselben sieben Positions-/Radius-/Intensitätstokens auf beiden Plattformen; Quellvergleich im bestehenden Film-Einstiegscheck ergänzt. Android hält die größenabhängigen Pinsel in `drawWithCache`.
- **Abnahmegrenze:** Keine neue Gesamtkomposition oder komplette Appmodernisierung behauptet. Lichtwirkung, Kontrast über verschiedene Motive, native Farbdarstellung und Bildrate müssen visuell beurteilt werden; gleicher Quellwert ist kein Pixelparitätsbeleg. Tab-/Medien-/Merchübergänge bleiben nachgelagerte Pakete. Keine neue Animation in diesem Lichtpass.
- [x] **Prüfstatus:** iOS-Debugbuild für generisches Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung und `detektAll` erfolgreich. Gesamte statische Strecke, zusätzlicher Lichttoken-Quellvergleich und `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/home-light-{ios,android,static}.log`; der nachträglich ergänzte Film-Einstiegscheck wurde zusätzlich direkt erfolgreich ausgeführt. Keine native Bild-/Performanceabnahme. Lokal auf Yotta/main, ohne Installation, Commit/Push oder Firebase-/Serveränderung.

## Freigegebene lokale Aufgaben-/Notiztests — 01.11.2026

- **Produktionspfad prüfbar gemacht:** Der Android-Home-ViewModel delegiert nun an `HomeCaptureController`; dessen SDK-freie Zustandsmaschine erhält ausschließlich Sitzungsabfrage und Schreibadapter. Kein kopierter Testalgorithmus und keine Firebaseinitialisierung im Test. Aufrufe werden vom Home-ViewModel auf dem Main-Dispatcher serialisiert; keine allgemeine Mehrthread-/Serveratomaritätszusage.
- **Abbruchkorrektur:** Cancellation beendet den Ladezustand und behält die Wiederholungsreferenz für denselben Kontext. Verspätete Sitzungsbereinigung darf einen bereits für die aktuelle Sitzung begonnenen Auftrag nicht entfernen. Fehlende Anmeldung erhält eine Fehlerrückmeldung ohne Schreibversuch.
- [x] **Ergebnis:** Neun Android-Speichertests, null Fehler/übersprungene Fälle. Abgedeckt: Bestätigung vor Erfolg, Doppeltippen, Speicherfehler mit gleicher ID/Inhalt/Ablauffrist beim Wiederholen, geänderter Aufgabentermin, A→B→A, alte Fehler während neuer Speicherung, verspätete Kontextbereinigung, Cancellation und fehlende/ungültige Ziele. Android-Kotlin-Kompilierung, `detektAll`, komplette statische Qualitätsstrecke und `git diff --check` bestanden. Swift-Fixture kompiliert und erfolgreich ausgeführt. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/capture-memory-{android,static}.log` und `capture-shared-store-swift.log` im selben Ordner; JUnit-XML unter `androidApp/build/test-results/testDebugUnitTest/TEST-com.nash.skyos.productivity.HomeCaptureControllerTest.xml`. Keine iOS-Produktionsquellen in diesem Testpaket geändert; kein erneuter vollständiger iOS-Appbuild behauptet.
- **iOS-Grenze:** Die vorhandene SDK-freie Swift-Fixture prüft erneut den auch von Aufgaben/Notizen verwendeten `HomeProductivityMutationStore` (Fehler, Cancellation, Doppeltippen, bestätigter Abschluss). Sie prüft nicht die Firebaseadapter, SwiftUI-Präsentation oder die Authmanageranbindung. iOS-Aufgaben-/Notiz-Wiederholungs-IDs bleiben weiterhin offen.
- **Betriebsgrenze:** Nur lokale Speicheradapter; keine echten Erinnerungen, Aufgaben, Notizen, Firebase-Schreibvorgänge oder Benachrichtigungen. Keine Installation, kein Commit/Push oder Liveänderung. Firestore-Transaktionen/Rules und native Gerätebedienung sind damit nicht abgenommen.

## Planfortsetzung: Aufgaben/Notizen und nachvollziehbare Bewegung — lokal 01.11.2026

- [x] **Konkrete Paritätslücke korrigiert:** Android-Aufgaben und Notizen schließen nicht mehr unmittelbar nach dem Start eines Schreibvorgangs. Erfolg wird erst nach Bestätigung veröffentlicht, Fehler behalten den offenen Entwurf. Speicheraktionen und Schließen sind während des Vorgangs gesperrt. Eingabeänderungen nach Start werden nicht durch dessen Abschluss gelöscht. Kontowechsel bereinigen Formularzustände und sperren alte Rückmeldungen. iOS wartete bereits auf den Mutationserfolg; keine neue Behauptung vollständiger Funktionsparität.
- [x] **Transport fokussiert:** Neuer `FirebaseHomeCaptureWriter` und SDK-freier Anfragewert für Aufgabe/Notiz. Der aktuelle unveränderte Wiederholungsversuch verwendet dieselbe Dokument-ID und Notizablauffrist; Transaktion vergleicht vorhandenen Inhalt, statt eine inzwischen geänderte Aufgabe zurückzusetzen. Keine dauerhafte Outbox oder Wiederherstellung nach Prozessende; ein zwischenzeitlich anderer Entwurf ersetzt den gehaltenen Wiederholungsversuch. Zusätzlicher Dokument-Leseversuch pro Transaktionsversuch erst beim späteren Einsatz, keine Livekostenänderung.
- [x] **Tastatur/Kalender:** Android-Aufgaben und Notizen erhalten begrenzte Formularhöhe und Scrollen über der Tastatur; Speichern schließt die Tastatur. Aufgabenkalender verwendet die bereits ausgelagerte UTC-Tagesumrechnung, Zeitwahl respektiert 12-/24-Stunden-Einstellungen. Native Geräteabnahme bleibt offen.
- [x] **Bewegung mit Zweck:** Beide Chat-Verbindungszeilen verwenden bestehende kurze Zustandstokens. Android nutzt eine höfliche Accessibility-Live-Region; iOS-Formularfeedback berücksichtigt reduzierte Bewegung. Keine neue Netzwerkwartefrist, dekorative Endlosschleife oder Änderung der Chatfreigabe. Tatsächliches Accessibility-Verhalten muss nativ abgenommen werden.
- [x] **iOS-Kontokontext nachgezogen:** Aufgaben-/Notizcomposer schließen und verwerfen ihren lokalen Zustand beim Kontextwechsel; beide Schreibaufrufe prüfen die erwartete UID und die aktuelle Lebenszyklusidentität vor/nach dem Await. Bereits gestartete Writes können weiterhin angenommen worden sein. iOS-Aufgaben/Notizen nutzen noch den bisherigen `addDocument`-Pfad ohne feste Wiederholungs-ID; dessen Angleichung an Android ist ausdrücklich offen.
- [x] **Abschlussnachweise:** iOS-Debugbuild (generisches Gerät) erfolgreich, Android-Kotlin-Kompilierung und `detektAll` erfolgreich, komplette statische Qualitätsstrecke und `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/capture-plan-{ios,android,static}.log`. Keine neuen funktionalen Tests für Aufgaben-/Notiztransaktionen ausgeführt; gezielte Simulationen wurden separat angefragt. Kein Beleg für echte Transaktions-, Tastatur-, Screenreader- oder Bewegungsqualität auf Geräten.
- **Recherche/Restplan:** [Fortsetzungsplan mit Primärquellen](design/SKYDOWN_RESPONSIVENESS_2026-11-01.md). Home-Bildregie, Tab-/Medien-/Merchübergänge und tatsächliche Chatzeiten bleiben eigene offene Pakete; kein vollständiger visueller Neubau in diesem Formularpaket. Lokal auf Yotta/main, uncommittet, ohne Installation, Git-Push, Server-/Rules-/Liveänderungen.

## Erinnerungen: Formular, Tastatur und bestätigtes Speichern — lokal 01.11.2026

- [x] **Bedienung:** Eigenständige native Erinnerungskomponenten statt weiterer Logik im Home-Screen. Android begrenzt die Formularhöhe, erlaubt Scrollen oberhalb der Tastatur und schließt diese vor Datum-/Zeitwahl; die Zeitwahl beachtet die Geräteeinstellung. iOS zeigt die Speicheraktion am unteren sicheren Rand und verwendet einen ausdrücklichen Abbrechen-Button. Kein automatisches Speichern durch die Tastaturaktion. Abbrechen verwirft die Erinnerungseingabe; Fehler lassen Titel und Termin im geöffneten Formular stehen.
- [x] **Speicherzustand:** Android schließt erst nach bestätigter Speicherung. Beide Plattformen sperren wiederholtes Speichern, prüfen Titel/Futurtermin und verwenden für denselben expliziten Wiederholungsversuch dieselbe Dokument-ID. Transaktionen bestätigen vorhandene, inhaltlich passende und noch geplante Erinnerungen, statt sie erneut anzulegen. Kontokontext wird vor und nach der Speicherung geprüft; alte Antworten dürfen keinen Erfolg im neuen Kontext darstellen. Bereits versandte Schreibvorgänge werden dadurch nicht rückgängig gemacht.
- [x] **Gezielte freigegebene Tests:** Neun Android-Speichertests einschließlich UTC-Kalendertagen in westlichen/östlichen Zeitzonen bestanden; SDK-freie Swift-Prüfung für stabile Absicht, geänderte Eingaben, Fehler, Abbruch, bestätigten Erfolg und Doppeltippen bestanden. Keine echten Erinnerungen oder Benachrichtigungen erstellt. Neue Quellverträge sind Teil der statischen Qualitätsstrecke; diese ist grün.
- [x] **Abschlussprüfung:** iOS-Debugbuild für generisches iOS-Gerät erfolgreich (Exit 0); Android-Kotlin-Kompilierung, `detektAll` und alle neun gezielten Tests erfolgreich. Statische Qualitätsstrecke und `git diff --check` bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/reminder-form-{android,ios,static,swift-memory}.log`. Das ist keine Prüfung realer Firestore-Transaktionen, Rules oder Geräte-Tastaturen.
- **Grenzen/Kosten:** Kein persistenter Offline-Auftrag und keine Wiederherstellung einer Wiederholungs-ID nach Prozessende. Eine Transaktion benötigt beim späteren Einsatz mindestens einen Dokument-Leseversuch; SDK-Wiederholungen können weitere verursachen. Lokale Benachrichtigungen bleiben von Systemfreigaben abhängig; deren tatsächliche Zustellung und Kontobindung im Hintergrund sind nicht hier abgenommen. Aufgaben-/Notizspeicherung auf Android bleibt ein eigener offener Punkt; lediglich die missverständliche iOS-Abbrechen-Beschriftung wurde dort mit korrigiert. Native Tastatur-/Picker-/Großschriftabnahme offen. Lokal auf Yotta, ohne Installation, Git-Push, Server-, Rules- oder Liveänderungen.

## Rückmeldung nach Installation: Chat sofort erkennbar statt Ladeinszenierung — lokal 01.11.2026

- [x] **Priorisiert/recherchiert:** [Responsiveness-Plan](design/SKYDOWN_RESPONSIVENESS_2026-11-01.md) verbindet Apple-/Google-/Samsung-/Gamingempfehlungen, ausdrücklich eingeordnete Spotify-/Netflixfälle und die Firebase-Offlinedokumentation mit konkreten Quellbefunden. Neue Priorität: Chatstart, danach Formular-/Tastaturfluss, danach Home-Tiefe und gemeinsame Zustandsregie. Kein vollständiges Top-App-Benchmarking oder künftiger Designstandard behauptet.
- [x] **Chat-Einstieg auf beiden Plattformen:** Kompakter Header vom ersten Aufbau an; kein Wechsel zum großen Marketingintro nach einer leeren Serverantwort. Bestehende Neuer-Chat-Aktion in der Navigation bleibt erhalten. Kleine native Verbindungszeile statt der großen initialen Warte-/Infokomposition; zusätzliches iOS-Lade-Overlay entfernt. Verbindungsfehler und bestehende Wiederholungs-/Aktualisierungswege bleiben zugänglich. Zwei Verbindungslabels in allen zehn App-Sprachen gepaart; reduzierte Bewegung verwendet ein statisches Symbol statt der Ladebewegung.
- [x] **Keine Sicherheits-/Kostenabkürzung:** Firestore-Server-/Cacheprüfung, Profilzugang, Zeitüberschreitung, Kontobindung, Listenerfenster und callable-Sendepfad bleiben unverändert. Keine erfundene Prozentzahl, Mindestwartezeit, Chatzeile oder Onlinepräsenz. Keine persistente Offline-Outbox, neue Hintergrundleitung oder Änderung der Pushfristen. Sofortige Oberfläche ist kein Nachweis sofort verfügbarer Nachrichten.
- [x] **Nachweise:** Beide nativen Kompilierungen, Android-`detektAll`, gesamte statische Qualitätsstrecke und Whitespaceprüfung bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/chat-entry-inline-{ios,android,static}.log`. Kein funktionaler Latenz-/Offline-/Push-/Tastaturtest und keine neue Geräteabnahme.
- **Offen/Status:** Ein neuer Chatansichtsaufbau kann weiterhin die Profilprüfung und erste Serverliste abwarten; deren tatsächliche Dauer wurde nicht gemessen. Gegenwärtige Live-Pushfreigabe wurde nicht gelesen oder verändert. Der nächste Formularbefund und die verbleibenden Chat-Push-Hinweistexte sind im Responsiveness-Plan markiert. Lokal/uncommittet, ohne Installation, Push oder Liveänderungen; Nash enthält dieses nachträgliche Paket noch nicht.

## Aktueller Gesamtstand auf Nash installiert — 01.11.2026

- [x] Gerätezuordnung geprüft: „iPhone von Yang D. Nash“, iPhone 16 Pro, `00008140-000A05163E98801C`, verbunden/vertraut. Kein anderes Gerät ausgewählt.
- [x] Aktuellen lokalen Stand gezielt für dieses Gerät gebaut und erneut signiert; `codesign --verify --deep --strict` erfolgreich. `devicectl` meldet anschließend erfolgreiche Installation von `com.skydown.ios` (Exit 0).
- Enthält die lokal dokumentierten Einstiegs-/Medien-/Shop-/Chat-/KI-/Kontoverbesserungen einschließlich der neuen Bereichsauswahl und Profilfoto-Bestätigung. Frühere Angaben „noch nicht auf Nash“ sind für diesen Installationsstand überholt, ihre historischen Prüfgrenzen bleiben bestehen.
- Keine vorherige Deinstallation, kein bewusster Appdatenreset, kein automatischer Appstart oder funktionaler Test. Kein Commit/Push, Storeupload, Server-/Rules- oder Livekatalogrollout. Android wurde dabei nicht installiert; native Bedien-/Geräteabnahme bleibt beim Owner.
- Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/account-nash-{build,signature,install}.log` und `account-nash-install.json`.

## Konto: klare Bereichsauswahl und bestätigte Profilfotoaktion — lokal 01.11.2026

- [x] **Einstellungen:** Beide Plattformen zeigen Ownernavigation und Ownerbadge nur bei zugleich bestehender Anmeldung. Sichtbare Auswahl und Erklärung verwenden denselben zulässigen Fallback auf „Mein Konto“, wenn der vorherige Bereich nicht mehr verfügbar ist. Das korrigiert widersprüchliche Präsentation, ersetzt keine serverseitige Rollenprüfung und schreibt selbst keine Rolle oder Auswahl in Kontodokumente. Vorhandene Root-/Rechtewechselbereinigung bleibt bestehen.
- [x] **Auswahlflächen:** Kleine eigene SwiftUI-/Compose-Leafs mit acht gemeinsamen Werten für adaptive Breite, mindestens 56 pt/dp Höhe, Symbole, Abstand, Radius und begrenzte Auswahltönung. Häkchen, stärkere Kontur und native Selected-Merkmale erklären die Auswahl nicht nur durch Farbe. Die Tönung liegt hinter dem Text, nicht darüber. Große Schrift bleibt gestapelt; Android besitzt eine sichere Einspalten-Fallbackregel bei unbeschränkter Breite. Die vorhandene optionale Tour bleibt an derselben Stelle erreichbar.
- [x] **Profilfoto:** Entfernen löst auf beiden Plattformen zuerst einen nativen Bestätigungsdialog mit Abbrechen aus. Ein nur im UI gehaltener Snapshot bindet die Aktion an UID, Kontorevision und Foto-URL. Kontextänderung bzw. nicht mehr mögliche Upload-/Fotoänderung verwirft die Präsentation. Der Elternscreen prüft die Bestätigung erneut gegen den aktuellen Featurezustand, iOS zusätzlich nach dem Taskstart; Android liest dafür den aktuellen StateFlow-Wert. Vorhandene Account-/Generationsprüfungen der Profilfunktion bleiben zuständig. Die iOS-Aktion hält ihren bestätigten Snapshot außerhalb des Action-Callbacks fest, damit automatisches Dialogschließen den Payload nicht vorher löschen kann.
- [x] **Sprache und Grenzen:** Die Erklärung „Profilfoto wird entfernt, Konto bleibt bestehen“ ist in allen zehn App-Sprachen gepaart. Keine wirkliche Löschung, neue Uploads, Konten, Abfragen oder zusätzliche Autorität durch diese Arbeit. Der neue Bestätigungskontext wird weder persistiert noch übertragen. Er ist kein serverseitiger CAS-/Mehrgeräteschutz; eine entfernte Änderung bei identischer URL wird damit nicht zuverlässig erkannt.
- [x] **Nachweise:** Beide finalen nativen Kompilierungen, Android-`detektAll`, gesamte statische Qualitätsstrecke und Whitespaceprüfung bestanden. Sourceguards prüfen Fallback-/Badgebedingungen, Kontextübergabe, explizite Bestätigung und Dialog-Payloadmuster; 68 Szenen-/Finish-/Auswahlwerte sind gepaart. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/account-navigation-{ios,android,static}.log`.
- **Offen/Status:** Keine neuen funktionalen Tests, echten Profiländerungen, Dialog-/A→B→A-/Remote-Fotowechsel-/Screenreader-/Kontrast- oder Geräteabnahme. Weitere Konto-/Hilfe-/Ownereditoren und die gesamte achte Nutzerreise bleiben offen; Quellverträge sind keine Sicherheits- oder Pixelparitätszertifizierung. Lokal/uncommittet auf Yotta/main, ohne Installation, Push, Store-/Server- oder Liveänderung.

## KI-Arbeitsbereich: Orientierung, Auswahl und sichtbarer Workflowzugang — lokal 01.11.2026

- [x] **Konkrete Brüche:** iOS markierte den bisherigen Chatmodus weiterhin farbig, wenn der Workflowbereich offen war. Beide Modusflächen sind dort nun ausdrücklich unselektiert wie auf Android. Der iOS-Workflowzugang trägt jetzt wie Android einen sichtbaren Aktionsnamen statt ausschließlich eines generischen Symbols; die Rückkehraktion bleibt eindeutig beschriftet. Bestehende Auswahl-/Workflowcallbacks, Zugangsprüfung und optionale Tourziele bleiben zuständig.
- [x] **Lesbare Modusflächen:** Kleine featureeigene SwiftUI-/Compose-Leafs mit acht gepaarten Typografie-/Geometriewerten: mindestens 64 pt/dp, vollständige umbrechende Beschreibungen, 18-pt/dp-Symbol, klare Kontur und Häkchen im ausgewählten Zustand. Große Systemschrift stapelt die Modusflächen auf beiden Plattformen; iOS versteckt den Zwecktext nicht mehr. Android entfernt die bisherigen einzeiligen Ellipsen. Native Systemschrift-Skalierung bleibt aktiv; keine Pixelparitätszusage.
- [x] **Material und Farblogik:** Ausgewählte Flächen verwenden die vorhandene opake sRGB-Material-/Schwarz-Weiß-Auswahl statt pauschal weißer Schrift auf jeder Akzentfarbe. iOS lässt Text und zugehörige Fläche gemeinsam wechseln statt sie über möglicherweise kontrastarme Zwischenfarben zu mischen; die bestehende native Druckreaktion bleibt erhalten. Android benennt Agent- und Workflowfarben jetzt über Mystic-/Highlightrollen wie iOS statt vertauschter Theme-Slots. Login-/Zugangssperren und Workflow-Arbeitskarte nutzen dort ruhige Leseflächen statt der allgemeinen Filmkartenoptik.
- [x] **Modularität/Tour:** Rendering aus den großen Hubdateien in begrenzte Präsentationskomponenten ausgelagert; ungenutzte Android-Modus-Hilfsfunktionen und nicht mehr benötigte Imports/Parameter entfernt. Die bereits gewählte Modusfläche bleibt ausdrücklich erneut auslösbar, weil die freiwillige interaktive Tour auch den ersten Modustipp benötigt. Kein globaler No-op-Guard, neuer Workflowstart, Modellaufruf, Provider oder Änderung der Budgets/Abos.
- [x] **Nachweise:** Beide finalen nativen Kompilierungen, Android-`detektAll`, gesamte statische Qualitätsstrecke und Whitespaceprüfung bestanden. Source-Verträge kontrollieren nun 60 gepaarte Szenen-/Finish-/Auswahlwerte, den Workflow-Auswahlzustand, sichtbare Workflowaktionen, benannte Farbrollen und nicht abgeschnittene Modusbeschreibung. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/ai-workspace-orientation-{ios,android,static}.log`.
- **Offen/Status:** Keine neuen funktionalen Tour-/Entwurfs-/Modell-/Reconnecttests, echten Anfragen, native Sicht-/Screenreader-/Kontrast-/Leistungsabnahme oder Freigabe der gesamten KI-Reise. Modellantworten, Bestätigungs-/Ausführungsabläufe, Kontingentfehler, verbleibende Fachsprache und Hub-/Workflowinhalte sind damit nicht vollständig geprüft. Lokal/uncommittet auf Yotta/main, ohne Installation, Push, Store-/Server- oder Liveänderung. Bereits vorhandene Service-/Storefrontinitialisierung bleibt bestehendes Verhalten; dieses Paket fügt keine neue Ausführungslogik hinzu.

## Pieces: klare Variantenwahl und Größenkontext — lokal 01.11.2026

- [x] **Konkreter UX-Bruch korrigiert:** Android setzte bisher bei jedem Farbtipp die Größe leer. Der Handler ändert jetzt nur eine tatsächlich andere Farbe; die vorhandene Prüfung der daraus entstehenden Größenliste verwirft weiterhin unpassende Größen. Kompatible Größen bleiben wie auf iOS erhalten. Erneutes Antippen einer bereits gewählten Option löst in beiden Auswahl-Leafs keine neue Auswahl aus. Kein Ersatzartikel, automatische Größenwahl oder Aufweichen der exakten Warenkorbfreigabe.
- [x] **Visuelle Auswahlstruktur:** Eigene kleine native Auswahl-Buttons auf beiden Plattformen statt Android-Standardchips. Adaptive Spalten ab 96 pt/dp, mindestens 48 pt/dp hohe Flächen, zentrierte mehrzeilige Namen, 16-pt/dp-Häkchen und stärkerer ausgewählter Rand. Elf gemeinsame Geometrie-/Tönungs-/Motionwerte; kurze 160-ms-Zustandsübergänge, bei Reduce Motion ohne Interpolation. Android verwendet stabile Optionsschlüssel und fällt bei unbeschränkter Breite auf eine Spalte zurück. Keine erfundenen Farbswatches oder veränderten Produktfarben.
- [x] **Lesbarkeit/Sprache:** Native Selected-Merkmale und explizite Feld-/Optionsbeschriftung statt ausschließlicher Farbcodierung. iOS erhält bei erhöhtem Kontrast zusätzlich volle Konturdeckung; dies ist keine Zusage desselben Systemmodus auf Android. Acht Auswahltexte einschließlich Farbe, Größe, Menge, Einzelfarbe und fehlender Größen sind in allen zehn App-Sprachen auf beiden Plattformen gepaart. Der Android-Artikelkopf und die Mengenbeschriftung nutzen dieselben Texte; bisherige Mengenbegrenzung bleibt unverändert.
- [x] **Technik/Nachweise:** Auswahl bleibt reine Präsentation; tatsächliche Größen, Preis-/Variantenauflösung, Warenkorbvalidierung, Persistenz, Serverpreise und Zahlungshoheit bleiben in bestehenden Schichten. Beide nativen Kompilierungen, finale Android-Kompilierung/`detektAll` nach der Breitenabsicherung, gesamte statische Qualitätsstrecke und Whitespaceprüfung bestanden. Guards kontrollieren 52 gepaarte Szenen-/Finish-/Auswahlwerte und die neue Größenkontextverdrahtung. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/pieces-selection-{ios,android,static}.log`.
- **Grenzen/Status:** Keine neuen funktionalen Tests, echten Warenkörbe/Käufe, Livekatalogabfragen oder native Sicht-/Screenreader-/Kontrast-/Performancemessung. Unterschiedliche native Schrift- und Systemsteuerungsdetails bleiben möglich; kein Pixelparitätsnachweis. Vollständige Farbfotos, tatsächlich angebotene Katalogvarianten und Checkout-Rückkehr sind nicht durch dieses UI-Paket abgenommen. Ganze Pieces-Reise und Gesamt-App bleiben in der Liefermatrix offen. Lokal/uncommittet auf Yotta/main, ohne Installation, Push, Store-/Serveränderung oder neue Cloudabrufe.

## Kommunikation: Composer, echte Sendephase und Bedienhinweise — lokal 01.11.2026

- [x] **Nutzer:** Senden und gewöhnliche Nichtverfügbarkeit sind visuell getrennt. Beide Composer behalten während der echten Sendephase die opake, mit vorhandener sRGB-Kontrastwahl aufgelöste Aktionsfläche, bleiben aber nicht erneut auslösbar. Reduzierte Bewegung ersetzt den laufenden Indikator durch eine Sanduhr. Entwurf bleibt während anderer laufender Aktionen editierbar; bestehende Leer-/Längenprüfung und expliziter Sendepfeil bleiben erhalten. Das sind keine neue Versand-, Zustell- oder Onlinegarantie.
- [x] **Sprachen/Lesbarkeit:** Sieben Composertexte in allen zehn App-Sprachen auf beiden Plattformen gepaart; bisher nur englisch/deutsch vorhandene Swift-Texte ergänzt und Androids hartcodierte Hinweise ersetzt. „Wird gesendet“ statt generischem „Wird verarbeitet“ für diese Aktion. Fünf gemeinsame Werte für UTF-16-Limit 2000, Zählerbeginn bei 200 verbleibenden Einheiten, fünf sichtbare Zeilen und 48-/22-pt/dp-Aktions-/Aktivitätsgröße. Kein Abschneiden langer Entwürfe und kein neues Zeichenlimit. iOS benennt das Eingabefeld und den vorhandenen Überlängenfehler explizit.
- [x] **Supportkorrektur:** Android übergab bisher konstant `sending = false`. `SupportChatState.sending` bildet jetzt die tatsächliche Sendeoperation ab; andere Operationen verwenden weiterhin `false`. Der vorhandene Busy-Schutz verhindert parallele Operationen, der vorhandene Generationstest begrenzt das abschließende Zurücksetzen. Kontobereinigung erzeugt den leeren Zustand einschließlich `sending = false`. Keine Änderung der Repository-/Nachrichten-/Idempotenzlogik oder automatischer Wiederholung.
- [x] **Chatliste:** Android verwendet für die vorhandene native Klickaktion eine stabile, chatgebundene Druckquelle; keine zusätzliche Tap-Geste. Dekorative Avatarinitialen sind wie auf iOS aus der gesprochenen Beschriftung ausgeschlossen. Name, tatsächliche Aktivität, Entwurf und Beziehungsstatus bleiben erhalten; keine künstlichen Ungelesen-/Onlineindikatoren.
- [x] **Nachweise:** Beide nativen Kompilierungen, finale Android-Kompilierung/`detektAll` nach der Support-/Listenänderung, gesamte statische Qualitätsstrecke und Whitespaceprüfung bestanden. Quellprüfungen kontrollieren die neue Supportverdrahtung, 41 gemeinsame Szenen-/Finish-/Composerwerte und die gepaarten Texte. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/chat-composer-material-{ios,android,static}.log`.
- **Offen/Status:** Keine neuen funktionalen Tests, echte Nachrichten, Reconnect-/Kontowechsel-/Tastatur-/Screenreader-/Kontrast- oder Leistungsabnahme. Native Textfeldgeometrie und Systemschrift bleiben plattformspezifisch; keine Pixelparitätszusage. Weitere deutsche Status-/Listen-/Supporttexte außerhalb des Composers sowie die vollständige Kommunikationsreise bleiben offen. Lokal/uncommittet auf Yotta/main, ohne Installation, Push, Serverrollout oder neue Cloud-/Modellaufrufe.

## Gesamt-App statt Einzelpolitur: gemeinsame Leseflächen und Formulare — lokal 01.11.2026

- [x] **Gesamtumfang festgehalten:** [Liefermatrix für die gesamte App](design/SKYDOWN_WHOLE_APP_DELIVERY_2026-11-01.md) umfasst acht Nutzerreisen einschließlich Auth, Medien, Shop, Kommunikation, KI/Workflows, Studio, Profil/Galerie sowie Owner-/Finanz-/Hilfeflächen. Kein Gesamtprozentsatz oder pauschaler Fertigstatus aus Komponentenchecks. Die Dokumentation trennt Quelländerung, Kompilierung, funktionale Abnahme und Release.
- [x] **Gemeinsame Grundlage:** Android besitzt nun wie iOS getrennte filmische und ruhige Panelrollen. Cinematic bleibt Standard; Statuspanels und Eingabeflächen nutzen Quiet. Das beeinflusst die bestehenden Verbraucher unter anderem in KI, Chat, Profil, Shop, Einstellungen und Ownereditoren; es sind keine individuell neu abgenommenen Screens. Supportanfragen auf beiden Plattformen und Androids lokale Adresssicherung erhalten ruhige Arbeitsflächen.
- [x] **Formulare:** Androids Standardlabels können umbrechen. Fokus-/Fehlerkontur ist durchgehend statt dekorativ verlaufend, Fehlerfarbe ist bei aktivem Fehler voll ausgeprägt. Native Editable-Text-Semantik bleibt erhalten; Defaultlabel und tatsächlich angezeigter Standardfehler werden verknüpft. Benutzerdefinierte Label-/Hilfeslots werden nicht mit möglicherweise abweichenden Standardtexten überschrieben. Keine neue Validierungs-, Preis-, Zahlungs- oder Persistenzregel.
- [x] **Dokumentationshygiene:** Alte Architekturhinweise sind als datierte Checkpoints eingeordnet; historische Android-/Deploymentlücken überschreiben nicht neuere Nachweise. Eine alte numerische KI-Budgetangabe wurde aus dem Architekturvertrag entfernt statt als heutiges aktives Limit ausgegeben. Aktive Limits und Deployment werden durch diesen lokalen UI-Auftrag weder geprüft noch geändert.
- [x] **Nachweise:** Beide nativen Kompilierungen, Android-`detektAll`, vollständige statische Qualitätsstrecke und Whitespaceprüfung bestanden. Finale Android-Kompilierung nach Absicherung der benutzerdefinierten Semantikslots ebenfalls bestanden. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/whole-app-foundation-{ios,android,static}.log`.
- **Grenzen/Status:** Keine vollständige Sichtprüfung aller Screens, neue funktionale Tests, native Accessibility-/Kontrast-/GPU-Abnahme oder Pixelparitätszusage. Androids Quiet-Rolle übernimmt nicht automatisch iOS-Systemoptionen für erhöhten Kontrast/Reduce Transparency. Weitere Art Direction, Fachzustände, Lokalisierung und Legacyzerlegung bleiben laut Liefermatrix offen. Lokal/uncommittet auf Yotta/main, ohne Installation, Push, neue Kostenquelle oder Liveänderung.

## Video-Fokusauswahl angeglichen — lokal 01.11.2026

- [x] **Nutzer:** Die Filmauswahl zeigt auf beiden Plattformen Film-/Auswahlzeichen und denselben Kanal-/Projektbezug statt auf Android teilweise des Songtitels. Leere oder zum Titel identische Metadaten werden ausgeblendet. Ausgewählte Zeilen besitzen zusätzlich eine begrenzte Lichttönung; die Auswahl ist über das native Selected-Merkmal auch ohne Farbe erkennbar. Fünf gepaarte Werte für Symbol, Abstand, Radius, Tönung und 180-ms-Übergang; Reduce Motion entfernt die Interpolation.
- [x] **Interaktion:** Android verwendet einen eigenen kleinen Auswahl-Leaf mit nativer Selectable-/Buttonsemantik, vorhandenem Druckfeedback und Auswahlhaptik. Wie auf iOS löst ein erneutes Antippen desselben Films keine neue Auswahl aus. Nur eine andere Auswahl ruft den bestehenden Handler auf und schließt die Liste; der Leaf besitzt keinen Player und startet keinen Stream. Vorhandene Filter, sechs Ergebnisse je Seite, Auswahlvalidierung und Medienübergabe wurden nicht umgebaut.
- [x] **Entwicklung/Nachweis:** Beide nativen Kompilierungen, Android-`detektAll`, gesamte statische Qualitätsstrecke und Whitespaceprüfung bestanden. Quellguards kontrollieren jetzt 36 gepaarte Szenen-/Finishwerte einschließlich dieser fünf Werte und die Verdrahtung des Android-Browsers. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/video-focus-{ios,android,static}.log`. Keine neuen funktionalen Tests oder native Sicht-/Screenreader-/Haptik-/Performanceabnahme; kein Nachweis kompletter Pixel- oder Funktionsparität.
- **Owner/Restpunkte:** Uncommittet auf Yotta/`main`, ohne Installation, Push oder Liveänderung; kein zusätzlicher Serverabruf, Bildbestand oder Framework. Der Android-Browser enthält außerhalb dieses Leafs weiterhin hartcodierte deutsche Bedienbeschriftungen. Deren Lokalisierung und die native End-to-End-Abnahme von Rückkehr, Filtererhalt und Wiedergabe bleiben eigene offene Punkte; dieser Pass erklärt nicht den gesamten Ablauf für fertig.

## Musik: Material, Orientierung und Zustandsrückmeldung — lokal 01.11.2026

- [x] **Nutzer:** Die echte Coverfläche erhält eine feine Kontur und einen lokalen Schatten; die Fotobühne wird nicht als Ganzes zum schwebenden Kasten. Die 56-pt/dp-Höraktion behält ihre opake, kontrastberechnete Basis und erhält dieselbe nach unten gerichtete Materiallogik wie der Einstieg. Angeforderte laufende/ladende Hörproben senken den Schatten 8→2 und Offset 4→1; pausierte/fehlerhafte Zustände heben ihn wieder an. Aktions- und Statustexte wechseln mit kurzer Überblendung. Reduce Motion entfernt die Interpolation; keine Daueranimation und kein erfundener Fortschrittsbalken.
- [x] **Orientierung/Zustandskorrektur:** Beim konkreten Werk nennt die Bühnenzeile den ausgewählten Künstler statt des generischen Fokuslabels; echte Credits bleiben darunter sichtbar. Android priorisiert pausierte Wiedergabe jetzt auch in der großen Werkaktion vor einem verbliebenen Anfrageflag: kein Ladeindikator im pausierten Zustand, korrektes Fortsetzen statt Pause. Das kleine Ladesymbol verwendet wie iOS das Pausenzeichen statt eines abweichenden Stoppsymbols. Vorhandene Player-/Abbruchaktionen bleiben unverändert zuständig.
- [x] **Entwicklung:** Zwei kleine featureeigene Finish-Leafs, acht gepaarte Material-/Motionwerte und eigene Zeilenbudgets. Keine zweite Gestenerkennung, kein zusätzlicher Player, Listener, Netzwerkabruf, Medienbestand oder neues Framework. Generations-/Kontowechsel- und Medienübergabepfade bleiben unangetastet; kein Umbau finanzieller oder privater Daten.
- [x] **Nachweis/Status:** Beide nativen Kompilierungen, Android-`detektAll`, gesamte statische Qualitätsstrecke und Whitespaceprüfung bestanden. Belege unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/music-finish-{ios,android,static}.log`. Keine neuen funktionalen Tests, native Sichtabnahme, Screenreader-/GPU-/Kontrastmessung; Quellparität ist keine Pixelparitätszusage. Uncommittet auf Yotta/`main`, ohne Installation, Push oder Liveänderung. Gerätefassung enthält diesen lokalen Stand noch nicht. Übrige Screens sind damit nicht automatisch fertig.

## Material-/Micro-Pass am filmischen Einstieg — lokal 01.11.2026

- [x] **Licht/Tiefe:** Geschützter, weicher Titelschatten statt eines Schattens um die gesamte Fotofläche. Eine 24-pt/dp-Lichtbrücke führt vom dunklen Fotoboden zur jeweiligen Hell-/Dunkelgrundfläche; Text liegt nicht in dieser Übergangszone. Originalmotiv und vorhandener kontrastschützender Scrim bleiben erhalten.
- [x] **Bedienmaterial:** Der Musik-Hauptaktion ist ein kleiner, 48-pt/dp großer glasartig veredelter Pfeil zugeordnet: opaker Grund, begrenzter diagonal verlaufender Glanz, feine Kontur und lokaler weicher Schatten. Native Presszustände ändern Schattenradius 8→2, Offset 5→1 und den Pfeilweg um 2 pt/dp in 160 ms. Keine zweite Klick-/Long-Press-Geste; Standard-Button/TextButton behalten Aktivierung und Abbruch. Es ist eine portable Glasoptik, ausdrücklich kein Live-Backdrop-Blur oder identisches Apple Liquid Glass auf Android.
- [x] **Bewegung/Lesbarkeit:** Die große Fotobühne wird beim Drücken nicht mehr als Ganzes geschrumpft/verschoben. Native Rückmeldung bleibt lokal. Reduce Motion schaltet den Pfeilweg und animierte Interpolation ab; iOS Reduce Transparency entfernt den zusätzlichen Glanz. Die Materialbasis selbst ist auf beiden Plattformen opak, die Schattenfläche bleibt auf den kleinen Indikator begrenzt.
- [x] **Nachweis:** Beide nativen Kompilierungen und Android-`detektAll` bestanden; gesamte statische Qualitätsstrecke und Whitespaceprüfung bestanden. Zehn Material-/Motionwerte sind als gepaarte Tokens geprüft. Der bisherige Quellguard erlaubt jetzt genau den vorgesehenen Titelschatten, weiterhin keine gerahmte Homefotokarte. Neue Leafs bleiben unter ihren eigenen Zeilengrenzen. Keine erneuten funktionalen Tests, native Sichtabnahme oder GPU-/Framezeitmessung; daraus folgt keine 60/120-fps- oder universelle Kontrastzusage.
- **Status:** Uncommittet auf Yotta/`main`; ohne Installation, Push, Store-/Serverrollout oder Liveänderung. Keine neuen Bilder, Bibliotheken, Provider, Shader, Dauerloops oder Kostenkontingente. Aktuelle Gerätetestversion enthält diese Quelle noch nicht. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/film-finish-{ios,android,static}.log`.

Gestaltungsabgleich: [Apple Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
ordnet Material als funktionale Trennung ein; [Androids Schattenführung](https://developer.android.com/develop/ui/compose/graphics/draw/shadows)
liefert die native Grundlage für begrenzte Schatten und Druckzustände. Die Übertragung auf Skydown ist eine eigene Designentscheidung,
keine Herstellerzertifizierung und noch kein abgeschlossener Detailpass der gesamten App.

## „Filmischer Eintritt“ nativ umgesetzt — lokal 01.11.2026

- [x] **Nutzer:** Die im Chat gewählte Komposition ist jetzt echter SwiftUI-/Compose-Homecode, keine eingebettete Entwurfsseite. Große, randfüllende Fotobühne mit mindestens 560 pt/dp Normalhöhe, transparentem Originalzeichen/22kydwn-Schriftzug, kräftiger Syne-ExtraBold-Displaytypografie und dem Standardnarrativ „WENN / DER / HIMMEL / FÄLLT.“. Kapitel-/Untertitel und geschützter heller Satz liegen im Motiv statt unter einer kleinen Bildkarte. Im großen Schriftmodus bleibt die Höhe inhaltsabhängig, nichts wird auf eine starre Posterhöhe abgeschnitten.
- [x] **Klare Wege:** Eine führende Text-/Pfeilaktion erreicht weiterhin den bestehenden Musik-/Artistkontext. Film/Video und Pieces haben eigene sekundäre Ziele, eine verifizierte direkte Artistseite bleibt zusätzlich erreichbar. Aktueller Release, Hörprobe, Video, Produktivität und Ownerfunktionen unterhalb der Szene bleiben erhalten. Kein automatischer Streamstart und keine Änderung der gemeinsamen Musiksession, Zahlung oder Berechtigungen. Die bestehenden Navigations-/Tour-IDs bleiben bestehen.
- [x] **Bildführung:** Standardmäßig das vorhandene Originalmotiv SkydownCollectiveHome, nicht mehr das niedrig aufgelöste Artwork des aktuellen Songs als große Kulisse. Die geschützte Fotobühne besitzt einen eigenen fokussierten HomeCinemaBackdrop; die fein gefiederten WorldPhoto-Komponenten anderer Screens wurden nicht global umgestaltet. Foto und Syne-ExtraBold-Datei sind zwischen iOS/Android byteidentisch geprüft. Die normalen Inhaltsränder werden nur an dieser Szene aufgehoben, die übrigen Homebereiche bleiben eingerückt.
- [x] **Entwicklung:** Zwölf gemeinsame Homegeometrie-/Typografietokens einschließlich dynamischer Breitenbegrenzung der Displaygröße; alle bisherigen Modulgrenzen bleiben bestehen. Sechs neue Narrative-/Aktionsschlüssel in allen zehn Sprachen gepaart, vorhandene explizite CMS-Titel/-Untertitel/-Details/-Kampagnenbilder behalten Vorrang. Das freigegebene Narrativ ist der Default; vorhandene Owner-CMS-Inhalte können den Wortlaut/Motiv also weiterhin ändern. Review-/Drittanbieter-Gates bleiben erhalten.
- [x] **Nachweis:** iOS-Debug-Kompilierung erfolgreich; Android-Kompilierung und `detektAll` erfolgreich. Gesamte statische Qualitätsstrecke, Ressourcen-/Geometrieparität, Bild-/Font-Hashes und Whitespaceprüfung bestanden. Guards prüfen jetzt die gezielte Posterkomposition statt weiterhin die frühere kleine WorldPhoto-Homevorlage zu erzwingen; Schutzgrenzen anderer Screens bleiben unverändert. Keine neuen funktionalen Tests, nativen Screenshots oder Geräteabnahmen in diesem Paket. HTML-Richtungsfreigabe, Quellstand und echte Gerätewirkung sind getrennte Nachweise.
- **Owner/Kosten/Status:** Uncommittet lokal auf Yotta/`main`, kein Commit/Push, Installation oder Cloud-/Store-/Katalogrollout. Nash zeigt noch den zuvor installierten Warenkorb-/Playerstand. Kein neuer Framework-/Shader-/Videodienst, keine Dauerschleife, kein neuer Katalogabruf oder neuer Bildbestand. Standardmotiv bleibt offline gebündelt; explizite CMS-Bilder nutzen den vorhandenen URL-Bildpfad. Native Speicher-/GPU-/Netzwerkkosten und Screenreader-/Kontrast-/kleine-Display-Abnahme sind nicht neu gemessen; keine pauschale 1:1-Pixel- oder Performancezusage. Geändert wurde der Home-Einstieg, nicht automatisch Launchscreen oder die komplette restliche App.

Nachweise: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/film-entry-{ios,android,static}.log`.

## Warenkorb-/Player-Feinschliff auf Nash installiert — 01.11.2026

- [x] Aktuellen lokalen Feinschliff gezielt für „iPhone von Yang D. Nash“ (`00008140-000A05163E98801C`) gebaut, erneut signiert und mit `codesign --verify --deep --strict` erfolgreich geprüft. `com.skydown.ios` anschließend erfolgreich installiert; enthält die nachfolgend dokumentierte Aktionsreihenfolge, kompakte Hörprobenführung, Schließen-/Fortsetzen-/Originalaktionen und Screenreaderrückmeldung.
- Erster Installationsversuch scheiterte an der Geräteverbindung (`Failed to allocate RSD device`). Nach erfolgreicher lesender Geräteabfrage war der erneute Installationsversuch erfolgreich. Keine Deinstallation, kein bewusster Appdatenreset, kein automatischer Start oder Funktionstest. Kein Commit/Push, Storeupload, Cloud-/Regel-/Livekatalogrollout; Quellstand weiterhin uncommittet auf Yotta/`main`.
- Belege unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/`: `cart-media-refinement-nash-build.log`, `cart-media-refinement-nash-signature.log`, `cart-media-refinement-nash-connection.log` und insbesondere die erfolgreichen `cart-media-refinement-nash-install-retry.{log,json}`. Die darunterstehende Aussage „noch nicht auf Nash“ ist für diesen gezielten iOS-Stand überholt; Geräteabnahme bleibt beim Owner.

## Warenkorb-/Transport-Feinschliff — lokal 01.11.2026, nach Nash-Installation

- [x] **Kundenführung:** Nach erfolgreichem Hinzufügen steht auf beiden Plattformen zuerst die primäre Aktion „Zum Warenkorb“, darunter das zurückhaltende „Weiter stöbern“. Die Meldung bleibt ausdrücklich eine lokale Warenkorbbestätigung, keine Zahlung. Fehlertext und Warenkorbaktion bleiben getrennt zugänglich; iOS gruppiert den Fehler nicht mehr mit seinem interaktiven Button als ein einziges Screenreaderelement. iOS kündigt tatsächliche Erfolgs-/Fehlerwechsel bei aktivem VoiceOver an; Android behält seine höfliche LiveRegion.
- [x] **Visuelle Kontinuität:** Der kompakte aktive Transport erhält auf beiden Plattformen dieselbe ruhige Abschnittsführung mit Akzenttrennlinie, Hörproben-Eyebrow, Werk-/Artist-/Albumtext und expliziter Schließen-Aktion mit mindestens 48 pt/dp. Die vorher fehlende Android-Schließen-Aktion bereinigt dieselbe bestehende Session wie iOS. Bestehende drucksensitive native Controls bleiben; keine neuen Flächenkarten, Player, Timer oder Autoplays. Kurze Status-/Größenübergänge verwenden vorhandene Reduce-Motion-fähige Motionhelfer.
- [x] **Zustandsklarheit:** Android priorisiert Pause nun auch dann vor dem alten Requested-Flag, wenn ein Aufrufer beide setzt: Fortsetzen-Beschriftung und Play-Symbol statt falschem Pause-Symbol/Ladespinner. Ohne Hörprobe kann auch die iOS-Kompaktzeile das vorhandene Original öffnen. Die Beschriftung heißt auf beiden Plattformen neutral „Original öffnen“, nicht fälschlich immer Spotify; HTTPS-/Host-/Credentialprüfung sperrt ungültige Ziele. Vor externem Öffnen wird die Hörprobe weiterhin pausiert.
- [x] **Lokalisierung/Code:** Schließen-Beschriftung in allen zehn Sprachen gepaart, fehlende iOS-Einträge ergänzt; wiederverwendete Play-/Original-/Nicht-verfügbar-Texte ersetzen weitere deutsche Android-Literale. Bestehende Quellenguards prüfen zusätzlich Aktionsreihenfolge, Pausenvorrang und beide Schließen-Ziele, ohne alte Speicher-/Kauf-/Sessiongrenzen abzuschwächen.
- [x] **Nachweis:** Finale iOS-Debug-Kompilierung und Android-`compileDebugKotlin`/`detektAll` bestanden. Gesamte statische Qualitätsstrecke einschließlich Ressourcenparität/-syntax und Whitespaceprüfung bestanden. In diesem Paket keine neuen funktionalen Tests oder Gerätetests ausgeführt; die 45 Zustandstests aus dem vorigen Paket sind kein neuer Lauf dieses UI-Stands. Keine pixelgenaue Sicht-/Screenreader-/Leistungsabnahme behauptet.
- **Owner/Betrieb:** Weiterhin uncommittet auf Yotta/`main`; kein Commit/Push, Installation, Store-/Server-/Katalogrollout, echter Kauf oder Streamtest. Preise, Kontingente, Datenformate und Zahlungsautorität unverändert. Nash enthält weiterhin den davor installierten Warenkorb-/Sessionstand, noch nicht diesen Feinschliff. Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/cart-media-refinement-{ios,android,static}.log`.

## Warenkorb-/Medienstand auf Nash installiert — 01.11.2026

- [x] Aktuellen lokalen Quellstand gezielt für „iPhone von Yang D. Nash“ (`00008140-000A05163E98801C`) gebaut, mit erneuter Signierung und erfolgreichem `codesign --verify --deep --strict` geprüft. Installation von `com.skydown.ios` (1.0.7 / 10059) per `devicectl` erfolgreich. Enthält den folgenden direkten Warenkorbablauf und die gemeinsame Musiksession einschließlich Fehler-Retryposition und pausierter Rückkehr.
- Keine Deinstallation, kein bewusster Datenreset, kein automatischer Appstart und keine Installation auf anderen Geräten. Kein Push/Commit, Storeupload, Server-/Regel-/Livekatalogrollout oder echter Testkauf. Weiterhin lokaler, uncommitteter Stand auf Yotta/`main`.
- Nachweise unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/`: `cart-media-nash-build.log`, `cart-media-nash-signature.log`, `cart-media-nash-install.log`, `cart-media-nash-install.json`. Erfolgreiche Installation ist keine neue Funktions-/Sichtabnahme.
- Geräteprüfung durch Owner: Piece → Farbe/Größe/Menge → einmal hinzufügen → Nachhermeldung → weiter stöbern/Cart; danach Hörprobe → Artist → Video → zurück, gleiche Auswahl/Position, bewusster Tap zum Fortsetzen. Keine echte Zahlung zur bloßen UI-Prüfung nötig. Die untenstehenden Aussagen „keine Installation“ beschreiben ihre vorherigen lokalen Pakete und sind für diesen iOS-Stand durch diese gezielte Installation überholt.

## Warenkorb und durchgängige Musikübergabe — lokal 01.11.2026

- [x] **Kundensicht, Artikel hinzufügen:** Der zusätzliche iOS-Vorabdialog ist entfernt. Beide Plattformen zeigen nach einem akzeptierten lokalen Speichervorgang „Im Warenkorb“, ausdrücklich noch keine Bestellung/Zahlung, mit „Weiter stöbern“ und „Zum Warenkorb“. Fehler bleiben im Produkt sichtbar; Auswahl und bisheriger sichtbarer Warenkorb bleiben erhalten. Der Warenkorb ist auch zur Fehlerklärung erreichbar. Erneutes Hinzufügen nach einem Fehler ist möglich, ein unverändertes erfolgreiches Hinzufügen wird nicht versehentlich wiederholt.
- [x] **Lokaler Kaufzugang:** Exakte Größe/Farbe, Veröffentlichung, Preisgültigkeit und Währung werden vor der lokalen Ergänzung geprüft. Bestehende iOS-Grenzen von 10 Stück je Variante und 100 Varianten sind im Android-Add-Pfad angeglichen. Shop-/Konto-/Publikationswechsel verwerfen veraltetes Erfolgsfeedback. Angefangenes/unklares Checkoutverfahren bleibt gesperrt statt durch einen neuen Add umgangen zu werden. Serverseitige Preis-, Steuer-, Bestands- und Zahlungsautorität bleibt unverändert.
- [x] **Speichervertrag:** Typed Add-Result und fokussierte Auswahl-/Commitmodule statt pauschalem Erfolgs-Toast. Geräteadapter speichern vor der sichtbaren Veröffentlichung; vor/nach dem Schreiben wird der aktuelle Konto-/Generationskontext geprüft. Ein bereits akzeptierter Write im alten UID-Slot ist kein Erfolg für eine neue Session und wird nicht als fremder Warenkorb veröffentlicht. Android behält das bestehende AES-GCM-/AtomicFile-Format mit minimaler CheckoutSelection, iOS das bestehende Keychain-/Codecformat. Keine privaten Lieferantenkosten werden dadurch neu in Kunden-/Serverdokumente geschrieben. Die unveränderte Stripe-HTTPS-Allowlist gehört nun zum CheckoutResumeRecord, nicht mehr als URL-Parser in den Store; dessen 240-Zeilen-Grenze bleibt bestehen.
- [x] **Musikreise:** Eine feature-eigene, appweite Hörprobensession je Plattform ersetzt die getrennten Previewplayer in Home, Musik und Artistseiten. Werkidentität umfasst Katalog-/Provider-ID, Artist und Quelle. Suche, Artistnavigation und das Herausrollen eines Lazy-Listeneintrags zerstören die Session nicht mehr. Der gewählte Song hat für den passenden Artist Vorrang vor dem ersten geladenen Track; beim Browsen eines anderen Artists bleibt der aktive Transport mit tatsächlichem Credit erreichbar. Home seedet beim derzeit gemeinsamen Musik-/Werk-Navigationseinstieg nur eine leere Session; ein bestehendes Werk wird dort bewusst nicht still ersetzt. Ein ausdrücklicher neuer Previewtap wechselt das Werk.
- [x] **Pause statt Verlust:** Video/externes Ziel, Hintergrund, Rootwechsel sowie iOS-Konto-/Settings-/Cart-Overlay pausieren die Hörprobe. Rückkehr und erneutes Sichtbarwerden starten nichts automatisch. Activity-/Appaktivität und Medienbereichssichtbarkeit bilden getrennte, kombinierte Gates. Kontowechsel und terminales Ende bereinigen die Session. Lade-, Wiedergabe-, Pause- und Fehlerzustand sind getrennt; Pause wird nicht als endloser Spinner dargestellt. Alte Player-/Timeout-/Seekereignisse sind generationsgebunden; Quelle/Spotify-ID-Wechsel verwenden keinen falschen alten Player. Auch der Fehler-Retry erhält bei gleichem Werk die Position; neue Werke/Quellen beginnen bei null. Die native iOS-Seek-Completion prüft Player, Generation und erfolgreichen Abschluss; Pause cancelt PendingSeeks und verhindert verspätetes Abspielen.
- [x] **Entwicklung/Parität:** SDK-freie Controller/Policies, native IO-Adapter und getrennte Präsentationskomponenten. Roots verdrahten Session und Sichtbarkeit, keine neue Zahlungs-/Mediengeschäftslogik. 14 neue Cart-/Pausehinweise sind auf beiden Plattformen in allen zehn Sprachen gepaart. Neue Quellenguards prüfen direkte Nachher-Rückmeldung, Speichern vor Veröffentlichung, gemeinsame Session und pausierten Transport. Bisherige Guards verlangen jetzt den fokussierten gemeinsamen Preview-Adapter statt fälschlich weiterhin einen eigenen Player pro Screen; Video-/Embed-/Origin-/Audiofocus-Schutz bleibt erhalten. Kein Regeln-Suppress und keine angehobene Modulgrenze zur Umgehung von Findings.
- [x] **Nachweis:** Beide finalen nativen Debug-Kompilierungen einschließlich iOS-Retrykorrektur bestanden; Android inklusive `detektAll` und 45 ausgewählten Android-/Shared-Fällen (18 Musiksession, 8 Variantenzugang, 5 Speicher-Commit, 1 Feedbackzustand, 7 Videoidentität, 3 Checkoutlinks, 3 Shared-Größe/Farbe), alle ohne Skip/Fehler. Swift-Produktionscontroller mit Fakeplayer sowie echter Resolver/Cartpolicy/CheckoutResumeStore mit Speicheradaptern bestanden: Savefehler/Wiederholung, A→B→A, unklares Checkout, kein privater Kostenexport, Rückkehr, erlaubte Zahlungs-URL sowie iOS-Retryposition, verspätete Seek-/Playerereignisse und gesperrte Credential-URLs. Die Storetests nutzen nur einen DocumentID-Compileshim, keine Firebase-SDK-/Keychainabnahme. Der initiale Detekt-Prozessabsturz während der Bearbeitung wurde nicht unterdrückt; im stabilen Folgelauf wurden echte ThrowsCount-/Wildcard-Findings korrigiert. Finaler Lauf war grün. Xcode-Placeholder- und Android-SDK-XML-Toolingmeldungen bleiben im jeweiligen Buildlog.
- **Owner/Kosten/Abnahme:** Lokal auf Yotta/`main`, uncommittet, HEAD `97cd0aac`. Kein Push, Installation, Storeupload, Cloud-/Regel-/Katalogrollout, echter Kauf oder Teststream. Keine zusätzlichen Backenddienste, Hintergrundwiedergabe, neuen providerseitigen Abfragen oder Modellaufrufe; reine Previewfokussierung bereitet keinen Stream vor. Das ist kein gemessener Gesamtkostendeckel. Bestehende synchrone, begrenzte Keychain-/AtomicFile-Speicherung bleibt synchron: kein Jank-, fsync-, Crash- oder ACID-Versprechen. Native AVPlayer-/Media3-/WebView-/Focus-/Seek-/Audio-Routen sowie Sichtprüfung, große Schrift und echte Checkoutanbieter bleiben separate Abnahme; gemeinsame Produktwege sind nicht pixelidentische Gerätebilder.

Nachweise: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/` —
`cart-media-handoff-{ios,android,static}.log`, `music-preview-session-local.log`,
`merch-cart-add-local.log`, `cart-media-checkout-resume-local.log`; JUnit-XMLs in den beiden
bereits dokumentierten lokalen Testresultatverzeichnissen. Die unten im vorherigen E1-Paket offenen
Vorabdialog-/Preview-Lebensdauerpunkte sind damit im Quellstand adressiert, nicht am Gerät abgenommen.

Technischer Abgleich: [Apples Unterbrechungsmodell](https://developer.apple.com/documentation/avfaudio/handling-audio-interruptions)
und [Androids Audiofocus-Regeln](https://developer.android.com/media/optimize/audio-focus)
begründen die Pause-/Ownership-Grenzen, nicht eine neue Hintergrundwiedergabe.
Ein Seekabschluss kann unterbrochen werden; deshalb reicht ein Completionaufruf ohne Erfolgs-/Generationsprüfung
nicht als Startfreigabe ([AVPlayer-Seek](https://developer.apple.com/documentation/avfoundation/avplayer/seek%28to%3Acompletionhandler%3A%29-75bls)).
Die Herstellerquellen ersetzen unsere native SDK-/Geräteabnahme nicht.

## Experience-Paket E1 und erste Medien-/Shopkorrekturen — lokal 01.11.2026

- [x] **Nutzer:** Drei eigene Einstiege statt derselben Hero-Karte: Home verbindet vorhandenes Werkfoto, kleinen transparenten Markenstempel und direktes Musikziel; die Musik-Hörbühne stellt Songtitel, tatsächliche Credits und eine unterscheidbare Hör-/Stopp-/Wiederholungsaktion vor den Artist-Willkommenstext; der Shop zeigt ein echtes Piece vor Betriebszählern und eine begrenzte, nicht doppelte Auswahlshelf. Explizite CMS-Texte/-Motive und bestehende Ziele bleiben erhalten. Kein erfundenes Werk und kein neuer Autostart.
- [x] **Medien:** Die Hörprobe bleibt beim Öffnen der Artistsuche erreichbar; erst ein tatsächlicher Artist-/Ansichtswechsel folgt weiter dem bestehenden Stopvertrag. Videoauswahl wird an der ID und am vollständigen Katalog gehalten, nicht am Suchfilter oder an der ersten anderen Kachel. Nur bestätigte Serverabwesenheit bestätigt eine Entfernung; Lade-/Cacheleere wird nicht damit verwechselt. Kataloggebundene Wiedergabeziele schließen dann kontrolliert, unabhängige CMS-Heroziele erhalten keine erfundene Katalog-ID. Bestehende YouTube-Ziele verwenden den YouTube-Weg; der geöffnete Reel-Kontext bleibt stabil.
- [x] **Shop:** Beide Detailgalerien passen das gesamte Produktbild ein, ohne den iOS-Schwarzverlauf über der Kleidung. Fehlt ein farbspezifisches Bild, wird die allgemeine Ansicht ausdrücklich gekennzeichnet, nicht künstlich umgefärbt. Android trennt Vorschau und Kauf: Nicht verkäufliche Varianten bleiben betrachtbar, aber die exakt gewählte Variante muss beim Warenkorbzugang freigegeben sein. ViewModel prüft aktuellen lokalen Anmeldestatus, Shopöffnung und Veröffentlichung erneut; Ablehnung erhält Auswahl/vorhandenen Warenkorb. Der Server bleibt Zahlungs-/Preisautorität. Keine Preise, Steuern, Livebestände oder POD-Abläufe geändert.
- [x] **Entwicklung:** Kleine gepaarte Home-, Musik- und Shop-Präsentationskomponenten mit gemeinsamen Geometrieverträgen statt zusätzlichem Player/SDK. SDK-freie Auswahl-/Warenkorbpolitik; bestehender Video-Listener liefert zusätzlich seine Metadatenautorität, Altadapter bleiben ausdrücklich vorläufig. Zwölf neue Szenen-/Galeriehinweise sind in allen zehn Appsprachen auf beiden Plattformen gepaart; fehlende Musik-Aktionsübersetzungen ergänzt. Quellenguards prüfen Verkabelung, 20 Geometriewerte, Übersetzungen, ehrliche Galerie und Kaufzugang. Neue Guards sind im gerätefreien Gesamtlauf registriert, keine Ersatz-Sichtabnahme.
- [x] **Nachweise:** iOS-Debug-Kompilierung für generisches iOS-Ziel erfolgreich (die Xcode-Placeholder-Metadatenmeldung zur fehlenden OS-Version bleibt im Log). Android-Debug-/Testkompilierung und `detektAll` erfolgreich. 19 gezielt ausgewählte Android/Shared-Tests bestanden: 7 Videoauswahl-, 6 Warenkorbfreigabe-, 3 Checkout-Return- und 3 Größen-/Farbresolverfälle. Swift: tatsächliche Videoauswahlpolitik, 15 Checkout-Korrelationen plus Redirectparser sowie Checkout-Store/Codec mit Speicheradaptern für Abbruch/unklares Ergebnis/Wiederherstellung/verspätete Antwort bestanden. Letzter Store-Test verwendet nur einen Firestore-DocumentID-Compileshim und sofort fehlschlagende IO-Defaults, keine echte SDK-/Keychainprüfung. Gesamte statische Qualitätsstrecke, Lokalisierungssyntax und Whitespaceprüfung bestanden.
- **Owner/Betrieb:** Weiterhin lokal auf Yotta/`main`, uncommittet; kein Push, Cloudrollout, Storeupload, Kauf, Modellaufruf oder Installation. Nash zeigt daher noch den vorher installierten Buttonstand. Keine neue explizite Katalogabfrage oder Medienbibliothek; jetzt früher sichtbare Produktbilder können mehr Cache-/Transferarbeit auslösen. Metadaten-Callbacks, Bildgrößen, reale Datenmengen und Betriebskosten sind nicht am Liveprojekt gemessen; kein Eurodeckel zugesagt.
- **Bewusst offen:** E1 ist als nativer Quell-/Buildstand umgesetzt, nicht visuell abgenommen. E2/E4 sind nur teilweise erledigt: keine durchgehende App-Medien-Session über Artist-/Videoansichten hinweg, zusätzlicher iOS-Dialog vor Warenkorbzugang noch nicht gemeinsam angeglichen, keine vollständige Liveprüfung aller Farbbilder/Varianten oder externer YouTube-Verfügbarkeit. SDK-Ereignisreihenfolge, Screenreader/Reduce Motion/große Schrift, echte Wiedergabe, Gerätebilder und Leistungsprofil bleiben Abnahmeaufgaben. E3/E5/E6 und die übrigen acht Nutzerreisen sind dadurch nicht vollständig abgeschlossen.
- **Nächster fachlicher Schnitt:** iOS-Warenkorbaktion mit ehrlichem Erfolg-/Fehler-/Rückweg an Android angleichen; danach Medienübergabe über die verbleibenden Ansichtswechsel absichern. Neue Server-/Store-/Gerätefreigaben bleiben getrennt.

Nachweise auf der SSD unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/`:
`experience-e1-ios.log`, `experience-e1-android.log`, `experience-e1-static.log`,
`video-hub-selection-local.log`, `e1-checkout-return-local.log`, `e1-checkout-resume-local.log`.
JUnit-XMLs zusätzlich in `androidApp/build/test-results/testDebugUnitTest/` und
`shared/build/test-results/testAndroidHostTest/`. Die darunterstehende Recherche ist der vorherige Planstand.

## Neue Experience-Planung — Recherche 01.11.2026

- [x] Aktuellen Quellstand in drei lesenden Audits (Medien, Shop, Gesamtsystem) mit offiziellen Design-/Produktquellen und UX-Forschung verglichen. Richtungsplan: [Skydown Experience Masterplan](design/SKYDOWN_EXPERIENCE_MASTERPLAN_2026-11-01.md), einschließlich acht vollständiger Nutzerreisen, P0-Vertragsbrüchen, Bild-/Motion-Regie, Paritäts-/Kosten-/Abnahmegrenzen und E0–E7-Arbeitspaketen.
- [x] Älteren Modernisierungsplan als historisch eingeordnet; widersprüchliche Schrift- und Paritätsangaben in den Designgrundlagen korrigiert. Keine historischen Bestellreferenzen oder Inhalte gelöscht.
- Zum Abschluss der Recherche waren neue Szenenlayouts, Medienkontinuität, Shop-Kauf-/Galerieangleichung noch offen; der nachfolgende lokale Umsetzungsstand steht im Abschnitt darüber. Codebefunde sind keine Geräte-Sichtabnahme oder Bestätigung aktueller Firebase-Inhaltsvollständigkeit. Die Recherche selbst änderte keine Laufzeitquellen und startete keine Tests/Builds, Installation, Commit/Push oder Liveänderungen.

## Aktionsqualität auf Nash installiert — 01.11.2026

- [x] Aktuellen lokalen Stand gezielt für „iPhone von Yang D. Nash“ gebaut, vollständig signaturgeprüft und `com.skydown.ios` (1.0.7 / 10059) erfolgreich installiert. Enthält die nachfolgenden gemeinsamen Button-/Busy-Zustände, bereinigten Druckgesten, Artist-Refokus und abbrechbare Hörprobe sowie das transparente Shop-Kombizeichen und die bisherigen Video-/Katalogkorrekturen. Die fehlenden Installationen der darunterstehenden lokalen Einträge sind damit für diesen iOS-Stand überholt.
- [x] Konkreter Gerätebuild mit erneuter Signierung statt Wiederverwendung eines möglicherweise veralteten Ressourcen-Seals; `codesign --verify --deep --strict` erfolgreich. Installation auf dem bestätigten Nash-Gerät, keine Deinstallation, kein bewusster Appdatenreset und kein automatischer Appstart. Keine Installation auf anderen Geräten.
- Nachweise unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/`: `action-quality-nash-build.log`, `action-quality-nash-signature.log`, `action-quality-nash-install.log` und `action-quality-nash-install.json`. Ziel-/Quellenprüfung und beide Aktionsquellenguards bestanden. Kein erneuter Funktionstest oder vorweggenommene Sichtabnahme; diese übernimmt der Owner am Gerät.
- Prüfstrecke: Home → Musik → gewählten Artist erneut antippen → Hörprobe starten/gegebenenfalls beim Laden stoppen → Artist/Video öffnen und zurück; zusätzlich Shop-Zeichen sowie Titel-/Busy-Zustände in Hell/Dunkel und bei großer Schrift prüfen. Lokal auf Yotta/`main`, weiterhin uncommittet; kein Commit/Push, Storeupload oder Server-/Live-Datenrollout.

## Native Bedienqualität und gemeinsame Aktionszustände — lokal 01.11.2026

- [x] Gemeinsame CTA-Zustände auf Android/iOS: bereit, Vorgang läuft, nicht verfügbar. Laufende Vorgänge behalten ihre erkennbare Aktionsfarbe, sperren aber die Ausführung — auch wenn der Aufrufer gleichzeitig `enabled=false` setzt. Dies ist Präsentation, keine neue Kauf-/Rollen-/Zahlungsautorität oder globale Wiederholungssicherung.
- [x] Gepaarte Grundgeometrie: mindestens 48 pt/dp, 20er Symbol-/Fortschrittsfläche, symmetrische dauerhafte Slots und zentrierte Beschriftung; Standardradius 22 und vertikaler Abstand 14. Defaulttitel verwenden die native skalierbare 17er-Größe und dürfen umbrechen. Explizite kompakte/Medien-/Schrift-/Zeilen-Overrides bleiben erhalten; identische Beschriftung/Symbolkonfiguration springt beim Busy-Wechsel nicht durch neu eingefügte Slots. Abweichende Titel oder Override-Maße sind kein getesteter Layoutvertrag.
- [x] Kurze native Druckreaktion mit Tiefenwechsel 6 → 1, Skalen-/Weg-Tokens und Reduce-Motion-Rücksicht. Gefärbte CTA-Flächen bleiben beim Drücken opak/unverändert, statt den gemessenen Kontrast durch eine helle Gesichtsschicht zu reduzieren. Native Button-/Surface-Aktivierung, Drag-off-Abbruch und Zugänglichkeit werden nicht durch neue Pointer-/Long-Press-Gesten ersetzt. Der Fortschritt wird separat, in zehn Sprachen, angekündigt; keine Erfolgsmeldung allein durch Antippen.
- [x] iOS-Akzentfarben werden in sRGB über der opaken Grundfläche aufgelöst; Android komponiert den Akzent ebenfalls opak. Der Text verwendet gemessen Schwarz oder Weiß, unabhängig vom Hell-/Dunkelmodus. Ausgewählte iOS-Iconflächen nutzen dieselbe Regel. Dies ist kein Nachweis für alle gerenderten Appfarben, Caller-Deckkraft, P3-Darstellung oder sämtliche Accessibility-Zustände.
- [x] 116 direkt angehängte alte CTA-Gestenmodifikatoren in 35 iOS-Dateien entfernt: native und alte Druckeffekte konkurrieren dort nicht mehr. Androids unverbundene Shop-Pressquelle entfernt. Gemeinsame Iconbuttons haben nur noch ihre eigene Druckhaptik statt zusätzlicher Selection-Haptik; drei doppelte/irreführende Android-Callbackhaptiken und die vorzeitige iOS-Pull-to-refresh-Erfolgshaptik entfernt. Sonstige fachliche/Legacy-Haptik wurde nicht pauschal gelöscht. Vorher-/Nachher-Audit: `IDE/CI-2026-11-01/cta-gesture-hygiene-{before,after}.json` auf der SSD.
- [x] Musik: erneutes Antippen des gewählten Artists erreicht auf beiden Plattformen wieder die bereits vorhandene Hörbühnen-Fokusaktion; der Parent behält seine kanonische Prüfung gegen unnötiges erneutes Laden. Die Rail verwendet native Druckzustände statt iOS-Nullzeit-Long-Press. Eine ladende Hörprobe zeigt weiterhin Stoppen im Fortschrittsindikator und bleibt abbrechbar; die zugehörige Videoaktion nutzt dieselbe taktile Familie. Keine neuen Player, Streams, Listener oder automatischen Starts.
- [x] Nachweise: beide nativen Kompilierungen und `detektAll` bestanden; fünf Android-Aktionspolicytests plus sieben Artist-Einstiegsentscheidungen bestanden. Swift-CLI prüft die tatsächliche Aktions-/Kontrastpolicy und Einstiegsentscheidung; je Plattform 4.096 opake sRGB-Proben. 14 Quellenfixtures prüfen den neuen Wrapper-Scanner. Gesamter statischer Lauf inklusive zehn Stringdateien und gezielten Aktions-/Wrapperverträgen sowie `git diff --check` bestanden. Finale Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/`: `action-quality-{ios-build,android-tests-build,static}.log`, `action-states-ios-tests.log`, `action-wrapper-fixtures.log`.
- Offen: native Sicht-/Gesten-/VoiceOver-/TalkBack-Abnahme bei schmalen Breiten und großer Schrift, reale Abbruch-/Buffering-Rennen und gemessene Performance. Lokale Policytests sind keine Geräte-, Zahlungs- oder vollständige visuelle Paritätsabnahme. Androids Iconprimitive erhält dadurch keine neue Selected-/Filled-API. Andere Screens und Legacy-Steuerungen bleiben separate Iterationen; kein Beleg für monetäre Wertsteigerung.
- Perspektiven: Nutzer bekommen lesbare, reagierende, wahrheitsgemäße Kontrollen. Entwickler bekommen fokussierte SDK-freie Policies, gemeinsame Tokens und überprüfte Callermigration. Owner behalten unveränderte Daten-/Kosten-/Freigabeverträge. Keine neuen Firebase-/Providerabfragen, Pakete oder Liveänderungen. Lokal auf `main`, uncommittet; keine Installation, kein Push, Storeupload oder Serverrollout. Nash zeigt noch den zuvor installierten Stand.

Gestaltungsgrundlage: erkennbare Hierarchie, ausreichend große Ziele und eigene Druckzustände gemäß [Apple Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons); native Interaktionsquellen und Drücken/Loslassen/Abbrechen gemäß [Android Compose Interactions](https://developer.android.com/develop/ui/compose/touch-input/user-interactions/handling-interactions). Keine Behauptung eines bereits feststehenden „2027-Standards“.

## Transparenter Shop-Markenauftritt — lokal 01.11.2026

- [x] Ursache geprüft: Shop verwendet das Kombizeichen `SkydownX22BrandLogo` / `BrandArtwork.Combined`, nicht das bereits korrigierte Home-Logo. iOS nutzte dafür eine 1.024-Pixel-Datei ohne Alpha und mit eingebautem schwarzem Rechteck; die Layouts selbst legen keinen Hintergrundkasten direkt um das Zeichen.
- [x] Vorhandene Android-Fassung visuell und anhand echter Alphapixel geprüft: 2.048 × 2.048, Alpha 0–255, 1.760.294 vollständig transparente Pixel und nichtleere Motivfläche; alle Außenkanten transparent. Diese unveränderte bestehende PNG-Datei wird jetzt bytegleich auch von iOS verwendet. Keine generative Neuerstellung oder Änderung des Motivs; die eigentliche runde Motivfläche bleibt erhalten. Android-Asset unverändert.
- [x] Alter iOS-Stand außerhalb der ausgelieferten Assets gesichert unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/shop-logo-original/skydown-x22-logo-opaque.png`, außerdem unverändert aus Git rekonstruierbar. Quelle steigt iOS-seitig von 173.688 auf 3.012.459 Bytes; statisches Budget 4 MiB, keine Firebase-Bandbreite für das gebündelte Zeichen. Asset-/Hash-/RGBA-Paritätsprüfung in bestehenden Brand-Guard aufgenommen, damit der deckende Export nicht zurückkehrt.
- [x] iOS-Debug-Build, gesamter statischer Check und `git diff --check` erfolgreich (`shop-logo-ios.log`, `shop-logo-static.log` im selben CI-Ordner). Native Sichtprüfung offen. Lokal auf `main`, uncommittet, ohne Installation, Commit/Push oder Live-/Store-/Preis-/Katalogänderung. Nash zeigt bis zur nächsten ausdrücklich beauftragten Installation weiterhin die alte Shop-Datei.

## Einheitliche Videozeilen und abgesicherte Kontextwechsel — lokal 01.11.2026

- [x] Neue gemeinsame `MusicVideoClipRow` pro Plattform für Hauptvideo und weitere Versionen statt vier abweichender Zeilen. Vier abgeglichene Tokens (Titel 17, Metadaten 13,4, Bild 56, Play-Symbol 24), native Schriftvergrößerung, vollständige Titel, höchstens zwei Zeilen vorhandener nichtdoppelter Metadaten und eine eindeutig benannte Abspielaktion. Versionsauswahl bleibt neutral/Skydown statt YouTube-rot; bündige Vorschaubilder und begrenzte, reduzierte-Bewegung-respektierende Rückmeldung. Bestehende Werk-/Clipkennungen, Auswahl und Aufklappgrenzen bleiben.
- [x] iOS-Vorschaubilder werden aus der tatsächlichen kanonischen Video-Adresse ermittelt. Ein gültiger Clip ohne redundante `sourceFileID` verliert dadurch nicht mehr sein Bild. Keine neuen Bildbestände oder API-Scrapes.
- [x] Beide Einstiegs-Handler verwenden dieselbe SDK-freie Entscheidungsregel: gültige Anfrage zuerst, Artistwechsel und Kontextreset unabhängig. Damit setzt auch Android eine neue Home-Anfrage zum bereits gewählten Artist zurück, ohne einen unnötigen Songabruf. Ungültige/Leer-Anfragen verbrauchen keine Revision; gewöhnliche Rückkehr bewahrt den Kontext. Bestehende explizite Aliaszuordnung bleibt erhalten, keine unscharfe Personenzuordnung.
- [x] Beide Player bieten ein ruhiges Mehr-Menü mit manuellem Neuladen auch im WebView-`Ready`-Zustand. YouTube kann trotz HTTP 200 Nichtverfügbarkeit melden; deshalb bleibt die Wiederholung erreichbar, ohne gesunde Wiedergabe mit Warntexten zu überladen. Menü/Reload/Callbacks sind an Clip-ID und URL gebunden. Neuer Menütext in zehn Sprachen; bestehende Schließen-/Extern-/Inline-Retry-Ziele bleiben.
- [x] iOS-Videoliste und Song-Verknüpfungen verwenden jetzt denselben Feature-Katalog-Owner. Die Kindansicht erzeugt und stoppt keinen konkurrierenden Beobachter mehr; Parent verwaltet Laden/Retry/Aufräumen. Artist-Videos starten unabhängig vom langsameren Songabruf. Eine lokale Inhaltsrevision löst die Verfügbarkeitsprüfung auch bei Fehler → erfolgreichem leeren Ergebnis aus, wenn sich die bereits leere ID-Liste nicht verändert. Fehler allein ersetzt oder entfernt keinen gewählten Clip. Direkte Home-Artist-Wege verwenden dieselbe Markenauflösung wie Musik, insbesondere für NICMA.
- [x] Freigegebene lokale State-Prüfungen bestanden: sieben Android-JVM-Tests der tatsächlichen Einstiegsregel; Swift-Hostprüfung derselben Regel mit injizierter Identität. Zusätzliche Swift-Prüfungen kompilieren echten Katalog-Owner, Artist-/Filteralgorithmen und Präsentationsqueue: ein Beobachter bei Wiederholungen/A→B→A, Cache-Entfernung, Retry/Abbruch, alte Callbacks und unveränderte Filtereingaben/Katalogdaten. Echter Combine-Publisher zusätzlich für Fehler → erfolgreiches leeres Ergebnis, unveränderte IDs, wiederholte leere Snapshots und verworfene alte Generationen geprüft. Transport-/DTO-/Lokalisierungsfixtures verhindern Netzwerk; URL-Erkennung wird dabei durch ein Testflag ersetzt. Kein Nachweis für native SwiftUI-/Compose-Gesten oder tatsächliche State-Binding-Persistenz durch diese Tests.
- [x] Kombinierter Schlusscheck nach der letzten Inhaltsrevisionskorrektur erfolgreich: iOS-Debug-Build, Android-Kotlin-Kompilierung, `detektAll`, Source-Gesamtcheck einschließlich vier Clip-Tokens/Owner-Vertrag und `git diff --check`. iOS meldet nur den vorhandenen DVT-Platzhalterhinweis. Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-01/`: `journey-clip-ios-final.log`, `journey-clip-android.log`, `journey-clip-static.log`, `entry-decision-{ios,android}.log`, `artist-catalog-state.log`.
- [ ] Native Sicht-/Interaktionsabnahme bleibt offen: lange Titel/große Schrift, Mehr-Menü, entfernte Clips nach Reconnect, Kontext-/Scrollrückkehr und Hell/Dunkel. Weniger redundante Katalogobjekte sind kein gemessener Firebase-Rechnungseffekt; überlagerte Featureansichten können weiterhin je einen eigenen öffentlichen Feed besitzen. Keine echten Nachrichten, Käufe, Uploads, Modell-/Serveraufrufe, Installation oder Commit/Push. Lokal auf Yotta/main, uncommittet; Nash zeigt weiterhin den zuletzt installierten Stand vom 31.10.

## Verbesserter Referenzablauf auf Nash installiert — 31.10.2026

- [x] Aktuellen lokalen iOS-Arbeitsstand auf ausdrücklichen Auftrag für „iPhone von Yang D. Nash“ erfolgreich gebaut, mit `codesign --verify --deep --strict` geprüft und `com.skydown.ios` als Aktualisierung installiert. Enthält den nachfolgenden Durchgang für Hörbühnen-Priorität, frische Home-Einstiege, benannte Artist-/externe Spotify-Wege, Filmraum-Player und wahrheitsgemäße Artist-/Release-Metadaten. Keine vorherige Deinstallation, kein bewusster Appdatenreset oder automatischer Prozessstart.
- Nachweise unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`: `journey-continuity-nash-build.log`, `journey-continuity-nash-install.log` und `journey-continuity-nash-install.json`. Referenzablauf- und Komponenten-Source-Checks ebenfalls bestanden. Kein Funktionstest oder visuelle Geräteabnahme durch den Agenten; dies erfolgt jetzt durch den Owner. Die darunterliegende Aussage zum vorherigen Nash-Stand ist damit überholt, nicht die offenen Abnahmepunkte.
- Lokal auf `main`, weiterhin uncommittet; kein Commit/Push, Storeupload oder Server-/Rules-/Liveänderung. Teststrecke: Home → Musik entdecken → Artist → Video öffnen/schließen → zurück; danach Artist-Wechsel und erneuten Home-Einstieg vergleichen.

## Zusammenhängender Hör-/Artist-/Filmablauf — lokal 31.10.2026

- [x] Musik zeigt jetzt zuerst die Hörbühne des gewählten Artists und anschließend die weitere Artist-Erkundung. Android bindet die Erkundung über einen reinen Präsentationsslot im bestehenden Katalog ein; kein zweiter Player. Tippen in der Artist-Leiste wählt den Hörfokus und führt zurück zur Bühne; Suchtreffer öffnen wie auf iOS die Artist-Seite. Dieselbe bereits gewählte Rail-Auswahl verursacht Android-seitig keinen erneuten Songabruf.
- [x] Explizite Home-Einstiege tragen zusätzlich zur Artist-Bezeichnung eine lokale Anfragerevision. Wiederverwendete Musikansichten unterscheiden diesen frischen Einstieg von normaler Rückkehr: Suche/Viewport werden nur für die neue Anfrage zurückgesetzt. Damit funktioniert auch ein erneuter Home-Einstieg mit demselben ursprünglichen Namen nach zwischenzeitlichem Rail-Wechsel. Artist-/Videorückkehr behält den bestehenden Kontext. iOS beendet Vorschauen beim Wechsel in die Artistsuche und vor einer neuen Medien-/Artist-Präsentation, entsprechend dem Android-Lebenszyklus.
- [x] Home benennt beim direkten Artist-Weg den tatsächlich eindeutig zugeordneten Künstler. Spotify-Aktionen sind lokalisiert, mit externem Symbol erkennbar und sekundär; bei fehlendem Song führt die primäre Aktion in die eigene Artist-Welt. Android-Aktionslabels dürfen in diesem Bereich umbrechen; das neue optionale Button-Limit verändert bestehende Aufrufe nicht. Drei zusätzliche Sprachschlüssel sind in allen zehn unterstützten Sprachen vorhanden.
- [x] Androids Hardware-Zurück und sichtbares Artist-Zurück teilen denselben Bearbeitungsschutz; interne NICMA-Profilwechsel ebenfalls. Normale Consumer-Rückkehr bleibt unmittelbar und ohne Datenmutation. Bei aktiver Bearbeitung erscheint vorsorglich eine Verwerfbestätigung, auch wenn keine sichere Dirty-Differenz vorliegt. Speichern/Upload/Verwerfen sperren paralleles Verlassen. Nach ausdrücklicher Bestätigung wird ausschließlich die bestehende temporäre Uploadbereinigung versucht: mit achtsekündigem Abbruchzeitlimit, Abbruchweitergabe und aktueller Seiten-/Sitzungsprüfung vor dem Rücksprung. Fehlgeschlagene Bereinigung kann temporäre Dateien zurücklassen; keine Erfolgsgarantie und kein neuer Löschzieltyp. Hier wurden keine echten Upload-/Löschaktionen ausgeführt.
- [x] Studio öffnet auf Android jetzt standardmäßig `NICMA STUDIO` wie die iOS-Ansicht; `NICMA MUSIC` bleibt die getrennte Artist-Seite. Der neue optionale Anfangsprofilparameter erhält andere explizite Routen.
- [x] Beide Videoansichten setzen die Film-Lichtwelt fort: ein Werktitel, der eigentliche Player, dauerhaft erreichbares Schließen oben und sekundäres externes YouTube-Ziel. Android zeigt den Filmraum vollflächig mit sicheren Systemabständen. Warnungen und Wiederholung dominieren nicht mehr den normalen Lade-/Bereit-Zustand. iOS verwirft Callbacks und Langsam-Timer alter Reload-Versuche; vorhandene URL-Prüfung, WebView-Aufräumen und Fullscreen-Mechanik bleiben. Eine fertig geladene Webseite ist weiterhin kein Nachweis, dass YouTube das Video tatsächlich abspielen darf; externes Öffnen bleibt verfügbar.
- [x] Keine falschen Artist-Statussignale mehr aus Layoutdaten: eigenes Profildesign bedeutet nicht „Live“, fehlende Social-Links bedeuten nicht „Offline“ oder „Entwurf“. Hero-/Story-Metadaten verwenden neutrale Markeninformationen und geladene Songzahlen. Home und Artist nutzen denselben fokussierten Release-Datumsformatter je Plattform; bestehende Parser-/Locale-/Zeitzonenlogik unverändert ausgegliedert, ungültige Daten ausgelassen. Technischer `Release:`-Präfix und leere Status-/Storyflächen entfernt.
- [x] Abschließender kombinierter iOS-Debug-Build, Android-Debug-Kotlin-Build samt `detektAll`, gesamter Source-Check einschließlich erweitertem Referenzablaufvertrag und `git diff --check` erfolgreich. Keine neuen Android-Compilerwarnungen; iOS meldet lediglich den vorhandenen DVT-Platzhalterhinweis für das generische Buildziel. Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`: `journey-continuity-ios-final.log`, `journey-continuity-android.log`, `journey-continuity-static.log`.
- [ ] Keine neuen Funktionstests oder native Sicht-/Gestenabnahme. Explizite Einstiege, Zurückgesten, Keyboard, große Schrift, Hell/Dunkel, Fullscreen und bestätigtes Editor-Verlassen müssen nativ geprüft werden. Bestehende mehrfache iOS-Video-Feed-Beobachter wurden nicht zusammengelegt; Kostenersparnis hierfür ist nicht nachgewiesen. Auch die vollständige iOS-Studio-Rückkehrpersistenz jenseits der Artist-Auswahl ist damit nicht nachgewiesen. Lokal auf `main`, uncommittet, ohne Installation/Commit/Push, neue Medien, Server-/Rules-/Preis-/Storeänderungen. Nash enthält weiterhin die zuvor installierte vereinfachte Künstler-/Videoauswahl.

## Vereinfachte Künstler-/Videoauswahl auf Nash installiert — 31.10.2026

- [x] Auf ausdrücklichen Auftrag aktuellen lokalen iOS-Stand für „iPhone von Yang D. Nash“ erfolgreich gebaut, vollständig signaturgeprüft und `com.skydown.ios` als Aktualisierung installiert. Enthält beide nachfolgenden Vereinfachungen: Kategorien/Format nur bei Nutzwert oder aktivem Filter, eine Ergebnisübersicht und Hauptabspielaktion je Werk, zunächst eingeklappte weitere Versionen und vollständiges Filter-Zurücksetzen. Die darunter dokumentierten Hinweise „noch nicht installiert“ sind damit für diesen Stand überholt; native Sicht-/Funktionsabnahme bleibt beim Owner.
- Nachweise unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`: `artist-video-selection-nash-build.log`, `artist-video-selection-nash-install.log` und `artist-video-selection-nash-install.json`. Xcode-Gerätebuild mit erneuter Signierung, `codesign --verify --deep --strict` und Installation erfolgreich. Kein vorheriges Deinstallieren, bewusster Appdatenreset oder automatischer Prozessstart. Lokal auf `main`, weiterhin uncommittet; kein Commit/Push, Storeupload oder Live-/Backendänderung.

## Klarere Artist-Werke und Videoauswahl — lokal 31.10.2026

- [x] Dieselbe Nutzwertregel jetzt auch für Videoformate: Auswahl nur bei mehreren tatsächlich geladenen Formaten oder aktivem Formatfilter; ausgewählte, inzwischen leere Optionen bleiben zurücksetzbar. Vorhandene `streams`-Metadaten sind als eigener Typ auswählbar, ohne aus Titel/Länge eine Einordnung oder einen laufenden Livestatus zu erfinden. Suche/Format bleiben bei leeren geladenen Daten erreichbar, solange ihre Auswahl aktiv ist.
- [x] Doppelte generische Trefferzahlen im iOS-Artistkatalog entfernt; eine verständliche Übersicht zählt Videos und zugehörige Werke. Kurzer redaktioneller Einstieg ersetzt die technische Verknüpfungsbeschreibung. Vier neue Textschlüssel einschließlich weiterer Versionen und Streamtyp sind auf beiden Plattformen für die zehn bestehenden Sprachen hinterlegt.
- [x] Android-Werkzeilen zeigen wie iOS genau eine primäre Abspielaktion mit 56-Punkt/dp-Bild, Werktitel und Quelltyp statt wiederholtem Titel/Artist-/Kategorieblock. Primärclip-Reihenfolge an iOS angeglichen: Nicht-Short vor Short, anschließend Datum/ID; Gruppierung weiter nach bestehender Werk-ID. Alternative Clips müssen ausdrücklich aufgeklappt werden, auch wenn nur eine zusätzliche Version existiert. Andere Related-Picker-Aufrufe behalten ihr bisheriges Verhalten. Bestehender Player und Öffnungscallback werden wiederverwendet.
- [x] Zurücksetzen betrifft jetzt gemeinsam Suche, Format und Kategorie. Bei Treffern liegt die Aktion bei den Filtern, bei leerem Ergebnis im Zustandshinweis — keine doppelte Reset-Aktion. Artist-/Videokontext, gespeicherte Auswahl und begrenzte Listen bleiben erhalten. Die ergänzten Präsentationskomponenten haben eigene Größen-/SDK-Grenzen; vorhandene Grenzen wurden nicht erhöht.
- [x] iOS-Debug-Build, Android-Debug-Kotlin-Kompilierung, `detektAll`, gesamter statischer Check inklusive erweitertem Referenzablaufvertrag und `git diff --check` bestanden. Logs unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/artist-video-controls-{ios,android,static}.log`. Keine neuen Funktionstests oder native Sichtabnahme. Keine neuen Abfragen/Listener/Player, Provider-, Konto-, Zahlungs- oder Liveänderungen; lokal auf `main`, uncommittet, ohne Installation oder Push. Nash zeigt weiterhin den zuletzt installierten Referenzablauf, noch nicht die beiden nachfolgenden lokalen Vereinfachungen.

## Artist-Kategorieauswahl nur bei echtem Nutzwert — lokal 31.10.2026

- [x] Owner-Feedback nach Geräteprüfung aufgenommen: Der neue Artist-Videopicker erschien bisher auch bei nur einer vorhandenen Kategorie. Android und iOS zeigen ihn jetzt nur bei mindestens zwei tatsächlich geladenen, bekannten Kategorien. Eine bereits aktive Auswahl bleibt ausdrücklich zurücksetzbar, auch wenn ihr letzter Clip verschwindet; kein stiller Filterwechsel. Android verwirft beim Ausblenden nur den offenen Menüzustand, nicht die Auswahl.
- [x] Videos bleiben direkt sichtbar; Kategorien in Videothek und Adminpflege sowie bestehende Such-/Formatfilter, Player, Datenquellen und Rechte bleiben unverändert. Keine zusätzlichen Datenabfragen oder Liveänderungen.
- [x] iOS-Debug-Build, Android-Debug-Kotlin-Kompilierung, `detektAll`, gesamter statischer Check samt Sichtbarkeitsvertrag und `git diff --check` bestanden. Protokolle `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/artist-category-{ios,android,static}.log`. Keine neuen Funktionstests; native Sichtprüfung offen. Lokal auf `main`, uncommittet, ohne Installation/Push; Nash enthält noch den darunter dokumentierten Referenzablauf vor dieser Korrektur.

## Referenzablauf auf Nash installiert — 31.10.2026

- [x] Aktuellen lokalen iOS-Arbeitsstand für „iPhone von Yang D. Nash“ gebaut und `com.skydown.ios` (1.0.7 / 10059) erfolgreich installiert. Enthält den nachfolgenden Referenzablauf Home → Musik → Künstler → Video sowie die zuvor lokalen Chat-/KI-/Einstellungsoberflächen. Die fehlende Installation der darunterliegenden Einträge ist damit für diesen Stand überholt; visuelle/funktionale Abnahme bleibt beim Owner.
- [x] Vor Installation einen veralteten Ressourcen-Seal erkannt: der konkrete Gerätebuild hatte `Assets.car` erneuert, die vorhandene Signatur war noch vom generischen Build. Anschließender Xcode-Build mit erneuter Signierung erfolgreich; vollständige `codesign --verify --deep --strict`-Prüfung bestanden. Erst danach installiert. Keine Quellen-/Signierungskonfiguration geändert, keine Deinstallation, kein bewusster Appdatenreset oder automatischer Appstart.
- Nachweise unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`: `reference-flow-nash-build.log`, `reference-flow-nash-resign-build.log`, `reference-flow-nash-install.log` und `reference-flow-nash-install.json`. Lokal auf `main`, weiterhin uncommittet; kein Commit/Push, Storeupload oder Live-/Backendänderung. Teststrecke: Home → Musik entdecken → Artist → Kategorie → Video öffnen/schließen → zurück; Auswahl, Lesbarkeit und Übergänge prüfen.

## Referenzablauf Home → Musik → Künstler → Video — lokal 31.10.2026

- [x] Home gewichtet jetzt das aktuelle Werk und seine Medien vor Services/Organisation. Eine eigenständige Hauptaktion „Musik entdecken“ führt in den Musikkatalog. Ein direkter Artist-Einstieg erscheint nur bei genau einer passenden kanonischen Artist-Seite mit passender Marke; mehrdeutige Credits erzeugen keine erfundene Zuordnung. Ein expliziter Home-Einstieg übergibt diese Auswahl auch an einen bereits geöffneten Musikkatalog.
- [x] Die Hero-Szene nutzt vorhandene Release-Daten/-Bilder als Ersatz für ungesetzte Owner-Felder; bestehende CMS-Texte/-Bilder bleiben vorrangig. Darunter ersetzt eine kompakte, ungefasste Hörleiste die zweite große Albumkarte: 52-Punkt/dp-Artwork, echte Metadaten, Vorschauzustand und eindeutiges externes Ziel. Das aktuelle Werk bleibt dadurch auch bei eigener Owner-Headline auffindbar. Datumsangaben werden lokal lesbar formatiert; unbekannte/ungültige Daten werden nicht als technischer Zeitstempel gezeigt.
- [x] Musik priorisiert das Hören: aktueller/erster Song und echte Vorschauaktion auf der Hörbühne, Artist-Erkundung und Songauswahl anschließend; Studio ist ein erkennbarer, ruhiger Service-Einstieg darunter. Hörbühne und Songzeilen verwenden denselben vorhandenen Player. Kein automatischer Start, keine Vollstreaming-/Lizenzzusage, keine zweite Audioinstanz. Ein Song-Ladefehler erhält auf beiden Plattformen eine explizite Wiederholung im selben Fetch-Owner.
- [x] Artist-Seiten zeigen die zugeordneten Videos vor ausgeklappter Geschichte/Biografie. Such-/Format-/Kategorieauswahl und begrenzte Ergebnislisten bleiben im Artist-Kontext. Der Player öffnet separat; ist der ausgewählte Clip nicht mehr im erfolgreich geladenen Katalog vorhanden, schließt er mit einem verständlichen Hinweis, ohne andere Videos/Artists einzusetzen. Dies ist keine neue Live-Prüfung jeder YouTube-Verfügbarkeit: externe Sperren/Entfernungen bleiben im bestehenden Player-/Synchronisationspfad.
- [x] Release-, Artist- und Film-Motive haben getrennte, abgeglichene Bildausschnitte und Ausblendverläufe statt desselben universellen Bildverlaufs. 37 Cinema-Tokens einschließlich der zwölf neuen Art-Direction-Werte werden plattformübergreifend geprüft. Dekoration bleibt begrenzt, Texte/Aktionen bleiben außerhalb ihrer Maske; Artist-Identitätsbilder und tatsächliche Videoplayer werden nicht ausgeblendet. Bestehende Raumlichtfarben und Syne-/native Lesetypografie bleiben die Skydown-Grundlage. Keine neue Effektbibliothek, Hintergrundvideo-Schleife oder zusätzliche Fotoassets.
- [x] Rückwege halten den Künstlerkontext; Android behält den Katalog-Unterbaum über einen lokalen SaveableStateHolder auch beim Wechsel auf Artist/Studio. Ein neuer expliziter Einstieg zu einem anderen Artist räumt einen alten Suchfilter aus dem Weg, während normale Rückkehr/Fehler die Auswahl nicht ersetzen. Request-Verbrauch löscht nur die jeweils konsumierte Anfrage, nicht versehentlich eine neuere. Der zugehörige Source-Guard ist Teil des gerätefreien Gesamtchecks.
- [x] Android-Musik-Owner: tatsächliche A→B→A-Lücke und Auswahlrücksetzung bei Katalogaktualisierung behoben. Generations-/Jobprüfung verwirft alte Antworten, auch bei gleicher Artist-Bezeichnung und Wiederholungen. Die injizierbare SDK-freie `MusicCatalogSource` und der Produktionsadapter trennen Testtransport von bestehenden Firebase-/Spotify-Quellen. Die doppelte initiale Songabfrage durch das erste Verbindungssignal entfällt. Keine zusätzlichen Firebase-Listener, neue Provideranbindung oder Serveränderung.
- [x] Freigegebene gezielte Zustandstests: sieben Android-JVM-Tests des echten MusicViewModel erfolgreich (alte Antworten, Abbruch, Wiederholung, Auswahloptionen). Swift-Hostprüfungen kompilieren den unverändert in `MusicCatalogViewModel.swift` ausgegliederten echten MusicViewModel, echten Track, Präsentationsqueue und Artistsuche mit Speichertransport. Geprüft: A→B→A, spätes Erfolg/Fehler-Ergebnis, Busy-Isolation, Fehler→Retry, Queue-Wechsel/Deduplizierung und unveränderte geladene Daten. Das testet **nicht** native SwiftUI-/Compose-Gesten oder die tatsächliche Bildschirmrückkehr.
- [x] Gesamter statischer Check einschließlich neuem `check_music_reference_flow.mjs`, Syntax der zehn iOS-Sprachen und fokussierte Zustandsprüfungen bestanden. Testbelege: `reference-flow-music-state-android.log` und JUnit-XML unter `androidApp/build/test-results/testDebugUnitTest/`; Swift ausführbar über `scripts/tests/run-music-reference-local.sh` mit explizitem SSD-Ausgabeordner.
- [x] Abschließender iOS-Debug-Build, Android-Debug-Kotlin-Kompilierung und `detektAll` nach den letzten Kompositions-/Metadatenänderungen erfolgreich. Protokolle: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/reference-flow-{ios,android}-final.log` und `reference-flow-static.log`. Swift-Speichertests nochmals erfolgreich protokolliert in `reference-flow-music-state-ios.log`; `git diff --check` bestanden. Der iOS-Build meldet lediglich den vorhandenen DVT-Platzhalterhinweis für das generische Geräte-Buildziel.
- [ ] Native Sicht-/Interaktionsabnahme der neuen Komposition, Hell/Dunkel, großer Schrift, Bildausschnitte und Übergänge bleibt offen. Ein erfolgreicher Build oder ein Source-/State-Test ist kein Nachweis für pixelgleiche Darstellung oder fehlerfreie Medienprovider. Nash enthält noch den zuvor installierten Stand. In diesem Durchgang ausschließlich lokal auf `main` gearbeitet, ohne Installation, Commit/Push, Upload, Rules-/Backend-/Storeänderungen; bestehende uncommittete Arbeiten bleiben erhalten.

## Chat, KI und Einstellungen als zusammenhängende Arbeitswelten — lokal 31.10.2026

- [x] Neue SDK-freie `SkydownWorldSectionHeader`-Familie auf beiden Plattformen: transparente Orientierungsebene statt zusätzlicher Hero-/Glowkarte, dieselbe Syne-Überschrift mit 26 Punkten/sp, native 17-Punkt-Lesetexte, fünf abgeglichene Geometrie-Tokens und dekorative Linie aus der tatsächlichen Raumlichtfarbe. Texte wachsen mit großer Schrift. Titel-Semantik und bei Bedarf die Kennung direkt auf dem Titeltext bleiben erhalten; Footeraktionen sind eigenständige Bedienelemente.
- [x] Chat-, Support- und Benachrichtigungseinstiege nutzen diese Familie. Kompakte Überschriften bei bestehenden Gesprächen bleiben kompakt. Verbraucherseitige Benachrichtigungen verwenden jetzt wie Chat/Support die Verbindungswelt; Operator-Warteschlangen und zugewiesene Supportfälle behalten die Verwaltungswelt und ihre tatsächlichen Privatsphäre-/Statusaussagen.
- [x] Chatoberflächen legen die Raumwelt frei, ohne Nachrichten oder Fehler transparent zu machen: ruhige deckende Nachrichten-/Hinweisflächen, schwebende mehrzeilige Composer mit verständlichen Fokus-/Fehler-/Sendezuständen und bestehendem 2.000-Zeichen-Limit. Keine neuen Anwesenheits-, Empfangs- oder Erfolgsaussagen. Keine Änderung an Versand, Listenern, Zeitlimits, Quoten, Kontowechseln oder Supportfreigaben.
- [x] KI-/Agent-Einstiege, Sitzungsorientierung und Promptköpfe übernehmen die offene Intelligenzwelt. Überlagerte generische Nebel-/Materialflächen entfallen; lesbare Anfragen, Antworten und lokale Auswahlfelder bleiben. Generierte Bildvorschauen zeigen ihren vollständigen Inhalt statt zugeschnittener Ausgabemasken. Schließen, Inspiration bestätigen, optionale Abschnitte und bestehende Zielkennungen bleiben erhalten; der Welcome-Titel behält `ai.welcome.title` direkt auf seinem Text.
- [x] Einstellungen, Ownerübersicht und verwaltete Konten verwenden offene Verwaltungsköpfe. Navigation läuft auf beiden Plattformen nach dem Kontokopf im Inhalt; deckende Navigation-/Scaffold-Untergründe entfallen. Gruppierte Formularfelder und Speichern-/Entwurf-/Fehlerkennzeichnungen behalten ihre Leseflächen. Gemeinsame Workspace-Header delegieren ebenfalls in diese Familie, ohne Editorentscheidungen oder Rechte zu übernehmen.
- [x] Neue Quellenprüfung vergleicht fünf Header-Tokens, native Überschriften und die tatsächlichen Anbindungen; vorhandene Account-Regel an die neue gemeinsame Header-Familie angepasst. Keine neuen Fotos, Netzabfragen, KI-/Agent-Ausführungen, Bibliotheken, Backend-, Preis-, Budget-, Abo- oder Berechtigungsänderungen.
- [x] Abschließende Prüfungen erfolgreich: iOS-Debug-Build, Android-Debug-Kotlin-Kompilierung, `detektAll`, gesamter statischer Check mit der neuen Workspace-Weltenprüfung und `git diff --check`. Protokolle `workspace-world-{ios,android,static}.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`. Die bestehende 300-Zeilen-Grenze für Chatblätter bleibt eingehalten; keine Grenzaufweichung oder Auslagerung von Orchestrierung zur Umgehung.
- [ ] Keine neuen Funktionstests, Installation, Commit/Push oder Liveänderungen; lokaler Quellstand auf `main`. Nash zeigt weiterhin den zuvor installierten Lichtwelt-Bilddurchgang.
- [ ] Bekannte nicht durch Gestaltung behobene Unterschiede: Android-Support reicht weiterhin `sending=false` an den Composer, während iOS expliziten Sendestatus verwendet; die KI-Sitzungsauswahl unterscheidet sich bei Suche/Paginierung. Die vorhandene feste „Memory Layer · 30 Tage pro Konto“-Aussage wurde nicht als neue Aufbewahrungsregel implementiert oder bestätigt. Native Tastatur-/Großschrift-/Kontrast-/Bewegungsabnahme und vollständige Funktionsparität bleiben offen.

## Erweiterte Lichtwelt-Screens auf Nash installiert — 31.10.2026

- [x] Auf ausdrücklichen Auftrag aktuellen iOS-Stand erneut erfolgreich gebaut, Paketsignatur geprüft und `com.skydown.ios` auf „iPhone von Yang D. Nash“ installiert. Enthält den nachfolgenden Durchgang für Musik, Video, Künstler-/Studioseiten, Profilheader und Shop-Highlight sowie das weiterverwendete Einstieg-/Home-Bildsystem.
- Kein vorheriges Deinstallieren, kein bewusster Datenreset oder automatischer Appstart. Lokal auf `main`, ohne Commit/Push, Storeupload oder Liveänderungen. Visuelle Geräteabnahme durch den Owner bleibt offen; dieser Installationsauftrag ergänzt den nachfolgenden zuvor lokalen Durchgang.
- Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`: `feature-world-nash-build.log`, `feature-world-nash-install.json`.

## Lichtwelt-Bildsystem auf übrige Bildbereiche übertragen — lokal 31.10.2026

- [x] Die bisherigen Home-Bühnen in wiederverwendbare `SkydownWorldHeroStage`-Blätter überführt. `SkydownWorldPhoto` übernimmt jetzt die tatsächlich übergebene Raumwelt statt immer Home. Bestehende Brand-Heros erhalten einen expliziten `blendsWithWorld`-Opt-in; ohne Bild bleibt ihr bestehender kompakter Fallback erhalten. Footeraktionen bleiben außerhalb des Headerklicks.
- [x] Musik-/Videohub sowie Künstler-/Studio- und Shop-Heros auf beiden Plattformen angebunden. Musik-/Künstlerfotografie nutzt die Musiklichtwelt, Video die Videowelt, Shop seine eigene Welt. Keine Ersatzkünstler, erfundenen Bilder oder neuen Provider-/Datenbankabfragen. Eigene Headerbilder/-texte behalten Vorrang und bestehende gebündelte Ersatzbilder bleiben erhalten.
- [x] Der ausgewählte Künstler im Musikkatalog ist keine deckende Bildkarte mehr: gemeinsames Fotodekor, eigenständige semantische Texte und unveränderte Artist-/Spotify-Aktionen. Neue Künstlerseitenblätter halten Avatar und Identität außerhalb des maskierten Fotos; aktive/ausgewählte Videos bleiben als bedienbare Medien unverändert unmaskiert. Haupttitel folgen derselben Syne-Editorial-Richtung. Bestehende plattformspezifische Metadatenanzeigen wurden nicht durch neue Ableitungen/Feeds vereinheitlicht.
- [x] Profilheader verwenden die Identitätslichtwelt. Ein Foto reserviert nur seinen festen Hintergrundbereich; Rolle, Plan, Avatar, Name und Bio stehen danach auf semantischen Lesefarben. Ohne nutzbare Bildadresse bleibt die Identität kompakt. Avatar, Social Links, Bilder-/Linkzähler, Upload-/Lösch-/Editoraktionen sowie Kontokontextschutz bleiben erhalten.
- [x] Das große Shop-Highlight verliert seine umgebende deckende Kartenfläche, Rand und Schatten. Produktbilder bleiben vollständig eingepasst: keine ausgeblendeten Drucke, abgeschnittenen Größen-/Farbmerkmale oder bearbeiteten Produktpixel. In Bilddateien bereits enthaltene Hintergründe bleiben bewusst erhalten. Kleine wählbare Produktshelf-Elemente, Galerie-/Medienthumbnails, Avatare, Vollbildansichten und KI-Ergebnisse behalten ihre für Auswahl bzw. unverfälschte Darstellung nötige Abgrenzung.
- [x] Gegenprüfung bereinigt: leere/fehlgeschlagene entfernte Fotos ohne Ersatzbild dürfen keine Licht-/Schwarzflecken zeichnen; leere Markenauswahl erzeugt kein zusätzliches Skydown-Logo (insbesondere Studio/NICMA). Kleine Künstlerstatuszeile verwendet volle semantische Sekundärfarbe statt 55%-Deckkraft. Keine neue dauerhafte Animation, Effektbibliothek, Assets oder laufende Kostenquelle; bestehende öffentliche Bildladepfade bleiben.
- [x] Abschließende Prüfungen erfolgreich: iOS-Debug-Build, Android-Debug-Kotlin-Kompilierung, `detektAll`, gesamter statischer Check einschließlich erweiterter Bild-/Szenenanbindungen und `git diff --check`. Protokolle `feature-world-{ios,android,static}.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`. Zusätzliche read-only Gegenprüfung von Fehlbildzuständen, Markenwahl, Lesebereichen und Header-/Footer-Trennung; dabei gefundene Bild-/Logo-/Kontrastprobleme im final kompilierten Stand bereinigt.
- [ ] Keine neuen Funktionstests, Installation, Commit/Push, Store- oder Serveränderung dieses Durchgangs; lokal auf `main`. Gerenderte Bildausschnitte, Übergänge, Hell-/Dunkel-Kontraste und vollständige Geräte-/Inhaltsparität bleiben visuell abzunehmen. Nash zeigt weiterhin den zuletzt installierten Einstieg/Home-Stand.

## Einstieg/Home mit Foto-Lichtwelt auf Nash installiert — 31.10.2026

- [x] Auf ausdrücklichen Auftrag aktuellen iOS-Stand erneut erfolgreich gebaut, Paketsignatur geprüft und `com.skydown.ios` auf „iPhone von Yang D. Nash“ installiert. Enthält den nachfolgenden Foto-Lichtwelt-Durchgang mit auslaufenden Bildmasken statt Kartenflächen und semantischen Textfarben.
- Kein vorheriges Deinstallieren, kein bewusster Datenreset oder automatischer Appstart. Lokal auf `main`, ohne Commit/Push, Storeupload oder Liveänderungen. Visuelle Abnahme durch den Owner bleibt offen; dieser Installationsauftrag ergänzt den nachfolgenden zuvor lokalen Durchgang.
- Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`: `world-photo-nash-build.log`, `world-photo-nash-install.json`.

## Fotos als Teil der Lichtwelt statt Karten — lokal 31.10.2026

- [x] Einstieg und Home verwenden denselben nativen `SkydownWorldPhoto`-Bildvertrag: Fotografie, dunkle lokale Tönung und Home-Lichtfarbe werden gemeinsam an allen vier Seiten ausgeblendet. SwiftUI verwendet multiplizierte Alphamasken, Compose eine begrenzte Offscreen-Ebene mit zwei `DstIn`-Durchgängen. Die echte äußere Lichtwelt bleibt sichtbar; keine zweite deckende Raumfläche, Rundkarte, Kantenlinie, Suchermarke oder Bildschatten im neuen Home-Pfad.
- [x] Home delegiert aus der bestehenden Hero-Komponente in eine fokussierte `SkydownCinematicHomeStage`; übrige Medien-Heros bleiben unverändert. Der alte Android-Home-Wrapper mit einem deckend endenden Hintergrundverlauf wurde entfernt, damit darunter nicht erneut eine abweichende Fläche erscheint.
- [x] Bilddekoration bleibt unabhängig von Textlänge 320 Punkte/dp hoch, bei großer Schrift 180. Bei unvergrößerter Schrift endet der Fotoverlauf bei y=224, der Text beginnt frühestens bei y=248; bei großer Schrift y=126 versus y=200. Texte und Buttons sind nicht maskiert und verwenden native semantische Hell-/Dunkelfarben. Das ist ein Layoutvertrag, keine gemessene gerenderte Kontrastabnahme.
- [x] Bestehende Fotos vor Anpassung geprüft. Gemeinsamer vertikaler Ausschnittanker 0,38 statt pauschaler Oberkantenausrichtung; transparenter Original-Schriftzug, Syne-Haupttitel und native 18,5-Punkt-Unterzeile. Owner-Bild-/Textüberschreibungen, lokale Ersatzbilder, separate Header-/Medienaktionen und Inhaltspriorisierung bleiben erhalten. Dieselbe vorhandene Detailtext-Normalisierung wird wiederverwendet, statt im neuen Home-Blatt doppelt implementiert.
- [x] 25 Cinema-Tokens einschließlich Verlauf, Ausschnitt und Vordergrundgeometrie werden plattformübergreifend verglichen. Quellenregeln verlangen die Foto-/Home-Anbindung, begrenzte Präsentationsblätter und verhindern die Rückkehr einer Kartenform im neuen Einstieg/Home. Keine neue Effektbibliothek, kein Shader-/Blur-/Partikelloop, keine neuen Medien; Einstieg lädt das gebündelte Foto direkt. Bereits konfigurierte entfernte Owner-Bilder behalten ihren bisherigen Bildladepfad. Keine Änderung an Firebase, Preisen, Chat oder Berechtigungen.
- [x] Abschließende Prüfungen erfolgreich: iOS-Debug-Build, Android-Debug-Kotlin-Kompilierung, `detektAll`, gesamter statischer Check und `git diff --check`. Protokolle `world-photo-{ios,android,static}.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`. Zusätzlich read-only auf Masken-/Layoutreihenfolge und getrennte Header-/Footeraktionen geprüft; dabei identifizierter abweichender Lichtverlauf und alter Android-Wrapper im finalen Stand bereinigt.
- [ ] Keine neuen Funktionstests, Installation, Commit/Push oder Liveänderungen dieses Durchgangs. Die tatsächliche gerenderte Bildführung, Bewegung, Kontraste und Geräteparität bleiben visuell abzunehmen; Nash zeigt noch die zuletzt installierte Fassung mit weichen Kartenkonturen. Aktueller Quellstand lokal auf `main`.

## Weiche Fotokonturen auf Nash installiert — 31.10.2026

- [x] Aktuellen iOS-Stand auf ausdrücklichen Auftrag erneut erfolgreich gebaut, Paketsignatur geprüft und `com.skydown.ios` auf „iPhone von Yang D. Nash“ installiert. Einstieg und Home enthalten die nachfolgende Korrektur der harten Fotokanten einschließlich entfernter Home-Suchermarken.
- Kein vorheriges Deinstallieren, kein bewusster Datenreset oder automatischer Appstart. Lokal auf `main`, ohne Commit/Push, Storeupload oder Liveänderung. Visuelle Abnahme bleibt beim Owner; dieser Installationsauftrag ergänzt den nachfolgenden zuvor lokalen Korrekturdurchgang.
- Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`: `soft-entry-nash-build.log`, `soft-entry-nash-install.json`.

## Korrektur nach Ownerfeedback: harte Fotokanten — lokal 31.10.2026

- [x] Die neu eingeführten rechteckigen Fotoflächen waren ein gestalterischer Rückschritt. Einstieg und Home verwenden auf beiden Plattformen wieder den vorhandenen Hero-Eckradius; die dekorativen, kantigen Suchermarken entfallen gezielt im Home-Editorial-Hero. Andere filmische Medienflächen bleiben unverändert.
- [x] Fotografie, lesbare Typografie, Kontrastverlauf und reduzierte Bewegung bleiben erhalten. Quellenprüfung verlangt weiche Ecken an beiden Opening-Komponenten.
- [x] iOS-Debug-Build, Android-Debug-Kotlin-Kompilierung, `detektAll`, statischer Gesamtcheck und Whitespaceprüfung erfolgreich. Protokolle `soft-entry-{ios,android,static}.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`.
- [ ] Keine Installation, Commit/Push oder Liveänderung; Nash zeigt noch die zuvor installierte kantige Fassung. Visuelle Abnahme bleibt offen.

## Filmischen Einstieg und Home auf Nash installiert — 31.10.2026

- [x] Auf ausdrücklichen Auftrag aktuellen iOS-Debug-Stand erneut erfolgreich gebaut, Paketsignatur geprüft und `com.skydown.ios` auf „iPhone von Yang D. Nash“ installiert. Enthält die nachfolgend dokumentierte fotografische Opening Stage und Home-Editorial-Überarbeitung.
- Kein vorheriges Deinstallieren, kein bewusster Datenreset, kein automatischer Appstart. Lokal auf `main`, ohne Commit/Push, Storeupload oder Liveänderungen. Visuelle Geräteabnahme durch den Owner bleibt offen; dieser Installationsauftrag ergänzt den nachfolgenden zuvor lokalen Durchgang.
- Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`: `cinematic-nash-build.log`, `cinematic-nash-install.json`.

## Einstieg und Home: fotografische Editorial-Führung — lokal 31.10.2026

- [x] Beide interaktiven Einstiege nutzen eine eigene native `SkydownOpeningStage`: vorhandenes Street-Foto, transparentes Original-Logo, neutraler Kontrastverlauf und die bestehende lokalisierte Leitzeile „Zwischen Straße und Horizont.“ statt generischer Überschrift mit separatem Logo. Der doppelte, blasse Fotohintergrund entfällt.
- [x] Home übernimmt dieselbe Syne-Editorial-Typografie statt der großen Brush-Headline, zusätzliche Bildruhe vor dem Text, eine geradlinige fotografische Fläche und neutrale Medienaktionen. Im Hero bleibt nur das Skydown-Markenzeichen statt des zusätzlichen System-Badges. Owner-Bild-/Textüberschreibungen, echte Ziele und Priorisierung bleiben erhalten.
- [x] Musik, Video und Merch im Einstieg als offene Kapitelzeilen mit Erläuterung, Richtungspfeil und Trennlinie statt umrandeter Karten. Helle/dunkle Bedienflächen bleiben semantisch; die Fotografie bekommt in beiden Modi weiß gesetzte Texte auf demselben Kontrastverlauf. Große Schrift darf die Fläche vergrößern, Inhalte werden nicht abgeschnitten.
- [x] Einmalige 320-ms-Einblendung mit Ease-out auf beiden Plattformen, ohne Partikel, Dauerschleife, Autoplay oder künstliche Wartezeit vor den Aktionen; Reduce Motion zeigt die Bühne direkt. 13 übereinstimmende Cinema-Tokens und Quellenprüfung für die neuen Blätter/Anbindungen; drei nicht mehr verwendete alte Einstiegstokens entfernt. Bestehende Home-/Shell-Übergänge weiterverwendet, kein neuer Navigationszustand. Medienaktionen erhalten auf Android wie auf iOS einen deckenden Untergrund, damit die Inkfarbe nicht auf dunklen Fotobereichen verschwindet.
- [x] Abschließende Prüfungen erfolgreich: iOS-Debug-Build, Android-Debug-Kotlin-Kompilierung, `detektAll`, statischer Gesamtcheck und `git diff --check`. Protokolle `opening-world-{ios,android,static}.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`. Keine neuen Funktionstests dieses Durchgangs.
- [ ] Native Darstellungs-, Kontrast- und Bewegungsabnahme bleibt offen: Quellengleichheit belegt keine pixelidentische Darstellung. Keine Installation, Commit/Push oder Liveänderung; Nash zeigt noch den zuvor installierten Stand.

## Einstieg: erste Korrektur der spielerischen Farbwirkung — lokal 31.10.2026

- [x] Blau eingefärbte Luminanzdarstellung des Skydown-Logos im interaktiven Einstieg auf beiden Plattformen durch das vorhandene transparente Original ersetzt. Einstiegsaktionen verwenden semantische Text-/Inkfarbe statt blauem Neonakzent; Raumfarben bleiben erhalten.
- [x] Zusätzliche bunte Halo-/Kreis-Overlays auf Home sowie ihre nicht mehr benötigten nativen Renderer entfernt. Keine neue Fotografie, erfundene Story oder weitere Effektbibliothek hinzugefügt.
- [x] iOS-Debug-Build, Android-Debug-Kotlin-Kompilierung, Detekt, statischer Gesamtcheck und Whitespaceprüfung erfolgreich. Protokolle `arrival-cinema-{ios,android,static}.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`.
- [ ] Dies ist eine erste Korrektur belegter Störfaktoren, keine vollständig abgenommene filmische Neugestaltung. Gesamte Dramaturgie, Bild-/Typografiehierarchie, Launch/Home-Übergang und gerenderter Vergleich bleiben offen. Keine Funktionstests, Installation, Commit/Push oder Liveänderungen dieses Durchgangs.

## Aktuellen Gesamtstand auf Nash installiert — 31.10.2026

- [x] Auf ausdrücklichen Auftrag aktuellen iOS-Stand erneut gebaut, Paketsignatur geprüft und `com.skydown.ios` erfolgreich auf „iPhone von Yang D. Nash“ installiert. Enthält transparentes Skydown-Logo, überarbeitete Farb-/KI-Flächen, NICMA im Künstlerkatalog und die Nutzerchat-Ladeoptimierung.
- Keine vorherige Deinstallation, kein bewusster Datenreset oder automatischer Appstart. Kein Commit/Push, Server-Rollout oder Storeupload. Reale Ladezeit und visuelle Bedienabnahme bleiben offen.
- Protokolle: `current-nash-build.log` und `current-nash-install.json` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`. Dieser Installationsauftrag ergänzt die nachfolgenden zuvor nur lokalen Durchgänge.

## Nutzerchat: Erstladen und Listener-Lebensdauer — lokal 31.10.2026

- [x] Normaler Erststart auf beiden Plattformen: bestehende Profil-/Freigabeprüfung bleibt, zusätzliche serielle Inbox-Callable entfällt zugunsten des vorhandenen serverbestätigten Echtzeit-Snapshots. Profilbereitschaft und tatsächliche Inboxbestätigung getrennt; kein falscher Leerzustand vor dem ersten Ergebnis.
- [x] Wiederholte Verbindungsstarts im selben Kontext dedupliziert. iOS-Token-/Scope-/Timeoutverwaltung in SDK-freien `DirectChatLiveConnection` getrennt; verschwindende Inbox stoppt keine bereits verbundene Unterhaltung. Alte Antworten und Registrierungen bleiben generationsgebunden, Kontowechsel bereinigt neue Ladeflags mit den übrigen privaten Daten.
- [x] Expliziter manueller Rückfall über bestehende servergeprüfte/metrierte Inbox-Callable, keine automatische Pollingschleife. Gesperrte/fehlende Profile abonnieren nicht; bestehende 15-Sekunden-Verbindungsfrist berücksichtigt auch eine ausstehende erste Inbox. Liveadapter/Cachefilter, Rules, Quoten und Querylimits unverändert.
- [x] Genehmigte lokale Tests mit ausschließlich simulierten Daten bestanden: Swift-Produktionsstore/-Livekoordinator mit Startup, Deduplizierung, manuellem Rückfall, Scope-Stopp, Reconnect und Accountwechsel; 12 gezielte Androidfälle (9 Zustand/Abbruch, 3 Accountepoch), darunter virtueller Timeout und fehlgeschlagener manueller Leseversuch. Keine echten Nachrichten oder Modell-/Serveraufrufe in diesen Tests.
- [x] iOS-Debug-Build, Android-Debug-Kompilierung mit gezielten JVM-Tests, `detektAll`, gesamter statischer Check und `git diff --check` erfolgreich. Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`: `chat-startup-ios.log`, `chat-startup-android-tests-final.log`, `chat-startup-swift-tests-final.log`, `chat-startup-static-final.log`. Bekannter iOS-DVT-Platzhalterhinweis bleibt.
- [ ] Verbleibend: reale Ladezeit der Profilprüfung/ersten Snapshotantwort, SDK-/Netzwechsel-/Geräteabnahme. Kein gemessener Ende-zu-Ende-Latenznachweis oder Eurodeckel. Lokal auf `main`, ohne Installation, Commit/Push, Backend- oder Storeänderung; auf Nash noch der vorherige installierte Stand.

Details: [Chat-Erstladen und Abnahmegrenzen](chat-inbox-startup-2026-10-31.md).

## NICMA MUSIC zusätzlich im Künstlerkatalog — lokal 31.10.2026

- [x] NICMA MUSIC einmal in beide kanonischen Musikkatalog-Roster aufgenommen. „Nicma“ und „Nicma Music“ normalisieren auf denselben Anzeigenamen; vorhandene Liveeinträge werden durch die bestehenden Mergefunktionen zusammengeführt.
- [x] Künstlerprofil, Auswahlbilder und Fokusbühne verwenden für NICMA die vorhandene `.nicma`-Seite (`nicma-nicma-music`) statt einer neuen ZweiZwei-Profilkopie. Android-Katalog erhält die bereits im Projekt konfigurierte direkte Spotify-Artist-ID `0OoRIo7pJjtLgg3qyf1oDS`; iOS nutzt seine bestehende Zuordnung. Separater Studio-/Serviceeinstieg bleibt erhalten.
- [x] iOS-Debug-Build für generisches iOS-Gerät, Android-Debug-Kotlin-Kompilierung, `detektAll` und gesamte statische Prüfung erfolgreich. Bestehenden Artist-/Studio-Sourcevertrag um NICMA-Roster, Alias, Profilrouting und Bildquellen ergänzt. Protokolle: `nicma-catalog-{ios,android}.log`, `nicma-catalog-static-final.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`.
- [ ] Geräte-/Bedienabnahme und tatsächliche öffentliche Medien-/Linkverfügbarkeit nicht geprüft; keine Funktionstests oder Liveabfragen. Keine Firebase-Dokumente angelegt, keine Rechte geändert. Lokal auf `main`, ohne erneute Installation, Commit/Push oder Liveänderung; der neue feste Katalogeintrag benötigt die nächste Appinstallation beziehungsweise ein späteres Storeupdate.

## Farbige Lichtakzente, transparentes Skydown-Logo und offene KI — lokal 31.10.2026

- [x] Vorhandenes transparentes Skydown-Original unverändert in beide nativen Clients übernommen; RGBA und 698.395 transparente Pixel geprüft, beide Kopien bytegleich. Vorherige schwarze App-Kopie unter `docs/assets/skydown-brand-opaque-2026-10-31.png` erhalten; keine Store-/Launchericon-Änderung.
- [x] Acht kräftige Hauptlichtfarben beibehalten, große Grundflächen neutraler/rauchiger und Gegenlicht dosierter. Markendarstellungen ohne zusätzliche Kachel-/Glührahmen; ausgewählte Hero-Lichtmischung auf beiden Plattformen gleich reduziert.
- [x] KI-/Agent-Hub übernimmt einen durchgehenden Intelligenzraum; eingebettete Ansichten malen keine eigene deckende Raumplatte. Zusätzlicher Außenrahmen der Modusleiste und äußere KI-Eingabeplatte entfernt; Eingabefelder und Steuerelemente bleiben. Prompt-Köpfe mit transparentem Skydown-Original ohne Kreis-Crop/Glühkarte.
- [x] iOS-Debug-Build für generisches iOS-Gerät, Android-Debug-Kotlin-Kompilierung, `detektAll` und gesamter statischer Check erfolgreich; `git diff --check` sauber. Protokolle: `refined-light-ios.log`, `refined-light-android-final.log`, `refined-light-static-final.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`. Bekannter iOS-DVT-Platzhalterhinweis bleibt. Neuer Marken-/KI-Sourcevertrag im Gesamtcheck.
- [ ] Native Sichtprüfung der neuen Farbwirkung und eingebetteten Flächen in Hell/Dunkel, Großschrift und mit Tastatur bleibt offen. Keine Funktionstests, erneute Installation, Commit/Push oder Liveänderungen dieses Durchgangs. Die zuletzt auf Nash installierte Fassung enthält diese Änderungen noch nicht.

Details: [Farbe, Logo und KI-Flächen](refined-light-and-open-ai-2026-10-31.md).

## Nachträglicher Installationsauftrag — Nash, 31.10.2026

- [x] Aktuellen iOS-Debug-Stand erneut auf Yotta gebaut, Paketsignatur mit `codesign --verify --deep --strict` erfolgreich geprüft und `com.skydown.ios` (Build 10059) mit `devicectl` erfolgreich auf „iPhone von Yang D. Nash“ installiert.
- [x] Keine vorherige Deinstallation, kein bewusster Datenreset, kein automatischer Appstart, kein Commit/Push und keine Server-/Storeänderung. Bedien- und visuelle Abnahme bleiben beim Betreiber; Android nicht installiert.
- Protokolle: `workspace-editors-nash-install-build.log` und `workspace-editors-nash-install.json` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`. Dieser nachträgliche Auftrag ergänzt die zuvor nur lokalen UI-Durchgänge.

## Weitere Screens und Admin-Editoren — lokal 31.10.2026

- [x] SDK-freie native `SkydownWorkspaceHeader`-Familie für Katalog, Kategorien, Piece/Preise, Bestellbearbeitung, Chat-Moderation sowie lesende Abo-/Projektbenachrichtigungsprüfung eingebunden. Kompakter Kontext statt zusätzlicher großer Hero-Flächen; Android-Katalog-Doppeltitel entfernt, iOS-Kategorieneuanlage ausdrücklich gekennzeichnet.
- [x] Einstellungen und Mitteilungseinstieg beider Clients ausdrücklich an Verwaltungslicht gebunden; Android-Ownerbühne und Android-Reviewhintergrund folgen demselben Raum.
- [x] Song-/Format-/Kategorieauswahl in beiden Videoeditoren mit gemeinsamer Auswahlfeld-Familie, großzügiger Geometrie, Umbruch und sichtbarem aktuellem Wert. Unbekannte Referenzen bleiben sichtbar, vorhandene Songzuordnung auch ohne frische Vorschläge erreichbar. Android-Songunlink erhält Titel-/Artist-Entwurf wie iOS; Hinweis in beiden Clients. Flüchtige Android-Menüs schließen bei Wert-/Verfügbarkeitswechsel.
- [x] Abschließende Android-Debug-Kotlin-Kompilierung und `detektAll`, iOS-Debug-Build für generisches iOS-Gerät sowie gesamte statische Prüfung erfolgreich; `git diff --check` sauber. Protokolle: `workspace-editors-{android,ios,static}-complete.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`. Bekannter iOS-DVT-Platzhalterhinweis bleibt. Neuer Editor-Sourcevertrag im Gesamtcheck; keine Funktionstests ausgeführt.
- [ ] Offen: reale Bedien-/Darstellungsabnahme (Hell/Dunkel, Großschrift, Tastatur, Querformat, Menü/Fokus/Screenreader), weitere spezialisierte Rollen-/Runtime-/Prompt-/Artisteditoren und vollständige funktionale Android-Katalog-/Finanzparität. Keine bestehende Sperre oder Berechtigungsgrenze durch den UI-Durchgang aufgehoben; keine Pixelparität behauptet.

Lokal auf `main`, ohne Commit/Push, Installation oder Liveänderungen. Details: [Screens, Auswahl und Abnahmegrenzen](workspace-editor-surfaces-2026-10-31.md).

## Skydown-Raumsystem und gemeinsame Einstiege — lokal 31.10.2026

- [x] Acht native Hell-/Dunkelwelten mit identischen Farb-, Geometrie- und 13 Lichttokenwerten. Chat und Profil erhalten eigene Räume; seitliche Rahmen-/Bodenlinien ergänzen die bestehende Tiefenarchitektur ohne dauerhafte Animation oder neue Netzwerkquelle.
- [x] Gemeinsame Hero-Komponenten akzeptieren dekoratives Raumlicht. Kompakte Layouts behalten ein eingepasstes Logo ohne zusätzliche Kachel. Androids Titel, Beschreibung und Detailtext umbrechen statt stillschweigend zu kürzen; native Überschriftensemantik ergänzt.
- [x] Home-, Musik-, Film-, Shop- und Chateinstiege zugeordnet. Nutzer-Support einschließlich Anfrageformular folgt dem Gesprächsraum; Queue und zugewiesene Anfragen bleiben Verwaltung. Profilhintergrund auf beiden Plattformen eigenständig. Keine Änderung von Berechtigungen, Käufen oder Accountdaten.
- [x] Android-Debug-Kotlin-Kompilierung und `detektAll` erfolgreich (`world-experience-android-verified.log`); iOS-Debug-Build für generisches iOS-Gerät erfolgreich (`world-experience-ios-final.log`). iOS meldet weiterhin den bekannten DVT-Geräteplatzhalterhinweis; kein fehlerfreier Warnungsstand behauptet.
- [x] Gesamte statische Prüfung erfolgreich (`world-experience-static-verified.log`), darunter acht Paletten-/Geometrieverträge und 30 Kontrastpaare ausschließlich auf deckenden Basisflächen. `git diff --check` sauber. Keine Funktionstests, Installation, Commit/Push oder Liveänderungen dieses Durchgangs.
- [ ] Offen: native Screens im tatsächlichen Layout vergleichen, Hell/Dunkel/Großschrift/Tastatur/Querformat und Kontrast über Fotos prüfen; Android-Kontrast-/Transparenzparität, spezialisierte Editorflächen und Leistungs-/Energieabnahme. Keine vollständige App- oder Pixelparität behauptet.

Details: [Raumsystem und Abnahmegrenzen](skydown-room-system-2026-10-31.md).

## Parallele Claims/Legacy-Fence — weiterer lokaler Schritt 31.10.2026

- [x] Managed- und Legacy-Rollenwriter verwenden dieselbe private transaktionale Sperre je Zielkonto. Eine laufende identische Anfrage dispatcht keine zweite Claimsmutation. Abschluss und Fehlerbehandlung pruefen Auftrag und eindeutigen Versuch.
- [x] Bestaetigte Authantwort mit fehlgeschlagenem Profilabschluss wird als `confirmed` gespeichert: identische Recovery beendet nur die Firestorestufe, ohne Claims erneut zu senden. Gilt auch im Legacy-Pfad.
- [x] Unbekannter Providerausgang/Prozessabbruch bleibt geschlossen (`uncertain` bzw. `running`). Keine TTL-Uebernahme und kein blindes Retry. Sicherer manueller Diagnose-/Freigabeflow bleibt offen; das ist eine bewusste Verfuegbarkeitsgrenze.
- [x] Erfolgreicher Legacy-Profilabschluss setzt erstmals verwaltete Revision/Syncstatus. Folgende Rollenmutationen muessen den neuen revisionierten Befehl verwenden; kein unversioniertes Ueberschreiben eines frischen Legacyabschlusses.
- [x] Legacyreservierung setzt schon `pending`; ein vorheriger Admin verliert im Zwischenraum seine kanonische Adminfreigabe. Gezielt mit altem Admin-Token und bisherigem Adminprofil getestet.
- [x] 65 ausgewaehlte Node-Tests und 8 Firestore-Emulatorfaelle bestanden. Beide Plattformbuilds, Detekt, statische/Syntax-/Whitespacepruefung erfolgreich. Keine Installation, kein Commit/Push, keine Liveaenderung.
- [ ] Noch offen: sichere Ownerdiagnose fuer unbekannte/abgestuerzte Provideroperationen, alte ungesperrte laufende Revisionen beim Rollout, weitere privilegierte Writepfade und Providerereignisordnung. Keine verteilte Auth-/Firestore-Atomaritaet behauptet.

Details: `managed-user-atomic-write-2026-10-31.md`, Abschnitt „Dauerhafte Projektionssperre“.

## Legacy-/Abo-Read-check-write — weiterer lokaler Schritt 31.10.2026

- [x] Verwaltete bezahlte Kontingente lesen `users/{uid}/entitlements/ai` innerhalb der Profiltransaktion: aktiver/trialender passender Plan mit bekanntem zukuenftigen Periodenende. Alte Profil-Abofelder sind keine Freigabequelle mehr.
- [x] Abschluss prueft Operator-/Ziellebenszyklus, Rollenauftrag, Rolle und Revision erneut. Bei inzwischen beendetem Abo werden Free-Kontingente begrenzt statt Paid-Erfolg bestaetigt; Rolle wird abgeschlossen, ohne ein dauerhaft blockiertes Pending-Abo zu erzeugen. Abodokumente/Zahlungen werden nicht veraendert.
- [x] Legacy-Rollensync prueft ebenfalls die kanonische Aboquelle in seiner Transaktion. Bestaetigte Paidkontingente bleiben auch bei normalen Nutzern erhalten; veraltete aktive Profilfelder bewahren kein Studio-Kontingent.
- [x] iOS unterscheidet den Sonderfall „Rolle synchronisiert, Abo beendet, Free begrenzt“ in der Fehlermeldung. Android behaelt die Serverfehlermeldung. Kein Gesamterfolg bei veraendertem Abo.
- [x] 61 ausgewaehlte Node-Tests, 7 Firestore-Emulatorfaelle und iOS-Debugbuild erfolgreich. Syntax, statischer Gesamtlauf und Whitespacepruefung erfolgreich. Kein Android-Quellcode geaendert/neu kompiliert.
- [ ] Weiter offen: konkurrierende identische Claimsprojektionen/Provider-Timeouts, weitere privilegierte Schreibtransaktionen, Providerereignisreihenfolge und vollstaendige SDK-/Mehrgeraeteabnahme. Auth/Firestore bleiben nicht gemeinsam atomar.

Details/Pruefgrenzen: `managed-user-atomic-write-2026-10-31.md`. Ausschliesslich lokal auf Yotta/main; kein Commit/Push, keine Installation, kein Cloud-/Store-Rollout.

## Kanonische Backendfreigaben und Rules-Budget — weiterer lokaler Schritt 31.10.2026

- [x] Gemeinsame Backend-Admin-/Staff-/Ownergates verwenden fokussierte kanonische Rollenpolicy statt altem Token allein. Pending/unklare Projektion, fehlendes Profil und zurueckgenommene Rolle gewaehren keinen Adminzugriff. Lesefehler fallen nicht auf Claims zurueck.
- [x] Ownerwiederherstellung setzt feste E-Mail plus `email_verified=true` voraus. Diese bewusste Verschaerfung vor spaeterem Rollout am echten Ownerprovider pruefen; jetzt keine Livepruefung.
- [x] KI-Burstprivilegien, Ownerdiagnose, Agent-Ownerflow und Uploadslots ebenfalls verdrahtet. Kein globaler Rollencache; fuer Nichtowner kann ein Profilread pro Pruefung hinzukommen. Kein neuer Hintergrundjob/Modellaufruf oder Eurodeckel.
- [x] Rules trennen eigene Profilupdates von fremden Staffupdates eindeutig statt beide Alternativen auszuwerten. Fuenf Emulatorfaelle bestehen jetzt ohne den bisherigen 1000-Ausdruecke-Hinweis; normale Profile/Consent und Manipulationsablehnung sind abgedeckt.
- [x] 56 ausgewaehlte Node-Tests (inklusive Security-Verdrahtung/Untertests) sowie fuenf Rules-/Transaktions-Emulatorfaelle bestanden. Statischer Gesamtlauf, JS-Syntax und Whitespacepruefung erfolgreich. Keine nativen Quellcodeaenderungen in diesem Schritt.
- [ ] Noch keine globale Berechtigungsabnahme: read-check-write-Fenster, weitere direkte Profilauswertungen, Lifecycle-/Tokenwiderruf und alle Legacy-Serverpfade separat pruefen. Kein Deployment/Push/Installation/Commit.

## Atomarer Rollen-/Kontingentwrite — 31.10.2026, nur lokal

- [x] Beide Clients nutzen einen Serverbefehl statt Rollen-Callable plus direktem Profilwrite; kein unsicherer Legacyfallback. Zielantwort, Revision und Sitzung werden geprueft.
- [x] Rolle, Quoten/Limits und Katalogrechte in einer Firestoretransaktion mit Lifecyclepruefung und Revisionsschutz. Deterministischer identischer Auftrag ist wiederaufnehmbar, andere Pendingauftraege gesperrt.
- [x] Claims sind getrennte Projektion mit `pending`/`synced`, kein falscher Gesamterfolg bei Projektionsfehler. Owner sieht Status und kann identisch abschliessen, ohne Werte erneut zu aendern.
- [x] Rules schuetzen Betriebsmarker/verwaltete Rollenfelder und verweigern Pending-Adminrechte im Firestorepfad. Eigene Profil-/Consentupdates getestet. Legacy-Rollensync kann verwaltete Quoten nicht zuruecksetzen.
- [x] 21 gezielte Node-Tests, 5 echte Firestore-Emulatorfaelle, 5 Android-Kontexttests und nativer Swift-Storespeichertest bestanden. Beide Builds, Detekt und statische Pruefungen erfolgreich.
- [ ] Auth/Firestore sind nicht gemeinsam atomar. Weitere privilegierte Callables, Claims-/Tokenwiderruf und sonstige Admin-SDK-Schreibpfade separat auditieren.
- [x] Der damalige Budgethinweis im gezielten Manipulationsfall ist im folgenden Schritt durch eindeutige Self-/Staffzweige behoben. Globale Rules-Budget-/Regressionabnahme ist damit nicht pauschal abgeschlossen.
- [ ] Neue Funktion und Rules nicht veroeffentlicht; koordinierter Server-/Clientrollout und echte SDK-/Mehrgeraete-/Storeabnahme bleiben separate Schritte. Keine Installation, kein Commit/Push, keine Liveaenderung.

Vollstaendiger Vertrag und Grenzen: `managed-user-atomic-write-2026-10-31.md`.

## Rollen- und Abo-Ownereditoren — lokaler Folgeschritt 31.10.2026

- [x] Rollenverwaltung beider Plattformen: Listenergeneration/Sitzungslease, veraltete Listen-/Speicherantworten verwerfen, Zielkonto der Serverantwort pruefen und Sitzung zwischen Rollen-Callable und separatem Profil-/Quotenwrite erneut pruefen.
- [x] iOS-Rollenstore und Membership-Command-Center-Singleton bei Ownerkontextwechsel leeren. Dashboard-/Timeline-/Hygieneantworten an Ausgangskontext binden; Membershipentwuerfe auf Revision zuruecksetzen.
- [x] Android-Membership-Callables auf Sitzung und aktuellen Ownerstatus pruefen, ein Dispatch ohne automatischen Mutationsretry. Dashboard-Gesamtabfrage gegen gemischte Sitzungen sichern; KPI-/Experiment-/Hygieneentwuerfe bei Kontextwechsel zuruecksetzen.
- [x] Zahlungsreview und Projekt-Outbox: iOS-Readergeneration plus Ownerrevision; Android-UIinstanz nach kanonischer Epoch neu erzeugen und Antwortlease pruefen.
- [x] Android-Debugkompilation, Detekt, statischer Gesamtlauf und Whitespacepruefung erfolgreich. iOS-Debugbuild ebenfalls erfolgreich; bekannter DVTiPhonePlaceholder-Hinweis bleibt.
- [x] Nach expliziter Freigabe: fuenf neue Androidtests an der echten Owner-Kontextgrenze und nativer Swift-Lauf an echten Rollen-/Membershipstores bestanden. Speicheradapter ausschliesslich, keine echten Konten/Server. iOS-/Androidkompilation, Detekt und statische Pruefungen erneut erfolgreich. Kein vollstaendiger SDK-/Sicherheitsnachweis.
- [x] Die damalige zweistufige Clientfolge wurde durch den oben dokumentierten atomaren Profilbefehl ersetzt. Auth-Claims bleiben nachgelagert; Kauf-/Restore-/Entitlement- und Governance-Paritaet ist damit nicht abgeschlossen.

Kein echter Rollen-/Abo-/Provideraufruf, keine Installation, kein Commit/Push und keine Liveaenderung. Pruefprotokolle auf Yotta: `IDE/CI-2026-10-31/roles-subscriptions-*`.

## Katalog-, Preis- und Abwicklungseditoren — weiterer lokaler Schritt 31.10.2026

- [x] Android-Katalogpflege, Preisgateway und manuelle Abwicklung an die beim Oeffnen erfasste kanonische SessionLease gebunden. Schnelles A → B → A bleibt ungueltig, auch wenn StateFlow Zwischenwerte zusammenfasst; aktuelle Ownerberechtigung bleibt erforderlich.
- [x] iOS-Katalog-/Finanzstore und manuelle Abwicklung an lokale Ownerrevision gebunden. AuthManager invalidiert sie bei Konto-/E-Mail-/Rollen-/Adminstatuswechsel; keine zusaetzlichen Firestoreabfragen. Alte Antworten duerfen keine privaten Daten zurueckbringen.
- [x] Serverseitige permission-denied/unauthenticated-Antworten entziehen dem betroffenen Editor lokal den Zugriff. iOS-Kataloglisteners senden dafuer ein eigenes Ereignis; private Kosten, Finanzdaten, Auswahl und Exportentwurf werden entfernt. Gewoehnliche Verbindungsfehler sind kein Rollenentzug.
- [x] Abwicklungsentwurf, Historie, Benachrichtigungsstatus und Busyflags werden bei Invalidierung geleert; lokale Bestaetigungen geschlossen. Es wird keine Bestellung/Produktion storniert oder neu ausgeloest.
- [x] Androidkompilation/Detekt und 28 gezielte Tests bestanden: bestehende Preisrepositorytests 23, Profil-/Owner-Sitzungstests 5. Neuer nativer Swift-Test fuer den echten Ownerrevision-/Observermechanismus bestanden. Kein vollstaendiger SDK-/Editor-Integrationstest.
- [x] Abschliessender iOS-Debugbuild erfolgreich; statischer Gesamtlauf und Whitespacecheck erfolgreich. Bekannter DVTiPhonePlaceholder-Hinweis bleibt.
- [ ] Uebrige Governance-, Rollen-, Abo- und sonstige Ownereditoren sowie vollstaendige Finanz-/Plattformparitaet nicht pauschal abgeschlossen. Serverseitige Rollen-/CAS-Pruefung bleibt final; abgesendete Writes koennen trotz lokalem Verwerfen bereits bestaetigt sein.

Details: `skydown-six-reference-flows-2026-10-31.md`, „Katalog-/Finanzeditoren“. Lokal auf main; kein Commit/Push, keine Installation/Liveaenderung.

## Ownereditoren, Profil und Checkout — 31.10.2026, lokaler Folgeschritt

- [x] Chatmoderation und Chat-Betriebseditor auf beiden Plattformen: private Listen, Auswahl, Cursor, Betriebsdaten und Bestaetigungsentwuerfe bei erkanntem Sitzungs-/Zugriffswechsel entfernen; alte Antworten duerfen neue Requests nicht beenden oder Erfolg melden.
- [x] Android-Sitzungslease auch bei Rollen-/Adminstatuswechsel invalidieren. iOS-Ownerdienste: Authwechsel und serverseitige Zugriffsverweigerung an gebundene Stores weitergeben. Serverautorisierung bleibt zwingend.
- [x] iOS-Profilbeobachtung ueber SDK-freies Protokoll angebunden; echte ViewModel-Zustandslogik mit Speicheradaptern getestet, keine produktiven Uploads/Loeschungen.
- [x] Echten iOS-Checkout-Resumestore und produktiven Codec lokal pruefen. Fremde/defekte/uebergrosse Eintraege und ungueltige Mengen ablehnen. Bestaetigte Zahlung bei lokalem Speicherfehler korrekt benennen und zweiten Checkout sperren.
- [x] 15 gezielte Androidtests (Ownereditoren 2, Profil/Owner 5, Checkout 8), Androidkompilation und Detekt erfolgreich. Native Swift-Speichertests fuer Ownerstores, Profil und Checkout erfolgreich.
- [ ] Nicht pauschal abgeschlossen: alle sonstigen Owner-/Finanzeditoren, echte SDK-Auth-/Berechtigungsereignisse, OS-Picker, Keychainfehler am Geraet, Provider-/Prozessrueckkehr und plattformuebergreifende visuelle Abnahme.

Details und reproduzierbare Speicher-Testanweisung: `docs/skydown-six-reference-flows-2026-10-31.md`, Abschnitt „Ownereditoren und native Speicherpruefung“. Keine Installation, kein Push, keine Liveaenderung.

## Profil- und Owner-Briefing-Sitzung — 31.10.2026, lokal

- [x] Profilentwuerfe bei gleichem Konto erhalten, bei Sitzungswechsel alte Form-/Busy-/Ergebnisdaten entfernen. Native Galerie-/Aktionsergebnisse und Bildauswahl an Generation binden; fremde Galerieauswahl nicht loeschen.
- [x] Android-SessionLease auch fuer zusammengefasste A → B → A-Wechsel; spaete Profil-/Refreshantworten duerfen die globale Sitzung nicht ersetzen. Fehlgeschlagener Refresh ist kein Logout. iOS AuthManager-/Profilabschluesse ebenfalls sitzungsgebunden.
- [x] Android-Owner-Briefing mit Session-/Owner-/Requesttokenpruefung. Vorhandenen iOS-Briefing-Store mit verzoegerten Antworten geprueft.
- [x] Vier gezielte Android-State-/Leasetests und Swift-Owner-Storepruefungen bestanden; beide Builds, Detekt und statischer Qualitaetslauf gruen. Keine vollstaendige SDK-Profilabnahme damit behauptet.
- [ ] Profil-/Auth-Infrastrukturtests, Betriebssystempicker, uebrige Ownereditoren und native Checkout-Persistenz/Provider-Rueckkehr weiterhin offen. [Nachweise und Grenzen](skydown-six-reference-flows-2026-10-31.md). Keine Installation, Commit/Push oder Liveaenderung.

## KI-/Support-Reset und Checkout-Abschluss — 31.10.2026, lokal

- [x] KI und Agent leeren private Eingabe-/Usage-/Diagnostikdaten beim Identitaetswechsel. Agent-Anhaenge, lokale Bildspeicherentwuerfe, ausgewaehlte Notizen und Dialoge gebunden; spaete Dateiauswahl verworfen. Workflow-Ausloesefreigabe zurueckgesetzt, keine Workflowausfuehrung.
- [x] Supportstores/-ViewModel mit Authreset und Generationsschutz versehen; private Ticket-/Nachrichten-/Retry-/UI-Zustaende bereinigen, alte Antworten/Ladeabschluesse verwerfen. Normale Navigation bleibt von Authreset getrennt.
- [x] Drei reine Android-KI-State-Tests, zwei echte Support-ViewModel-Tests und Swift-Tests beider Supportstores bestanden. Mit bisherigen Chat-/Checkoutregressionen 18 Androidtests gruen. Beide Builds/Detekt und statische Qualitaetspruefungen bestanden.
- [x] Sechs neue lokale Tests des echten Checkout-Anfrageabschlusses bestanden; betroffene Chat-/Supportregressionen nach Testadaptererweiterung erneut gruen (27 Backendtests). Keine echten Transaktionsrennen damit bewiesen.
- [ ] Sichere native Checkout-Persistenz/Provider-/Prozessrueckkehr, echte Authzustellung, vollstaendige KI-ViewModels und uebrige Owner-/Profilmodelle bleiben offen. [Details](skydown-six-reference-flows-2026-10-31.md). Keine Installation, Commit/Push oder Liveaenderung.

## Wiederverwendete Chatmodelle und Checkout-Rueckkehrtests — 31.10.2026, lokal

- [x] Authkontowechsel loescht privaten Chatstate auf beiden Plattformen, normale Navigation nicht. Alte suspendierte Antworten sowie alte Busy-/Sending-Abschluesse duerfen die neue Sitzung nicht veraendern.
- [x] Private UI-Felder/Dialoge und Conversation-Navigation bei Kontorevision zuruecksetzen; Notification-Ziel nicht erneut oeffnen. Native Verdrahtung vorhanden, visuelle Geraeteabnahme nicht behauptet.
- [x] Android-Checkoutparser auf strengere iOS-Pruefung angeglichen und SDK-frei getestet. Echter Swift-Rueckkehrstore plus Kontextkorrelationen geprueft; 14 lokale gemeinsame Merch-Backendtests bestanden.
- [x] 16 gezielte Androidtests sowie erweiterte Swift-Chatstoretests bestanden. Beide Builds, Detekt, kompletter statischer Qualitaetslauf und Whitespacepruefung bestanden; bekannte generische iOS-Warnung bleibt.
- [ ] Vollstaendiger nativer Checkout-/sicherer Speicher-/Providerprozess und andere private Featuremodelle weiterhin separat pruefen. [Details und Nachweise](skydown-six-reference-flows-2026-10-31.md). Keine Installation, Commit/Push oder Liveaenderung.

## Abbruchtests und A → B → A — 31.10.2026, lokal

- [x] Echter Android-Checkout-Pruefpfad verwendet testbaren Busy-/Cancellation-Lifecycle mit vorhandener Kontolease. Fuenf gezielte Coroutine-Tests bestanden; alte A-Operation darf neue A-Sitzung nicht entsperren.
- [x] Swift-/Kotlin-Chat-Sitzungsgeneration eingefuehrt und in beiden Callableadaptern geprueft. UID allein reicht nach beobachtetem A → B → A nicht mehr. Erfolgs- und Fehlerantworten alter Sitzungen werden verworfen.
- [x] Drei Android-Sitzungstests und zwei Tests am echten Chat-ViewModel bestanden. Swift-Epochmatrix und Reconnect-Speicheradaptertest bestanden. Beide Builds, Detekt und statische Qualitaetspruefungen gruen. Testabhaengigkeit nur lokal/JVM, kein neuer Laufzeitdienst.
- [ ] Echte Firebase-Authreihenfolge, vollstaendiger CartViewModel mit Infrastruktur sowie private UI-Bereinigung wiederverwendeter ViewModels bleiben offen; keine End-to-End-Abnahme behauptet. [Belege und Grenzen](skydown-six-reference-flows-2026-10-31.md). Keine Installation, Commit/Push oder Liveaenderung.

## Checkout-Abbruch, Reconnect und Kontobindung — 31.10.2026, lokal

- [x] Android-Recovery nach Coroutine-Abbruch freigeben, ausschliesslich fuer die aktuelle Kontolease; Statuspruefung/Anfrageabschluss nicht parallel zum Checkout-Start. UI-Sperren angeglichen.
- [x] Beide Chatclients invalidieren Listenergeneration bei Livefehler; iOS behandelt auch synchronen Registrierungsfehler. Alte Callbackdaten koennen keine beendete Verbindung reaktivieren, Entwuerfe bleiben erhalten.
- [x] Erneut freigegebene lokale Pruefungen: Reconnect-Szenarien am echten Swift-Chatstore mit Speicheradaptern und 15 echte Checkout-Rueckkehrkontextpruefungen bestanden. Beide Builds/Detekt, statische Checks und Whitespacepruefung bestanden.
- [ ] Android-ViewModel-Cancellationtests, A → B → A-Wechsel, erneuter Login desselben Kontos und echte Provider-/Prozessrueckkehr bleiben offen. Details im [Ablaufbericht](skydown-six-reference-flows-2026-10-31.md). Keine Installation, Commit/Push oder Liveaenderung.

## KI-Ablehnungen und Chat-Verbindungszustand — 31.10.2026, lokal

- [x] Text-/Visual-Entwurf auch bei fachlicher Bot-Ablehnung ohne Exception wiederherstellen, falls kein neuerer Text existiert; native identische Phasenregel. Keine automatische Wiederholung, keine Budgetaenderung.
- [x] Chat-Leerzustand unterscheidet Verbindungsaufbau und Livefehler vom echten leeren Verlauf auf beiden Plattformen. Datenschutzbedingtes Verwerfen bei Listenerfehlern nicht gelockert.
- [x] Vier gezielte Kotlin-Tests und Swift-Matrix aller elf Botphasen samt Entwurfsvarianten bestanden; Androidkompilation/Detekt und kompletter statischer Qualitaetslauf bestanden. Details und Werkzeughinweise im Ablaufbericht.
- [x] Abschliessender iOS-Debugbuild und Whitespacepruefung bestanden; bekannter generischer iOS-Platzhalterhinweis bleibt.
- [ ] Reale Verbindungsunterbrechung, Kontowechsel und native Gesten weiterhin nicht vollstaendig abgenommen. Keine Installation, kein Commit/Push, keine Liveaenderung.

## Sechs konkrete Rueckwege und Fehlerpfade — 31.10.2026, lokal

- [x] Quellenpfade auf beiden Plattformen nachverfolgt und Befunde pro Referenzablauf dokumentiert: [Uebergangspruefung und offene Abnahmen](skydown-six-reference-flows-2026-10-31.md).
- [x] Produkt-Rueckkehr ohne iOS-Auswahlreset; entfallene Farbe/Groesse nicht stillschweigend ersetzen; sichtbare Galerie-URL erhalten. Musikzeilen auf Android identitaetsgebunden; iOS-Erstvideoaktion stoppt andere Medien.
- [x] Kontaktanfrage waehrend Schreiben nicht veraendern/schliessen; bestaetigtes Schreiben von fehlgeschlagenem Listenrefresh getrennt. Bestehende Nachrichten-Retry-IDs nicht geaendert.
- [x] KI-Welcome schuetzt Entwuerfe, Fehlanfrage laesst Eingabe offen und stellt leeren Prompt nach kontextgepruefter Ausnahme wieder her; Busy-Sessionwechsel auf Android gesperrt. Keine automatische Neuanfrage.
- [x] Erneut ausdruecklich freigegebene lokale Pruefungen: 29 gezielte Androidtests, Swift-Botphasen/Queue sowie 12 In-Memory-Chat-Backendtests. Veraltete Artist-Testerwartung sachlich korrigiert, kein Kuenstler entfernt.
- [x] Abschliessender iOS-Debugbuild, Android-Debugkompilation/Detekt und kompletter statischer Qualitaetslauf bestanden. Bekannter iOS-Platzhalterhinweis bleibt. Lokal auf `main`, ohne Commit/Push.
- [ ] Vollstaendige funktionale/visuelle Abnahme bleibt offen; besonders echte Checkout-Rueckkehr, Offline/Reconnect/Kontowechsel, Prozessende und alle weiteren Admineditoren. Keine Installation, Git-Push, Cloud- oder Storeaenderung.

## Gemeinsame Zustandswechsel begonnen — 31.10.2026, lokal

- [x] iOS-Debugbuild, Android-Debugkompilation/Detekt (14 Aufgaben, 12 Sekunden), kompletter lokaler statischer Qualitaetslauf und Whitespacepruefung bestanden. Keine funktionalen Tests. Protokolle auf SSD unter `IDE/CI-2026-10-31/flow-states-{ios,android,static}.log`; bekannte generische iOS-Geraeteplatzhalterwarnung kein Funktionsnachweis.
- [x] Bestehende native Statuskarten mit endlichen Text-/Groessenwechseln versehen, Reduced-Motion ueber vorhandene Tokens beruecksichtigt. Android-Aktionen ausserhalb der animierten Textgruppe, keine kopierten Wiederholungsziele. Bestehende Lade-/Retry-Freigaben unveraendert.
- [x] KI-/Agent-Ergebnis auf beiden Plattformen neutral statt pauschal gruen: eine fertige Antwort ist kein Beleg fuer gespeicherte Aufgaben, Zahlungen oder ausgefuehrte Werkzeuge. Keine Zustandsmaschine oder Ausfuehrungslogik veraendert.
- [ ] Dieser gemeinsame Baustein schliesst nicht die sechs Ablaeufe ab. Screenbezogene Rueckwege, Auswahl-/Entwurferhalt, Medienfehler, Checkout-Rueckkehr und Ownerkonflikte weiterhin konkret durchgehen und funktional/visuell abnehmen. Keine Installation, Push oder Liveaenderung.

## Skydown-Referenzablaeufe begonnen — 31.10.2026, lokal

- [x] Sechs bereichsuebergreifende Ablaeufe mit gemeinsamen Gestaltungs- und Abnahmekriterien konkretisiert; mehrere Vorbilder nach Aufgabe kombinieren, nicht eine App kopieren. Bestehende native Home-Horizontflaeche mit Hero-Typografie und gerichteter raeumlicher Farbebene aufgewertet; keine neuen Medien, Daueranimationen oder fachlichen Aktionen.
- [ ] Weitere Screen-/Uebergangsarbeit fuer alle sechs Sequenzen und gerenderte Plattformabnahme bleiben offen. Keine Behauptung einer abgeschlossenen Gesamtmodernisierung. Keine Installation, Push oder Liveaenderung. [Ablaufvertrag und Umfang](skydown-six-reference-flows-2026-10-31.md).

## Bot-Sprache und Default-Vertrag praezisiert — 31.10.2026, lokal

- [x] Gemeinsame Qualitaetsregeln fuer alle vier Bot-Defaults: konkrete statt aufgeblasene Sprache, Aufgabentiefe statt starrem Bericht, unterschiedliche ausformulierte Kreativoptionen und ruhige Hilfe-/Kauf-/Kontokommunikation. Teilbare Texte eigenstaendig und ohne interne/private Angaben.
- [x] Statischer Default-Vertrag im lokalen Qualitaetslauf ergaenzt; prueft die Verdrahtung, nicht Modellverhalten oder Sicherheit. Keine Modellaufrufe, Testsuiten, Installation, Push oder Liveaenderung.
- [ ] Inventur zeigt weiterhin globale gespeicherte Overrides in `resolveAiPromptSettings` und persoenliche Agent-Ergaenzungen in `buildEffectiveAgentSystemInstruction`. Diese koennen Defaults ersetzen/ergaenzen; ihre konfliktarme Migration und Modell-Evaluation sind noch offen. Sie wurden weder live gelesen noch veraendert. Promptregeln sind keine technische Berechtigungs- oder Kostensperre.

## Bot-Defaultprompts nachgeschaerft — 31.10.2026, lokal

- [x] Text-, Visual-, FAQ- und Agent-Defaults um gemeinsame SDK-freie Marken-/Verlaesslichkeitsregeln unter `functions/src/help/bot-prompt-policy.js` ergaenzt. Kreative Mystik von Fakten getrennt; keine erfundenen Personen-/Werkzuordnungen, Kennzahlen, Zugriffe oder Aktionsbestaetigungen. Rollen-/Kostenlimits und private Ownerdaten ausdruecklich geschuetzt; einfache Antworten nicht zum Pflichtbericht aufblasen.
- [x] FAQ/Agent unterscheiden Zahlung, Bearbeitung und Versand sowie manuelle POD-Abwicklung und angefragten statt zugesagten Live-Support. Syntax und Whitespace geprueft. Keine Modellaufrufe, funktionalen Tests, Installation, Push oder Livekonfiguration geaendert.
- [ ] Dies sind lokale Defaults, keine umfassende Promptmigration: gespeicherte globale/persoenliche Overrides und weitere eingebettete Workflowprompts sind separat zu inventarisieren. Kein Nachweis durch Modellevaluation; Prompttext allein ersetzt keine serverseitige Berechtigungs-/Kostenkontrolle. Vor Rollout reale Antwortqualitaet und Konflikte mit gespeicherten Einstellungen pruefen.

## Android-Kategorien und öffentliche/private Preisverwaltung — 31.10.2026, lokal

- [x] Bestehende Kategorie-Grundpflege um Slug-Vorschau, Mediathekbild/Uploadzuordnung, vollflächigen Marken-Editor und expliziten bestätigten Speicherabschluss erweitert. Keine Erfolgsableitung aus bloßem Busy-Ende. Bisherige Ausblenden-/Löschsperre sichtbarer Kategorien aus Referenzschutzgründen beibehalten.
- [x] Separater Owner-Preiseditor für Grund-/Varianten-Bruttopreise, optionale Basis-/Varianten-Stückkosten und Mindestdeckungsbeitrag; bestätigtes Übernehmen des Grundpreises nur im Entwurf und nur bei gleicher Währung. Exakte Centvalidierung, unbekannt nicht null, keine automatische Verkaufsfreigabe. Private Kosten in `merchandiseCosts`, öffentliche Preise in `merchandise`; atomarer CAS gegen beide Dokumente und aktuellen Kategoriezugriff. Bestand/Orders/Zahlung/Preisplan bleiben unberührt, bekannte öffentliche Legacykosten werden privat gesichert und entfernt.
- [x] SDK-freie Verträge/Mutation/Repository und account-/generationsgebundener ViewModel mit separatem Firebasegateway. 23 freigegebene Kotlin/JVM-Tests und 8 lokale Firestore-Emulator-Tests bestanden. Android-Debugkompilation/Detekt (Hauptlauf 36 Aufgaben, 14 Sekunden), statischer Qualitätslauf samt Preis-Schichtvertrag und Whitespaceprüfung bestanden. Keine echte Nachricht, Zahlung, Upload, Installation, Commit/Push, Rules-/Store-/Cloudänderung. iOS-Quellen unverändert.
- [ ] Vollständiger Kalkulationsassistent/Finanz-/Währungs-/Veröffentlichungs-CRUD und sicheres Kategorie-Ausblenden/Löschen noch offen; Geräte-/Android-SDK-/Upload-/Claim-/visuelle 1:1-Abnahme nicht durchgeführt. [Bedienung, Schichten, Testgrenzen und Kosten](android-catalog-prices-2026-10-31.md).

## Support, Moderation und Katalogeditoren abgestimmt — 31.10.2026, lokal

- [x] Gemeinsame Support-Bühnen, Ticketkarten und Anfrageformulare; Android-Formular tastatur-/systemleistenbewusst. Lange Anliegen aufklappbar und in der Höhe begrenzt, Android-Kontext scrollt mit dem Verlauf. Native Chatblasen/Composer wiederverwendet; keine vorgetäuschte Echtzeit-/Push- oder Antwortzeitzusage.
- [x] Zuweisungsentwurf pro Ticket statt einer geteilten Konto-ID für alle Zeilen. Schließen auf beiden Plattformen erst nach Bestätigung. Tatsächliche Gesprächsziele und ursprüngliche Callbacks; Request-/Notiz-Zähler in UTF-16 abgestimmt. Keine Änderungen an Store-/Repository-/Serverautorität.
- [x] Moderation mit Verwaltungswelt und erklärtem Prüfablauf; gemeldete Ausschnitte und bestehende Bestätigungs-/Rollen-/Revisionsgrenzen erhalten. Katalog-/iOS-Piece-/Kategorieeditoren mit Markenbezug und sichtbaren Entwürfen. Videozuordnung mit gemeinsamer Feldfolge, deckender Fläche und reduziert bewegtem Aufklappen. Preis-, Steuer- und Freigabelogik unverändert.
- [x] Abschließender iOS-Debugbuild, Android-Debugkompilation/Detekt (14 Aufgaben, 10 Sekunden), kompletter statischer Qualitätslauf einschließlich Support-/Editor-Quellvertrag und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Commit/Push, echten Vorgänge oder Liveänderungen. Neuer Stand nur lokal auf Yotta.
- [ ] Androids vollständige Kategorie-/Preis-/Finanz-CRUD-Parität, weitere Admin-Spezialeditoren, Lokalisierung sowie gerenderte Plattform-/Tastatur-/Screenreader-/Fehler-/Konfliktabnahme offen. [Nutzer-, Owner- und Entwicklerdetails](support-admin-editor-experience-2026-10-31.md).

## Verwaltungs- und Servicewege zusammengeführt — 31.10.2026, lokal

- [x] Owner-Hub priorisiert den vorhandenen Agent-Einstieg mit gemeinsamem Markenkopf; nicht angebundene Kennzahlkarten sind eindeutig als unbekannt bezeichnet und optional aufklappbar. Roadmap als geplant markiert. Keine neue Kennzahl-/Billingabfrage oder Rollenänderung.
- [x] Bestellübersicht auf beiden Plattformen mit gemeinsamer Markenbühne und Shop-Lichtwelt; Zähler ausdrücklich auf geladene Bestellungen begrenzt, keine Zahlungsbestätigung. Android-Übersicht als kleines UI-Blatt extrahiert. Mitteilungsverlauf mit kompakter Überschrift bei vorhandenen Einträgen, optionalen Kategorie-Schaltern und sichtbarer Speichern-/Verwerfen-Rückmeldung auch im geschlossenen Zustand. Nicht geladene Versandfreigabe bleibt unbekannt.
- [x] Manuelle Abwicklung mit gemeinsamer Kontextkarte, eigener Status-/Tracking-Kundenvorschau und unterscheidbaren Speichern-/Neuladen-Aktionen. Android-System-/Tastaturabstände und Eingabeformen abgestimmt. Private Kosten/Lieferantenreferenzen nicht an die neue Kundenvorschau übergeben; bestehende Store-, Revisions-, Zahlungs- und Versandlogik unverändert.
- [x] Abschließender iOS-Debugbuild, Android-Debugkompilation/Detekt (14 Aufgaben, 17 Sekunden), kompletter lokaler statischer Qualitätslauf samt neuem Operations-Quellvertrag und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Commit/Push, echten Pushs, Käufe oder Cloud-/Storeänderungen. Neuer Stand ausschließlich lokal auf Yotta.
- [ ] Gerenderte Plattform-, Großschrift-, Tastatur-, Screenreader-, Fehler-/Konflikt- und Leistungsabnahme offen; nicht sämtliche Nischeneditoren oder vollständige 1:1-Parität abgeschlossen. [Nutzer-, Owner- und Entwicklerdetails](operations-experience-2026-10-31.md).

## Zusammenhängende Chat-, Profil- und Einstellungsflächen — 30.10.2026, lokal

- [x] Beide Plattformen mit gemeinsamer Chat-Einstiegsbühne (bei vorhandenen Gesprächen kompakt), aufklappbaren Hilfezielen und weicheren deckenden Composerflächen abgestimmt. Zeilen zeigen nur wirkliche Anfrage-/Blockier-/Entwurfszustände, keine erfundene Präsenz oder Lesebestätigung. Bestehende Live-, Entwurfs- und Sendepfade nicht verändert.
- [x] Profilaktionen aus der Identitätsfläche in eine beschriftete separate Leiste verlegt; Haupt-/Bild-/Entfernenaktionen unterschieden. Foto-Textplatten und Avatarfallback stabilisiert. Androids alte private Floating-Action-Komponente entfernt; Rollen und Speicher-/Uploadfreigaben bleiben maßgeblich. Gleiche Settings-Kopfkartenfamilie und deckende Bereichsauswahl; keine neuen Medien, SDKs, Dienste oder Dauerschleifen.
- [x] iOS-Debugbuild, Android-Debugkompilation/Detekt (14 Aufgaben, 15 Sekunden), lokale statische Qualitätsprüfung samt neuem Account-Quellvertrag und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Commit/Push oder Cloud-/Storeänderungen. Lokaler Stand neuer als Nash-Installation.
- [ ] Gerenderte Hell-/Dunkel-/Großschrift-/Foto-/Tastatur-/Screenreader- und Plattformabnahme offen; vollständige 1:1-Darstellung oder Funktionsparität nicht behauptet. [Nutzer-, Owner- und Entwicklerdetails samt Prüfgrenzen](account-chat-settings-experience-2026-10-30.md).

## Aktueller Erlebnis-Stand auf Nash installiert — 30.10.2026

- [x] Auf ausdrücklichen Wunsch den zuvor erfolgreich kompilierten aktuellen iOS-Stand nach bestandener strikter tiefer Signaturprüfung auf „iPhone von Yang D. Nash“ installiert. devicectl bestätigt `com.skydown.ios`, Exitcode 0. Enthält die nachgeschärften Farben, KI-/Agent-Composer mit Vorlagenschutz sowie Musik-/Shop-Editorialansichten. Protokoll: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/editorial-experience-nash-install.log`.
- [x] Keine vorherige Deinstallation, kein bewusster Datenreset oder automatischer Appstart. Kein Commit/Push, Storeupload oder Cloud-Rollout; Android nicht installiert. Frühere „nur lokal“-Notizen beschreiben den Zustand vor diesem Installationsauftrag.
- [ ] Visuelle/funktionale Betreiberabnahme bleibt offen.

## Bildstärkere Musik-/Shop-Bühnen — 30.10.2026, lokal

- [x] Ausgewählte Artist-Bühne auf iOS/Android mit gemeinsamer 38er-Markenschrift, mindestens 240 hohem Bildraum, klar hinterlegtem Fokuslabel und vorhandenem Cinema-Rahmen aufgewertet. Fotofallback, Kontrast-Scrim und bestehende Zielaktionen erhalten; kein Autoplay oder erfundener Wiedergabestatus.
- [x] Shop-Highlight und Empfehlungen zeigen vollständige Produktbilder statt beschnittener Prints. Deckende Inhaltsflächen und ausdrückliche Detailaktion „Piece ansehen“; keine Änderung an Preisen, Verfügbarkeit, Checkout oder Ownerfreigabe. Androids bisher rein textliche Empfehlungen haben nun echte Katalogbilder und Bild-Override-Parität; die fünfteilige Galerie bleibt lazy. Normale Bild-/Transferkosten beim späteren Anzeigen bleiben möglich.
- [x] Android-Kurationsansicht aus dem großen Shopscreen in eine fokussierte Präsentationskomponente extrahiert, neutraler Bildfallback separat. Bestehende öffentliche Katalogdaten und callbacks bleiben maßgeblich. Editorial-Quellvertrag und bestehende Größen-/Schichtgrenzen ergänzt.
- [x] iOS-Debugbuild, Android-Debugkompilation/Detekt (14 Aufgaben, 14 Sekunden), lokale statische Qualitätsprüfung und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Commit/Push, Cloud-/Storeänderung oder echten Bild-/Kauf-/Modellaufrufe durch den Agenten. Stand nur lokal auf Yotta, neuer als Nash-Installation.
- [ ] Reale Bild-/Großschrift-/Screenreader-/GPU-/Layout-/Plattformabnahme bleibt offen; keine vollständige 1:1-Darstellung oder Gesamtmodernisierung behauptet. [Gestaltungs- und Kostengrenzen](spatial-light-and-color-2026-10-30.md).

## Markante KI-/Agent-Eingaben und durchdachter Vorlagenfluss — 30.10.2026, lokal

- [x] Gemeinsame native Kopfleisten mit lokalem Original-Logo, gezieltem Licht, klarer Überschrift und 44-Punkt-Schließen auf iOS/Android ergänzt. Bestehende iOS-Chrome delegiert; beide Android-Composer teilen dieselbe Komponente. Keine neuen Assets, Dienste, Timer oder Frameworks. Header-/Aufklappdarstellung und lokale Ersetzungsdialoge bleiben in fokussierten SDK-freien UI-Dateien.
- [x] KI: Eingabe vor optionalen Einstellungen/Ideen; aktuelle Auswahl im geschlossenen Optionsbereich sichtbar. Agent: Modus-/Workflowkontrollen bleiben vor Eingabe sichtbar, Eingabe/Anhänge vor Inspiration und umfangreicher Social-Konfiguration. Deutlich gerundete Felder mit Fokusrahmen, stärker erkennbare breite Sendeaktionen und umbrechende Header statt gedrängter Einzeilen. Aufklappen startet nichts und respektiert reduzierte Bewegung.
- [x] Bestehende Entwürfe werden bei Vorlagenwahl in beiden Composern erst nach ausdrücklicher Bestätigung ersetzt. Leerer Entwurf übernimmt direkt; Abbrechen lässt den Text stehen. Vorlagenaktion ausdrücklich als Übernehmen/Entwurf beschriftet, nicht als unmittelbares Starten/Rendern. Busy-Zustände sperren Ersetzen und relevante Eingabe-/Optionsaktionen. Server-/Budget-/Provider-/Berechtigungs- und Sendepfade bleiben unverändert; keine echten Anfragen oder Workflows ausgelöst.
- [x] Abschließende iOS-Debugkompilation und Android-Debugkompilation/Detekt (14 Aufgaben, 17 Sekunden) erfolgreich. Alle lokalen statischen Qualitätsgrenzen einschließlich neuem Prompt-Quellvertrag sowie Whitespaceprüfung bestanden. Kein Funktionstest, keine Installation, kein Commit/Push, keine Cloud-/Storeänderung. Neuer Stand nur lokal auf Yotta.
- [ ] Geräte-/Tastatur-/Großschrift-/Screenreader-/Dialog-/Layout-/Leistungsabnahme und vollständige Übersetzung aller Sprachen offen. Nicht alle übrigen Screens oder jede Vorlagenaktion außerhalb der Composer sind hiermit fertig. [Nutzer-, Owner- und Entwicklerdetails](premium-composer-experience-2026-10-30.md).

## Sattere Markenfarben — 30.10.2026, lokal

- [x] Abschließende iOS-Debugkompilation, Android-Debugkompilation/Detekt (14 Aufgaben, 22 Sekunden), statische Qualitätsprüfung und Whitespaceprüfung bestanden. Keine funktionalen Tests.
- [x] Gemeinsame Primär-/Sekundär-/Messingakzente auf satteres Kobalt, Violett und Gold abgestimmt; dunkle Hintergrund-/Kontroll-/Kartenflächen tiefer gesetzt. Haupt-/Gegenlichtfarben der kreativen Welten stärker gesättigt, bestehende Lichtstärken nicht angehoben. Dadurch keine pauschale zusätzliche Weißwäsche; Text-, Status- und fachliche Zustände unverändert. Original-Logoassets nicht umgefärbt.
- [x] Plattform-Farbvertrag und 30 deckende Basis-Text-/Akzentkontraste ab 4,5:1 bestanden. Kein gerenderter Gesamt-Kontrastnachweis. Nur lokale Palettenänderung, keine Installation, kein Push, keine neuen Medien oder Cloudänderungen.
- [ ] Wirkung auf dem Gerät, Bildüberlagerungen, Farbsehschwächen und die gesamte visuelle Plattformgleichheit weiterhin abzunehmen. Build-/Guardprotokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/saturated-color-*.log`.

## Präzisierte KI-/Button-/Logoflächen auf Nash installiert — 30.10.2026

- [x] Auf ausdrücklichen Wunsch aktuellen zuvor kompilierten iOS-Stand nach erfolgreicher strikter tiefer Signaturprüfung auf „iPhone von Yang D. Nash“ installiert. devicectl bestätigt `com.skydown.ios`, Exitcode 0. Protokoll: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/crisp-brand-nash-install.log`.
- [x] Keine vorherige Deinstallation, kein bewusster Datenreset, kein automatischer Appstart, kein Push, Storeupload oder Cloud-Rollout. Frühere lokale Statusnotizen beschreiben die Entwicklung vor diesem Installationsauftrag. Android nicht installiert.
- [ ] Visuelle/funktionale Betreiberabnahme bleibt offen.

## Präzisere Aktionsflächen und Logoanker — 30.10.2026, lokal

- [x] Abschließende iOS-Debugkompilation und Android-Debugkompilation/Detekt (14 Aufgaben, 16 Sekunden) erfolgreich; statische Qualitätsprüfung und Whitespaceprüfung bestanden. Keine funktionalen Tests oder Geräteabnahme.
- [x] Gemeinsame Hauptbuttons auf beiden Plattformen mit deckender Akzentfüllung statt transparent auslaufendem Glanz versehen; nachgeordnete Android-Aktionen mit deckender Inhaltsfläche. KI-Promptflächen erhalten ruhigere deckende Untergründe und übereinstimmende weichere Außenkonturen. Androids Visual-Composer verwendet wie iOS den sekundären Markenakzent. Keine Änderungen an Aktionen, Kontingenten oder Datenpfaden.
- [x] Logoabbildungen in den gemeinsamen Markenkacheln auf beiden Plattformen nicht mehr zusätzlich an ihren Bildrändern beschnitten. iOS entfernt die zusätzliche Abdunklung; Originaldarstellung und proportionaler Fit bleiben. Die Marke wird dadurch nicht neu gezeichnet. Keine neuen Medien oder Dienste.
- [ ] Dieser Pass ersetzt keine vollständige Screen-/Logo-/Großschrift-/Kontrastabnahme; weitere Screenvarianten bleiben offen. Änderungen nur lokal, keine Installation, kein Push oder Cloud-Rollout. Prüfprotokolle: `crisp-brand-static.log`, `crisp-brand-android.log`, `crisp-brand-ios.log` unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30`.

## KI-Formen und Wiedergabeaktionen — 30.10.2026, lokal

- [x] Erster gezielter Formenpass: iOS-Prompt-/Einstellungskarten und Android-KI-Promptkarten verwenden die bestehenden weicheren Hero-Radien. Musik-Previewaktionen erhalten auf beiden Plattformen Kapselform; sekundäre Spotify-Navigation bleibt getrennt. Androids gemeinsame Aktionskomponente besitzt dazu einen optionalen, standardmäßig deaktivierten Medienformparameter. Keine Wiedergabe-, Zahlungs-, Berechtigungs- oder Datenlogik geändert.
- [x] Android-Debugkompilation/Detekt und lokale statische Qualitätsprüfung bestanden; iOS-Debugkompilation bestanden. Keine funktionalen Tests, Installation, Push oder Liveänderung. Formenanpassungen neuer als der installierte Nash-Stand.
- [ ] Umfang dieses Passes ist begrenzt: restliche KI-Eingabe-/Dialogformen, weitere Medienaktionen und übrige Screens sind noch systematisch durchzugehen. Keine vollständige visuelle Parität oder Geräteabnahme behauptet.

## Lichtwelt-Stand auf Nash installiert — 30.10.2026

- [x] Auf erneuten ausdrücklichen Wunsch den zuvor erfolgreich kompilierten aktuellen Lichtwelt-/Designstand nach bestandener strikter tiefer Paketsignaturprüfung auf „iPhone von Yang D. Nash“ als `com.skydown.ios` installiert. devicectl bestätigt Installation mit Exitcode 0; Protokoll `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/spatial-color-nash-install.log`.
- [x] Keine vorherige Deinstallation, kein bewusster Datenreset, kein automatischer Appstart, keine Tests, kein Commit/Push, Storeupload oder Cloud-Rollout. Android nicht installiert. Frühere lokale Statusangaben dokumentieren den Zustand vor diesem Installationsauftrag.
- [ ] Visuelle/funktionale Betreiberabnahme weiterhin offen.

## Kräftigere Lichtwelten und klarere Orientierung — 30.10.2026, lokal

- [x] Zentrale Hell-/Dunkelrollen auf iOS/Android auf Kobalt, Indigo und Messing mit deckenden Lese-/Kontrollflächen umgestellt. Ausgewaschene abwechselnd transparente Hintergrundstreifen durch deckende Grundebenen ersetzt; bestehende Aufrufargumente bleiben quellkompatibel. Button-/Iconvordergründe für helle/dunkle Akzentfüllungen berücksichtigt; Erfolgs-/Fehlerrollen unverändert.
- [x] Sechs native, übereinstimmende Raumidentitäten mit eigener Geometrie, Haupt-/Gegenlicht und ruhiger Vordergrundebene: Home, Musik, Video, Shop, KI und Verwaltung. Paletten vom Renderer getrennt. Musik-Einstieg, iOS-KI/Agent, Einstellungen/Owner und Profil explizit an ihre Welt angebunden, damit eine darüberliegende Standardfläche die gewünschte Identität nicht verdeckt. Dekorative Weltfarbe ist kein Erfolgsnachweis; keine Daueranimation oder neue Netzwerkmedien.
- [x] Gemeinsame Hero-/Panelhierarchie mit deckender Bühne, klarer Lichtkante und Kontakttiefe überarbeitet; Foto-Scrims und bestehende Arrival-/Pressreaktionen erhalten. Home-Leistungskarten zeigen konkrete Umfänge, gut erkennbare Aufklappzustände, Recording-/Nicma-Zuständigkeit sowie Ziel beziehungsweise lokalen Entwurf. Bestehende Navigation, One-open-Zustand und fachliche Aktionen erhalten.
- [x] Kontrastkorrektur nach Quellprüfung: hellere helle Bodenflächen, deutlichere Begleittextfarben in beiden Modi, begrenzte Lichtstärken und normale Textfarbe für kleine Kapitelnummern. Neuer statischer Raumvertrag prüft sechs Hell-/Dunkelpaletten, Geometrie/Horizonte, elf Lichtstärken, 30 deckende Basis-Text-/Akzentpaare ab 4,5:1 und gezielte native Bereichszuordnung. Kompositionsstichproben sind kein gerenderter Kontrast-/WCAG-Nachweis.
- [x] Abschließende Android-Debugkompilation/Detekt erfolgreich (14 Aufgaben, 19 Sekunden), generischer iOS-Debugbuild erfolgreich; alle lokalen statischen Qualitätsgrenzen und Whitespaceprüfung bestanden. Der bekannte generische Xcode-Geräteplatzhalterhinweis ist keine neue funktionale Abnahme. Keine funktionalen Tests, Installation, Commit/Push, Store-/Cloudänderungen, Käufe oder Modellaufrufe. Neuer Stand nur lokal auf Yotta, nicht erneut auf Nash installiert.
- [ ] Geräte-/Foto-/Großschrift-/Screenreader-/Leistungsabnahme und vollständige Übersetzung neuer Home-Texte bleiben offen. Keine vollständige 1:1-Darstellung, Gesamtmodernisierung oder Framerategarantie behauptet. [Design-, Owner- und Entwicklerdokumentation](spatial-light-and-color-2026-10-30.md).

## Premium-Stand auf Yang D. Nash installiert — 30.10.2026

- [x] Auf ausdrücklichen Wunsch den aktuellen lokalen iOS-main-Arbeitsstand als Debug 1.0.7 (10059) für „iPhone von Yang D. Nash“ gebaut und als `com.skydown.ios` installiert; devicectl bestätigt Installation, Exitcode 0. Enthält die bisherigen Premium-/Onboarding-Pässe und die anschließenden Admin-/Abwicklungs-/Support-/Abo-/Bestellansichten.
- [x] Bei der Paketprüfung einen inkonsistenten inkrementellen Ressourcen-Signaturstand (`Assets.car`) erkannt und dieses Paket nicht installiert. Isolierter Neuaufbau unter `/Volumes/SkyOS-Workspace/BuildCache/NashInstall-20261030.wOqiRB`; `codesign --verify --deep --strict` erfolgreich vor Installation. Buildlog: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/premium-admin-nash-fresh-device-build.log`; Installationslog: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/premium-admin-nash-install.log`.
- [x] Keine vorherige Deinstallation, kein bewusster Appdatenreset, kein automatischer Appstart, keine funktionalen Tests, kein Commit/Push, Storeupload oder Cloud-Rollout. Android bleibt unverändert beim lokal geprüften Stand. Die App kann beim manuellen Start vorhandene konfigurierte Dienste verwenden.
- [ ] Visuelle und funktionale Betreiberabnahme bleibt offen. Installation und gültige Paketsignatur bestätigen weder vollständige Plattformparität noch die Laufzeitkorrektheit von Rollen, Bestellung, Zahlungs- oder Speicherabläufen.

## Premium-Pass: weitere Screens und Adminflows — 30.10.2026, lokal

- [x] Manuelle Abwicklung auf iOS/Android mit klaren Lade-/Fehler-/Entwurfszuständen, unbekanntem statt erfundenem gespeicherten Status und nachvollziehbarer Historie versehen. Alte iOS-Speicherbestätigung bei neuen Eingaben unterdrückt; Android-Rückmeldung ohne typisierte Erfolgsart neutral. Begrenzte Kosten-/Statusauswahl-Übergänge berücksichtigen reduzierte Bewegung. Private Kosten, Validierung, Bestell-/Produktions- und Save-/Reloadpfade unverändert.
- [x] Owner-/Moderations-/Chatbetriebsansichten: fehlende Kennzahlen ausdrücklich unbekannt, Bereich öffnen nicht gleich Aktion ausführen, Filter-/Lade-/Fehlerzustände getrennt. Begründung mit Umfang und Busy-Sperre; lokale Grenzen/Notiz von Serverstand getrennt. Bestätigungen nur über vorhandene echte Rückgabepfade. Keine neuen Rollen-/Freigabe-/Policy-Schlüssel oder Serveraufrufe.
- [x] Auth/Support: verständliche tatsächliche Verarbeitung und Fehler, scrollbarere Eingabeansichten, kein Erfolg aus Busy-Ende und keine Live-Supportzusage. Requestfelder während Übermittlung gesperrt; vorhandene Entwürfe/Servicepfade beibehalten. iOS-Sendespinner folgt tatsächlichem Senden statt jedem Verlaufsabruf.
- [x] Kundenbestellungen: geladenen Inhalt während Aktualisierung nicht durch Vollbildladung verdrängt, Lade-/Fehlerzustände nicht als bestätigte Nullbestellungen ausgegeben. Android-Bestellfehler laufen nicht mehr durch den Drei-Sekunden-Toasttimer aus; bestätigte Bestelldaten bleiben von Kauf/Paymentstatus getrennt. Aboansichten scrollbar, Preisabfrage/Storevorgang/Kontoabgleich erklärt; konkurrierende Aktionen während laufender Prüfung deaktiviert. Android-Startbarkeit an wirklich vorhandenes Produkt der gewählten Laufzeit gebunden, keine neue Preis-/Entitlementlogik.
- [x] Abschließende Android-Debugkompilation/Detekt erfolgreich (14 Aufgaben, 13 Sekunden), generischer iOS-Debugbuild erfolgreich; statische Qualitätsgrenzen inklusive neuem Admin-Feedback-Quellvertrag und Whitespaceprüfung bestanden. Bestehende Dateibudgets beibehalten. Keine funktionalen Tests, Installation, Commit/Push, echten Käufe, Modellaufrufe oder Cloud-/Storeänderungen.
- [ ] Keine vollständige Geräte-/Rollen-/Zahlungs-/1:1-Abnahme oder Komplettmodernisierung jedes Nischeneditors behauptet. Antwortverlust, konkurrierende Revisionen, laufende Käufe/Restore, fehlender Zugriff, Großschrift/Keyboard sowie verbleibende Spezialeditoren sind gesondert abzunehmen. [Nutzer-, Owner- und Entwicklerdokumentation](premium-admin-and-remaining-flows-2026-10-30.md).

## Premium-Pass für weitere Screens — 30.10.2026, lokal

- [x] Home: nicht abgeschnittene Sync-/Recoverykarte, kein gleichzeitiger allgemeiner „noch nichts aktiv“-Hinweis bei bekanntem Syncfehler; verständliches lokalisierbares Aufklappen statt R/T/N-Kurzform und größere Bedienflächen. Owner-Briefing zeigt Vorbereitung/unbestätigten Abschluss/neutralen Hinweis mit Momentaufnahme-Erklärung; Daten-/Kostenanbindung unverändert.
- [x] Musik/Video auf beiden Plattformen: vorhandene Lade-/Fehler-/Verknüpfungs-/Filter-Leerzustände deutlicher getrennt, bestehende reine Lesewiederholungen/Filterrücksetzung beibehalten. Stabile Auswahlmarkierungen, native begrenzte Auswahl-/Aufklappübergänge mit reduzierter Bewegung. Android-Gastvideo verwechselt Erstladen nicht mehr mit leerem Katalog; kein automatischer Wiedergabestart.
- [x] Profil/Galerie: bestätigte Erfolgs-/Fehlerrückmeldungen ausblendbar und kontogebunden sichtbar; alte Bestätigung bei Beginn neuer Bearbeitung/Speicher-/Uploadaktivität entfernt. Reale Uploadzustände, Vorschaufehler/Öffnen klarer, Fehleransichten scrollbar; Druckfeedback und reduzierte-Bewegung-kompatibler Aktivitätswechsel. Keine Service-/Berechtigungsänderungen.
- [x] Einstellungen/Mitteilungsverlauf: Systemerlaubnis nicht als Zustellung dargestellt, initiales Laden/Verarbeitung/ungespeicherte Auswahl/bestätigtes Speichern getrennt. Keine alte Erfolgskarte bei neuen ungespeicherten Änderungen oder falsche Leermeldung bei bekannten Fehlern. Bewusstes Neuladen, Filterreaktionen und native Listenübergänge; Speichern/Versandcallbacks unverändert.
- [x] Finale Android-Debugkompilation/Detekt erfolgreich (14 Aufgaben, 18 Sekunden), generischer iOS-Debugbuild erfolgreich; statische Qualitätsgrenzen inklusive neuem Sekundärscreen-Quellvertrag und Whitespaceprüfung bestanden. Komponentengrößenbudgets unverändert. Keine funktionalen Tests, Installation, Push oder Cloud-/Storeänderungen.
- [ ] Keine vollständige App-/1:1-/Laufzeitabnahme: expliziter Galerie-Erstladezustand und dauerhafter iOS-Songfehler sind im untersuchten Model nicht verfügbar und wurden nicht erfunden. Geräte-, Großschrift-, Screenreader-, Tastatur-/Netzfehler-/Kontowechselabnahme und übrige Nischen-/Adminflows bleiben offen. [Umsetzung und Grenzen](premium-secondary-screens-2026-10-30.md).

## Premium-Zustände in Shop, Chat und KI — 30.10.2026, lokal

- [x] Gemeinsame native Statuskarten um neutrale/Erfolgs-/Warn-/Fehlertöne, passende Symbole und adaptive Anordnung bei großer Schrift ergänzt. Statische Sanduhr bei reduzierter Bewegung; keine falschen Prozente oder automatischen Erfolgs-/Retry-Timer. Farbvertrag umfasst jetzt 20 abgestimmte Hell-/Dunkelrollen.
- [x] Shop auf beiden Plattformen mit klaren Erstlade-/Aktualisierungs-/Fehlerkarten, bewusstem Lesewiederholen und kontogebundener bestätigter Warenkorb-Rückmeldung versehen. Hinzugefügt bedeutet ausdrücklich keine Bestellung/Zahlung. Androids zuvor versteckter Fehler bei leerem Katalog ist sichtbar. Beide Modelle behalten alte Katalogdaten nur bei bekannten transienten Netzfehlern; Zugriffs-/unbekannte Fehler und erfolgreiche leere Ergebnisse bleiben fail-closed. Überholte Refresh-/Observer-Ergebnisse werden ignoriert.
- [x] Chat unterscheidet Laden, leeres Gespräch, Senden und unbestätigte Aktionen. Details bleiben abrufbar, Entwurfs-/Transportlogik unverändert. Eigene bestätigte Nachrichten zeigen ein einzelnes „Gesendet“-Häkchen mit ausdrücklicher Abgrenzung von Zustell-/Lesebestätigung. Metadaten/Statusbereich für große Schrift angepasst.
- [x] Bot-/Agent-Phasen über fokussierte native Mapper visualisiert, im Hauptverlauf und vollständigen Composer eingebunden. Unvollständige Streamingantworten markiert; Antworten bestätigen keine gespeicherte Aufgabe/Zahlung, unklare externe Aktionen sind nicht als Erfolg dargestellt. Bestehende History-Lesecallbacks bleiben unverändert; drei ersetzte alte Fortschrittsbanner entfernt.
- [x] Android-Debugkompilation/Detekt nach abschließender Integration erfolgreich (14 Aufgaben, 9 Sekunden), generischer iOS-Debugbuild erfolgreich. Statische Qualitätsgrenzen, neuer Feedback-Quellvertrag und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Push, Käufe, Modellaufrufe oder Cloud-/Storeänderungen.
- [ ] Geräte-/Laufzeitabnahme, parallele/überholte Ladevorgänge, Kontowechsel, verlorene Bestätigungen, externe Teilabschlüsse und Großschrift/Screenreader bleiben zu prüfen. Kein Nachweis vollständiger Zahlungs-/Sicherheits-/UX-Parität; Android-History-Paging bleibt separat offen. [Nutzer-, Betreiber- und Entwicklerdokumentation](premium-feedback-states-2026-10-30.md).

## Bereichsübergreifender Premium-Motion-Pass — 30.10.2026, lokal

- [x] Bestehende native Bewegungs-/Lichtbausteine beider Plattformen geprüft, statt ein zweites Framework einzuführen. Gemeinsam tokenisierten, einmaligen 900-ms-Kantenreflex an die vorhandenen Marken-Header angebunden; Home berücksichtigt mit oberer Teilkante die offene immersive Bühne. Reflex verändert weder Layout noch Aktionen oder Textinhalt und wiederholt sich nicht endlos. Einmal pro montiertem Header, nicht garantiert bei jedem Tabwechsel.
- [x] Neue Dekoration an Vordergrund, Bewegungspräferenz und Energiesparen gebunden; iOS zusätzlich reduzierte Transparenz/erhöhten Kontrast berücksichtigt. Android zeichnet Animation und Lichtzustände ohne Frame-State-Lesen in der Composition; statische Raumgeometrie gecacht. Bewegungspräferenz im Theme geteilt, damit nicht jede animierte Zeile eigene Settings-Observer anlegt; Liveänderungen, Resume-Fallback und Cleanup vorhanden.
- [x] iOS-Ausnahmen korrigiert: gemeinsam genutzte Segmentauswahl und Track-Zustandswechsel respektieren reduzierte Bewegung. Endlosschleife im Künstler-Wiedergabeindikator durch kurzen, abbrechbaren Impuls ersetzt, nur bei aktivem Playback, aktiver Szene und freigegebener Energie-/Bewegungspolitik. Keine Wiedergabe-, Bestell-, KI- oder Rollenlogik verändert.
- [x] Android-Debugkompilation/Detekt nach allen Änderungen bestanden (14 Aufgaben, 7 Sekunden); generischer iOS-Debugbuild erfolgreich. Statische Qualitätsgrenzen inklusive neuem Fünf-Token-/Lifecycle-Quellvertrag und Diff-Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Commit/Push, Cloud- oder Storeänderungen.
- [ ] Das ist ein gemeinsamer Motion-Pass, keine vollständige Premium-/1:1-Abnahme aller Screens. KI/Chat/Settings bekommen keine zusätzlichen schimmernden Marken-Header. Geräteprofiling, Sichtbarkeit, Großschrift, Kontrast, Hintergrund/Energiesparen und Screenwechsel bleiben abzunehmen; keine FPS-/Batteriegarantie. [System, Quellen, Screenmatrix und nächste Schritte](premium-motion-system-2026-10-30.md).

## Schnellere Themenwahl und lokale Suche — 30.10.2026, lokal

- [x] KI-Übungsvorschau standardmäßig eingeklappt: iOS über native DisclosureGroup, Android über ausdrücklich beschrifteten Auf-/Zuklappbutton. Die App-Themen werden nicht mehr durch die vollständige Ablaufvorschau nach unten verdrängt. Kein automatischer Übungsstart durch Aufklappen; Startbutton und Hinweis zum Sichern ungesendeter Inhalte bleiben im aufgeklappten Bereich.
- [x] Beide Plattformen filtern Themen lokal nach Titel, Bereich und Schlagwörtern, ohne Groß-/Kleinschreibung zu unterscheiden. Suchfeld auf 120 Zeichen begrenzt, Leerraum am Rand ignoriert; Trefferzahl, Zurücksetzen und verständlicher Leerzustand ergänzt. Originalindizes erhalten die richtige Themenzuordnung nach Filterung. Suchtastatur per Suchaktion und vor direkter Themenöffnung geschlossen. Keine Suchabfragen oder Analytics an Firebase gesendet.
- [x] Android-Debugkompilation/Detekt bestanden (14 Aufgaben, 10 Sekunden), generischer iOS-Debugbuild erfolgreich; statische Qualitätsgrenzen und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Push oder Liveänderungen. Aktueller Stand nur lokal auf Yotta, neuer als die vorherige Geräteinstallation.
- [ ] Suche, Aufklappen, Rückwege mit erhaltenem Suchtext und Tastatur/Großschrift sind auf Geräten visuell/funktional abzunehmen. Keine vollständige Laufzeitparität oder vollständige Sprach-/Barrierefreiheitsabnahme behauptet.

## Visueller Onboarding-Stand auf Yang D. Nash installiert — 30.10.2026

- [x] Auf ausdrücklichen Wunsch aktuellen lokalen iOS-Stand signiert gebaut und auf „iPhone von Yang D. Nash“ installiert; devicectl bestätigt `com.skydown.ios`. Enthält Themenkarten/Icons, Ablaufvorschau, feste Coach-Bedienelemente und getrennte Einzelthemen-/Rundgang-Navigation. Keine zusätzliche globale Tour-Leiste. Buildprotokoll: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/tour-reading-device-build.log`.
- [x] Kein Push, Storeupload, Cloud-Rollout, vorheriges Deinstallieren oder bewusster Datenreset. App nicht automatisch gestartet. Frühere lokale „noch nicht installiert“-Einträge dokumentieren die jeweiligen vorherigen Entwicklungsschritte.
- [ ] Visuelle/funktionale Abnahme durch Betreiber bleibt offen; Installation und Build ersetzen keine Prüfung von Layout, Screenreader oder Navigation.

## Einzelthemen und Lesetour klar getrennt — 30.10.2026, lokal

- [x] Ein direkt gewähltes Thema öffnet jetzt auf beiden Plattformen eine einzelne Leseseite ohne irreführenden Gesamtfortschritt oder Weiterleitung zu anderen Themen. Ein deutlicher Rückweg führt zur Themenauswahl. Nur der bewusst gestartete Rundgang zeigt Gesamtfortschritt, Zurück und „Nächstes Thema“; sein Abschluss führt ebenfalls zur Auswahl zurück, statt das Onboarding sofort zu schließen.
- [x] Wiederverwendbare visuelle Moduskennzeichnung mit Buch-Symbol und „Nachlesen · keine Ausführung“ ergänzt. Themenbereich und bestehendes Themen-Icon bleiben sichtbar; Lesemodus ändert keine KI-/Workflow-Freigaben und startet keine Übung. Schließen bleibt weiterhin ausdrücklich verfügbar.
- [x] Android-Debugkompilation/Detekt bestanden (14 Aufgaben, 15 Sekunden), generischer iOS-Debugbuild erfolgreich; statische Qualitätsgrenzen und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Push oder Liveänderungen. Aktueller Stand nur lokal auf Yotta.
- [ ] Lesemoduswechsel, Rückwege, Modusanzeige, Großschrift und knappe Bildschirmhöhen sind noch visuell/funktional auf Geräten abzunehmen. Keine Behauptung bereits nachgewiesener Laufzeitparität oder abgeschlossener Barrierefreiheitsabnahme.

## Visuellere Onboarding-Orientierung — 30.10.2026, lokal

- [x] Wiederverwendbare native `TourVisuals` auf iOS/Android ergänzt: themenbezogene Vektorsymbole für Einstieg, Musik, KI, Agent, Workflows, Planung, Chat, Mitteilungen, Shop und Versand. Die Symbole stehen neben beschrifteten Themenkarten und wiederholen sich auf der Leseseite. Farbe allein trägt keine Bedeutung; dekorative Icons ersetzen keine Titel.
- [x] Vor der interaktiven Führung eine dreiteilige Ablaufvorschau mit Icons und kurzen Texten ergänzt: Orientieren, Ausprobieren, Abschließen. Dies sind drei Phasen der weiterhin sechs Schritte umfassenden Tour, keine zusätzlichen interaktiven Funktionen. Native Materialflächen passen sich dem jeweiligen Hell-/Dunkelmodus an; keine Fotos, Downloads, neue Bibliotheken oder zusätzliche Animationen.
- [x] Android-Debugkompilation/Detekt bestanden (14 Aufgaben, 15 Sekunden), generischer iOS-Debugbuild erfolgreich; statische Qualitätsgrenzen und Whitespaceprüfung bestanden. Neue Präsentationskomponenten in Tour-Quellgrenzen aufgenommen. Keine funktionalen Tests, Installation, Push oder Liveänderungen.
- [ ] Native Darstellung, Kontrast, Großschrift und Screenreader auf Geräten bleiben abzunehmen. Es wurde keine Simulator-/Geräteinstallation für Screenshots durchgeführt; visuelle Parität ist nicht durch die Kompilation bewiesen.

## Klarerer Onboarding-Start — 30.10.2026, lokal

- [x] Themenübersicht auf beiden Plattformen in zwei verständliche Wege gegliedert: „Direkt ausprobieren“ mit einer hervorgehobenen KI-/Agent-/Workflow-Übung und „In Ruhe nachlesen“ mit fortlaufender Erklärung oder einzelnen Themen. Länge der interaktiven Führung, fehlende Ausführung und Hinweis zum Sichern ungesendeter Inhalte vor dem Start sichtbar erklärt.
- [x] Drei konkurrierende untere Start-/Später-Buttons entfernt; Schließen bleibt im Kopf verfügbar. Überschrift, Einführung, Übungseinstieg und Themen liegen gemeinsam im scrollbaren Bereich statt den verfügbaren Platz für die Themenliste durch feste Blöcke zu verkleinern. Themenzeilen nennen ihren Bereich. iOS-Leseseiten setzen ihren Scrollcontainer beim Themenwechsel zurück.
- [x] Android-Debugkompilation/Detekt bestanden (14 Aufgaben, 34 Sekunden), iOS-Debugbuild erfolgreich; statische Qualitätsgrenzen und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Push oder Liveänderungen. Bestehende Tour-Navigation und lokale Übungsdaten unverändert beibehalten.
- [ ] Große Schrift, kleine/querformatige Ansichten, Screenreader und tatsächliche Verständlichkeit sind auf Geräten durch den Betreiber abzunehmen; Quellcode und Build sind dafür kein Nachweis. Dieser lokale Stand ist noch nicht installiert.

## Einfachere Tour-Bedienung — 30.10.2026, lokal

- [x] iOS-/Android-Coach mit kurzen, inhaltlich gleichen Handlungsanweisungen und benannten Stationen statt langen Techniktexten überarbeitet. Kopf mit beschriftetem Schließen-Icon, Fortschritt und separate Fußnavigation liegen außerhalb des auf 84 pt/dp begrenzten scrollbaren Hinweistextes. Keine erneute globale Leiste oder überlagerte App-Steuerung ergänzt.
- [x] Zurück-Pfeil für vorherige Übungen, Überspringen und Fertig mit zugänglichen Beschriftungen; native Mindest-Touchflächen. Übungen zeigen kontextabhängig das fehlende erste/zweite Feld oder die nötige zweite Schrittzeile. Vollständige Eingaben werden als bereit zum lokalen Weitergehen erklärt, nicht als erfolgreicher Modell-/Workflow-Aufruf.
- [x] Android-Debugkompilation/Detekt bestanden (14 Aufgaben, 9 Sekunden), iOS-Debugbuild erfolgreich; statische Qualitätsgrenzen und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Push oder Liveänderungen. Tourdaten bleiben flüchtige lokale Übungswerte.
- [ ] Geräteabnahme für große Schrift, Querformat, Screenreader, Tastatur und verfügbare Bildschirmhöhe bleibt offen. Die lokale Fassung ist neuer als die nachfolgend dokumentierte Installation; kein Anspruch auf bereits nachgewiesene vollständige visuelle Parität.

## Korrigierte Tour-Navigation auf Yang D. Nash installiert — 30.10.2026

- [x] Auf ausdrücklichen Wunsch aktuellen lokalen Stand ohne zusätzliche globale Tour-Kopfzeile signiert gebaut und auf „iPhone von Yang D. Nash“ installiert. `devicectl` bestätigt erfolgreiche Installation von `com.skydown.ios`. Tour-Einstieg jetzt in vorhandenen Session-Navigationsaktionen; verbesserte Übungsführung enthalten. Buildprotokoll: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/tour-corrected-device-build.log`.
- [x] Keine vorherige Deinstallation, bewusste Datenrücksetzung oder automatischer Prozessstart; kein Push, Storeupload oder Cloud-Rollout. Frühere Aussagen zum noch nicht installierten Korrekturstand sind damit historisch.
- [ ] Sichtprüfung und funktionale Abnahme durch Betreiber bleiben offen; erfolgreiche Installation beweist keine überlappungsfreie Darstellung auf jedem Screen.

## Tour-Platzierung korrigiert und Führung vereinfacht — 30.10.2026

- [x] Nach Betreiberbefund zur überdeckten Leiste zusätzliche globale Kopfzeile auf beiden Plattformen entfernt, einschließlich der zwei nicht mehr benötigten Zeilen-Komponenten. Einstieg in vorhandene gemeinsame Session-Navigation integriert: „App-Tour öffnen“ im kompakten Mehr-Menü, Hilfe-Icon im breiten Layout. Einstellungen/FAQ behalten ihre Einstiege. Keine zusätzliche Overlay- oder Safe-Area-Zeile; vorhandene temporäre Unterdialoge erhalten keine eigene globale Hilfeleiste.
- [x] Führung auf beiden Plattformen mit Fortschrittsbalken, klarer Abschlussüberschrift, überspringbaren Schritten und Rückweg zur vorherigen Übung ergänzt. Überspringen bestätigt keine absolvierte Eingabeprüfung und ändert keine Zugangsrechte. Beispielbutton füllt ausschließlich leere Übungsfelder; vorhandene Texte werden nicht ersetzt. Weiterbuttons benennen das nächste Ziel.
- [x] Android-Debugkompilation/Detekt bestanden (14 Aufgaben, 15 Sekunden), iOS-Debugbuild erfolgreich; statische Qualitätsgrenzen und Diff-Whitespaceprüfung bestanden. Keine funktionalen Tests. Aktuelle Korrektur nur lokal auf Yotta, kein Push, Installation oder Liveeingriff.
- [ ] Tatsächliche Sichtbarkeit/Bedienung, große Schrift, Querformat, Tastatur und modale Übergänge auf Geräten bleiben visuell/funktional abzunehmen. Das zuvor installierte Paket enthält noch die alte Kopfzeile; die lokale Änderung ist nicht auf dem iPhone angekommen.

## Globaler Tour-Button auf Yang D. Nash installiert — 30.10.2026

- [x] Auf erneuten ausdrücklichen Wunsch aktuellen lokalen main-Arbeitsstand mit globalem Tour-Einstieg signiert gebaut und als iOS 1.0.7 (10059), `com.skydown.ios`, auf „iPhone von Yang D. Nash“ installiert. Generischer Debugbuild und devicectl-Installation erfolgreich; Buildprotokoll auf Yotta: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-30/global-tour-device-build.log`.
- [x] Keine vorherige Deinstallation, bewusste Datenrücksetzung oder automatischer Appstart. Kein Commit/Push, Storeupload oder Cloud-Rollout. Nachfolgende „ohne Installation“-Angaben dokumentieren die vorherigen Entwicklungsschritte.
- [ ] Funktionale/visuelle Abnahme durch Betreiber: Tour-Einstieg aus verschiedenen Hauptbereichen, Schließen/erneutes Öffnen sowie KI-/Agent-/Workflow-Übungen prüfen. Installation bestätigt keine Laufzeit- oder Layoutfehlerfreiheit.

## Globaler optionaler Tour-Einstieg — 30.10.2026

- [x] „App-Tour öffnen“ in einer eigenen Navigationszeile der iOS-/Android-App-Shell ergänzt: unabhängig vom gewählten Hauptbereich erreichbar, ohne Composer oder Kaufbuttons zu überlagern. iOS zusätzlich in zentralen Root-Modals/Inspector eingebunden; Android konsumiert die reservierten Scaffold-Inset-Abstände. Systemdialoge, Startbildschirm und temporäre Unterdialoge sind keine zusätzlichen Tour-Oberflächen.
- [x] Öffnet zunächst die bestehende freiwillige Themenübersicht. Erst der separate Einstieg in die interaktive Führung wechselt in den KI-Bereich; Hinweis zum vorherigen Sichern ungesendeter Texte/Anhänge ergänzt. Kein automatischer Tourstart, neue Abhängigkeit, Modellaufruf oder Workflowstart durch den Tourbutton.
- [x] Android-Debugkompilation und Detekt bestanden (14 Aufgaben, 21 Sekunden), generischer iOS-Debugbuild erfolgreich; statische Qualitäts-/Tourgrenzen und Whitespaceprüfung bestanden. Keine funktionalen Tests, Installation, Push oder Liveänderungen. Der obige Stand ist neuer als die nachfolgend dokumentierte frühere Geräteinstallation.
- [ ] Visuelle Abnahme mit Tastatur, Großschrift, Querformat und modalen Oberflächen bleibt dem Betreiber vorbehalten; Kompilation belegt keine vollständige Laufzeit-/Layoutabnahme.

## Interaktives Onboarding auf Yang D. Nash bereitgestellt — 30.10.2026

- [x] Nach erneuter ausdrücklicher Gerätefreigabe aktuellen signierten iOS-Debugbuild 1.0.7 (10059), com.skydown.ios, auf dem physischen „iPhone von Yang D. Nash“ installiert; devicectl bestätigt erfolgreiche Installation. Enthält Navigationstour, lokale KI-/Agent-/Workflow-Eingabeübungen und optionalen Tourbutton. Keine vorherige Deinstallation, kein GitHub-Push oder Storeupload.
- [ ] Funktionale und visuelle Abnahme erfolgt durch den Betreiber. Keine automatischen Tests oder echten KI-/Workflow-Ausführungen durch den Agenten; App nicht automatisch gestartet. Die früheren „ohne Installation“-Angaben beschreiben die jeweiligen vorangegangenen Entwicklungsschritte.

## Interaktive Eingabeübungen — 30.10.2026

- [x] Drei sichere Übungsmasken an die bestehende Navigationstour angeschlossen: KI-Frage/Antwortformat, Agent-Ziel/Grenzen und Workflow-Name/Schrittzeilen. Echte native Formularbausteine (SkydownTextEditor bzw. SkydownPremiumTextField), editierbare Beispiele, markierte Felder und lokal validiertes Weiter. Workflow benötigt mindestens zwei nicht leere Zeilen. Sechs geführte Schritte plus Abschluss; der jeweilige Hubmodus folgt der Übungsart.
- [x] Ausschließlich eigene flüchtige Übungswerte, maximal 1500 Zeichen je Feld; Beispielbutton befüllt nur diese Werte. Keine Verbindung zu produktiven Entwürfen, Aufgaben-, Termin-, Modell- oder Automationsdiensten. Abschluss ist nur eine lokale Vollständigkeitsprüfung, keine Qualitätsprüfung, Speicherung oder Ausführung. Workflowübung ist ein konzeptioneller Entwurf, kein Activepieces-Verbindungseditor. Normale Zugangsgrenzen bleiben bestehen.
- [x] Optionaler zentraler „Tour & Eingaben üben“-Button im KI-Hub, weiterhin Einstieg über Einstellungen/FAQ. Kein überall schwebender Button. Tourstart setzt Übungszustand zurück, Beenden verwirft ihn; Scrollposition/Tastatur beim Schrittwechsel berücksichtigt. Android-Zurück kann die Tour beenden. Produktive Arbeitsflächen bleiben während der Tour ersetzt; keine echten Sendeaktionen.
- [x] Final geprüft: vollständiger generischer iOS-Debugbuild erfolgreich (keine Installation), Android-Debugkompilation und Detekt erfolgreich (14 Aufgaben, 14 Sekunden), gerätefreie statische Prüfungen und Whitespaceprüfung bestanden. SDK-freie Grenzen um beide Übungskomponenten erweitert, zusätzliche Quellprüfung gegen produktive Service-/Speicherbindungen. Keine funktionalen Tests; lokal/uncommitted auf Yotta.
- [ ] Sicht-/Screenreader-/Großschrift-/Keyboard-/Rotationsabnahme und vollständiger Erhalt aller ungespeicherten produktiven Ansichtszustände bei Navigation sind nicht belegt. Aktuelle Eingabeführung ist ein expliziter Übungsmodus mit gleichen Formularbausteinen, keine über die produktiven Entwürfe gelegte Live-Aktionsführung. Kein Push, keine Installation, kein Cloud-/Store-Rollout. iOS-Debugbuild und Android-/Detekt-Prüfungen siehe jüngste lokale Ergebnisse.

## Geführte KI-/Agent-/Workflow-Einstiege — 30.10.2026

- [x] Optionaler Start „KI, Agent & Workflows direkt zeigen“ in der Themenübersicht auf iOS/Android. Öffnet den echten Tools-/KI-Bereich, markiert nacheinander Core AI, Agent und Workflow-Einstieg und wartet auf den jeweiligen echten Tap. Workflow-Tap öffnet die Übersicht, ohne eine Automation zu starten; auch bei vorherigen außerplanmäßigen Taps bleibt das Endziel eindeutig geöffnet.
- [x] Kurze scrollbar begrenzte Coach-Hinweise, Abbruch/Fertig und Fortschritt; keine pulsierenden Effekte oder koordinatenbasierte Touch-Übernahme. Während der Tour werden die KI-/Agent-Komponisten und die Workflow-Ausführungsfläche durch eine Erklärung ersetzt. Kein Prompt wird vorbefüllt/gesendet, keine Freigabe oder Verbindung eingerichtet. Zugangssperren bleiben bestehen; normale Hub-/Kontodaten-Ladevorgänge werden damit nicht pauschal ausgeschlossen. Tourzustand nur im Speicher, Abbruch bei Verlassen bzw. Kontowechsel.
- [x] Android-Debugkompilation und Detekt bestanden (14 Aufgaben, 10 Sekunden), vollständiger generischer iOS-Debugbuild erfolgreich, zusätzlich gerätefreie statische Checks/Swift-Syntax/Whitespaceprüfung. SDK-freie Quellgrenzen um beide Tourkomponenten erweitert. Kein Gerät installiert, kein Push, kein Store-/Cloud-Rollout, keine funktionalen Tests.
- [ ] Spätere manuelle Abnahme: Start aus Einstellungen/FAQ mit verschachtelten Modals, eingeschränkte/abgemeldete Konten, Abbruch/Neustart/Kontowechsel, Rotation, Großschrift/Screenreader und sichtbare Markierungen auf Geräten. Aktueller Umfang ist die interaktive Drei-Einstiege-Tour, nicht bereits eine vollständige Eingabefeld-/Aufgaben-/Workflow-Aktionsführung. Die zuletzt aufs iPhone installierte Fassung enthält diese neue Fortsetzung noch nicht.

## Gerätebereitstellung des aktuellen Standes — 30.10.2026

- [x] Nach ausdrücklicher Installationsfreigabe vollständigen signierten iOS-Debugbuild auf Yotta erstellt: Version 1.0.7 (10059), Bundle com.skydown.ios. Festgelegte SwiftPM-Versionen beibehalten; Build-/Paketkopien unter BuildCache/Xcode auf Yotta. Enthält Studio-Einstieg und optionales Onboarding mit elf Themen und drei praktischen KI-/Agent-/Workflow-Anleitungen.
- [x] Installation auf dem verbundenen physischen „iPhone von Yang D. Nash“ erfolgreich von devicectl bestätigt; keine vorherige Deinstallation. Buildprotokoll unter IDE/CI-2026-10-30/iphone-current-build.log auf Yotta. Keine automatischen Geräte-/Funktionstests, kein Workflowstart oder Cloud-/Store-Rollout; visuelle und funktionale Abnahme durch den Betreiber offen.
- [x] Dieser Schritt aktualisiert den lokalen Arbeits-/Dokumentationsstand, nicht GitHub: HEAD weiterhin 97cd0aac mit uncommitteten Änderungen. Kein Push oder neuer GitHub-CI-Lauf. Die vorigen Angaben „ohne Installation“ gelten für die jeweiligen früheren Prüfstände, nicht für diese ausdrücklich freigegebene Gerätebereitstellung.

## Optionales Onboarding — Themenauswahl, 30.10.2026

- [x] Drei praktische, gemeinsam generierte Lernstationen ergänzt: erster KI-Auftrag mit kopierbarem Caption-Beispiel und Überarbeitung, Agent-Auftrag mit Rückfragen/Checkliste sowie manueller bzw. angebundener Workflow mit Speicher-/Termin-/Kostenkontrolle. Jetzt elf Tourthemen; Beispieltexte auf beiden Plattformen auswählbar. Keine automatischen Modellaufrufe oder Automationsstarts. Das sind geführte Beispielanleitungen, noch keine interaktive Live-Demo mit hervorgehobenen Bedienelementen.
- [x] Bestehenden Einstieg „App kennenlernen“ in Einstellungen und FAQ auf beiden Plattformen erweitert: gesamte Tour oder direkter Themenstart, jederzeit zur Themenübersicht zurück, Zurück/Weiter/Fertig sowie Schließen/Später entdecken. Acht bestehende, gemeinsam generierte Themen zu Welt/Einstieg, Musik, KI, Planung, Chat, Push, Shop und Tracking; keine neuen Berechtigungs-, Kauf-, Analytics- oder KI-Aufrufe.
- [x] Native scrollbare Themenauswahl mit großen Bedienflächen und umbrechenden Texten; bestehende freiwillige, erneut aufrufbare Offline-Tour weiterverwendet. Kein Zwangsdurchlauf, neue Bibliothek, Serververtrag oder Liveeingriff.
- [ ] Kontextbezogene Hinweise direkt an Funktionen, vollständige Sprach-/Screenreader-/Großschrift-/Querformatabnahme und ein persistenter, versionsgebundener Tourfortschritt sind weitere Ausbaustufen, nicht durch diese Themenübersicht belegt. Aktuelle Prüfung: Quellgrenzen, Swift-Syntax und Offline-Android-Debugkompilation bestanden (12 Aufgaben, 11 Sekunden). Kein vollständiger iOS-Build oder funktionaler Test. Lokal/uncommitted, kein Push oder Installation.

## AGP-/KMP-Werkzeugmigration — lokal auf Yotta, 30.10.2026

- [x] Android-App auf AGP Built-in Kotlin/neue DSL umgestellt: separates Kotlin-Android-Plugin und beide Legacy-Opt-outs entfernt. Shared nutzt `com.android.kotlin.multiplatform.library` mit `kotlin.android`; Versionen von AGP/Kotlin/Gradle, SDK 37/Minimum 26 und App-/Signieridentität bleiben unverändert.
- [x] Shared-Hosttests ausdrücklich aktiviert. Modellprüfung bestätigt `commonTest` und alle fünf bisherigen Testdateien; alle fünf Testklassen kompiliert, keine Tests ausgeführt. Drei Apple-Ziele behalten statisches Framework `Shared`; Test-/Framework-Taskgraph nur als Dry-run geprüft, kein neuer iOS-Build oder Native-Compilerdownload.
- [x] Neue KMP-Compile-/Bundle-Aufgaben in den vorhandenen AppleDouble-Metadatenschutz aufgenommen. CI und lokaler Gate nutzen `compileAndroidHostTest` und echte `compileCommonMainKotlinMetadata` statt der alten übersprungenen Metadatenaufgabe; `allTests` bleibt erhalten. CI-Datei nur lokal bearbeitet, nichts gestartet.
- [x] Finaler Offline-Lauf mit Konfigurationscache erfolgreich: 73 Aufgaben, 2m29s; Android Debug-/Release-Lint ohne Befunde, Detekt, Debug-/AndroidTest-/Release-Kompilation sowie Shared-Hosttest-/Common-Metadatenkompilation bestanden. Statische Grenzen, YAML-/Shellsyntax und Whitespaceprüfung bestanden. Vier kleine zuvor fehlende öffentliche Bibliotheks-Metadaten für die echte Metadatenkompilation einmal nachgeladen; keine SDK-/Appinstallation oder Versionsanhebung.
- [ ] Separater SDK-XML-Metadatenhinweis bleibt sichtbar; keine globale Warnunterdrückung. Laufzeit-/Geräte-/Apple-Binärabnahme und funktionale Tests bleiben offen. Änderungen lokal/uncommitted auf Yotta, kein Push, Storeupload oder Liveeingriff. [Prüfbelege und Grenzen](ci.md#agpkmp-plugin-migration-local-only).

## API-37-Umstellung — lokal auf Yotta, 30.10.2026

- [x] App und Shared-Androidmodul kompilieren gegen SDK 37; App-Target auf 37 angehoben. `minSdk=26`, App-Version, AGP/Kotlin/JDK und Signierkonfiguration unverändert. Vorhandene SDK-Plattform genutzt, automatische SDK-Downloads beim Prüflauf deaktiviert. Keine Target-Warnungsunterdrückung oder Sicherheits-Ausnahme hinzugefügt.
- [x] Intro und Artist-Seite starten Medien nur bei sichtbarem Lifecycle. Artist-Hörprobe beim Verlassen gestoppt/zurückgesetzt, Hero-Video pausiert; Rückkehr verwendet bei gleicher URL das vorhandene Medienobjekt statt es erneut zu setzen. Zwei im Releasecompile aufgefallene alte OpenInNew-Icons auf AutoMirrored umgestellt; LTR-Darstellung und Ziele bleiben gleich. Statischer Medienguard ergänzt.
- [x] Abschließender Offline-Lauf erfolgreich: Debug-/Release-Lint, Detekt, Debug-/AndroidTest-/Release-Kompilation, 120 Aufgaben, 3m56s. Beide Lintberichte enthalten null Fehler, Warnungen und Hinweise; Target-SDK-Warnung behoben, nicht unterdrückt. Beide zusammengeführten Manifeste bestätigen Target 37/Minimum 26. Gerätefreie statische Prüfungen und `git diff --check` bestanden. Keine funktionalen Tests, Installation, Uploads oder Liveänderungen; weiterhin lokal/uncommitted.
- [ ] Eigenständige spätere Laufzeitabnahme: Intro-/Musikpause bei Hintergrundwechsel, Rückkehr/Audiofokus, große Fenster/Rotation/Chat-Tastatur, Anmeldung/Spotify-/Checkout-Rücksprünge und TLS-/SDK-Kompatibilität. Bestehende AGP-/KMP- und SDK-Metadaten-Toolinghinweise sind nicht Teil der Target-SDK-Warnung. [Details](ci.md#api-37-source-migration-local-only).

## Studio-Sichtbarkeit und Sprachabschluss — 30.10.2026

- [x] Studio-Einstieg in iOS/Android direkt unter dem Musikkopf und vor die Künstlerauswahl verschoben, auch bei Künstlersuche sichtbar. Kurzes lokalisiertes „Studio“, Regler-Icon, gefüllte Markenaktion und separate umbrechende Leistungsbeschreibung statt langem, zurückhaltendem Footerbutton nach Songs/Videos. Bestehendes Navigationsziel und Accessibility-ID bleiben erhalten; keine neue Datenabfrage oder Buchungsaktion.
- [x] Vier bestehende deutsche Hilfe-/Rechtstextabsätze in portugiesischen Ressourcen sinngleich übersetzt; Platzhalter erhalten, keine neuen Rechtszusagen. Sprachkorrektur ist keine rechtliche Freigabe oder vollständige Lokalisierungsabnahme.
- [x] Android: Offline-Lint, Detekt und Debug-/AndroidTest-Kompilation erfolgreich, 75 Aufgaben, 1m11s. Jetzt eine Lintwarnung (`OldTargetApi`), null Fehler/Hinweise. iOS: geänderte Swift-Datei syntaxgeprüft, kein vollständiger Xcode-Build und keine visuelle/gerätebezogene Abnahme. Gerätefreie statische Prüfungen und zusätzlicher Studio-Quellpositionsguard bestanden.
- [x] API-37-Voraussetzungen mit offiziellen Android-Unterlagen abgeglichen: Plattform 37.0 lokal vorhanden, eingesetztes AGP 9.1.1 kompatibel. Umstellung noch nicht vorgenommen; Audio-/Lifecycle-, große Fenster-/Rotations-, Netzwerk-/SDK-Kompatibilität benötigen eigene Prüfung. Keine zusätzliche Plattforminstallation, keine globale Warnunterdrückung.
- [x] Weiter ausschließlich lokal/uncommitted auf Yotta; kein Push, GitHub-CI-Start, Geräteinstallation oder Liveeingriff. [Nachweise und SDK-Folgeplan](ci.md#studio-follow-up-and-api-37-readiness).

## Android-Warnungsbereinigung auf Yotta — 30.10.2026

- [x] Lokaler Folgestand: 280 → 5 Lintwarnungen, null Fehler und null Hinweise (vorher fünf Autoboxing-Hinweise). Fünf Komponenten bekommen `modifier` als ersten optionalen Parameter; numerische Compose-Zustände nutzen primitive State-Typen. Warenkorb orientiert sich an tatsächlichen Fenstermaßen. Benachrichtigungskoordinator akzeptiert/speichert ausschließlich `Application`, nicht Activity-/Service-Kontexte.
- [x] 71 betroffene Bedienungstexte auf Portugiesisch/Spanisch korrigiert, Pluralformen für fünf Sprachen bereinigt, Anzeige-Typografie und Übersetzungskennzeichnungen korrigiert. Neun identische lokalisierte App-Namen und zehn unbenutzte Shopify-Ladetoasts entfernt; unveränderter zentraler Markenname bleibt erhalten. Kein Anspruch auf vollständige Lokalisierung.
- [x] Sechs bytegleiche Bildkopien durch Ressourcen-Aliase ersetzt; Originalbilder und Ressourcen-IDs bleiben erhalten. 39 gezielte Lintausnahmen ausschließlich für unveränderte ASCII-URI-/Schlüssel-/Codebeispiele und Spotify-ID-Fehlalarme dokumentiert, keine globale Deaktivierung oder neue Baseline. Die Warnungsreduktion besteht also nicht ausschließlich aus Laufzeitkorrekturen.
- [x] Abschließender Offline-Lauf: `lintDebug`, `detektAll`, Debug-/AndroidTest-Kompilation erfolgreich (75 Aufgaben, 59 Sekunden). Gerätefreie statische Prüfungen, Formatplatzhalter-Abgleich und `git diff --check` bestanden. Keine funktionalen Tests, Installation, Liveänderung, Push oder neuen GitHub-Läufe; Änderungen weiterhin lokal/uncommitted auf Yotta, veröffentlichter Stand unverändert `97cd0aac`.
- [ ] Zum damaligen Checkpoint blieben vier Sprachwarnungen in `values-pt` und eine Target-SDK-Warnung. Die vier Übersetzungen sind im anschließenden Studio-Folgeschritt erledigt; rechtliche Freigabe, Target-SDK-/AGP-/KMP-Migration und Geräte-/Performanceabnahme bleiben getrennte Aufgaben. [Technischer Nachweis und Grenzen](ci.md#android-warning-cleanup-local-only).

## Lokale Qualitätsfortsetzung ohne GitHub-Verbrauch — 30.10.2026

- [x] Android-Lintbestand nach Ursachen gruppiert statt Warnungen pauschal zu unterdrücken. Chat-Scrollbeobachtung auf abgeleiteten Neueste-Zustand begrenzt; Nachrichtenankunft prüft weiterhin den aktuellen Scrollstand im Effekt. Shop-Parallax liest Offset ausschließlich in der Grafikphase, ohne nachlaufendes Animationsziel; bei Reduce Motion bleibt die zusätzliche Verschiebung aus.
- [x] Berechtigungsdialog prüft Android 13 ausdrücklich unmittelbar vor POST_NOTIFICATIONS-Anfrage. Offline-Lint, Detekt, Debug-/AndroidTest-Kompilation und gerätefreie statische Prüfungen erfolgreich: 286 → 280 Warnungen, null Fehler, fünf Hinweise unverändert. Keine funktionalen Tests, Geräte-/Performance-/Pixelabnahme oder iOS-Änderung in diesem Schritt.
- [x] Keine Pushs, neuen GitHub-Läufe, Budgetänderungen, Installation oder Liveänderungen. Der veröffentlichte Quellstand bleibt 97cd0aac; diese Fortsetzung ist lokal/uncommitted auf Yotta.

## CI-Aufarbeitung auf Yotta — 30.10.2026

- [x] Drei Android-Lintfehler ohne Suppression behoben: SecurityException beim Pushposten und reaktive Sprachdarstellung in Settings. Vollständige lokale Android-CI-Aufgaben erfolgreich; null Lintfehler, 286 Warnungen und fünf Hinweise bleiben. Metadatenaufgabe war von Gradle übersprungen, keine vollständige Shared-Testabnahme.
- [x] Backendprüfungen an tatsächliche modulare Guards, Shopify-Stilllegung, acht genehmigte Artists und aktuelle Kalkulations-/Persistenzverträge angepasst: 74 Nodeprüfungen sowie vier zugehörige Emulatorfälle bestanden. Echte Emulatortransaktionen lassen nur eine von zwei letzten-Stück-Bestellungen zu; keine Aufweichung produktiver Rules/Finanzautorität.
- [x] CI-Summary propagiert fehlgeschlagene/abgebrochene Voraussetzungen; ausschließlich der Diagnosearchiv-Upload ist bei Quotenfehlern nichtblockierend, mit sichtbarer Warnung und sieben Tagen Aufbewahrung. Kein Artefakt gelöscht oder kostenpflichtiger Speicher aktiviert.
- [x] Veraltete interne Buildumleitung auf nicht-native externe Dateisysteme begrenzt; APFS-Buildausgaben tatsächlich auf Yotta nachgewiesen. Eigene Zwischenprodukte des ersten fehlgeleiteten Laufs bereinigt, Diagnose erhalten; vorhandenes JDK 21 statt erneuter Provisionierung verwendet.
- [x] Reparaturcheckpoint 97cd0aac auf main committed/gepusht und Remote-Ergebnis geprüft. GitHub verweigerte bereits den Jobstart wegen der Konto-/Abrechnungssperre; kein ausgeführtes Testergebnis. Keine Installation oder Liveänderung.
- [ ] Tatsächliche GitHub-Gesamt-CI weiter ausstehend. Nach rein lesender Kontoprüfung keine kostenpflichtige Freigabe; bis auf Weiteres keine neuen Pushs/CI-Läufe, lokal auf Yotta weiterarbeiten. [Prüfstand und Grenzen](ci.md#yotta-repair-checkpoint--2026-10-30).

## Sourcefreeze und Speicherbereinigung

Der [Archiv-/Bereinigungsvertrag](source-freeze-and-cleanup-2026-10-30.md) sichert die zuvor separaten KI-/Kosten-/Versionsdateien als Quellcheckpoint. Ziel sind gleicher main-Stand auf GitHub und lokal, zusätzlich überprüfte externe Source-/Git-Sicherung und ausschließlich regenerierbare Projektcaches. Kein neuer Deploy oder Storeupload, kein Löschen von Medien/Secrets/Finanzdaten. Konkrete Speicher-/Prüfsummenresultate siehe Übergabe, nicht aus diesem Plan ableiten.

## Handbücher und optionaler Einstieg

- [x] Achtteilige Offline-Tour aus einem gepflegten Hilfekatalog, Einstiege in Einstellungen und App-Hilfe beider Plattformen. Keine neue Hauptfläche oder Zusatzbibliothek; native Builds erfolgreich. Vier visuell geprüfte PDF-Handbücher mit insgesamt 16 Seiten, reproduzierbarer Generator und konkrete Kostenimportplanung ohne Aktivierung. [Umfang, Befunde, Rolloutvertrag](handbooks-and-rollout-2026-10-30.md).
- [x] Owner übernimmt Geräteabnahme. Ein alter manueller April-Billing-Snapshot wurde als Grund der aktuellen Kostenlücke identifiziert; neue Diagnose unterscheidet Zeitraumfehler von 0 EUR. Automatischer Billingimport bleibt gesondert einzurichten.
- [x] Nach ausdrücklicher Freigabe: 15 gezielte Serverexports bereitgestellt; private Ownerleserechte als eng begrenzte Live-Rules-Ergänzung nach 15 Emulatorassertionen veröffentlicht. Geräteindex READY, alle sechs Notificationexports ACTIVE samt Env-/Runtimefreigaben, Startkontingente 500 global/50 je Konto täglich. Keine Installation, Storefreigabe, Testpushs oder Replays. [Tatsächlicher Umfang/Rücknahme](handbooks-and-rollout-2026-10-30.md).
- [x] GitHub-Hygienepfad auf echte Dateischreibweise korrigiert und erfolgreich gelaufen. 147 Android-Detekt-Befunde vollständig im lokalen Stand beseitigt; Kotlin und Detekt danach erfolgreich, keine Regelabschwächung. Nach zusätzlicher Freigabe Rollen-Testmock um Collections/Transaktionen und Fixtureisolation ergänzt; alle acht lokalen Rollentests bestanden, produktive Rollenlogik unverändert. Tatsächliches Ergebnis der nachfolgenden Gesamt-CI separat prüfen; kein pauschales Gesamtgrün aus lokalen Tests.

## Konsolidierung Chat / Bestellungen / Benachrichtigungen

Der [Checkpoint mit Nutzer-, Entwickler- und Ownerperspektive](notification-commerce-checkpoint-2026-10-30.md) verknüpft Implementierung, Prüfbelege, Grenzen und geordnete Folgeziele. Alte „nicht committed“-Angaben sind historische Prüfstände, keine aktuelle Gitabfrage. Lokaler Commit ist weder Cloudfreigabe noch Storeupdate. Ältere KI-/Kosten-/Versionsänderungen bleiben separat.

## Benachrichtigungen: Verlauf-Fortsetzung 30.10.2026

- [x] iOS/Android: gleichartige Filter für geladene Chats/Bestellungen/Support/Ungelesenes, ehrliche Ausschnittzählung, explizites Gelesen-Icon ohne Zielnavigation. Kategorieentwürfe vor Refresh-Überschreiben geschützt, Verwerfen angeboten und unverändertes Speichern blockiert. Keine neue Pollingschleife oder Filterabfrage. Bestellabschluss als dedupliziertes Ereignis ergänzt, kein Zustellnachweis; alte Versandhinweise/Refunds bleiben unterdrückt. Vier lokale und 20 Emulatorfälle sowie gesamte gerätefreie statische Prüfung bestanden. [Umfang und Grenzen](notification-system-implementation-2026-10-30.md).
- [ ] Gerätesichtprüfung, globale echte Ungelesenzählung/Banner, native Kommunikationsfunktionen, Aufbewahrungsentscheidung und kontrollierter Live-Rollout weiterhin separat; nichts installiert oder live verändert.

## Merch-Status und Versand 30.10.2026

- [x] Ownerstatus-Picker auf iOS/Android angeglichen, nur aktuelle/nächste Stufe, gespeicherten Stand und Kundenvorschau sichtbar. Optionaler Carrier mit Nummer/HTTPS-Link, tatsächlicher öffentlicher Aktualisierungszeit und Kundenanzeige; Kosten einklappbar/privat, unveränderte öffentliche Daten werden nicht unnötig geschrieben. Korrigierte Versanddaten erzeugen ein eigenes dedupliziertes, weiterhin nicht live freigegebenes Benachrichtigungsereignis. [Ablauf/Grenzen](merch-order-progress-2026-10-30.md).
- [x] Vier lokale und sieben Emulatorfälle bestanden, inklusive echter Kunden-Livebeobachtung unter lokalen Rules und verweigerter fremder/privater Lese-/Schreibzugriffe. Kein echter Kauf, Lieferantenauftrag, Push, Deploy oder Geräteinstallation. Geräte-/Liveabnahme offen.

## Benachrichtigungen: Recherche und Planung 30.10.2026

- [x] Lokaler V1-Umfang umgesetzt: modulare callable-only Inbox/Präferenzen/Gerätegenerationen, Chat-/Kontakt-/Zahlungs-/Fulfillment-/Supportereignisse, begrenzter default-geschlossener Dispatch, Legacytokenfilter und operationsgebundene Kontobereinigung. Beide nativen Clients mit Verlauf/Kategorien, Permissionintegration, Empfangs-/Tapbrücke und serverautorisierter Zielauflösung. [Implementierung, Prüfnachweise und offene Ausbaustufen](notification-system-implementation-2026-10-30.md).

- [x] Native Permission-/Tokenpfade, Android Reminder-Only-Empfang, iOS-Delegaterouting-Lücke, Backendreminder und bestehende Kundenmail-Outbox geprüft. Aktuelle Apple-/Android-/Firebase-Primärquellen recherchiert; [vollständiger Plan](notification-system-plan-2026-10-30.md) trennt Vorschläge, Kosten, Privacy und Abnahme.
- [x] Geräte-/Logoutgenerationen, Kategorien/Präferenzen, ereignisbasierte Outbox und authentifiziertes Taprouting lokal implementiert; Android-Kotlin und iOS-Debugbuild erfolgreich, vier lokale und 18 Emulatorprüfungen bestanden. Neue statische Schichtprüfung im gemeinsamen Hygiene-CIpfad und modulare Exportliste nachgezogen. Kein Versand an echte Provider, keine Installation, Cloud-/Storeänderung oder Commit/Push.
- [ ] Praktische Geräte-/Zustellungs-/Offline-/Fokusabnahme, abgestimmte Aufbewahrung, Owneroberfläche und erweiterte Kommunikations-/Mute-/Badge-Funktionen separat ausführen; Livefreischaltung bleibt unautorisiert/aus. [Abgrenzung](notification-system-implementation-2026-10-30.md).

## Chat-Fortsetzung 30.10.2026

- [x] Nachrichtenspezifische native Menüs „Kopieren“/„Teilen“ mit lokalem Feedback, ohne Transkript-/Kontometadaten. Platform-IO in Adaptern, iOS-Menükopie localOnly/Android sensitive markiert (keine identische OS-Aufbewahrungszusage). Nachrichten- und Menü-Semantik getrennt, Absender und Zeitpunkt zugänglich; auch Support nutzt Metadatenaktionen. Gesprächsrefresh in beiden Aktionsmenüs, Androidkopf kompakter. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; keine Installation/Liveänderung, praktische Share-/Accessibility-/Pixelabnahme offen. [Umfang/Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Lokale Timeline-Hinweise für beobachtete neue Eingänge statt erfundener Unreadzahl; Suchauswahl verhindert Tail-Autoscroll, expliziter Neueste-Sprung setzt Hinweis und gemeinsam gehaltene Suchauswahl zurück. Android berücksichtigt Scrolloffset, Inboxkopfzeilen bei großer Schrift gestapelt. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; keine Installation/Liveänderung. iOS-Bottommarker-/Scroll-/Geräte-/Pixelabnahme ausdrücklich offen. [Details und Einschränkungen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Anfrageformulare als native Bausteine angeglichen; SDK-freie Handle-Normalisierung/Validierung auch im Feature-State, führendes @ möglich, eigener Handle mit Erklärung ausgeschlossen. Anfragefehler im offenen Androiddialog sichtbar, kein Wiedereinstieg während busy, Abbruch verwirft Eingabe nicht. Aktivitätsdarstellung heute/Uhrzeit, gestern/Label, sonst Datum angeglichen. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; keine Installation/Liveänderung, Geräte-/visuelle und funktionale Abnahme offen. [Details/Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Anfrage-/Block-/unbekannte Zustände in eigenen nativen Karten angeglichen, direkte Anfrageaktionen und deaktivierte Annahme bei gesperrtem Konto; Androidkarten bei großer Schrift scrollbar. Lade-/Leer-/Fehlerhinweiszustände getrennt und unnötige Nachrichtenabfrage für inaktive Kontakte in beiden Feature-States vermieden. iOS-Annahme nutzt aktualisierten Kontaktstatus. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; Geräte-/Funktions-/visuelle Abnahme offen. Keine Installation/Cloudänderung. [Details](chat-lifecycle-hardening-2026-10-26.md).

- [x] Suchtreffer auf beiden Plattformen sichtbar umrandet, Erstnavigation korrigiert, Trefferzahl vor Auswahl ehrlich dargestellt und Auswahl bei verschwundenem Treffer zurückgesetzt. Großschriftfreundlich getrennte Zähler-/Aktionszeilen; kompakter Gesprächsfehler mit separatem vollständigem Detaildialog statt verdrängender Meldung. Keine neuen Abfragen/Retries. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich, Geräte-/Pixel-/Funktionsabnahme offen; keine Installation/Liveänderung. [Grenzen/Details](chat-lifecycle-hardening-2026-10-26.md).

- [x] Nachrichtensuche in beiden nativen Gesprächen mit Lupe, geladener Trefferzahl, explizitem Ersttreffersprung und älterer/neuerer Treffer-Navigation. Keine zusätzliche Abfrage oder vorgetäuschte serverweite Suche; Ergebnisidentität per Nachrichten-ID, originaler Verlauf bleibt sichtbar. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich. Keine Installation/Liveänderung; visuelle und funktionale Geräteabnahme offen. [Umfang/Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Gemeinsame Composer-Präsentation mit 48er Sendekreis, 18er Rundung, fünf Textzeilen, UTF16-Zähler ab 1800, Kürzungs- und Versandhinweis; Androidbaustein extrahiert. Gesprächskopf Name/Handle, gekapselte Tagestrenner, Nachrichten-Gegenrand und initiale Android-Leseposition angeglichen. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; keine Installation/Liveänderung, Geräte-/Screenshotabnahme offen. [Details und verbleibende Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Native Inboxzeilen auf Android/iOS extrahiert und angeglichen: Initialen, echte Aktivitätszeit, explizite Anfrage-/Block-/Entwurfszustände statt reinem Namen/Handle. Unbekannter Status bleibt unbekannt, keine Online-/Unreadfiktion oder zusätzliche Abfrage. Finale Android-Kotlin-/iOS-Debugkompilation und statische Grenzen erfolgreich; Geräte-/visuelle Abnahme offen. Keine Installation/Liveänderung. [Umfang](chat-lifecycle-hardening-2026-10-26.md).

- [x] Gesprächsentwürfe auf iOS/Android in accountgebundenem Feature-State nach Gesprächs-ID getrennt; Sendebestätigung löscht nur unveränderten ursprünglichen Entwurf, kein stilles Kürzen langer Eingaben. Keine Persistenz-/Neustart-/Offline-Outboxzusage, keine zusätzlichen Firebasewrites. Finale Android-Kotlin-/iOS-Debugkompilation und statische Chat-/Shop-/Settingsprüfung erfolgreich. Keine Installation oder Liveänderung. [Umfang/Grenzen](chat-lifecycle-hardening-2026-10-26.md).

- [x] Gemeinsame Direktchat-UI weiter angeglichen: Tagestrenner, fokussierte iOS-Bubble, vergleichbare Breite/Rundung/Zeitdarstellung und expliziter Sprung zum neuesten Verlauf, ohne ältere Leseposition durch eingehende Nachrichten zu verdrängen. Keine zusätzlichen Serverreads/erfundenen Statusanzeigen. Android-Kotlin und vollständiger iOS-Debugbuild erfolgreich, Geräte-/visuelle Abnahme offen. Keine Installation/Liveänderung. Details im [Lifecycle-/UI-Paket](chat-lifecycle-hardening-2026-10-26.md).

- [x] Zusätzlich echten lokalen Zwei-Teilnehmer-Listenerfluss über Handler-Senden geprüft (1/1 bestanden, kein Polling). Server-Dokument-ID uid_requestID dabei auch für beide nativen bestätigten Sendebubbles vereinheitlicht, um Doppelanzeige beim Liveevent zu vermeiden. Finale Android-APK und unsignierter iOS-Debugbuild erfolgreich. Echtzeitregeln/Flag live, aber keine Geräteinstallation/-zustellungsabnahme oder öffentliche Storeveröffentlichung.

- [x] Nach ausdrücklicher Freigabe Echtzeit serverseitig aktiviert: eng auf Livebasis aufgesetzter Chat-Ruleset (keine weiteren lokalen Regeln mitdeployt), 13/13 Emulatorfälle bestanden, Rulesrelease und einzelner Runtimeflag samt Audit verifiziert. Android-APK und signierter iOS-Debugbuild erfolgreich. **Keine Installation** gemäß letzter Owneranweisung, kein Storeupload. Keine echte Zwei-Geräte-Abnahme oder garantierte Readkostengrenze; Firestore-App-Check nicht global erzwungen. Rollout-/Rollback-IDs und Restgrenzen im [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md).

- [x] Initialen Live-Verbindungsversuch auf beiden Plattformen auf 15 Sekunden begrenzt; danach Listenerende und manuelle Wiederverbindung statt Endlosspinner/Retry-Polling. Konkrete Fehler werden nicht durch Timeout überschrieben. Android-Kotlin nach finaler Änderung erfolgreich; iOS-Debugprüfung nach Build-DB-Konflikt neu gestartet, alter irrtümlicher Releasebuild beendet. Keine Cloud-/Rules-/Storeaktion. Siehe [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md).

- [x] Updatekandidat lokal auf 1.0.7/10059 für iOS/Android/VERSION angehoben; Releaseidentität/Firebasezuordnung beider Plattformen erfolgreich geprüft. Android-Releasebuild wegen fehlender Upload-Signierung korrekt gesperrt; kein Debugsignatur-Bypass. iOS-Releasekompilation gestartet. Kein Upload/Review/Release; Echtzeit-/Geräte-/Storeverfügbarkeit weiter Freigabeblocker. Maßgeblich: [Release-Runbook](release/store-upload-runbook.md).

- [x] iOS-Authlistener entfernt Liveabonnement aktiv beim Kontowechsel; Android-Callablefehler für Chat/Support/Owner verständlich vereinheitlicht, Cancellation bleibt Abbruch. Android-Kotlin und vollständiger unsignierter iOS-Debugbuild erfolgreich; statische Chat-/Shop-/Settingschecks bestanden. Vorheriger iOS-Ladezustandsbuild ebenfalls erfolgreich. Keine Liveänderung oder funktionale Geräteabnahme. Details im [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md).

- [x] Initiale Inboxbereitschaft auf Android/iOS nach erfolgreichen Abruf verschoben; iOS-Verbindungsanzeige ohne Profil entfernt und wartende Kontakte ohne unnötige Nachrichtenverbindung korrekt angezeigt. Keine zusätzlichen Reads oder Liveänderungen. Android compileDebugKotlin und Chat-/Shop-/Settingsstatik erfolgreich; iOS-Build bei Übergabe noch laufend. Siehe Fortsetzung im [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md). Geräteabnahme/Release weiter offen.

Statusdefinition: `[x]` bedeutet im Quelltext umgesetzt, nicht getestet, installiert oder veröffentlicht. Funktionale Abnahme übernimmt der Betreiber; keine automatischen Tests ohne neue Freigabe. Kein Cloud-Rollout aus einer Quelltextfreigabe ableiten.

Verbindlicher Gesamtplan ab 22.10.2026: [app-parity-master-plan-2026-10-22.md](app-parity-master-plan-2026-10-22.md).
Consumer-KI, Abos, Planung, Erinnerungen und Betrieb: [consumer-workflow-subscription-cost-master-plan.md](consumer-workflow-subscription-cost-master-plan.md). Enthält aktuelle Quelltextbefunde und P0–P4; nicht als bereits implementierte Gesamtintegration lesen.
P0–P7 trennen Routenvertrag, Funktionsparität, Betreiberabnahme und Auslieferung.
Bestehende Häkchen sind keine Gesamtfreigabe; frühere visuelle Betreiberchecks werden anerkannt.

## Gezielte Livekorrektur 2026-10-25

## Messenger und KI-Diagnose 2026-10-26

- [x] Lokale Chat-Lebenszyklushärtung: iOS-Verbindungen nur aus sichtbarer aktiver View, Android-Generationen gegen verspätete Events nach Abbruch/Navigation/Sperre, iOS-Auswahlprüfung nach manuellem Read. Statische Chatprüfung bestanden; Build-/Abnahmegrenzen im [Lifecyclepaket](chat-lifecycle-hardening-2026-10-26.md). Kein Live-/Rules-/Kostenwechsel.

- [x] Android-Owner-Chatbereiche lokal nachgezogen: gemeldete Ausschnitte/Entscheidung/Chatkontosperre mit Begründung und Bestätigung; Betriebsstatus, Tagesgrenzen und Pause mit Serverrevision. Accountgebundener Callable-only-Adapter, keine privaten Vollchatqueries oder Erstfreischaltung. Statische Grenzprüfung erweitert; Build-/Abnahmestatus im [Owner-Paritätspaket](android-chat-owner-parity-2026-10-26.md). Kein Rollout/Installation/Storeupdate.

- [x] Android-Supportgegenstück lokal ergänzt: eigene/zugewiesene/Owner-Queue, Anliegenformular mit stabiler Wiederholungs-ID, revisionsgebundene Zuweisung/Übernahme/Schließen, serverfreigegebene Unterhaltung mit Nachrichtenpaging und sicherer Sendewiederholung. Schichten/Callable-only-Guard erweitert. Kein Live-Supportversprechen, keine Cloud-/Rules-/Kontoänderung. Build und Restpunkte: [Android-Support](android-support-parity-2026-10-26.md).

- [x] Fehlenden Android-Nutzerchatkern lokal ergänzt: Home-/Settings-Einstieg, SDK-freie Verträge, accountgebundener Callable-/Liveadapter, eigene VM, Inbox/Profile/Anfragen/Threads/Senden/Block/Meldung/FAQ und foregroundgebundene Livefenster. Beide Plattformen mit MetadataChanges-Listenern gegen fehlende reine Serverbestätigung; iOS-Zeichenlimit auf Server-UTF16-Vertrag abgeglichen. Android Debug-APK und iOS-Debugbuild erfolgreich, Chat-/Shop-/Settingsstatik bestanden. Kein Deploy/Installation; Support/Owner-Moderation/Readkosten/Abnahme/übrige Screens bleiben offen. Siehe [Android-Messenger-Parität](android-messenger-parity-2026-10-26.md).

- [x] Betreiberfehler nach Textmigration konkret nachgewiesen: Genkit baut falsches `eu-aiplatform.googleapis.com`, HTTP 400. Fokussierten Text-REST-Transport mit offiziellem EU-Multiregionhost, ADC, vorhandenen Grenzen und Delta-Streaming ergänzt; 9 lokale Routen-/Transportfälle bestanden. Ausschließlich `generateAiText` erneut bereitgestellt, ACTIVE `generateaitext-00026-nuf` separat bestätigt (07:26 UTC). Kein Global-Fallback, keine zusätzlichen Providerläufe, 2-EUR-Gemeinschaftsreservierung unverändert. Echter Reply weiterhin vom Betreiber zu bestätigen. Details im [Transportnachtrag](vertex-text-migration-2026-10-26.md).

- [x] Nach separater Ownerfreigabe KI-Textmigration und 2-EUR-Gemeinschaftsreservierung lokal/emuliert geprüft (4+5 Fälle), ausschließlich `generateAiText` erfolgreich bereitgestellt und ACTIVE-Revision `generateaitext-00025-fex` separat bestätigt. Gemini 3.5 Flash-Lite/EU, 32k UTF-8-Kontext, 1024 Ausgabetokens, Minimal-Thinking, kein automatischer Textfallback, 0,03-EUR-Reservierung pro Request, maximal 66 angenommene Requests je UTC-Monat über alle Rollen. Keine neuen Preise/anderen KI-Deploys/Rules/Modellaufrufe. Erster echter Appreply und Agent-/Bildmigration offen. Siehe [Modellmigration und Kostenvertrag](vertex-text-migration-2026-10-26.md).

- [x] Erster iOS-Messengerumbau im Quelltext: nichtblockierende Oberfläche, Sende-/Ladezustände getrennt, serverbestätigtes Senden ohne zusätzlichen Reload, Verlauf unten und kontrolliertes Nachführen. SDK-freie Liveverträge, eigene Firebasebeobachtung und Vordergrund-/Navigationslebenszyklus; begrenzte Inbox-/Nachrichtenfenster und standardmäßig geschlossene, mitgliedschaftsgebundene Read-Rules. iOS-Build und statische Chatprüfung bestanden; genehmigte lokale Rulesfälle ausgeführt. Siehe [Umsetzung und Grenzen](messenger-realtime-and-ai-diagnosis-2026-10-26.md).
- [ ] Vor Echtzeitrollout: Read-/Reconnectkosten und App Check für direkte Firestorelistener, Geräte-/Mehrgeräte-/Offline-/Accountwechsel-/Listenerentzugsabnahme, Androidparität, neue App und gesonderter Rules-/Gate-Rollout. Direkte Listener unterliegen nicht den bisherigen Callable-Tageszählern. Kein vollständiger Messenger-/Kostenschutz behauptet.
- [x] KI-Ausfall lesend konkretisiert: Livefunktion vom 13.10., zwei aggregierte NOT_FOUND-Fehler für Vertex gemini-2.5-flash-lite; Google bestätigt Retirement 20.10.2026. Keine Prompts ausgegeben, kein Modellaufruf/Deploy. Modell-/Region-/Preis-/Guardmigration weiterhin offen, KI nicht als repariert markiert.

## Fortsetzung der Punkte vom 25.10.2026

- [x] Chat ohne Clientupdate: unabhängige Admission-/Setup-/Kontaktreads in derselben Transaktion parallelisiert, Limits/Auth/App Check/Löschbarrieren und Antwortverträge unverändert. Statische Syntax-/Chat-/Shopguards bestanden; gezielter Deploy `directChat` erfolgreich, ACTIVE-Revision `directchat-00002-jev` separat bestätigt. Keine funktionalen Tests/realen Nachrichten, keine gemessene Ladezeitverbesserung; Clientcall-Kette, US-Region und Kaltstart bleiben. Siehe [Chat-Serveroptimierung](direct-chat-server-latency-2026-10-25.md).

- [x] Nach ausdrücklicher Owner-Livefreigabe vorhandenen Nicht-Owner-KI-Tagesguard gezielt konfiguriert: `adminConfig/aiRuntime.costGuardEnabled=true`, `costGuardrails.dailyBurnCapMicros=100000`, atomarer Commit mit Versionsvorbedingung/Audit und erfolgreichem Readback am 25.10., 16:17 UTC. Keine Store-/Billing-/Rulesänderung, kein Functionsdeploy oder Modellaufruf. Schätzwerte, Owner-Ausnahme und großzügiger Fehlerfallback bleiben Einschränkungen; kein vollständiger 5-EUR-Schutz. Details im [Betriebskostenvertrag](owner-operating-cost-policy-2026-10-25.md).

- [x] Owner-Betriebsvorgabe zentral lokal hinterlegt: 5-EUR-Eigenzuschuss als Richtwert, keine garantierte Rechnungssperre, keine automatische Finanzierung aus Bruttoumsätzen, unbekannte Kosten nicht 0. Statischer Konfigurationsvalidator ergänzt. Noch keine Laufzeitanbindung, Warnung oder Cloudänderung; separater 15-EUR-Owner-KI-Guard unverändert. Siehe [owner-operating-cost-policy-2026-10-25.md](owner-operating-cost-policy-2026-10-25.md).

- [x] Abo-Sicherheitskern im Quelltext: positiver serverseitiger Preisfloor statt Nullschätzung, transaktionale Mengen-/EUR-Reservierung je bestätigter Monatsperiode, stabile Request-ID, erneute Vertrags-/Plan-/Lifecycleprüfung, private Ledger und explizites deaktiviertes Rolloutgate. Apple-Periodenstart aus verifiziertem Kaufdatum ergänzt. Vom Owner freigegebene 18 lokale + 8 lokale Firestore-Emulatorfälle bestanden; kein Provider-/Kauf-/Liveaufruf aus den Tests. Noch kein Deploy/Flag/Preiswechsel. Siehe [paid-ai-period-protection-2026-10-25.md](paid-ai-period-protection-2026-10-25.md).
- [ ] Vor Aktivierung: tatsächliche Modell-/Regionsmigration, verifizierte Routenpreise und Requestobergrenzen, konkrete Kundenkontingente/Bestandsmigration/UX, Google-/Stripeperioden, Proration/Reconciliation/Retention und Store-Kaufabnahme abschließen. Keine vollständige Abo-Freigabe aus dem Sicherheitskern ableiten.

- [x] KI-Abo-Preis-/Leistungsprüfung rein lesend: Apple DE Creator 4,99 EUR, Studio 9,99 EUR, angezeigte Erlöse dokumentiert; Google-Händlerkontosperre, leere Android-Produkt-IDs, tägliche statt monatliche Quoten, teilweise gleiche effektive Plangrenzen und veraltete Modell-Defaults als Freigabeblocker erfasst. Reproduzierbare Cent-Kalkulation mit ausdrücklich vorgeschlagenen Kostenannahmen; keine Preis-/Quota-/Storeänderung. Siehe [ai-subscription-price-audit-2026-10-25.md](ai-subscription-price-audit-2026-10-25.md).

- [x] Berichtserstellung und Billing-Quellenalter im Quelltext getrennt: Monatsbezug, Quellenzeit, fehlend/unbekannt/veraltet/gemeldet; fehlend ist nicht 0 EUR. Projektkosten und KI-Verbrauch getrennt. YouTube-Privatkonfiguration live nicht vorhanden, bestehender Blueprint nicht als fertige Appautomatik darstellen. Metadatenprüfung ohne BigQuery-Query/Ressourcenaktivierung. Siehe [catalog-and-briefing-freshness-2026-10-25.md](catalog-and-briefing-freshness-2026-10-25.md).

- [x] BADMEN — FULL SONG (`3ZJETr5N7f0`) mit Versionsvorbedingung live reversibel archiviert; öffentliche/Homeflags deaktiviert, aktive Abspiel-URLs unter `retiredSource` gesichert und geleert. Readback bestätigt. Andere BADMEN-Inhalte unverändert. Beide vorhandenen Adapter verwerfen URL-lose Karten auch für Owner. Seitenneuladung/Serverabgleich erforderlich; kein Gerätetest.
- [x] App-Ownerbriefing über fokussierten kanonischen Router direkt aus Firebase, ohne Activepieces-/KI-Aufruf. Owner-/Konto-/Datum-/Zielprüfung; Teamtext nur aus ausdrücklich freigegebenen Zusammenfassungen. Sechs ausgewählte Briefing-/KPI-/Gateway-Functions erfolgreich live aktualisiert, einschließlich früherer Künstler-/KPI-Datenkorrekturen. Keine pauschale Backendbereitstellung.
- [ ] Tatsächlichen neuen App-Bericht durch Owner abnehmen; aktuelle Billing-/Analyticsquellen, verifizierte Release-IDs, externe Activepieces-Flowausgaben und automatische Videoprüfung/Reuploadfreigabe weiterhin offen. Details: [briefing-and-badmen-live-fix-2026-10-25.md](briefing-and-badmen-live-fix-2026-10-25.md).

## Entfernte Videos und bestätigte Reuploads 2026-10-24

- [x] FAQ-Helfer: 15 kuratierte Fragen in gemeinsamer Quelle, generierte Swift-/Kotlin-Offlinekataloge, lokale Suche/Aufklappen und E-Mail-Handoff; iOS-Share. Bestehenden KI-FAQ-Default auf gemeinsame Faktenbasis umgestellt statt zweiten bezahlten Bot. Keine Livekonto-/Zahlungszusagen, kein Modell-/Activepieces-Aufruf durch lokale Hilfe. Nicht installiert/deployed; Owner-Live-CRUD und vollständige visuelle/Sprachparität offen. Siehe `faq-helper-2026-10-24.md`.

- [x] Supportunterhaltung im Quelltext: Nachrichten erst nach Übernahme, nur Requester/aktuell zugewiesener Bearbeiter, Reihenfolge/Pagination/Retry-ID/Sendelimits; iOS-Unterhaltung und zugewiesener Support-Arbeitsplatz. Nicht zugewiesener Owner liest keine Transkripte. Löschung entfernt Supportnachrichten vor Ticketkopf. Neun lokale Supportfälle und iOS-Build bestanden, kein Deploy/Installation/Push/echtes Live-Presence-System.

- [x] Erste separate Supportanfrage-/Zuweisungsschicht: iOS-Kontaktentry und Owner-Eingang, SDK-freie Verträge/Store, authgebundener Callableadapter, serverseitige Rollen-/Revisions-/Quotenprüfung, stabile Anfrage-ID, Löschintegration im Quelltext. Sieben Support- plus 17 bestehende lokale Chatfälle bestanden, iOS-Build erfolgreich. Gate aus, kein Deploy/Installation; noch kein Supportnachrichten-/Livekanal. Siehe `support-request-workflow-2026-10-24.md`.

- [x] Ownerbestätigter erster Chat-Liverollout: directChat/Moderation/Operations neu, deleteCurrentUserAccount gezielt aktualisiert. Freigaben und Limits 3.000/500 appweit, 200/50 je Konto atomar geschrieben und zurückgelesen; Support/Retention bestätigt. Endpunkt antwortet unauthentifiziert 401 statt 404. Keine Messages/Profil-/Löschaktionen ausgeführt, kein Store-/Rules-/Hosting-/Reminder-/Briefingrollout. Details `release/chat-first-rollout-2026-10-24.md`; echte Zwei-Konten-Geräteprüfung und Android weiter offen.

- [x] Kostenloser Textchat erhält Owner-Betriebssteuerung im Quelltext: eigener App-Check-/Ownerclaim-Callable für Status, revisionsgeprüfte Limitänderung und Pausieren mit Audit; iOS-Ansicht über Chatmoderation. Keine Freischaltung/Euro-Kostenzusage/Liveänderung. 17 lokale Tests bestanden; ergänzende Emulator-/Buildresultate unter `chat-owner-controls-2026-10-24.md`.

- [x] Nach ausdrücklicher Freigabe gezielte Chatprüfungen: 12 lokale Tests plus 5 Firestore-Emulatortests bestanden (Deduplizierung, finale Quotenkapazität unter Parallelität, Blockieren/Senden, Löschbarriere/Purger und Clientdeny auch mit Ownerclaim). Blockieren/Melden erhält separaten begrenzten Sicherheitspfad unabhängig vom normalen Tageskontingent. Kein Deploy/Cloudchat; Grenzen unter `chat-local-verification-2026-10-24.md`.

- [x] Rein lesender Live-Updateabgleich: Chatfunctions fehlen; Runtime-Freigaben/Chatlimits fehlen; aktueller Billingbeleg fehlt (vorhandener Snapshot April 2026); externer Musiklookup ist bereits false. Maskierter wiederverwendbarer Readiness-Reader ergänzt. Kein Deploy/Flowstart/Modellaufruf. Siehe `release/chat-briefing-update-readiness-2026-10-24.md`.

- [x] Originalbriefing ausgewertet: Auth-Anmeldungen nicht mehr als Appaktivität, unvollständige Orderstichprobe nicht als voller Umsatz, keine rohen Einzelkontodetails oder unbelegte Abo-/Betriebsfreigaben im Bericht. Korrigierte Firebasequelle hat Vorrang vor längerem Activepieces-Text; Fehler der kanonischen Quelle führt nicht zum ungeprüften Ersatz. Quellstand, kein Deploy; Backendsyntax und Briefing-Grenzen bestanden.

- [x] Nach Ownerbefund Briefing-Integritätskorrekturen im Quelltext: externe Artist-Namenssuche unabhängig von Altconfig deaktiviert, null/leere/Boolean-Billingbeträge nicht als 0, explizite EUR-Währung bei Projektsnapshots; Android-Teamfallback aus privatem/unbeschriftetem Text entfernt und laufende Workflows nicht als fertig dargestellt. Kein Deploy/Installation. Vollständiger Inhaltsaudit offen: `briefing-data-integrity-2026-10-24.md`.

- [x] Chat-Kostenadmission im aktiven Backendpfad verdrahtet: explizite runtime-sanitized globale/Konto-Tagesaktions- und Sendeversuchsgrenzen, transaktionales privates Tagesaggregat, ungültige Zähler fail closed. Keine produktiven Limits gewählt/geschrieben, kein Deploy. Betrieb und korrigierte Zugriffsschätzung: `chat-controlled-rollout-2026-10-24.md`.
- [ ] Chat-Livebereitstellung, Owner-Limitoberfläche, Android, Sicherheitskanal bei erreichtem Kontingent und funktionale Abnahme offen; neue Quoten sind kein Euro-Gesamtdeckel.

- [x] AP-Free-Kostenvertrag und dreistufiges Betriebs-/Kalkulationshandbuch ergänzt. SDK-freie Admission-/Deckungsbeitragsarithmetik lehnt unbekannte Kosten/Währung/Usage ab, berücksichtigt Lauf-/Parallelitäts-/Monatsgrenzen plus Reserve. Keine aktiven Limits verändert; Gateway-/Owner-UI-Anbindung und transaktionale Reservierung weiterhin offen. Siehe `automation/activepieces-operating-and-cost-handbook.md`.

- [x] Erste P0-Schicht: Reminder-Scheduler delegiert an injiziertes Deliverymodul, private transaktionale Versandreservierung, kein automatischer Nutzerabschluss nach Push und kein blindes Replay unklarer Versuche. Syntax und gezielter Quellguard; kein Deploy/Push/Funktionstest.
- [ ] Reminder-Deliveryqueue, Revision/Neuterminierung, Claim-Recovery, Kontolöschbereinigung und Client-Zustände weiterhin zwingende Rollout-Sperren. Begrenzter Legacy-Scan ist keine skalierbare fertige Queue. Siehe `reminder-delivery-foundation-2026-10-24.md`.

- [x] Owner-Briefing-Sharing: vorhandenes serverseitiges Erstellungsdatum auf iOS/Android anzeigen, von KPI-Quellzeit unterscheiden; WhatsApp-/Copy-/Share-Export mit Titel, Metadaten und Snapshot-Hinweis. Android-Fehler-/Leerantworten nicht teilbar. Keine neue KI, keine Listener, kein Cloud-/Activepieces-Deploy. Kosten-/Realtimevertrag unter `automation/owner-live-data-cost-contract-2026-10-24.md`.
- [ ] Echter accountgebundener Owner-Livestatus, kanonische deduplizierte KPI-Aggregation, geprüfter Activepieces-Tarif und serverseitig erlaubnisbegrenzte Live-Link-Ansicht bleiben offen; Textnachrichten in WhatsApp aktualisieren sich nicht nachträglich.

- [x] Chat-404 am konfigurierten öffentlichen Endpoint rein lesend bestätigt (24.10.2026). iOS unterscheidet fehlenden Dienst von nicht gefundenem Kontakt und zeigt verständliche Dienst-/Anmelde-/Limit-/Timeoutmeldungen. Initialer Fehler führt nicht in die Profilanlage. Keine Cloudbereitstellung, keine Aktivierungsflags, keine Gesprächsdaten gelesen/geändert. Swift-Parse und statischer Chat-Guard bestanden; funktionale Fehlerpfade nicht getestet.

- [x] iOS-Chat-Einstieg zusätzlich als beschriftete Home-Zeile direkt unter dem Hero eingebunden; vorhandene Inbox-/Loginroute wiederverwendet, keine erfundenen Ungelesen-/Zustellungsanzeigen. Kein Serverflag verändert und keine Cloudfreischaltung. Statischer Chat-Guard und Swift-Parse bestanden; keine Funktionstests.
- [ ] Nutzerchat bleibt ein eigener Fertigstellungsschritt: Serverrollout/-freigabe samt Moderation/Löschung, Android-Oberfläche, Push und funktionale Abnahme sind nicht durch den sichtbaren Einstieg erledigt. Siehe `direct-chat-2026-10-17.md`.

- [x] SDK-freie Verfügbarkeitspolicy an die Syncvorschau angeschlossen: unbekannte Provider-/Netzfehler, wiederholt nicht auflösbare IDs mit mindestens 24 Stunden Abstand, privat/nicht gelistet, Embed-Sperre und wieder verfügbar unterscheiden. Keine automatische Sichtbarkeitsänderung oder Löschung.
- [x] Separater Reupload-Plan mit expliziter Alt-ID/Version, frischem Draft-Fingerprint und zu erhaltender Werk-/Song-/Creditidentität. Maximal 30 Statusänderungsvorschläge/Lauf zusätzlich reserviert, gleiche Metadatenabrufe statt neuer Providerkosten. [Vertrag und Grenzen](youtube-removal-and-reupload-lifecycle-2026-10-24.md).
- [ ] Persistenter versionsgeprüfter Status-/Ersetzungswriter, autorisierte Ownerentscheidungen, Kundenzustände, Runtime-/Kosten-/Mehrgeräteabnahme weiterhin offen. Keine Liveänderung/Installation und keine funktionalen Tests.

## Kostenbegrenzte Upload-Freigabe: erste Backend-Schicht 2026-10-24

- [x] Fünf getrennte Syncmodule: SDK-freie Regeln, offizieller begrenzter API-Transport, Vorschauplan, transaktionale Tagesreservierung und private Create-only-Entwürfe. Default aus; ein gemeinsamer Tageslauf, 20 API-Anfragen/30 Entwürfe und separate 30 Freigabeversuche pro UTC-Tag vorgesehen. Keine automatische Veröffentlichung/Archivierung, keine KI oder Videodateien.
- [x] Kosten-/Freigabevertrag mit Quota-/Operationsszenarien, separaten Firebase-Kosten und ausdrücklich fehlender Euro-Garantie dokumentiert: [youtube-sync-cost-and-approval-2026-10-24.md](youtube-sync-cost-and-approval-2026-10-24.md). Gezielte statische Grenzen ergänzt.
- [ ] Noch nicht exportiert/aktiv: Ownerendpunkte/Autorisierung, begrenzte persistente Orchestrierung, Freigabe-/Ersetzungstransaktionen, native iOS-/Android-Owneroberflächen, Runtime-/Billing-/Mehrgeräte-Abnahme und realer Tarif-/Kontingentabgleich. Kein Deploy/Installation und keine neuen Provideraufrufe aus den Syncmodulen.

## Rein lesender Videolink-Abgleich 2026-10-24

- [x] Authentifizierter öffentlicher Katalogabgleich: 88 öffentliche Dokumente, 84 YouTube-Verweise. 81 oEmbed-Metadatenantworten erfolgreich; BADMEN Full, BADDEST Part 01 und LIFESTYLE Hook liefern oEmbed 404 und auf der Watch-Seite „Video nicht verfügbar“. Andere BADMEN-Clips/Song-Eintrag nicht gleichgesetzt. Frühere anonyme 403-Auflistung umgangen durch berechtigten CLI-Lesepfad, ohne Rulesänderung.
- [ ] Reversibles Ausblenden und bestätigter Reupload-Link separat freigeben. Keine Liveänderung/Installation aus dem Check. Bericht: [public-video-link-audit-2026-10-24.md](public-video-link-audit-2026-10-24.md).

## Gerätefeedback: Main Artists, Markenlink und KI-Löschung 2026-10-24

- [x] Adnan/J3r-ry bleiben Main Artists statt öffentlicher Doppelanzeige unter Kollabos; gespeicherte Informationen/Rollen unverändert. Topracks bestätigten Highlightclip lokal normalisiert. Home-ZweiZwei-Link von JANNOs Artist Page entkoppelt, beide Plattformen.
- [x] KI-Sessionlöschung in servergelesene 200er-Seiten aufgeteilt, Auth-/Abbruchprüfung und alte UUID-Schreibweisen berücksichtigt; Sessionköpfe zuletzt löschen. Keine tatsächlichen Nutzerchats gelöscht. Android-Kotlin und vollständiger unsignierter iOS-Debug-Build erfolgreich; Sourceguard ergänzt.
- [ ] Konkrete Laufzeitursache der gemeldeten Löschmeldung, mehrgerätefeste Löschmarker, aktuelle Social-/Inhaltsmigration und neue Geräteinstallation offen. Details: [artist-placement-home-and-history-fixes-2026-10-24.md](artist-placement-home-and-history-fixes-2026-10-24.md).

## Portfolio-Discovery und gemeinsame Raumtiefe 2026-10-24

- [x] Kollabo-Suche sowie extrahierte native Portfolio-Komponenten in iOS/Android: explizite öffentliche Zuordnung, deduplizierte YouTube-IDs, Werksuche, Treffer/Reset, leere Credits separat von leeren Suchtreffern. Vier Clips initial und jeweils vier weitere lokal einblenden; kein neuer Firebase-Abruf. Bestehende Einzel-/Socialaktionen erhalten.
- [x] Gemeinsame Atmosphären mit fünf abgeglichenen Horizont-/Vordergrund-Tokens ergänzt, ohne zusätzliche Medien/Timer. iOS-Kontrast-/Transparenzfallback; entsprechende Android-Systemanbindung offen. Vollständiger unsignierter iOS-Debug-Build und Android-Release-Kotlin erfolgreich; gezielter Portfolio-/Tokenguard ergänzt.
- [ ] Vollständige Live-Werkinventur, stabile Personen-/Credit-IDs, appweite visuelle/Performance-/Accessibility-Abnahme und echte Player-Rückkehr offen. Kein Deploy oder Installation. Details: [portfolio-discovery-and-spatial-depth-2026-10-24.md](portfolio-discovery-and-spatial-depth-2026-10-24.md).

## Betreiberangaben und Credit-/Pseudonymgrenzen 2026-10-24

- [x] Owner-bestätigten Betreibernamen in lokalen Legal-/Rechnungsdefaults und Editor-/Kontakttexten beider Plattformen korrigiert; alte exakte Standardwerte nur zur Migrationserkennung erhalten. Keine bestehenden Rechnungen oder Live-Konfigurationen geändert.
- [x] Lokale KI-Hilfetexte verweisen für Betreiberangaben auf aktuelles Impressum; keine öffentliche Pseudonymauflösung, Produktion getrennt von Nicma-Mix/Master und Rechtezuordnung. Neue statische Konsistenzprüfung; Android-Release-Kotlin, vollständiger unsignierter iOS-Debug-Build und gerätefreie Prüfungen bestanden.
- [ ] Rechtliche Livefreigabe, Geschäftsanschrift/Rechtsform, Steuerkennung, werkbezogene Credits/Nutzungsrechte und Anonymitätsprüfung weiterer Datenquellen offen. Keine Zusage „rechtssicher“. Details: [legal-identity-and-production-boundaries-2026-10-24.md](legal-identity-and-production-boundaries-2026-10-24.md).

## Personen, Werke und räumlicher Gesamtvertrag 2026-10-24

- [x] Aufklappbare explizit zugeordnete YouTube-Werkauswahl pro Kollabo in iOS/Android; bestehende Social-/Einzellinkaktionen erhalten. Namenvergleich ist noch kein stabiler Personen-ID-Vertrag. Vollständiger iOS-Debug-Build, Android-Release-Kotlin und statische Guards bestanden.
- [x] Rein lesendes öffentliches Kollabo-Inventarskript und appweiter Inhalts-/Raumvertrag ergänzt: [universe-content-and-spatial-experience-2026-10-24.md](universe-content-and-spatial-experience-2026-10-24.md).
- [ ] Vollständige aktuelle Liveinventur: Videoauflistung antwortet HTTP 403. Keine Berechtigungen geändert; fehlende Socials/Produktionscredits nicht erfunden. Stabile Personen-/Rollenbeziehungen, appweite räumliche Umsetzung und visuelle Abnahme bleiben offen. Keine Liveänderung/Installation.

## Medienfluss und Katalogqualität 2026-10-24

- [x] Zusammenhängendes iOS-/Android-Medienpaket: validierte YouTube-Links, tatsächlicher Android-App-Referer, Lade-/Fehler-/Langsamzustände, manuelles Neuladen und Rückmeldungen außerhalb des Players. Android-Katalog deutsch/englisch lokalisiert, Treffer/Videozahlen pluralisiert, Formatfilter umbrechend; horizontale Künstlerleiste erhalten. Hörproben-Buffering auf Android mit begrenztem Wartezustand. Details: [media-flow-quality-2026-10-24.md](media-flow-quality-2026-10-24.md).
- [x] Android-Release-Kotlin, vollständiger unsignierter iOS-Debug-Build und gerätefreie statische Qualitätsprüfungen erfolgreich. Keine funktionalen Tests, Installation oder Liveänderung.
- [ ] Echte Wiedergabe, Netzwechsel, Hintergrund/Rückkehr, große Schrift und Anbieterbeschränkungen abnehmen. Webdokument geladen bedeutet nicht Video abspielbar; Android-Positionswiederherstellung und vollständige App-Parität bleiben offen.

## Pausenstand 2026-10-16

### Plattformangleichung 2026-10-20

- [x] Optionalen verschlüsselten Android-Kontakt-/Adressentwurf mit bestätigtem Speichern/Übernehmen/Löschen, Kontoabgrenzung und eingeklapptem Einstieg ergänzen; Kontoänderung leert Formular, Profilupdates überschreiben keine laufenden Eingaben mehr. Keine Zahlungsdaten/Liveänderung. Release-Kotlin/Gesamtstatik bestanden; iOS-UI-Vertragsabgleich, Lokalisierung und Laufzeitabnahme offen.

- [x] Normalen Android-Warenkorb vor Checkout verschlüsselt je Gast/Konto sichern; serverseitige Katalogrekonstruktion bei Start/Kontowechsel, generationengebundener Restore, keine stille Teilwiederherstellung. Gastmerge ohne Mengensummierung, Retry/Verwerfbestätigung, Bestellstart bei unsicherer Sicherung sperren. Release-Kotlin/Gesamtstatik bestanden; keine Liveänderung, Formularpersistenz und Laufzeitabnahme offen (android-cart-persistence-2026-10-22.md).

- [x] Checkout-Auswahl (Produkt-/Varianten-ID, Farbe/Größe/Menge) atomar mit Anfrage vor Netzstart sichern; nach bestätigt unbezahltem Abschluss aus Serverkatalog mit Preis-/Währungs-/Bestandsprüfung wiederherstellen, gefüllten Warenkorb nicht überschreiben. Explizites Verwerfen nur nach terminalem Servernachweis. Gewöhnlicher Warenkorb vor Checkout/Formulare weiterhin nicht persistent. Erste Shell-Routenaufnahme dokumentiert, vollständiges P0 offen.

- [x] 22.10.: Android-Checkoutreferenzen verschlüsselt/kontogebunden und atomar vor V2-Start sichern; offene Vorgänge sperren Neubestellungen, Server-Recovery/Owner-/Session-Abgleich und bestätigter Abschluss nicht angenommener Anfragen. Rücksprünge sind kein Zahlungs-/Stornonachweis. Recoverykarte auch ohne Warenkorb; gezielter Sourceguard. Kein Deploy/Livekauf; vollständige Auswahlpersistenz, Backendkompatibilität und Provider-/Prozessabnahme offen (android-checkout-reference-recovery-2026-10-22.md).

- [x] 22.10. größerer Ownerblock: zusätzliche einzelne Varianten anlegen (stabile Entwurfs-IDs/SKUs, Preis0/Verkauf aus, alte IDs/Finanz-/Bestandswerte erhalten, 200er-Limit, keine persistierten Varianten löschen); fehlende Größentabellen explizit leer strukturieren und Tabellenänderungen separat zurücksetzen. Neuer Wartungsgrenzen-Guard im Gesamtcheck. Gesamte Statik und Release-Kotlin bestanden, keine Liveänderung. Visuellen Betreibercheck von funktionaler/offener versionsbezogener Abnahme trennen; parity-functional-status-2026-10-22.md.

- [x] Musik-Discovery auf Android mit iOS-Sechserseiten für Künstlerleiste und Suche, nativer Einrastbewegung, Positionsreset und Auswahlhäkchen ergänzen; Song-/Videozuordnung unverändert. Kotlin-Release/Designguard bestanden, Sicht-/Bedienabnahme offen.

- [x] Android-Profilkopf inhaltsgetrieben statt fester Höhe, Mindesthöhe286/Innenabstand22/Avatar96 und iOS-Identitätsabstand44; Status, Avatar/Identität und soziale Links bei großer Schrift stapeln, Bio ohne Zweizeilengrenze. Kotlin-Release bestanden, Sichtabnahme weiterhin offen.

- [x] 22.10.: Android-Profilgalerie auf acht Medien je Seite wie iOS begrenzen, Konto-/Listenwechsel setzt Seite zurück; Profilkopf Normalhöhe286 und mehr Platz bei großer Schrift, Nutzername nicht mehr einzeilig erzwungen. Adaptive Identity-Anordnung und visuelle Abnahme bleiben offen.

- [x] 22.10.: Bestehende Android-Größentabellen in Ownerpflege bearbeitbar: Maße je Größe, Hinweis/Prüfdatum, gemeinsame cm-Validierung vor Speichern und Adapterprüfung in Konflikttransaktion. Keine erfundenen Maße/automatischen Prüfdatumsänderungen. Release-Kotlin/Shopguard bestanden; Tabellenanlage und Geräteabnahme offen, keine Liveänderung.

- [x] 21.10.: GitHub-main 50c151cf wegen fehlendem externem Projektlaufwerk in separatem lokalem Checkout wiederherstellen; keine alten Dateien überschrieben. Android-Titelbildübersteuerung in Ownerpflege sichtbar machen, Galeriebild als Titel auswählen oder zum ersten Galeriebild zurückkehren. Explizites Speichern/Konfliktprüfung bleiben; keine Liveänderung.

- [x] Android-Produktgalerie zusätzlich zu Variantenbildern: Fotopickerupload, Vorschau, Reihenfolge/Zuordnungsentfernung, Acht-Bild-Limit, ausdrückliches Speichern mit Konfliktprüfung. Beide Firebase-Bildarrayfelder synchron, separates Titelbild bleibt erhalten. Keine Liveänderung; Uploadbereinigung und Funktionsabnahme offen.

- [x] Android-Pieceentwürfe mit Farb-/Größenmatrix, stabilen IDs/SKUs und create-only-Transaktion anlegen; Preis null und sämtliche Verkaufs-/Sichtbarkeitsflags aus. Bestätigte revisionsgeprüfte Archivierung ohne Datenlöschung; Variantenbildreihenfolge und Zuordnungsentfernung im Entwurf. Keine Liveänderung. Private Kalkulation/Produktbilder/Publikationsprüfung und Vollparität offen; Release-Kotlin/Shopguard bestanden.

- [x] Android-Variantenbilder per Systemfotopicker hochladen: vorhandenen serverseitigen Asset-Slot-Adapter wiederverwenden, Vorbereitung auf IO-Dispatcher, Produkt-/Varianten-/Kontobindung, Acht-Bild-Grenze und Vorschau. Explizites Katalogspeichern nötig. Release-Kotlin/Shopguard bestanden; kein echter Upload. Verwaiste Draftdateien/Bildreihenfolge/Produktbilder und Funktionsabnahme offen.

- [x] Android-Kategorieneditor: ausgeblendete Entwürfe anlegen; Name, Untertitel, HTTPS-Bild, Sortierzahl und Entwurfssichtbarkeit pflegen. Create-only-/Originalvergleich, beständige IDs/Slugs, Fehlerversuch behält Entwurf und Verwerfbestätigung. Ausblenden sichtbarer Kategorien/Löschen mangels sicherem Referenzprotokoll gesperrt; keine Liveänderung. Release-Kotlin/Shopguard bestanden.

- [x] Android-Einstellungsnavigation wie iOS als Bereichsmenü mit Erklärung statt drei horizontalen Segmentflächen; konten-/rollenabhängige Optionen und DE/EN. Katalogeditor: „Zurück zum Bestand“ nach Verwerfen schließt nicht mehr die gesamte Pflege. Visuelle und funktionale Abnahme offen.

- [x] Android-Ownerpflege: echte servergelesene Kategorieauswahl und kanonische categoryId-Zuordnung mit Unsaved-Änderungsstatus; Kategorieexistenz und Sichtbarkeit bei sichtbarem Piece in derselben Produkttransaktion lesen. Kategorieanlage/Reihenfolge/Archivierung weiterhin offen; keine Liveänderung.

- [x] Android-Pflege bestehender Varianten ergänzen: einzeln aufklappbare Farbe/Größe/SKU/HTTPS-Bildreferenzen, stabile IDs und unveränderte Preis-/Bestands-/Verkaufsfelder; doppelte Kombinationen/lokale SKUs und Konflikte ablehnen. Kotlin-Release/Shopguard bestanden; keine Liveänderung. Uploads, Variantenanlage, Kategorien und private Kalkulation bleiben offen.

- [x] Android-Katalogpflege beginnen: paginierter durchsuchbarer Serverbestand, Farb-/Varianten-/Bildzahlen, Produktname/Beschreibung mit Transaktionskonfliktschutz bearbeiten. Separater Adapter, kontogebundenes ViewModel und Dialoglebensdauer; Owner-Rules bleiben Autorität. Keine Liveänderung, vollständiges CRUD/Varianten/Bilder/Kategorien/Privatkosten weiterhin offen.

- [x] Android-Videoseitenreihenfolge an iOS angleichen: Filter/Player/Filmauswahl vor Rechner; Equipment und Kooperationen standardmäßig eingeklappt, Heroaktionen öffnen Zielbereiche. Filmauswahl klappt zu und aktualisiert Player statt direktem externem Ziel. Hero-/Zeilendetails und Wiedergabeabnahme bleiben offen.

- [x] Tatsächlich vorgeschalteten Android-Altmusikhub entfernen: Musik öffnet direkt den Katalog, Artist-/Studiorückkehr dorthin, Studioaktion sichtbar. Discoveryüberschrift/Akzent und adaptive Fokusaktionen angleichen; Videofilmliste separat einklappbar mit sichtbaren Filtern und datenbasierten Kategorien. Künstlerkatalog-Kategoriefilter ergänzen. Kotlin-Kompilierung statt Funktions-/Sichtabnahme.

- [x] Android-Arrival aus großem Composition Root als eigene Komponente nach iOS-Hierarchie aufbauen: identische Kerntexte, Logo-Luminanzmaske, Home und drei direkte Ziele, große Schrift/Scroll. Alte Landing-Implementierung entfernen. Musik-Masthead aus Konfiguration, Artistbild-Fallback und markenkonforme Aktionen angleichen. Kotlin-Releasekompilierung; visueller Vergleich und Gesamtparität bleiben offen.

- [x] Vorhandene Firebase-Farbbilder lesend bestätigen und Vorschau von Größen-/Kaufprüfung trennen: iOS sofortige Farbvorschau, Android-Variantenbildmodell/Mapping und Detail-/Vollbildgalerie ergänzen. Swift-Syntax, Release-Kotlin und Shopguard bestanden; iOS-Vollbuild, Geräteabnahme und Veröffentlichung offen. Keine Firebaseänderung.

- [x] Android-Build auf externem macOS-Volume gegen AppleDouble-Klassendateien absichern: generierte Subprojekt-Artefakte liegen unter ~/Library/Caches/SkyOS/gradle-builds mit checkout-spezifischem Schlüssel statt auf /Volumes. Vorhandene Quelldaten/alte Buildordner bleiben unverändert. Gradle-Sync in Studio erforderlich; keine Funktionsabnahme daraus ableiten.

- [x] Android-Benachrichtigungseinstellung wie iOS als echte Systemstatuskarte statt simulierter App-Schalter darstellen; separate wertbasierte Komponente, DE/EN-Texte und mindestens 48-dp-Aktion zu Android-Einstellungen. Bestehender Resume-Abgleich bleibt erhalten; einzelne Kanalzustände werden nicht als geprüft behauptet. Geräteabnahme offen.

- [x] iOS als verbindliche visuelle/funktionale Referenz festhalten; Screen-/Bereichsledger in platform-parity-2026-10-20.md.
- [x] 15 gemeinsame Layoutwerte ausrichten und statischen Vertragscheck ergänzen; Android-Eintritts-/Status-/Dockdauer angleichen.
- [x] Android-Musik-/Artistkatalog mit Firebase-Metadaten, Preview und Clipauswahl ergänzen; doppelte Songliste entfernen und veraltete Artistantworten abfangen.
- [x] iOS-Artist-Rail, Fokuskarte und kompakte Songzeilen in Compose ergänzen; Home-Reihenfolge und nummerierte Einzelaufklappung mit Studio-/Merchzielen angleichen. Aktueller Kotlin-Releasequelltext kompiliert.
- [x] Android-Video-Katalogfelder in Create/Edit bis Firestore verdrahten; Songauswahl, sechs Filterdimensionen einschließlich Suche und Sechserseiten für Kundenkatalog, Sechserseiten für Owner-Bibliothek. Visuelle/Funktionsabnahme offen.
- [x] Android-Shopauswahl an iOS angleichen: alle Farben vor Größen anzeigen, keine erfundenen Standardgrößen, explizite Größenwahl bei Farbwechsel, Menüfelder statt horizontaler Chiplisten und positiver Preis vor Warenkorbaktion. Kotlin-Releasekompilierung und gezielte statische Guards bestanden; keine Zahlungs-/Geräteabnahme.
- [ ] Aktuellen Release-Build, APK-Signatur, visuelle Hell-/Dunkelabnahme und sämtliche weiteren Bereiche abschließen. Keine Gesamtparität behaupten.
- [x] Android-Shop: Suche, Sechserseiten und eingeklappte redaktionelle Auswahl; Katalog auch bei pausiertem Shop sichtbar, Kauf bleibt gesperrt. Galerie als eigene 390-dp-Komponente, Name/Preis darunter und Käuferauswahl direkt anschließend. Bereitschaftsmeldung an dieselbe gültige Auswahl wie Warenkorbaktion binden. Release-Kotlin und statische Shop-/Designguards bestanden; keine visuelle oder funktionale Abnahme.

### Gesamtapp: Verlässlichkeitsblock 2026-10-17

- [x] KI-History-Präsentation auf Source-gefilterte 12-/60-Fenster und explizite Cursorseiten umstellen; ausgewählten Chat gezielt in 30er-Seiten lesen, Konten-/Auswahlgenerationen und serverbestätigte Cursor. Bot/Agent teilen Window/Ladekomponente, partielle Cache-Merges statt Löschannahmen; drei Indexdefinitionen nur lokal ergänzt.
- [x] Codec, SDK-freie Verträge, Anzeigeadapter und Wartung separieren; Migration mit zwei begrenzten Existenzprüfungen und vollständige Pruning-Scans pro Adapter/Konto/Quelle/Retention für 15 Minuten zusammenfassen. Keine globale Firebase-Kostenobergrenze.
- [ ] KI-Cursor-/Offline-/Kontowechsel-/Mehrgeräte-Abnahme, Indexrollout vor Clientfreigabe, paginierte konfliktfeste Wartung, Lösch-Tombstones und Android-Parität. Details: ai-history-window-2026-10-17.md.
- [x] Anschlussblock: persistente iOS-UUID bis Backend, atomare Request-/Order-/Finanz-/Bestandszuordnung, unveränderliche Stripe-Eingaben und stabiler Provider-Wiederholungsschlüssel, separater Recovery-Callable im Quelltext. Kein Deploy oder Zahlungsnachweis.
- [x] Alte Clients ohne Anfrage-ID kompatibel behandeln, Account-Cleanup für private Zuordnungen verdrahten und neue Module statisch schützen. Android erhält dadurch noch keine persistente Request-ID.
- [x] V2-Checkout mit eigenem Endpunkt ohne Legacy-Fallback und ausdrücklichem terminalem Abschluss noch nicht angenommener Anfragen ergänzen; gleiche Request-Transaktion sperrt verspätete Starts. Native Freigabe nur nach gebundenem Servernachweis, keine Stornierung vorhandener Bestellungen. Nur Quelltext, kein Deploy.
- [ ] Abschluss-/Start-Transaktionsrennen, Antwortverlust, Altversion/Backend-Rollback und vorhandene Bestell-/Finanzdaten funktional abnehmen; V2 vor Clientfreigabe separat deployen.
- [ ] Parallel-/Crash-/Webhook-/App-Check-/20h-/Schlüsselwechsel-Abnahme und gezielter Backendrollout; alte/unbekannte Vorgänge und gecachte Providerfehler können weiterhin Support brauchen.

Anschlussdetails: [checkout-request-recovery-2026-10-17.md](checkout-request-recovery-2026-10-17.md).

- [x] KI-History-Listener: gemeinsamen Accumulator für beide Listener stark halten, statt ihn nach Methodenrückkehr zu verlieren; Live-Sync weiterhin nicht funktional abgenommen.
- [x] Kontoindividuelle Warenkorb-/Checkout-Sicherung in separatem Keychain-Adapter und Resume-Store ergänzen; minimales versioniertes Auswahlformat, Intent vor Netzwerkrequest, kein lokaler Zahlungsnachweis.
- [x] Server-Order-/UID-/Session-Abgleich, bestehende Session wiederöffnen, explizite Wiederherstellung erst nach expired/failed und direkten Bestelleinstieg implementieren. Browser-Abbruch ist keine Stornierung.
- [x] Betroffenen Checkout-Button und Bereitschaftstexte an offene/unklare Vorgänge anbinden; gezielten Reliability-Guard in lokalen/CI-Statik-Einstieg aufnehmen.
- [ ] Implementierte Request-ID/Idempotenz sowie KI-History-Lese-/Indexvertrag funktional abnehmen; weitere Sicherheits-/Zahlungsabnahme, Wartungskonflikte, Übersetzungen und Android-Parität.

Verhalten und wesentliche Restgrenzen: [core-reliability-2026-10-17.md](core-reliability-2026-10-17.md).

### Nutzerchat-Erstfassung 2026-10-17 — nicht freigeschaltet

- [x] Messenger-Vorbilder recherchieren und native iOS-Inbox mit Home-Icon, exakten Chatnamen, Kontaktanfragen, Textunterhaltung, Blockieren/Melden und begrenzter Pagination implementieren.
- [x] Modularen App-Check-erzwungenen Backend-Callable mit Teilnahmeprüfung, Quoten, Idempotenz und Kontolösch-Barrieren verdrahten. Keine Client-Firestore-Freigaben.
- [x] Owner-Moderationsliste/-Detail mit begründeter, revisionsgeprüfter Entscheidung und Chatkontosperre im Quelltext ergänzen; keine allgemeine private Inbox für Owner.
- [x] Chatdatenbereinigung mit begrenzten Transaktionspaketen in serverseitige Kontolöschung verdrahten; Chatkopf zuletzt, Operationsbindung und Lease-Erneuerung, keine tatsächliche Löschung ausgeführt.
- [x] Chat-Modulguard in statischen lokalen/CI-Prüfeinstieg aufnehmen und signierten iOS-Debugstand kompilieren. Kein Funktions-/Sicherheitsnachweis.
- [ ] Moderation/Löschung funktional abnehmen, Support-/Entsperr- und Aufbewahrungsprozess einschließlich gemeinsamer Verlaufslöschung bestätigen; alle drei Freischaltungsflags bleiben aus.
- [ ] Ungelesen, Push, automatische Aktualisierung, Übersetzungen, Android-Parität und funktionale/Sicherheits-/UI-Abnahme. Keine Livezustellung/E2EE behaupten.

Vertrag, Quellen und Rolloutgrenzen: [direct-chat-2026-10-17.md](direct-chat-2026-10-17.md).

### Gerätefreier Qualitätsdurchgang 2026-10-17

- [x] Sechs Modul-/UI-Guards, alle 39 produktiven Backend-JS-Dateien, zehn Strings-Dateien, Privacy-Manifest und Brand-Microcopy statisch prüfen.
- [x] Integrierten signierten iOS-Debugstand und unveränderte Android-/Shared-Kotlinquellen kompilieren; keine Funktionstests.
- [x] Checkout-Rückkehr mit gestarteter Bestellung korrelieren und konfliktfreie lokale Warenkorbwiederherstellung ergänzen.
- [x] Alle hinterlegten Farben zeigen, passende Größen nach Farbe anbieten und explizite Größenwahl verlangen.
- [x] Falsche Erfolgsmeldung vor Warenkorbmutation beseitigen; Bestätigung und Checkout-Leiste modularisieren und für große Schrift vorbereiten.
- [x] Einheitlichen statischen Prüf-Einstieg und erweitertes Backend-Syntaxparsing in Hygiene-CI hinterlegen; keinen CI-Erfolg daraus ableiten.
- [ ] Persistente Checkout-Wiederaufnahme, Nutzerchat, weitere Modularisierung, Android-Parität und serverseitige Katalogpagination.
- [ ] Funktionale/Sicherheits-/Sandboxprüfungen nach Testfreigabe sowie gezielte Cloud-/Store-Schritte und Betreiberabnahme.

Aktueller Nachweis und Grenzen: [device-free-quality-2026-10-17.md](device-free-quality-2026-10-17.md).
Ältere Pausen-/Sicherungsnotizen darunter sind zeitgebundene Historie, keine aktuelle Releasefreigabe.

### Musikeinstieg 2026-10-17

- [x] Artist-Auswahl vorziehen, Fokusdarstellung kompakter machen und zugeordneten Katalog direkt im Musikeinstieg anbieten.
- [x] Direkte Playeraktion mit echten Vorschauen, aufklappbaren Begleitclips, Song-/Clipsuche und Formatfilter als wiederverwendbare Komponenten umsetzen.
- [x] Öffentlichen Kataloglistener beim Artistwechsel wiederverwenden; Artistkontext vor Anzeige prüfen und Hintergrundbeobachtung bei Artist-Sheet pausieren.
- [ ] Visuelle/funktionale Betreiberabnahme; serverseitige Katalogpagination, globale Songsuche, Playback-Koordination und Android-Parität bleiben offen.

Details: [music-entry-experience-2026-10-17.md](music-entry-experience-2026-10-17.md).

### Musik-/Medien-Recovery 2026-10-17

- [x] Wiederholen bei Songlistenfehler und beschriftete Spotify-Alternative ohne Hörprobe ergänzen.
- [x] Preview-URL-Prüfung zentralisieren, Start-Timeout und Schutz vor alten Player-Ende-Callbacks ergänzen.
- [x] Artist-Hörprobe beim Öffnen verknüpfter Katalogvideos stoppen; YouTube-Hinweise/Reload DE/EN verbessern.
- [ ] Betreiberabnahme von Titelwechsel, schlechter Verbindung, Videowechsel und großen Schriftgrößen; appweiter Player-Koordinator weiterhin offen.

Details: [media-flow-quality-2026-10-17.md](media-flow-quality-2026-10-17.md).

### Forschungsbasierte UI-Arbeit 2026-10-17

- [x] Aktuelle Google-/CHI-2026-, Apple-, W3C- und ergänzende Verlagsquellen recherchieren; Aussagekraft und Grenzen getrennt dokumentieren.
- [x] Home-Schnellnavigation vor Leistungsübersicht platzieren und verzögerte Navigationseinblendung entfernen.
- [x] Gemeinsame Zielkarten in eigene Komponente/Tokens modularisieren, erhöhten Kontrast/deaktivierte Darstellung ergänzen.
- [x] Druckeffekte bei Reduce Motion ohne Skalierung und Verschiebung darstellen; statische Komponentenprüfungen erweitern.
- [ ] Betreiberabnahme der Navigation und Barrierefreiheitszustände; nachfolgende Musik-/Shop-/Chat-Flows anhand expliziter Kriterien prüfen.

Recherche, Entscheidungen und Abnahmekriterien: [ux-research-and-implementation-2026-10-17.md](ux-research-and-implementation-2026-10-17.md).

### Qualitätsdurchgang 2026-10-17: Einstellungen

- [x] Irreführenden Push-Schalter durch differenzierten iOS-Berechtigungsstatus und explizite Aktionen ersetzen.
- [x] Berechtigungsadapter aus AppServices ausgliedern; Anfragesperre, Fehlerdarstellung, Refresh bei Rückkehr und Schutz vor veralteten Antworten ergänzen.
- [x] Redundantes Push-Badge entfernen, Design-/Konto-Beschriftungen DE/EN lokalisieren und responsive Infozeile für große Schrift ergänzen.
- [ ] Visuelle und funktionale Geräteabnahme einschließlich iOS-Rückkehr und tatsächlicher Pushzustellung durch Betreiber.

Details und anschließende Screen-Prüfbereiche: [settings-quality-pass-2026-10-17.md](settings-quality-pass-2026-10-17.md).

### Anschlussarbeit: öffentlicher Artist-/Song-/Videokatalog

- [x] 36 vorhandene Medieneinträge über stabile Song-IDs zuordnen und Firebase-Readback prüfen; keine Rollen-/Artist-Seitenänderungen.
- [x] iOS-Artist-Seiten um aufklappbaren Song-/Videokatalog, begrenzte sichtbare Gruppen, Lade-/Fehlerzustände und YouTube-Wiedergabe ergänzen.
- [x] Songfilter und bestehende Song-Auswahl in der Owner-Metadatenpflege implementieren; signierter Debugbuild erfolgreich, keine Funktionstests.
- [x] Source-Regeln um importierte YouTube-Metadaten ergänzen; bestehende Admin-/Owner-Grenzen beibehalten.
- [ ] Regelkorrektur separat prüfen und gezielt veröffentlichen, native Owner-Bearbeitung und Wiedergabe vom Betreiber abnehmen lassen.
- [ ] Anschließenden Store-Build erstellen/hochladen; bereits eingereichtes 1.0.5 (10053) unverändert lassen.

Details: [artist-song-video-links-2026-10-16.md](artist-song-video-links-2026-10-16.md).

Übergabe: [pause-handoff-2026-10-16.md](pause-handoff-2026-10-16.md).
Rechnungs-/Outboxmodule sind noch nicht verdrahtete Entwürfe. Keine neue Installation,
kein Cloud-Rollout beim Pausenabschluss. GitHub-Checkpoint auf `main` anschließend ausdrücklich
beauftragt; tatsächlichen Push über Remote-Commit prüfen, CI für diesen Sicherungsstand übersprungen.
Firmenanschrift und steuerliche
Identifikation/Kleinbetragsbehandlung bleiben zu klären; keine Rechnung live erzeugt oder versendet.

## A. Architektur und Shopify-Ablösung

- [x] Tangajoe007 als dritten freigegebenen YouTube-Kanal ergänzen: 44 eindeutige Inhalte live importiert (2 Videos, 17 Shorts, 26 Release-Zuordnungen mit einer Überschneidung), 42 bestehende Einträge unverändert; öffentlicher Readback 86 insgesamt. Verifizierte Release-Credits und tatsächliche Topic-/Kollaborations-Herausgeber berücksichtigen; keine Konto-/Artist-Seitenrechte vergeben, keine Videodateien oder Store-Reviewänderung: tangajoe-youtube-import-2026-10-16.md.

- [x] Ersten nativen iOS-Katalogschritt umsetzen: Suche, kombinierte Kanal-/Format-/Artistfilter, paginierte Kunden-/Adminlisten, pflegbare Kategorie-/Artist-/Song-Metadaten, DE/EN und accountbezogener UI-Reset. Signierter Debug-Build erfolgreich; keine Tests/Geräteabnahme/Installation oder Live-Datenänderung. Nicht im eingereichten Build 10053; Android, echte Artist-/Songverknüpfung und serverseitige Skalierung offen: video-catalog-navigation-2026-10-16.md.

- [x] Auf ausdrücklichen Auftrag alle aktuell öffentlichen Inhalte der Owner-Kanäle Skydown und ZweiZwei als YouTube-Verweise live in `videographyHub` ergänzen: 37 neue Einträge (9/28, davon 35 Shorts), fünf bestehende unverändert, öffentliche Readbacks verifiziert. Originaltitel/Publikationsdatum, keine Videodatei-Uploads oder neue App-Builds, kein automatischer Folgesync: youtube-channel-import-2026-10-16.md.

- [x] Nach Betreiber-Vertragsfreigabe Apple Business Free/Paid Apps als Active bestätigen; iOS-Updateentwurf 1.0.5 mit Build 10053, deutschen Updatehinweisen und ergänztem Reviewhinweis zum geschlossenen Shop speichern. Veröffentlichung auf MANUAL umgestellt. Keine Review-Einreichung, Veröffentlichung, Preis-/Tester-/Bankänderung: release/ios-update-preparation-2026-10-16.md.

- [x] App Store Connect read-only prüfen: TestFlight 1.0.5 (10053) zeigt `Ready to Submit`, Verarbeitung abgeschlossen. Blocker: aktualisierten Paid Applications Schedule muss Account Holder prüfen/akzeptieren; keine Verträge angenommen, keine Review-Einreichung/Veröffentlichung oder Testeränderung vorgenommen. Details: release/ios-update-preparation-2026-10-16.md.

- [x] Bestehendes iOS-App-Update 1.0.5 (10053) vorbereiten: Release-Identitätsprüfung, signierter Release-Build und Archiv erfolgreich; nach ausdrücklicher Fortsetzungsfreigabe Xcode-Upload nach App Store Connect erfolgreich (`EXPORT SUCCEEDED`). Drei gRPC-dSYM-Warnungen offen; Apple-Verarbeitung, Geräteabnahme und Review-Einreichung nicht bestätigt/ausgeführt. Shop live read-only geschlossen bestätigt, keine Cloudänderung: release/ios-update-preparation-2026-10-16.md.

- [x] Separaten Kundenmail-Handler nach bestätigter Zahlung ergänzen: Artikel/Farbe/Größe/Menge, abgeglichene Bruttobeträge und Lieferhinweis; private Versandstatus ohne interne Kalkulation. Syntax/Boundary/Whitespace geprüft, keine Tests oder Cloud-Veröffentlichung. Rechnungs-PDF, Versandwiederherstellung und Versandnachweis weiterhin offen: customer-order-communication-2026-10-16.md.

- [x] Aktuellen Build mit entfernter Home-Fußnote und X-only-Settingsschließen auf iPhone von Yang D. Nash installieren; devicectl bestätigt `com.skydown.ios`, Sequenz 3916. Buildlog `/tmp/skyos-settings-close-icon-20261016.log` erfolgreich. Keine Deinstallation/Datenlöschung oder Cloud-/Storeänderung; funktionale Geräteabnahme offen.

- [x] Settings-Hauptansicht und Verwaltungs-Sheet: Schließen auf gemeinsames X-only-Toolbaricon umstellen, lokalisierte VoiceOver-Beschriftung/44pt-Touchfläche erhalten. Keine Rechte-/Datenänderung; Installation/Geräteabnahme offen.

- [x] Funktionslose Home-Fußnote `home.hero.tagline` („Öffnen und abspielen.“) am Ende der Seite entfernen; vorhandene Musik-/Videoaktionen unverändert. Quellstelle eindeutig bestätigt, keine neue Interaktion oder Datenänderung. Geräteabnahme/Installation dieses Fixes offen.

- [x] Ausdrücklich im Gespräch bestätigte Ownerabnahme für bestehenden Kauf-/Zahlungs-/Benachrichtigungsweg und manuelle POD-Beschaffung nach Zahlung speichern; sechs Wochen Lieferziel hinterlegen. Firebase-Readback: Freigabe true, Store weiterhin false. Owner-Freigabe-/Liefertexte aktualisieren, signierter Build erfolgreich. Kein eigener Kauf-/Open-/Close-Test: owner-manual-shop-release-2026-10-16.md.

- [x] Nach Betreiberbefund Käuferauswahl auffindbar machen: expliziter Produktbutton und Listenbildaktion führen zur Auswahl, native Größen-/Farbpicker und Mengenstepper direkt unter Hero, alten späten Auswahlblock/überlange fixe Confidenceleiste entfernen. Verkaufsfreigabe unverändert; Geräteabnahme offen: buyer-selection-entry-fix-2026-10-16.md.

- [x] Aktuellen Käufer-Katalogstand read-only abgleichen (17 Pieces/33 Colorways/149 Varianten, errors leer), aktuellen Build erfolgreich erstellen und auf iPhone von Yang D. Nash installieren, Sequenz 3892. Käufer-Auswahl im Quelltext vorhanden, funktionale Geräteabnahme offen; Shop bleibt geschlossen: customer-catalog-device-install-2026-10-16.md.

- [x] Gemeinsamen Loginabschluss mit optionalem einmaligem Callback und tatsächlicher Sitzungsänderung ergänzen; zentralen Login aus Warenkorb korrekt kontextualisieren und nach erfolgreichem Schließen zum vorherigen Aufgabenmodal zurückführen. Neutraler Musik-Logintext DE/EN statt unbelegtem Libraryversprechen. Abbruch-/Formresume-/Social-/Geräteabnahme offen: auth-task-return-2026-10-16.md.

- [x] Bereichsübergreifende Hierarchie über gemeinsame Hero-, SectionCard-, StatePanel- und Aktionskomponenten umsetzen: Home-Signature vs. fachliche Redaktion, lesbare Hero-Beschreibungen, ruhigere Funktionsüberschriften, klare erste Zustandsaktion und stabile Iconladegeometrie. Betroffenheitsliste für Home/Musik/Studio/Video/Shop/KI/Profil/Settings/Bestellungen dokumentiert. Kein vollständiger Screenredesign-/Abnahmenachweis: cross-app-hierarchy-2026-10-16.md.

- [x] Musikbühne nach Urban Cinema/Clear Control trennen: fotografischer Fokus oben, ruhige themengerechte Aktionen unten; redaktioneller Künstlername statt konkurrierendem Brush-Hero, Disc-Dekoration entfernen. Artistselektion klarer umranden und nur bei Wechsel auslösen. Visuelle Geräte-/Kontrastabnahme offen: urban-cinema-music-stage-2026-10-16.md.

- [x] Bestell-/Checkoutantworten an UID und lokale Sitzung binden, parallele Vorbereitung/Warenkorbmethoden sperren und kontofremde Checkout-Rückkehr in Kundenansicht ignorieren. Hinzufügen 1–10 pro Variante begrenzen und Varianten-ID für Mengenänderung berücksichtigen. Backend-/Zahlungs-/Geräteabnahme offen: checkout-account-context-2026-10-16.md.

- [x] Home-Projektentwurf um lesbare Textvorschau und nutzerbestimmte native Weitergabe ergänzen; keine Versand-/Buchungsbestätigung suggerieren. Account-/Locked-/Feldgrenzengates erhalten, deutsche Texte und statischen Bausteinguard ergänzen. Automatischer Anfrage-/Empfangsabschluss und bestätigte Kontaktziele bleiben offen: project-inquiry-user-handoff-2026-10-16.md.

- [x] Appweiten evidenzbasierten Audit mit Primärquellen, Rollen-/Nutzerwegmatrix, 16 priorisierten Befunden, eigenständiger Designrichtung und IA-Alternativen erstellen. Quellenindex: 117 Viewdateien / 68 Präsentationsstellen, keine Runtimevollständigkeit. Artist-/Musikkatalogantworten requestgebunden absichern und Typografie-Fallback dynamisch machen. Signierter Build/statische Prüfungen erfolgreich; visuelle und funktionale Abnahme offen: global-product-design-audit-2026-10-16.md.

- [x] Settingsbereichsauswahl in reinen Präsentationsbaustein mit erklärten Zielen auslagern; Rechte unverändert. Avatarzuschnitt explizit begrenzen, lange Profilnamen/Kurzzeilen umbrechen lassen und Socialaktionen mit Text-/Iconfallback versehen. Geräte-/Kontoflowabnahme offen: profile-settings-orientation-2026-10-16.md.

- [x] Gemeinsame iPhone-Kopfleiste vereinfachen: direkter Warenkorb statt doppelter Settingsaktion, Menü/Konto bleibt erreichbar; 44pt-Touchflächen und zugängliche Badges ergänzen. Video-Rückweg/Hinzufügen auf kompakte Toolbaraktion umstellen, Clipauswahl reaktiv machen ohne erneuten Auswahlaufruf auf aktivem Clip. Geräte-/Providerabnahme offen: video-session-toolbar-2026-10-16.md.

- [x] Wiederverwendbare zugänglich benannte Toolbaraktion mit 44pt-Touchfläche/Text-Icon-Fallback ergänzen; Artist- und Katalogeditoraktionen platzsparend integrieren. Bot-/Agentstatus und KI-Bildtitel nicht mehr schrumpfen. Neue Komponenten statisch auf Schicht/Größe begrenzen. Gesamt-Screen-/Geräteabnahme offen: compact-actions-typography-2026-10-16.md.

- [x] Artist-Editor gegen unbeabsichtigtes Verlassen absichern: Verwerfbestätigung, interaktives Schließen während Editieren sperren, Zurück bei Speichern/Uploads sperren, Mehrfachsave verhindern. Identitätsänderung nur Owner auch in UI/Save-Vorbedingung; Artist-Editor verständlich benennen. Geräte-/Kontowechselabnahme bleibt offen: artist-edit-exit-role-2026-10-16.md.

- [x] Home-Studioeinstieg mit bestehendem NICMA-Angebot verbinden und Projektentwurf als Nebenaktion erhalten; Musikrouter erkennt NICMA STUDIO. NICMA-Profilwechsel in erklärenden Präsentationsbaustein auslagern, während Bearbeitung sperren, lokale Viewzustände je Profil trennen. Deutsche Settings-Bereiche verständlich benennen. Funktionale Abnahme und Übersetzungen offen: home-nicma-connected-flow-2026-10-16.md.

- [x] Appweites iOS-Einstiegs-/Rolleninventar mit priorisierten vollständigen Nutzerwegen erstellen; belegte Befunde und offene Abnahme trennen. Musik-Shell/Präsentation aus MainTabView herauslösen und Artist-Rückweg zum normalen Katalog vereinheitlichen. Gesamtinventar/Android/Runtime bleiben offen: app-experience-inventory-2026-10-16.md.

- [x] Konkreten Kunden-Shopblocker im Quelltext beheben: geschlossener Store verdeckt nicht mehr den gesamten veröffentlichten Katalog; Pausenhinweis oben. Admin-Browse nicht mehr als geöffneter Shop behandeln. Appweiten UX-/Rollen-/Modularisierungsplan neu auf funktionale Wege ausrichten; keine Gesamtfertigquote. Geräteabnahme offen: product-experience-reset-2026-10-16.md.

- [x] Finalen 17-Piece-/Colorway-Build auf iPhone von Yang D. Nash installieren; `devicectl` bestätigt Bundle `com.skydown.ios`, Sequenz 3844. Keine Deinstallation/kein Datenreset. Funktionale Geräte-/Zahlungsabnahme und Storeöffnung bleiben offen: full-merch-collection-2026-10-16.md.

- [x] Gesamte vereinbarte 17-Piece-Kollektion fotografisch vervollständigen: 33 Colorways, 66 echte PODpartner-Ansichten, alle 149 Varianten mit Bildern. Import/Download-Hashes und Readback erfolgreich; öffentlicher Katalogaudit ohne Befunde. Alle Pieces sichtbar konfiguriert, 15 verkaufsfreigegeben, Full-Zip/Tank nur Vorschau. iOS-Farb-/Größenanzahlen und nicht kaufbare Vorschau ergänzen, finaler Build erfolgreich. Neue Installation, Geräte-/Checkoutabnahme und Storeöffnung offen: full-merch-collection-2026-10-16.md.

- [x] MAIN-T-Shirt im offenen PODpartner-Designer ohne Vorlagenspeicherung erfassen: sechs echte Front-/Back-Renderings in Black, Off White, Heather Gray. 270.424 Bytes in Firebase Storage ergänzen, Download-Hashes prüfen, allen 18 bestehenden Varianten passend zuordnen und zurücklesen. Keine Preis-/Storeänderung. Andere Pieces und neue Geräteinstallation offen: main-t-shirt-colorway-import-2026-10-16.md.

- [x] Optionale echte Variantenbilder durch Modell, Firebase-Lesen/-Schreiben und Admineditor führen; Detailgalerie auf exakte Variante abstimmen, Bildindex zurücksetzen und fehlende Farbaufnahme ausdrücklich kennzeichnen. Maximal acht HTTPS-Bildadressen pro Variante. Echte weitere Mockups, gebündelte Farbpflege, Android und Geräteabnahme offen: merch-variant-images-2026-10-16.md.

- [x] 15 vorbereitete Start-Pieces, drei Kategorien und 127 Varianten in Firebase freigeben und zurücklesen; Store geschlossen und Owner-Kostenfreigabe unverändert lassen. Farbauswahl lokal als adaptives Raster, keine erfundenen Ersatzgrößen und positiver Detailpreis. Farbbezogene Mockups und Geräteabnahme offen: merch-catalog-publication-2026-10-16.md.

- [x] Geladenen leeren Shop als eigenen Markenraum ohne leere Filter/Null-Kennzahlen gestalten; direkter Musikweg mit Reviewgate, Owner-Shopsteuerung und Refresh erhalten. Geschlossen/Laden/Fehler getrennt. shop-waiting-experience-2026-10-16.md.

- [x] Gesamterlebnis-/Flowplan mit explizitem Nutzerchat (nicht KI), Navigationszielbild und Abnahmematrix festhalten; normalen doppelten Musik-Einstieg durch direkten Katalogstart plus Studioaktion ersetzen. Chat und Shop-Leerraum im Plan, noch nicht umgesetzt. integrated-product-experience-plan-2026-10-16.md.

- [x] Kuratierten Shop-Einstieg auslagern und Textzettel-Leiste durch visuelle Piece-Auswahl mit Katalogbildern ersetzen; adaptive Überschrift, lesbare Produktnamen und neutrale Bildfallbacks ergänzen. Preise/Detailnavigation unverändert. shop-editorial-experience-2026-10-16.md.

- [x] Kollaborationszeile/Socialaktionen aus VideoHub auslagern; horizontale 28pt-Linkkapseln durch klar benannte, vertikal erreichbare Aktionen mit 44pt-Mindesthöhe ersetzen und ungenutzten Altbutton entfernen. Link-/Geräteabnahme offen. collaboration-social-2026-10-16.md.

- [x] Equipment-Detailansicht aus VideoHub auslagern und mit Bild-vor-Text-Hierarchie/Video-Lichtwelt versehen; Equipment-/Kollaborationszeilen für große Schrift adaptieren, Namens-/Highlightschrumpfung entfernen. Geräte-/Linkabnahme offen. video-context-details-2026-10-16.md.

- [x] Video-Fokusdetails aus Playeroverlay in lesbaren separaten Baustein verschieben; Beschreibung nur einmal aufklappbar, Lade-/Leerzustände unterscheiden. Provider-/Geräteabnahme offen. video-focus-details-2026-10-16.md.

- [x] Öffentliche Videoseite um kompakte aufklappbare Clip-Auswahl unter dem Fokusplayer ergänzen; Auswahl von Wiedergabestart trennen und redaktionellen Einstieg vereinfachen. Provider-/Scroll-/Geräteabnahme offen. video-selection-experience-2026-10-16.md.

- [x] Studio-Angebot als offene nummerierte Leistungsliste statt verschachtelter Preiskarten gestalten; doppelte Bio entfernen und Music-/Studio-Wechsel adaptiv machen. Preise/Callbacks unverändert, keine Buchung ergänzt. studio-service-experience-2026-10-16.md.

- [x] Künstler-Trackzeilen in SDK-freie MusicPreviewTrackRow auslagern; fehlende Hörprobe, wartende Wiedergabe, laufendes Audio und Retry sichtbar unterscheiden. Mini-Player auf gemeinsame Paneloberfläche umstellen. Keine Pause-/Resume-Implementierung; funktionale Audioabnahme offen. music-preview-row-2026-10-16.md.

- [x] Künstlerdetailfluss verdichten: Bio als natives Disclosure, drei Songs mit Erweiterung auf geladene Liste, adaptive externe Links und Editorinfos nur für Bearbeiter. Aufklappzustand bei Künstlerwechsel zurücksetzen; Geräteabnahme offen. artist-experience-followup-2026-10-16.md.

- [x] Künstlerseiten an Musik-Lichtwelt und Markentitel anbinden; Spotlight als nativen Preview-Button mit sichtbarem fehlender-Hörprobe-Zustand statt Tippgeste darstellen. LIVE-/In-Arbeit-Pauschallabels korrigieren; Audio-/Geräteabnahme offen. artist-experience-followup-2026-10-16.md.

- [x] Musik-Einstieg kompositorisch überarbeiten: sichtbarer Masthead, fotografische Künstlerbühne, horizontale Auswahl statt wiederholter Aktionskarten; direkte Suchergebnisse erhalten. Zwei SDK-freie Präsentationsmodule ergänzen und alte lokale Kartendarstellung entfernen. Visuelle/Funktionsabnahme und neue Installation offen; music-editorial-experience-2026-10-16.md.

- [x] Settings-Aboübersicht/-Produktkonfiguration und Accountheader modularisieren und branden; adaptive Aktions-/Statusgruppen, technische ID-Felder und gemeinsame Fehlerkarten ergänzen. Kauf-/Restore-/Rollenlogik unverändert. Settings-Rootgrenze auf 6.000 Zeilen senken; Geräte-/Storeabnahme offen. membership-account-branding-2026-10-16.md.

- [x] Fünf Settings-Detailkomponenten für Zahlungsanbieter, Backend-Secrets, Bankdaten und Artistpflege auslagern und branden; adaptive Status-/Aktionsgruppen, gemeinsame Namensfelder und lesbare Editorauswahl ergänzen. Admin-Workspace-Lichtwelt und Locked-Hinweise vereinheitlichen. Settings-Rootgrenze auf 6.300 Zeilen senken; funktionale/visuelle Abnahme offen. settings-detail-branding-2026-10-16.md.

- [x] Breiten iOS-Markenpass über Auth/Profil/Settings, Owner-Hub, KI-Hub/Composer/Chatverwaltung, Musik-/Videodetails, Produkt-/Bestelldetails, Shopverwaltung sowie Anfrage-/Erfassungssheets integrieren. Gemeinsame lokale Screen-Lichtwelt ergänzen; native Mengen-/Preisdarstellung und Zugriffsgates erhalten. Detailabnahme und Android-Parität offen; screen-branding-coverage-2026-10-16.md.

- [x] Screenübergreifende Markenhierarchie um wiederverwendbare Screenüberschrift erweitern; SectionCard/StatePanel auf Markentypografie und kontrastfähige Flächen abstimmen. Rechtliches, Video-Kollaborationen/-Ladefehler und Shop-Featured konkret integrieren. Gesamtabdeckung bleibt offen: screen-branding-coverage-2026-10-16.md.

- [x] Agent-Notizeditor in fokussierte View und SDK-freien Draft-Store zerlegen: Schreibfehler sichtbar, Schließen erst nach Erfolg, Mehrfachaufrufsperre, Lösch-/Verwerfbestätigung. Kontogebundene Editoraktionen und veraltete NoteStore-Leseantworten absichern. Funktionale Offline-/Kontowechselabnahme bleibt offen; siehe agent-note-editor-2026-10-16.md.

- [x] Manus-Key-Validierung in SDK-freien Vertrag, injizierbaren Firebase-Adapter und MainActor-Store trennen. Direkten Callable-Zugriff aus Settings entfernen; laufende Ergebnisse bei Konto-/Keywechsel und Verlassen invalidieren, Provider-Rohmeldungen nicht anzeigen. Funktionale Abnahme offen; settings-manus-modularity-2026-10-15.md.
- [x] Sieben Settings-Präsentationsmodule aus der Großdatei lösen: Eingaben, Profil, Hero, Owner-Kommandos, Oberflächen, Status/Aktionen und Admin-Navigation. Passive Badges von echten Buttons unterscheiden; VoiceOver-Namen und große Schrift verbessern. Statischen Settings-Guard in Hygiene-CI ergänzen; Restdatei mit ca. 6.800 Zeilen bleibt Migrationsarbeit. settings-component-modularity-2026-10-15.md.
- [x] Home-UI nach Verantwortung zerlegen: Produktivitätsübersicht/-zeilen/-aktionen, Owner-Bereich, Mediensektionen, Vollbildvideo sowie Erfassungs-/Verwaltungssheets. Home-Einstieg unter 650 Zeilen; Budget-/Layerguard in Hygiene-CI verdrahtet. Sheet-Mutationszustand getrennt, Speicherfehler sichtbar statt stillschweigendem Schließen; funktionale Abnahme offen. Siehe home-component-modularity-2026-10-15.md.
- [x] Home-Briefing-Zustand in injizierbaren MainActor-Store auslagern: Request-Token, Claims-Retry, Ergebnis/Fehler und Invalidierung bei Konto-/Ownerwechsel. Home bindet Zustand und delegiert Aktionen. Funktionale Sitzungs-/Retryabnahme bleibt offen; briefing-state-modularity-2026-10-15.md.
- [x] Home-Briefing-Transport/Claims-Retryklassifizierung in injizierbaren Firebase-Adapter, Antwortauswertung in SDK-freien Parser und typisierten Vertrag auslagern; direkte FirebaseFunctions-/JSON-Auswertung aus Home entfernen. Stateholder anschließend umgesetzt; funktionale Responseabnahme offen; briefing-service-modularity-2026-10-15.md.
- [x] Launch-Altimplementierung entfernen, Intro-UIKit-Brücke separieren und Home-Briefing-Wertmodell/Ergebnisdarstellung herauslösen; fokussierten statischen Boundaryguard ergänzen. Home-Orchestrierung/weitere Großdateien bleiben offen; code-modularity-research-2026-10-15.md.
- [x] iOS-Shopverwaltung in zwölf Module aufteilen.
- [x] Manuellen Fulfillment-Handler aus Functions-Einstieg auslagern, Infrastruktur injizieren.
- [x] Shopify-Settings, Listener, Collection-/Sync-Aufrufe und sechs ungenutzte native Providerdateien entfernen.
- [x] Statische Modulgrenzen, CI-Berechtigungen und Job-Zeitlimits ergänzen.
- [x] Nicht mehr aufgerufene Shopify-Netzwerk-/Import-/Bestellerstellungshelfer und Token-/Konfigurationsabrufe entfernen; allgemeine Helfer und historische Datenleser erhalten.
- [ ] Verbleibende Legacy-Schemafelder, Kompatibilitätsendpunkte und produktive Altinstanzen gesondert inventarisieren/stilllegen.
- [ ] Produkt-/Warenkorbmodell auf eigene stabile Varianten-IDs prüfen; Legacy-Felder gezielt aus aktiven Entscheidungen lösen.
- [x] Bestelllisten-Datenzugriff in eigenen Observable Store auslagern; Kontowechsel/Stale-Responses im Quelltext absichern.
- [x] Fulfillment-Editor-Datenzugriff und Zustand in separaten Store auslagern; Kontowechsel invalidiert den Editor.
- [ ] Weitere Großdateien strukturiert zerlegen und Repository-Schnittstellen für Stores einführen.
- [x] Bestelllisten-Repository injizierbar machen; Firestore-Abfragen/Mapping aus dem Store entfernen, SDK-freie Page-/Cursor-Modelle ergänzen.
- [x] Fulfillment-Repository injizieren; Serverzugriff, Historie und Benachrichtigungsabruf aus Editor-Store lösen.
- [x] Katalog-Schreibzugriffe über injizierbaren Adapter abwickeln; Produkt-/Kosten-Transaktion und Kategorie-/Sortier-/Archivoperationen aus dem Store lösen.
- [x] Echtzeit-Katalogleser und Finanz-/Kosten-Mapping aus dem Store lösen; Kontowechsel und veraltete Listenerantworten im Quelltext absichern. Serverdaten-Vollständigkeit vor Produktbearbeitung prüfen; funktionale Abnahme bleibt offen.
- [x] Vollständige Dokumentstände von Produkt und privaten Kosten beim Speichern transaktional vergleichen; Kategorieänderung/-löschung und Archivierung gegen veraltete Dokumentstände absichern. Funktionale Konfliktabnahme bleibt offen.
- [ ] Kategorien-Referenzen serverseitig absichern, damit gleichzeitiges Löschen und neue Produktzuordnung nicht auseinanderlaufen.
- [ ] Shopify-bezogene Übersetzungen/Testfixtures/Dokumentation nachziehen.
- [ ] Secrets und deployte alte Funktionen separat inventarisieren und nach Freigabe stilllegen.

## B. Katalog und manuelle Auftragsbearbeitung

- [x] Eigene Pieces/Kategorien, Bilder, Varianten, Entwürfe, Duplizieren, Reihenfolge und Basisprüfungen.
- [x] Interne deutsche EUR-/19-%-Preisvorschau, ausdrücklich keine endgültige Gewinnberechnung.
- [x] Bestellliste mit Serverpagination, lokaler Suche und strukturierter Adressdarstellung.
- [x] Owner-Callable für PODpartner-Referenz, Ist-Kosten, Tracking, Revision und History.
- [x] Öffentliche Trackingdaten und lokale Kundenstatusanzeige ohne Lieferantenkosten.
- [x] Letzte 25 Bearbeitungsrevisionen im iOS-Admin anzeigen; Status, Bearbeiter-ID, Zeit und Referenzen, getrennte Ladefehler.
- [ ] Archivieren/Entfernen, ungespeicherte Änderungen und Upload-Orphans konsistent behandeln.
- [ ] Android-Adminpflege an iOS angleichen.
- [x] Android-Editor für manuelle Abwicklung mit privaten Ist-Kosten, Referenz, Tracking, Revision, Historie und Zustellprotokoll ergänzen; funktionale Abnahme offen.
- [x] Android-Bestellliste bei Konto-/Rollenwechsel leeren und verspätete Antworten aus altem Kontext verwerfen; funktionale Abnahme offen.
- [x] Alte direkte Abschluss-/Zahlungs-/Löschbuttons aus Bestellkarten entfernen; direkte Repositoryschreibwege sperren und Order-Clientupdates in Rules untersagen.
- [ ] Separate verifizierte Zahlungsbearbeitung für Bank-/Offlinefälle samt Belegabgleich umsetzen, bevor solche Zahlmethoden freigegeben werden.
- [ ] Admin-Mail/Push und Kundenbenachrichtigungen mit Zustell-/Fehlerstatus anschließen.
- [ ] Rechnungen, Lieferantenbelege, Erstattungen, tatsächliche Gebühren und Nachkalkulation verbinden.
- [ ] Finanzexport um echten Belegabgleich erweitern; keine DATEV-/Steuerkonformitätsbehauptung ohne Nachweis.

## C. Gesamte App und Kosten

- [x] Screenübergreifendes Paket für Profil/Galerie, Musik-/Video-Leerzustände, Bot/Agent-Nutzungshinweise/Membership, Support und Produktionsanfrage integrieren; Premium-Eingabefelder in Login/Registrierung/Checkout/Profil erben gemeinsame Field-Tokens. Vier Profilmodule, Lead-Sheet/Formmodule und gemeinsames Abo-Sheet getrennt. Sechster statischer Screen-Guard in Hygiene-CI. Detail-/Composer-/Adminzustände, Android und gesamte Geräte-/Funktionsabnahme offen; remaining-screens-integration-2026-10-16.md.
- [x] Kundenbestellansicht in Root/Karte/Overview-/Metabausteine und SDK-freie Statusformatierung zerlegen; gemeinsame StatePanel-/Section-/Badge-/Disclosurelayouts integrieren. Checkout-Rückkehr neutral statt pauschalem Erfolgssymbol, mit explizitem Zahlungsprüfungshinweis. Status-/Währungs-/Listener-/Geräteabnahme offen; customer-orders-design-integration-2026-10-16.md.
- [x] Bestellübersicht in wertbasierte Orderkarte und Listenkomposition trennen, gemeinsame Disclosure-/Status-/Aktionskomponenten nutzen. Leere Suche erklärt und löschbar; Retry nach Folgeseitenfehler erhält Cursor/geladene Einträge statt Initialreload. Geräte-/Pagination-/Kontowechselabnahme offen; order-list-design-integration-2026-10-16.md.
- [x] Manuelle Abwicklung auf gemeinsame Felder, Statuskarten und adaptive Aktionen integrieren; Historie separiert, Kostenparser zwischen Feldhinweisen/Store geteilt, Feedback explizit typisiert und parallele Zustellstatusabfragen gesperrt. Keine Preis-/Zahlungs-/öffentliche Datenvertragsänderung. Geräte-/Server-/Konfliktabnahme offen; fulfillment-design-integration-2026-10-16.md.
- [x] Shop-Produkt-/Kategoriepflege auf gemeinsame Felder/Schalter/Statuskarte integrieren, Variantendarstellung mit Bindings separieren, direkte numerische Feldhinweise ergänzen und lokale Save-Mehrfachaufrufe sperren. Preis-/Steuer-/Persistenzlogik unverändert; Geräte-/CRUD-/Konfliktabnahme offen. shop-admin-design-integration-2026-10-16.md.
- [x] Gemeinsame adaptive Aktionsgruppe in Home-Erfassen/Kennzahlen/Ownerbriefing und Settings-Shortcuts/Owner-Kommandos einsetzen. Home-Schnellaktionsbutton auf vorhandenen Markenbutton konsolidiert; Kennzahlenchips mit Mindesttouchhöhe/Textumbruch. Aktions-/Geräte-/Lokalisierungsabnahme offen; design-system-component-plan.md.
- [x] Gemeinsame Toggle-Zeile/-Tokens mit großer Schrift, Disabled-Umgebung und nativer Accessibility-Repräsentation ergänzen. Settings, Home-Fälligkeit und Katalogfilter migriert; bestehenden PremiumToggleStyle modularisiert und Reduce-Motion-konforme Mikroanimation integriert. Funktions-/VoiceOver-/Geräteabnahme offen; design-system-component-plan.md.
- [x] Vorhandene Panel-Oberfläche modularisieren und um quiet/Accessibility-Fallback erweitern; Panel-Tokens und generische SectionCard ergänzen, Settings-Sektionen und Musik-/Video-Disclosure migriert. Keine zweite globale Oberflächenimplementation. Appweite visuelle Kontrast-/Reduce-Transparency-Abnahme offen; design-system-component-plan.md.
- [x] Gemeinsame Disclosure-Komponente mit semantischen Tokens, nativer Aufklappsemantik, Kontrastrand und Reduce-Motion-Verhalten ergänzen; drei Musik-/Videoabschnitte migriert, Bindings und Scrollanker erhalten. Geräte-/VoiceOver-/Medienabnahme offen; design-system-component-plan.md.
- [x] Echte gemeinsame Text-/Secure-/Editor-Komponenten auf Feld-Tokens aufbauen; Settings-Kompatibilitätshüllen und fünf Home-Erfassungsfelder anbinden. Fokus-/Keyboardaktionen zentral, technische Eingaben ohne Autokorrektur. Keine Fach-/Persistenzlogik im Designsystem; statische Guard-Erweiterung. Geräte-/Keyboard-/VoiceOver-Abnahme offen; design-system-component-plan.md.
- [x] Gemeinsame Feld-Tokens/-Oberfläche für Fokus/Fehler/Disabled und Kontrast ergänzen; alle drei Settings-Eingabetypen migriert, optionale Feature-Fehlermeldung und Reduce-Motion-konforme Fokusanimation. Feldvalidierung je Feature und visuelle/VoiceOver-Abnahme offen; design-system-component-plan.md.
- [x] Wiederverwendbare Statuskarte/-Badge mit semantischen Tokens auf vorhandenen Grundlagen ergänzen; beide Settings-Statuskarten und Badge migriert. Skalierende Texte, Heading-/Icon-Semantik und erhöhter Kontrastrand; keine automatische Animation. Statischer Designguard ergänzt. Visuelle/VoiceOver-/Kontrastabnahme und weitere Featuremigration offen; design-system-component-plan.md.
- [x] Gemeinsame Auswahlkarte mit semantischen Komponenten-Tokens auf bestehenden Farb-/Layout-/Motiongrundlagen beginnen; Settings-Erscheinungsauswahl migriert. Zustandsanimation mit Reduce-Motion-Fallback, Kontrastrand und Selected-Semantik. Appweite Migration/Android/visuelle Kontrastabnahme offen; design-system-component-plan.md.
- [x] iOS-Start-Landing modernisieren: lokale Logomaske, Hell/Dunkel nach Einstellung, ein Home-CTA und klare Bereichsziele, scrollbar/große Schrift, Intro freiwillig statt automatischem Tonstart. OS-Launchscreen/Android und Geräte-/Analyticsabnahme offen; launch-modernization-2026-10-15.md.
- [x] Zusammenhängendes iOS-Admin-UI-Paket: adaptive Katalogzeilen/-Bereichswahl, lesbare Quellenfehler, Lade-/Fehler-/Leerzustände in Bestellungen, Upload-/Speicherfeedback und Tastaturbedienung in Piece/Kategorie/Abwicklung. Datenlogik unverändert; Geräte-/Lokalisierungs-/Androidabnahme offen. Siehe admin-ui-workflow-2026-10-15.md.
- [x] iOS Profil/Settings: adaptive Identitäts-/Meta-/Linklayouts, skalierender Profilname, lesbare Bio/Uploadanzeige, korrekte Linkzählung und adaptive Settings-Shortcuts. Headeroverlays, Editierflows/Adminlisten, Android und visuelle Abnahme offen.
- [x] iOS-Checkoutlayout fortsetzen: Zahlmethoden einspaltig bei großer Schrift mit ausgewählter Semantik und ungekürzten Erklärungen; Variantbadges/Mengenaktionen und Bestätigungszeilen adaptiv. Zahlungs-/Mengenlogik unverändert, Geräte-/Funktionsabnahme offen.
- [x] iOS-Produktfooter/Warenkorb: adaptive Summen-/Artikelübersicht, ungekappter Titel bei großer Schrift, scrollbare Bestellbestätigung und gestapelte Aktionen. Finanzlogik unverändert; übrige Checkoutlayouts/visuelle Abnahme offen.
- [x] Inhaltsflächenpaket iOS: Tracklayout/-aktionen bei großer Schrift stapeln, Videothek-Laden/Fehler auf StatePanel, Produktvarianten mit Touch-/Auswahlsemantik und Mengenbuttons mit Grenzsperren/Labels. Weitere Player-/Detail-/Checkoutzustände und visuelle Abnahme offen; media-product-quality-2026-10-15.md.
- [x] iOS-KI-/Agent-Einstiege mit semantischen skalierenden Titeln; KI-Header bei großer Schrift stapeln, unbelegtes Live-Badge entfernen und Composer-Tiefenerklärung ungekürzt anzeigen. Restliche Chips/Composer/Android und Geräteabnahme offen.
- [x] iOS-Agentfehler auf gemeinsamen StatePanel migrieren (Retry/Upgrade erhalten, keine Textkappung); Shop-Statuskarten mit Body-Schrift und Mindestaktionshöhe verbessern. Visuelle/Action-Abnahme offen, keine Zahlungslogikänderung.
- [x] Gemeinsame Zustandsanzeigen beginnen: iOS-StatePanel in Shopladen/Profilgalerie integrieren; vorhandenes Android-StatePanel mit Body-Schrift, Heading-Semantik und Ladesperre verbessern. Vollständige Fehler-/Offline-/KI-Migration und visuelle Abnahme offen.
- [x] Plattformübergreifendes Grundlagenpaket: Android-Lichtwelten für Musik/Video/Shop/KI/Agent anschließen und Interface-Metadaten auf Systemschrift bringen; iOS-Videoatmosphäre explizit integrieren. Zustands-/Accessibilityparität und visuelle Abnahme offen; siehe app-wide-foundations-2026-10-15.md.
- [x] iOS-Entdecken-Karten mit lokalisierten Zielbeschreibungen, umbrechendem Untertitel und Screenreader-Hinweis ergänzen; kompakte Portal-Chips auf Mindest-Touchfläche bringen. Geräte-/Layoutabnahme und Android offen.
- [x] Briefing-UI bereinigen: doppelte Root-Exportwege entfernen, Kopierfeedback, semantische Überschriften, zusätzliche Listenformate und eigener Hinweis für wartende Runs. Kein Polling, keine Geräte-/Funktionsabnahme.
- [x] iOS-Ownerbriefing mit UUID-Anfragegeneration und Invalidierung bei Konto-/Ownerwechsel absichern; alte Ergebnisse, Retrypfade und Completion-Status verwerfen, vorbereitete Exportdaten leeren. Keine serverseitige Run-Stornierung, Funktionsabnahme offen.
- [x] Serverquelltext: direkte Privat-zu-Team-Kopien in Webhook-Parsing und Fallbackwegen entfernt; iOS prüft Konto/Ownerstatus erneut vor Briefingdarstellung. Nicht deployt, keine Run-/Inhaltsabnahme; Sessiongeneration und explizite Inhaltsfreigabe bleiben offen.
- [x] iOS-Briefing-Lesbarkeit und Export überarbeiten: Body-Schrift/Textauswahl, adaptives Aktionslayout, privater Export mit Bestätigung, lokale Share-Sheet-Präsentation und kodierte WhatsApp-URL/Fallback. Backend-Privat-/Gruppenfallback und Geräteabnahme ausdrücklich offen; siehe briefing-sharing-handoff-2026-10-15.md.
- [x] Erstes iOS-Wolkenlicht-Fundament mit semantischen Bereichs-/Zustandsrollen, Hell/Dunkel-Intensitäten und Accessibility-Fallbacks. Home/Music/Shop und Hauptnavigation angebunden; übrige Zustandsintegration, visuelle Abnahme und Android offen. Details in atmosphere-worlds-2026-10-15.md.
- [x] Produktive Home-Entdecken-/Hero-Aktionen für Musik/Video an Hauptnavigation anbinden statt nicht mehr vorhandene Scrollanker anzusteuern; Video-Nebenbereiche und Musik-Einleitung aufklappbar machen. Funktions-/Geräteabnahme noch offen; Android unverändert.
- [x] iOS-Atmosphärenlogo proportional innerhalb der verfügbaren Fläche zentrieren und schwarzen Assetgrund per Helligkeitsmaske entfernen. Betrifft gemeinsame Hintergründe; separate Hero-Markenkacheln und Android noch offen. Vollständiger iOS-Debugbuild am 15.10.2026 erfolgreich, keine visuelle Geräteabnahme/Installation dieses Pakets.
- [x] Erste Typografie-Trennung im Quelltext: iOS-Interface nutzt semantische Systemschrift, Android-Body/Labels und kompakte Titel nutzen Default-Familie; Marken-Displayrollen bleiben erhalten. Swift-Syntax und statische Shopgrenzen geprüft, kein vollständiger Build/keine Geräteabnahme dieses Pakets. Individuelle Font-Overrides noch inventarisieren.
- [ ] Home/Music/Video/Galerie/Profile/Settings gegen einheitliche Komponenten- und Accessibilityregeln abschließen.
- [x] Native Standard-Textpfade an Server-Streaming mit Autorisierung vor Generierung anbinden; direkten Modell-Fallback entfernen.
- [ ] Verifizierte EUR-Kostenschätzungen, Modell-/Fallbackkosten, übrige KI-Routen und tatsächliche Abrechnung gegen das 15-EUR-Owner-Budget abnehmen. Kein garantierter Rechnungsdeckel.
- [ ] Security-/Lifecycle-Lücken und Aufbewahrung aus dem Risiko-Register schließen.
- [ ] CI-Spending/Branch-Schutz und getrennten Releaseprozess auf GitHub konfigurieren (nicht lokal simulierbar).

## D. Sicherung, Geräte und Veröffentlichung

- [x] Full-Zip auf ausdrücklichen Wunsch tatsächlich in Firebase vervollständigen: 18 eigene SKU-/Größen-/Farbvarianten und 89,90 EUR per updateTime-geschütztem Commit; keine Verkaufsflags geändert. Gesamtkatalog 149 SKUs ohne fehlende/globale Duplikate geprüft; signiert gebaut und auf Yangs iPhone installiert. Full-Zip-Budget/Checkout-Scope weiterhin getrennt offen; main-fullzip-three-colorways-2026-10-16.md.

- [x] Owner-Freigabeweg ergänzen: Varianten gesammelt nach lokaler Prüfung/Bestätigung im Entwurf schalten, getrennte ausdrückliche Owner-Kosten-/Liefer-/Zahlungsprüfbestätigung in Shopsteuerung, danach bestehender Öffnungsschalter mit Configprüfung. Signierter Build/Shopguard bestanden, keine Funktionsabnahme/Livefreigabe; owner-variant-release-flow-2026-10-16.md.

- [x] iOS-Owner-Schalter absichern: unbekannter Status geschlossen, parallele Toggleaktionen verhindern; Öffnen mit veröffentlichtem Piece und transaktionaler Config-/Stripe-/Kostenfreigabeprüfung, konkrete Fehlermeldungen; Schließen ohne Freigabehürden. Nur lokaler Quelltext, keine Liveöffnung oder Widerruf bestehender Stripe-Sessions; owner-store-switch-2026-10-16.md.

- [x] MAIN Full-Zip auf Owner-bestätigte Light Gray/Grey Blue/Red planen; einmalige Editoraktion für 18 gesperrte Größen-/Farbvarianten und 89,90-EUR-Basis/Variantenpreis ergänzen. Signiert gebaut und auf Yangs iPhone installiert. Speicherung durch Owner im Editor noch auszuführen; keine Livevarianten-/Startscopefreigabe. main-fullzip-three-colorways-2026-10-16.md.

- [x] Konsolidierten neuesten iOS-UI-Stand auf ausdrücklichen Wunsch signiert bauen und auf iPhone von Yang D. Nash installieren: BUILD SUCCEEDED, devicectl bestätigt com.skydown.ios. Keine Datenrücksetzung, kein automatischer Appstart/Shopöffnung/Kauf; manuelle Gesamt-Abnahme weiterhin offen. yang-iphone-installation-2026-10-16.md.

- [x] Fünftes lokales Doomscrolling-Paket: Shopkonfiguration in drei Aufgaben mit gepinntem Picker, FAQ-/Inspirationspflege kompakt aufklappbar bei erhaltenen Parent-Entwürfen; keine Autosaves/Cloudänderung. Statische Shop-/Settingsgrenzen bestanden, manuelle Geräteabnahme/Android und weitere Ownerbereiche offen; bounded-app-navigation-2026-10-16.md.

- [x] Viertes lokales Doomscrolling-Paket: Einstellungen-Bereichsmenü gepinnt, KI-Sessionauswahl mit Suche/acht Einträgen pro Seite, Streaming folgt nur nahe dem unteren Rand; manuelle Neueste-Nachricht-Aktion. Vorhandener KI-Chat, kein Nutzerchat. Statische Shop-/Settingsgrenzen bestanden, Funktions-/Geräteabnahme und Android offen; bounded-app-navigation-2026-10-16.md.

- [x] Drittes lokales Doomscrolling-Paket: Shop sechs Pieces/Seite plus Suche/keine-Treffer-Zustand und optionale kuratierte Auswahl; Profilgalerie acht Bilder/Seite; Bestellungen sechs/Seite. Gemeinsame Seitensteuerung, Reset bei Inhalts-/Filterwechsel; keine Checkout-/Cloudänderung. Android, übrige Screens und Geräteabnahme offen; bounded-app-navigation-2026-10-16.md.

- [x] Zweites lokales Doomscrolling-Paket: Musik-Suche/Künstlerrail auf sechs Einträge pro Seite, bewusste gemeinsame Seitensteuerung mit Video, Reset bei Suche/Katalogänderung; Home-Servicekapitel standardmäßig geschlossen. Keine Daten-/Abfragebegrenzung behauptet, keine Funktions-/Geräteabnahme, Installation oder Cloudänderung; bounded-app-navigation-2026-10-16.md.

- [x] Erstes Doomscrolling-UI-Paket lokal umsetzen: Piece-Editor in sechs gezielt anwählbare Bereiche mit gepinntem Picker trennen, Varianten kompakt aufklappen; Video-Filmauswahl auf sechs Clips pro Seite begrenzen. Keine Zoom-/Accessibilitysperre, keine Cloudänderung; appweite/Android-Fortsetzung und Geräteabnahme offen. bounded-app-navigation-2026-10-16.md.

- [x] Betreiberfreigegebene DE-/Stripe-Planbudgets live übernehmen: sieben Schutzfelder maskiert zurückgelesen, 15 private Stückkostenbudgets und 10-EUR-Mindestbeitrag je Piece gespeichert. Originalreferenzen/Annahmen erhalten; Tank und MAIN Full-Zip zurückgestellt. 15er-Policy erfolgreich deployt und Scope de-stripe-15-v1 live; Shop/Kostenfreigabe weiterhin false. merch-approved-budget-15-2026-10-16.md.

- [x] DE-Standardversand im angemeldeten PODpartner-Konto erneut lesen und aktuelle öffentliche Stripe-Kartenpreise recherchieren; konkrete 16-Piece-Planung mit 5,5%+0,35 EUR Payment, 7,50/4,50 EUR POD-Versandbudgets und getrennten Reserven rechnen. Nur Vorschlag, kein bestätigter Vertragstarif; Tank unterschreitet 5-EUR-Ziel nach Reserven knapp. Keine Livekonfiguration/Verkaufsfreigabe; merch-launch-cost-envelope-2026-10-16.md.

- [x] Mehrstück-Margenschutz ergänzen und gezielt in submitMerchOrder/startMerchCheckout erfolgreich deployen (beide Updates/Deploy complete bestätigt): echte Stückzahl und ausdrückliche POD-Zusatzversandkosten je Lieferzone; fehlender Ansatz sperrt bei aktiviertem Schutz. Centarithmetik/Safe-Integer-Prüfung, Syntax/Shopguard bestanden, keine Funktionstests; merch-multi-shipping-2026-10-16.md.

- [x] Gezielter Backendrollout nur submitMerchOrder/startMerchCheckout (us-central1, Node22) erfolgreich, Firebase CLI bestätigt beide Updates und Deploy complete. Startpolicy / Kostenkonfigurationsprüfung / falsche Shopify-Sync-Sperre in diesen Routen veröffentlicht. launchScope DE/Stripe/16 live, isOpen=false und launchCostsReviewed=false bestätigt. Kein Rules-/Webhook-/KI-Rollout, keine Variantenfreigabe/Zahlungsabnahme. merch-germany-launch-2026-10-16.md.

- [x] Betreiberentscheidung DE / Stripe / 16 Pieces ohne MAIN Full-Zip in fokussierter serverseitiger Startpolicy vorbereiten; exakte IDs und ausdrückliches Kostenfreigabe-Gate. Syntax/Shopguard bestanden. Noch nicht deployt/konfiguriert; fehlender CLI-Deploymentzugang und vollständige Gebühren-/Mehrstückversandkalkulation verhindern seriöse Verkaufsfreigabe. merch-germany-launch-2026-10-16.md.

- [x] Restliche drei private Kostendokumente MAIN Full-Zip / HORIZON Tank / Sweatshirt mit datierter Angebotsquelle und EUR-Basiskosten über Firebase Console anlegen; damit 17/17 Basis-Stückkosten vorhanden. Keine öffentlichen Kosten, Preis-/Verkaufsflags oder Tarife geändert. Vollständige Kalkulation und Release bleiben offen.

- [x] Fehlende private Basiskosten als Ursache der Adminmeldung identifizieren und 14 von 17 über angemeldete Firebase Console ergänzen, inklusive privater Quellenhinweise. Nach Verbindungsfehler vier Einträge erfolgreich erneut durchgeführt. Drei fehlende Kostendokumente/volle Preispläne offen. Quellenhinweis im iOS-Editor anbinden, Build/statische Grenzen bestanden; nicht installiert. private-cost-backfill-2026-10-16.md.

- [x] Aktuellen iOS-Stand mit privatem Preisplaner und Preisvorschlägen für alle 17 Pieces signiert bauen und auf iPhone von Yang D. Nash installieren (devicectl bestätigt). Keine Appdatenrücksetzung, kein Start/Funktionstest, keine automatische Firebasepreisänderung oder Verkaufsfreigabe; yang-iphone-installation-2026-10-16.md.

- [x] Preisvorschläge von vier auf sämtliche 17 eigenen Pieces ausdehnen (MAIN 8 / HORIZON 7 / HENTAI 2); bestehende vier Owner-Bestätigungen von 13 neuen Planungsvorschlägen unterscheiden. Statische ID-Abdeckung, getrennte interne Kostenbasis und Versand-/Gebührenannahmen dokumentiert; keine Livepreis-/Verkaufsfreigabe. collection-price-proposals-2026-10-16.md.

- [x] Vier freigegebene HORIZON-Kundenpreise in den iOS-Piece-Editor integrieren: exakte Katalog-IDs, EUR, nur gesperrte Entwürfe; bestätigte Übernahme auf Basis/Varianten mit normalem Speichern. Keine privaten Einkaufskosten eingebettet, keine Verkaufsflags/Versandtarife geändert. Noch nicht installiert oder in Firebase übernommen.

- [x] Auf Betreiber-bestätigten Original-Stückpreisen eine unveröffentlichte HORIZON-Preisstaffel für vier belegte Modelle rechnen; Gebühren-/FX-/Beschaffungs-/Retourenannahmen und Szenario-Deckungsbeiträge getrennt dokumentieren. Keine Garantie oder Liveübernahme; horizon-price-proposal-2026-10-16.md.

- [x] Drei vorhandene PODpartner-Bestellungen nur lesend als Kostenreferenz prüfen; aktuelle HORIZON-Variantenpreise und historische separate Brandingkosten dokumentieren. EUR-Anzeige nach USD-Vergleich wiederhergestellt. Widersprüchliche 0%-Differenzzeile in allen drei Bestellungen ungeklärt; keine Preis-/Kostenübernahme oder Verkaufsfreigabe daraus. Siehe podpartner-order-cost-audit-2026-10-16.md.

- [x] Private iOS-Preisplanung mit vollständigen Kostenansätzen, DE/EUR/19%-Einzelstückrechnung, konservativer Preisuntergrenze und rundem Vorschlag implementieren; nur in merchandiseCosts speichern, keine automatische Verkaufsfreigabe. Siehe merch-pricing-readiness-2026-10-16.md. Neue Preisplanung noch nicht installiert; reale Kosten/Gebühren und Server-Margenschutz offen.
- [x] Backend-Quelltext: bei aktiviertem Margenschutz fehlende explizite Payment-/Lieferkostenkonfiguration ablehnen statt Defaults als verifiziert zu verwenden. Syntax/statische Prüfung bestanden; nicht deployt, keine Funktionsabnahme. Liveconfig und Anbietergebühren noch einzutragen.

- [x] Owner-Sammelimport auf dem iPhone am 16.10.2026 tatsächlich ausgeführt und serverseitig lesend bestätigt: 17 neue ausgeblendete Produktentwürfe, 34 Bilder, 17 cm-Größentabellen, 131 gesperrte Varianten; alle 58 Shopify-Altimporte archiviert. Keine Löschung/Verkaufsfreigabe. Kalkulation, Lieferfreigabe und Backendrollout weiterhin offen.

- [x] Aktuellen signierten iOS-Importstand am 16.10.2026 auf „iPhone von Yang D. Nash“ installieren (`com.skydown.ios`, Installer bestätigt). Kein Appdaten-Reset, Start oder Funktionstest. Tatsächlicher Owner-Sammelimport und Backendrollout bleiben offen.

- [x] Lokaler iOS-Sammelimport für den geprüften PODpartner-Bestand: 17 ausgeblendete Piece-Entwürfe / drei Kollektionen, 34 echte Front-/Rückvorschauen mit wiederverwendbaren Storage-Uploads, atomare Create-only-Katalogübernahme mit stabilen IDs. TANGAJOE bis Designkorrektur ausgeschlossen; keine Provider-API oder Veröffentlichung. Siehe podpartner-app-draft-import-2026-10-16.md.
- [x] 11 modellbezogene Zentimeter-Größentabellen für 17 Pieces übernehmen, persistieren, in iOS/Android-Produktdetails anzeigen und bestehende Tabellen im iOS-Admineditor bearbeitbar machen. 131 gesperrte Größen-/Farbkandidaten vorbereiten; keine Lieferbestätigung. Quellen: podpartner-size-guides-2026-10-16.md. Geräte-/Funktionsabnahme offen.
- [x] Alten Shopify-Testkatalog im Owner-Sammelimport zur revisionsgeprüften, wiederherstellbaren Archivierung vorsehen; Sichtbarkeit/Verkauf/Sync deaktivieren, Bestellungen/Kosten erhalten. Tatsächliche Cloudbereinigung nicht ausgeführt. Unzulässige Abhängigkeit des manuellen Checkouts/Owner-Briefings vom alten Sync-Schalter im Quelltext entfernt; Backendrollout offen.
- [ ] Nach tatsächlich erfolgtem Owner-Import weitere Colorway-Fotos / reale Varianten / private Lieferantenzuordnung und vollständige Preiskalkulation ergänzen; HORIZON schwarz mit blauem Motiv, HENTAI hell/dunkel, Rest maximal drei verfügbare Farben abnehmen. MAIN-Full-Zip-Farbwahl offen; Sweatshirts nur Faded Black.

- [ ] Gesamten aktuellen Diff konsolidieren und nächsten nachvollziehbaren Git-Snapshot erstellen.
- [ ] GitHub-main erst mit bewusstem CI-Verhalten aktualisieren; vorhandene Testjobs bleiben erhalten.
- [x] Modularen iOS-Debugstand bauen und Android-Kotlinquellen kompilieren (keine Tests); Nachweis in consolidation-2026-10-15.md.
- [x] Signierten iOS-Debugstand auf Betreiber-iPhone installieren (2026-10-15, Yang D. Nash, com.skydown.ios). Nicht gestartet; Backendabhängigkeiten bleiben bis separatem Rollout unaktiviert. Kein Nachweis funktionaler Abnahme.
- [x] Konkrete Betreiber-Abnahmeliste in manual-release-acceptance.md für CRUD, Zahlungsabbrüche, Doppelklicks, Kontowechsel, Versand und Erstattung vorbereiten; nicht ausgeführt.
- [ ] Cloudfunktionen und Rules gemeinsam nach separater Freigabe veröffentlichen.
- [ ] App-Store-Update erst nach bewusster Betreiberfreigabe; keine unbelegte Fehlerfreiheits-/Gewinnzusage.

Aktuelles Paket: verbleibende Release-Risiken schrittweise schließen. Bestell-/Katalogdatenzugriff ist separiert. Variantenauflösung nutzt eigene gespeicherte IDs; fehlende/doppelte IDs und alte Shopify-Referenzen werden abgelehnt. Plattformübergreifende Funktionsabnahme und die offenen Punkte oben bleiben erforderlich. Keine neue Storeplattform, keine automatische PODpartner-Produktion.

## Ergänzung 2026-10-23 – Android Medien und Checkout-Sitzung

- [x] 2026-10-24: Alle zwölf Collabos gegen den 88-Einträge-Videokatalog geprüft. Jojee/Directa mit Inlitore-Arbeiten und Artist-/BTS-Metadaten ergänzt; Phils Spotify-URL-als-ID korrigiert. Native Spotify-Zielauflösung und umbrechende Android-Aktionen ergänzt. Vollständige Abdeckung/Lücken in collaboration-system-audit-2026-10-24.md; sieben Video-Zuordnungen ohne Beleg weiterhin offen. Keine unbelegte Vollständigkeitszusage.

- [x] 2026-10-24: Collabo-Aktionen direkt mit Arbeiten verknüpft: Toprack941 → Mama/Annem; Adnan und J3r-ry → gemeinsames Done Enough. Firebase versionsgeprüft geändert und vollständig nachgelesen; andere Collabos/Seiten/Videos unverändert. Adnans Artist-Page-Kanal bleibt erhalten, kein Kanal für J3r-ry. Keine App-Neuveröffentlichung nötig für diese vorhandenen Linkfelder; Geräteprüfung offen.

- [x] 2026-10-24: Owner-bestätigten Adnan-Kanal geprüft und verknüpft; „Jerry X Adnan (Done Enough)“ plus zugehörigen Short create-only in Firebase ergänzt. Release-/Artist-Credits Adnan + J3r-ry, Kanal ausschließlich Adnan. Nachgelesen; bestehende Videos/Collabos nicht überschrieben. Keine Medien in Firebase Storage, kein Store-Upload. Geräte-/neue Client-Zuordnungsabnahme offen.

- [x] 2026-10-24: Adnan und J3r-ry als Firebase-Artist-Pages und Collabos ergänzt, bestehende Einträge unverändert nachgelesen. iOS-/Android-/Shared-ID-Auflösung und Credit-Aliasse ergänzt. Android kompiliert, Swift-Syntax und statische Prüfungen erfolgreich. YouTube-Links noch beim Owner angefragt; keine geratenen Videolinks. Details: artist-pages-adnan-j3r-ry-2026-10-24.md. Kein neuer Store-Build/Upload.

- [x] Käuferauswahl: Farbe/Größe mit Menü-Pfeil und markierter aktueller Option; offene Menüs werden bei geändertem Optionssatz geschlossen. Mengenwahl als eigener wertbasierter `MerchQuantityStepper` (1–10) mit 48-dp-Iconaktionen, zugänglichen Aktionsnamen, stabiler Kennung und umbrechendem Layout aus dem Shop-Root extrahiert. Preise, Varianten-/Bildauflösung und Kaufberechtigung unverändert. Statische Prüfungen und Release-Kotlin-Kompilation erfolgreich, Geräte-/Kaufabnahme nicht durchgeführt.

- [x] Android-Systembereich wie iOS mit Systemsprache und eigenem Benachrichtigungsstatus gegliedert. Pauschale, nicht belegte „Reminder + Push: fully active“-Anzeige samt Workflow-Behauptungen entfernt. Statusfläche mit erlaubtem/deaktiviertem Icon, zugänglicher Statusänderung und Systemverwaltungsaktion; Bereichsmenü markiert aktuelle Auswahl visuell und semantisch. Keine neue Push-Funktion oder Berechtigung zugesagt; Android-Systemdialog bleibt plattformspezifisch. Geräteabnahme offen.

- [x] Musik-/Videosuche mit gemeinsamem SDK-freien Suchvertrag: Wörter unabhängig von Reihenfolge, Großschreibung und diakritischen Zeichen. Songgruppen enthalten nach der Suche nur passende Clips statt aller Clips einer teilweise passenden Gruppe. Hörprobenzeilen mit expliziten zugänglichen Aktionen, korrektem Lade-/Fehlersymbol und iOS-ähnlichen Zeilengrenzen außerhalb großer Schrift. Statische Prüfungen/Release-Kotlin-Kompilation separat geprüft; funktionale und visuelle Abnahme offen.

- [x] Video-Aufklappflächen mit Pfeil-Icons und zugänglichem Aufklappzustand; ausgewählter Clip mit Check-Icon statt Textsymbol. Seitennavigation kann umbrechen. Allgemeine Disclosure-Bewegung berücksichtigt reduzierte Bewegung; Clipauswahl öffnet/schließt unmittelbar.
- [x] Musik-Fokuskarte mit iOS-Notensymbol und mystischer Kontrast-Farbebene ergänzt; bestehende kompakte Höhe bleibt gemäß iOS-Aufruf `compact: true` erhalten.
- [x] Videofilter wie iOS als adaptives Raster statt horizontal versteckter Leiste: Kanal, Format, Artist, Song, Kategorie; bei großer Schrift einspaltig. Nur vorhandene Formate und optionale Metadatengruppen anzeigen. Treffer/Reset vor dem Player; Reset nur bei aktiven Filtern. Musik-Katalog nutzt den gemeinsamen Texteingabebaustein, zeigt Treffer/Leerzustand-Reset und verwirft den offenen Videodialog beim Künstlerwechsel.
- [x] Checkout-Antworten und Wiederaufnahme an Warenkorb-Sitzungsgeneration gebunden, nicht nur UID. Sitzungswechsel setzen Checkout-UI erneut auf den gespeicherten Zustand. Keine neue Zahlungsautorität und keine Backendänderung.
- [x] Gerätefreie statische Prüfungen und Android `compileReleaseKotlin` erfolgreich; keine funktionalen Tests ausgeführt.
- [ ] Ab-/Anmelden desselben Kontos während laufender Anfrage sowie visuelle Medienzustände am Gerät abnehmen. Gesamte App weiterhin nicht als 1:1 bestätigt. Keine Installation, Cloudbereitstellung oder Storeeinreichung in diesem Paket.

### Eingebettete Player und zugänglicher Videodialog 2026-10-24

- [x] Android ManagedAndroidWebView verwendet per-View onRelease für Freigabe und entfernt Hintergrund-WebViews unter STARTED aus der Composition. Globale pauseTimers-Aufrufe entfernt, damit andere WebViews nicht mitpausiert werden. Medien benötigen explizite User Gesture. Nach Rückkehr frischer Embed statt Hintergrundfortsetzung; Playerposition/Browserhistory können dabei verloren gehen und sind nicht als wiederhergestellt zugesichert.
- [x] Android YouTube-Dialog an verfügbare Höhe gebunden und scrollbar; Aktionen untereinander in voller Breite, Schließen-Icon 48 dp. Externes Öffnen schließt den internen Dialog zuerst. iOS fordert über bestehenden Coordinator Pause vor externer YouTube-Übergabe an.
- [ ] Native Abnahme für geringe Höhe/Querformat/große Schrift, Appwechsel, mehrere WebViews, Spotify-/YouTube-Provider, Fokus und Wiedergabeposition. Kein vollständiger WebView-Sicherheitsaudit, kein unterbrechungsfreies Resume zugesagt. Providerbeschränkungen nicht umgangen. Statische Guards/Swift-Parsing geprüft, Android-Kompilation separat; keine funktionalen Tests, Installation oder Liveänderung.

### Medien: Audiofokus und Unterbrechungen 2026-10-24

- [x] Android: gemeinsame Media3-Factory mit explizitem Musik-/Video-/SilentVideo-Vertrag an neun Player-Erzeugungen in Home, Artistprofil, Songkatalog, Video/Reels, Originaldialog und Agent eingesetzt. Hörbare Medien mit Plattform-Audiofokus und Becoming-Noisy-Pause; stummes Hero-Video ohne Fokusübernahme und mit Lautstärke null. Factory startet nicht selbst; bestehende explizite Aufrufoptionen bleiben erhalten. Intro behält eigenen Fokusvertrag und erhält Becoming-Noisy-Schutz.
- [x] iOS-Hörproben: kein mixWithOthers; fehlgeschlagene Sessionaktivierung startet keinen Player und meldet Fehler. Aktuelle Playerinstanz wird bei beginnender Unterbrechung und oldDeviceUnavailable gestoppt, ohne automatische Wiederaufnahme. Observer beim Stop/Deinit entfernt, verspätete Notifications durch Instanzvergleich abgegrenzt. Nicht pauschal auf alle AVPlayer-/WebView-Komponenten ausgedehnt.
- [x] Bestehenden statischen Playback-Guard um die neuen Quellverträge erweitert. Android compileReleaseKotlin, Swift-Parsing und Guards erfolgreich. Kein vollständiger iOS-Build, keine funktionalen Tests, Fokus-/Anruf-/Bluetoothmessung, Installation oder Liveänderung. Android-native Fokuswiederaufnahme und iOS-Stop unterscheiden sich; diese Policy ist noch nativ abzustimmen. WebView-Audio bleibt eigener Restpunkt.

### Musik-Songkatalog und Medienwechsel 2026-10-24

- [x] iOS-Musikfokus nicht länger auf vier Songs ohne Erweiterung begrenzt: zunächst vier, danach je sechs weitere; separate Rückkehr zu vier. Android ArtistMusicVideoCatalog ersetzt sofortiges Alle-Aufklappen durch denselben schrittweisen Umfang. Neue Aktionen DE/EN lokalisiert. Nur bereits geladene Songs, keine zusätzliche Netzwerkpaginierung behauptet.
- [x] iOS stoppt Hörprobe ausdrücklich beim Künstlerwechsel, vor zugehörigem Video und vor externem Songoriginal. Android-Menü für zugehörige Videos verwirft offenen Zustand bei geänderter Video-ID-Liste. Android-Video-ViewModel verwirft alte Listenerantworten nach Reload/Cleared über Generation; vorhandener iOS-Generationsschutz bleibt unverändert.
- [ ] End-to-End-Abnahme: Künstler → Song → mehrere zugehörige Clips → zurück, externe Provider, Hintergrund, Reload während Antwort, Auswahlwechsel während Streaming sowie überarbeitete Layouts. Keine neue Zuordnung aus unbekannten Song-IDs erfunden; vorhandener Titel-Fallback und dessen Grenzen bleiben eigenständiger Restpunkt.

### Gesamtabschluss und Home-Medienziele 2026-10-24

- [x] Bestehenden Gesamtplan `app-parity-master-plan-2026-10-22.md` um verbindliche Fortschreibung erweitert: High-End-Gestaltung zusätzlich zur Parität, 16 Abnahmebereiche, gemeinsame Qualitätsgates und konkrete bekannte Lücken. Kein Gesamtabschluss behauptet. Quellenindex 142 Swift-/27 Kotlin-Dateien separat; keine Gleichsetzung Datei = Screen oder indexiert = vollständig auditiert.
- [x] Android Home-Hero/Utility/People-Fallback öffnet echte music-/video-Shellziele statt bei beiden Aktionen nur denselben Mediencluster anzuscrollen. Beide Home-Player vor Navigation gestoppt, aktive Kennungen zurückgesetzt. Optionaler lokaler Fallback bleibt für nicht verdrahtete Standalone-Verwendungen.
- [x] Statische Gesamtchecks und Android compileReleaseKotlin erfolgreich. iOS-Referenz nur lesend verglichen, kein neuer iOS-Build. Keine funktionale/visuelle Abnahme, Geräteinstallation, Daten-/Backendänderung oder Veröffentlichung.

### Künstler entdecken: durchgehende horizontale Leiste 2026-10-24

- [x] Normale Musik-Discovery auf iOS/Android zeigt alle gefilterten Künstler im bestehenden Lazy-Horizontal-Layout statt zusätzlich auf Sechser-Seiten begrenzt zu sein. Suchergebnisse bleiben paginiert und zugänglich; keine Künstler-/Profil-/Wiedergabefunktion entfernt. DE/EN-Hinweis benennt horizontales Entdecken.
- [x] iOS-Scrollposition als Künstler-ID im Screen-State, auch bei Auswahl aus Suchergebnissen aktualisiert. Android erhält vorhandenen LazyListState statt bei jeder Liste auf Index 0 zu springen; echte Auswahl außerhalb des sichtbaren Ausschnitts wird eingeblendet, bei Reduce Motion ohne animiertes Scrollen. Kein Autoplay oder automatischer Künstlerwechsel beim Wischen.
- [ ] Native Abnahme: lange Listen, VoiceOver/TalkBack, große Schrift, Suche öffnen/schließen, Profil öffnen/zurück, Live-Reordering und Screen-Neuerstellung. Keine Zusicherung prozessübergreifender Positionserhaltung oder visuell identischer Zentrierung. Neue Künstler werden weiterhin über bestehende Datenquellen geladen, nicht durch neue Listener pro Karte.

### Scrollrichtung und Orientierung 2026-10-24

- [x] Bestehende Orientierung geprüft: iPhone Portrait, iPad alle Richtungen, Android ohne Lock. Keine pauschale Querformatfreigabe oder Activity-configChanges-Umgehung. Entscheidungen und offene Zustands-/Gestenabsicherung in `docs/spatial-navigation-and-orientation-2026-10-24.md`.
- [x] Einzelne Künstleraktion im Android-Musik-Hero nicht mehr horizontal versteckt. Gemeinsame BrandPills mit Textumbruch und ausreichender Mindesthöhe (iOS bestehender Touch-Token, Android interaktiv 48 dp). Statische Gesamtchecks, Swift-Parsing und Android compileReleaseKotlin erfolgreich.
- [ ] Drehung, große Schrift, schmale Fenster, Tastatur und Rückkehrzustände funktional/visuell abnehmen. Kein vollständiger iOS-Build oder Performance-/Sicherheitsnachweis, keine Installation/Veröffentlichung.

### Gemeinsame Mikrointeraktion 2026-10-24

- [x] Bestehende Druckreaktion weitergeführt statt neues Animationssystem eingeführt. iOS-Tactile-Style und Android-Pressable unterdrücken Skalierung/Versatz bei Reduce Motion. iOS-Style/Modifier ohne animierte Schatten, Sättigung und Helligkeitsfilter. Android: ein gemeinsamer Fortschritt statt drei unabhängiger Animationszustände; vertikaler Versatz in dp statt geräteabhängigen Pixeln.
- [x] iOS SkydownBrandActionButton und BrandHeroPill verwenden nativen ButtonStyle statt zusätzlicher Zero-Duration-Long-Press-Geste. Zusätzliche lokale Selection-Haptik im ActionButton entfernt; Press-Haptik bleibt. Keine verzögerte Aktionsausführung, Timer, Netzwerk-/Firebase-Zugriffe oder dauerlaufende Animation ergänzt.
- [x] Statische Gesamtprüfung, Swift-Parsing und Android compileReleaseKotlin erfolgreich. Keine funktionalen Tests, Performance-/Energie-/Scrollmessung, vollständiger iOS-Build oder Geräteinstallation. Andere Verwendungen des bisherigen Gesture-Modifiers sind noch nicht vollständig umgestellt; Haptik in aufrufenden Aktionen nicht global dedupliziert. Keine pauschale Leistungs- oder 1:1-Zusage.

### Home: Dramaturgie, Metapher und Fakten 2026-10-24

- [x] Bestehenden Home-Hero statt Fremdentwurf weitergeführt: DE/EN „Zwischen Straße und Horizont“ und verständlicher Einstieg über Musik, Filme, Pieces und Menschen. Owner-Overrides bleiben maßgeblich und können die neuen Fallback-Texte weiterhin ersetzen.
- [x] Kapitelintro erklärt ZweiZwei/Skydown als gemeinsamen Kontext. Android-Intro/Headline aus direktem deutschen Text in Ressourcen überführt; übrige Kapiteltexte sind noch nicht vollständig lokalisiert.
- [x] Standardmäßig geschlossene Entdeckung „Hinter dem Horizont“ in beiden bestehenden Kapitelkomponenten: eigener poetischer Entwurf ausdrücklich als Metapher, separat erklärter Luftspiegelungs-Fakt mit externer englischer WMO-Quelle. Keine Behauptung zu viralen China-Clips, numerologischer Wissenschaft oder psychologischer Wirkung. Keine Medienuploads oder neuen Datenlistener. Reduzierte Bewegung und zugängliche Aufklappsteuerung berücksichtigt.
- [x] Statische Guards und Swift-Parsing erfolgreich; Android Release-Kotlin kompiliert. Kein vollständiger iOS-Build, keine funktionale/visuelle Abnahme, keine Installation oder Veröffentlichung. Diese begrenzte Home-Änderung ist keine vollständige High-End-Überarbeitung von Musik, Film oder Gesamt-App.

### Medienwelt: native Hero-Grundlage 2026-10-24

- [x] iOS BrandHeroSurface/Android BrandHeroCard unterstützen optionale lokale Bildquellen als Hintergrund/Fallback. Vorhandene Owner-URL hat Vorrang; bei Laden/Fehler lokales Motiv, andernfalls dunkle Grundfläche. Helle Schrift bleibt nicht mehr auf einer hellen leeren Bildfläche stehen. Bild-Scrim auf beiden Plattformen verstärkt; dekorative Bilder ohne zusätzliche Screenreader-Ausgabe.
- [ ] Yotta-Entwürfe noch nicht als Standardbilder eingebunden. Rechte-/Motivfreigabe, Ausschnitt, tatsächliche Kontraste, Hell/Dunkel und visuelle Abnahme bleiben offen. Keine Behauptung, eine feste Deckkraft garantiere WCAG-Kontrast für jedes Foto. Keine neuen Downloads, Listener oder Hintergrundvideos durch die optionale lokale API.
- [x] Statische Gesamtguards und Swift-Frontend-Parsing erfolgreich; Android compileReleaseKotlin erfolgreich. Kein vollständiger iOS-Build, keine funktionalen Tests, keine Installation oder Veröffentlichung.

### Fotobasierte Markenflächen 2026-10-24

- [x] Lichtwelten erweitert: eigene Hauptlichtquelle/Position/Streuung je Home, Musik, Film, Shop, KI, Verwaltung, je Hell/Dunkel; sechs numerisch gleiche Profile auf beiden Plattformen. Endliche Kontexttransition/Reduce-Motion berücksichtigt, keine Loop/Downloads. Bestehende Screen-Zuordnungen genutzt, keine universelle Status-/Chat-Parität behauptet. Statische Checks, iOS-Simulator-Build und Android-Kotlin bestanden. Neue visuelle Weltenabnahme/Installation offen. Siehe `docs/light-worlds-2026-10-24.md`.

- [x] Home-Markenkomposition: frei gesetzte DE/EN-Horizont-Aussage statt weiterer Karte, doppelte Musik-/Videokarten unter dem Hero entfernt (Ziele in Hero/Tabbar erhalten). Native iOS-Hellmodus-Sichtung durchgeführt; Aussage und vorhandene Wolken-/Logowelt lesbar zusammen. Beide Builds/Checks erfolgreich, Android-/Dunkel-Sichtung offen. Nur Simulator installiert, keine physische Installation oder Cloudänderung.

- [x] Erste native Home-Screenshot-Sichtung im iOS-Simulator: fehlerhafte Wortumbrüche in schmalen Entdecken-Karten erkannt, adaptive Mindestbreite 260 auf beiden Plattformen umgesetzt. Nachher-Screenshot auf iOS angesehen: Titel lesbar, dafür mehr vertikaler Platz. Simulator-Build, Android-Kotlin und Gesamtcheck bestanden. Physisches Gerät, Dunkelmodus, kleine Breiten und Android-Sichtprüfung offen. Siehe `docs/home-native-visual-review-2026-10-24.md`.

- [x] Visuelle Signatur: skalierende Home-Markentypografie auf beiden Plattformen auf 52 angehoben, cinematische Untertitel verstärkt, statische obere Sucher-Ecken für Home-/Film-Fotos. Keine Utility-Titel vergrößert, keine neuen Downloads/Loops. Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin bestanden (`/tmp/skyos-visual-signature-*.log`). Noch keine native Screenshot-/Geräteabnahme, keine Installation; kein kompletter visueller Relaunch behauptet.

- [x] iOS-KI-Recovery korrigiert: bestätigter Server-Snapshot räumt alten Listener-Fehler auf, Cache nicht; gezieltes Seiten-Retry erhält Cursor/Readlimits, Listenerfehler verbindet explizit neu. Doppelter Reload bei Fehler entfernt. Gesamtcheck und iOS-Build bestanden; Android unverändert, keine Installation/Cloudänderung. Geräteabnahme offen.

- [x] iOS-Chat-Eingabe modularisiert: Entwurf/Sendecallback getrennt von Präsentation, Zeichenlimit/Zähler/Fehler sichtbar, kein stilles Abschneiden, Busy-Rückmeldung, interaktives Tastaturdismiss. iOS-KI-Verlaufsfehler mit explizitem Retry über bestehende Cursor-/Reload-Pfade. Gesamtcheck und iOS-Debug-Build bestanden. Keine Cloudänderung/Installation. Android-Nutzerchat-Oberfläche und funktionale Abnahme weiterhin offen; keine 1:1-Parität behauptet. Siehe `docs/chat-composer-recovery-2026-10-24.md`.

- [x] Merch-Produktauswahl: vorhandene Farben/Größen als direkt sichtbare benannte Optionen statt Dropdowns, Auswahlhäkchen/Selected-Semantics, bei großer Schrift einspaltig. Mengensteuerung, Variantenauflösung, Preise und Checkout unverändert; keine erfundenen Swatches. Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin bestanden. Keine Datenänderung/Installation/Kauffreigabe; echte Varianten-/Bildwechsel-Abnahme offen. Siehe `docs/merch-visible-options-2026-10-24.md`.

- [x] Settings-Einstieg: adaptive sichtbare Bereichskarten statt Menü, Icons/volle Titel/Auswahlhäkchen, bei Accessibility-Schrift einspaltig. Rollenbedingungen und Callbacks unverändert, iOS-Bereichserklärungen DE/EN lokalisiert. Benachrichtigungs-Systemaktion klarer gestaltet, keine neue Berechtigungslogik. Gesamtcheck/Modulguard sowie iOS-Debug-Build und Android-Release-Kotlin bestanden. Keine Installation; Geräteabnahme, Zustandsmodell-Parität und übrige Settings offen. Siehe `docs/settings-area-cards-2026-10-24.md`.

- [x] Film-Discovery: Kategorien mit geladenen Kataloganzahlen und Auswahlhäkchen direkt sichtbar; Detailfilter für Kanal/Format/Artist/Song aufklappbar mit Aktivzähler. Bestehende Suche, Reset, Pagination und Player erhalten. Eigene native Kategoriekomponenten, statische Modulgrenzen erweitert. Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin bestanden. Keine Datenänderung/Installation; Geräteprüfung, unbekannte Kategorie-Parität und restliche Android-Lokalisierung offen. Siehe `docs/video-discovery-categories-2026-10-24.md`.

- [x] Collabo-Portfolio auf beiden Plattformen mit modularen Werk-Karten: Thumbnail/Platzhalter, umbrechender Titel, getrennte Open-/Share-Aktionen, Thumbnail bei großer Schrift verborgen. Share enthält nur kanonischen öffentlichen Videolink und Titel; Android-Adapter mit Fehlerbehandlung. Einklappen setzt das Viererlimit zurück. Statische Gesamtprüfung und erweiterte Guards bestanden, iOS-Debug-Build und Android-Release-Kotlin erfolgreich. Keine Datenänderung/Installation; Geräteprüfung und Film-Kategorien offen. Siehe `docs/portfolio-work-cards-2026-10-24.md`.

- [x] Musik-/Artist-Verknüpfungen sichtbarer: wiederverwendbare native Clip-Auswahl mit Thumbnail, Titel, Play-Aktion und progressiver Offenlegung (drei Zeilen, Erweiterung in Dreierschritten). Dropdown-/textlastige Mehrfachauswahl in Song-/Artist-Flächen ersetzt; ID-Wechsel setzt Zustand zurück, Reduce Motion respektiert. Statischer Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin-Kompilierung bestanden. Keine Datenänderung/Installation; Geräteabnahme und Detail-Parität offen. Siehe `docs/music-film-discovery-2026-10-24.md`.

- [x] Gemeinsame Cinema-Präsentationsschicht für Home-/Film-Bühnen und Musik-Fokus auf beiden Plattformen: neun abgeglichene Tokens, gerichteter Textkontrast, zusätzlicher Bildraum mit Accessibility-Reduktion. Android-Cinema-Texte wachsen statt ein-/zweizeilig abzuschneiden; Musik-Crossfade/Inhaltshöhe nutzen Reduce-Motion-Helfer. Ankunft um 80 Punkte/dp reinen Abstand bei Normalschrift verdichtet. Gerätefreier Gesamtcheck, iOS-Debug-Build und Android-Release-Kotlin-Kompilierung erfolgreich. Keine Installation, keine Cloudänderung. Vollständige Screen-/Zustandsmatrix und verbleibende Grenzen: `docs/experience-universe-2026-10-24.md`. Keine Gesamt-App- oder visuelle Abnahme behauptet.

- [x] Nach Sichtung von 98 weiteren Studio-Vorschauen DSC01739 als dekorativen Musik-Fokus-Fallback auf iOS/Android eingebunden. Remote-Artist-Bild bleibt vorrangig; lokale Fläche auch während Laden/Fehler sichtbar. Keine neue individuelle Zuordnung oder Firebase-Änderung. Vier byte-identische Fotos, insgesamt 762.768 Bytes je Plattform. Statische Gesamtprüfung, Android-Release-Kotlin-Kompilierung und unsignierter iOS-Debug-Build erfolgreich; keine Funktionstests, visuelle Geräteabnahme weiterhin offen.

- [x] Vorauswahl aller 49 Fotos in den zwei Shooting-Serien abgeschlossen; drei stärkste bereits eingebundene Flächenmotive beibehalten, keine weiteren fast identischen Gruppenbilder ergänzt. Drei engere Individualkandidaten bleiben mangels Zuordnung unveröffentlicht. Zusätzliche beschriftete Adnan-Referenzen wegen Bildqualität nicht übernommen. Beide Builds des bereinigten Bildpakets erfolgreich; Einzelporträts weiterhin offen.

- [x] Nicht mehr verwendetes Inlitore-Asset aus beiden App-Paketen entfernt, im lokalen Review-Cache gesichert und über Git wiederherstellbar. Aktiver Paketvertrag: drei Shooting-Fotos, 684.537 Bytes je Plattform. Keine Yotta-Originale gelöscht. Frühere Drei-/Vier-Datei-Zahlen in den Durchgangsnotizen sind historische Zwischenstände.

- [x] Film-Fallback nach erneuter Fotosichtung durch echtes Live-Shooting-Foto DSC_0181 ersetzt (146.508 Bytes, beide Plattformen identisch). Balkonmotiv ausdrücklich ausgeschlossen, Phil-Zuordnung separat von Bildfreigabe dokumentiert. `docs/media/photo-editorial-decisions-2026-10-24.md` nennt tatsächlich gesichtete Bilder und Ausschlussgründe; kein vollständiger 49-Bilder-Audit behauptet.

- [x] Musik-Fokusbild auf beiden Plattformen oben ausgerichtet, mittlere Abdunklung reduziert; Film-Hero mit vorhandenem Inlitore-Produktionsmotiv als lokalem Fallback. Drei Bilddateien zusammen 765.300 Bytes je Plattform im statischen Integritäts-/Budgetvertrag. Individuelle Artist-Fotoauswahl und native Sichtprüfung weiterhin offen.

- [x] Zwei echte Yotta-Shooting-Fotos in bestätigter kühl/warm-Farbrichtung nicht-generativ in Adobe bearbeitet, auf 1.600 px begrenzt und in Home/Einstieg beider nativer Clients als lokale Assets eingebunden. Owner-Home-URL bleibt vorrangig. Keine personenbezogene Zuordnung aus Gesichtern und kein Cloud-Upload.
- [x] Beide eingebundenen Fotos als JPEG auf zusammen 538.029 Bytes je Plattform verkleinert (rund 91 % weniger als PNG-Arbeitsstände), komprimierte Bilder angesehen. Herkunft/Hash/Budget-Manifest und statischer Plattform-/Dateigrößen-Guard in den gerätefreien Gesamtcheck aufgenommen. PNG-Arbeitsstände außerhalb der App gesichert.
- [ ] Vollständige Fotoarchivsichtung und individuelle Artist-/Musik-/Film-Motive offen, ebenso Geräteabnahme. Siehe `docs/media/photo-selection-2026-10-24.md`. Die frühere Aussage „Yotta-Entwürfe noch nicht als Standardbilder eingebunden“ ist für Home/Einstieg durch diesen Schritt überholt, nicht für alle anderen Screens.

### Instagram-Portfolio-Abgleich 2026-10-24

- [x] Native Lichtarchitektur differenziert: gebogener warmer Home-Horizont, seitliches Musiklicht und diagonaler Film-Projektionskegel; ruhigere Owner-/Shop-Flächen. Standard-Wasserzeichen iOS aus, globale Android-Skyline entfernt. iOS-Debug-Simulatorbuild und Android-Debug-Kotlin-Kompilierung erfolgreich, gezielte statische Guards bestanden. Interaktive lokale Raumstudie gerendert und drei Dunkelansichten gesichtet. Kein nativer visueller Paritätsnachweis, keine Funktionstests/Installation/Cloudänderung. Siehe `docs/universe-art-direction-v2.md`.
- [ ] Lichtwelt hinter tatsächlichen nativen Inhalten in Hell/Dunkel, großer Schrift und Accessibility-Modi visuell prüfen; Android-Kontrast-/Transparenzparität und vollständiger Screen-Umbau bleiben offen.

- [x] Beide sichtbaren Profilraster geprüft: 24 Nash-/14 Skydown-Positionen, 36 unterschiedliche Beitragsseiten plus ein zusätzliches Reel. Kein vollständiger Archiv-/Story-Audit behauptet.
- [x] Firebase: Kazzal und Benji7 ergänzt; Adnan-/J3r-ry-Instagram-Links und drei Live-Clip-Credits korrigiert. Cop nach Owner-Bestätigung ausschließlich Adnan zugeordnet. Vier Dokumente atomar geändert und zurückgelesen; erneuter Dry-Run ohne Änderungen.
- [ ] Weitere Festival-Auftritts-Credits von direkten Partnerschaften unterscheiden; Blank ist inzwischen als Anzeigename vom Owner bestätigt, öffentliche Erfassung noch offen; mehrere Werke pro Collaborator zugänglich machen. Details und Quellen: `docs/instagram-portfolio-audit-2026-10-24.md`.

### Produktionspakete 2026-12-02 (lokaler Quellstand)

- [x] Zwei native Paketeinstiege und paketgebundener Serververtrag im Quellcode ergänzt; keine Migration bestehender Anfragen. [Handbuch-Nachtrag](handbooks/produktionspakete-nachtrag-2026-12-02.md).
- [ ] Native Builds, genaue Schriften und visuelle Parität, Emulator-/Geräteabnahme, PDF-Export und getrennte Rolloutfreigabe stehen aus.

### SKYDOWN Deep – Schritt 4: Intro clean und Hero-Plätze (2026-12-03)
- [x] Intro beruhigt: zentrierte Marke, einmaliger Aufstieg, ein Lichtkegel, Horizontlinie; keine Strahlen, kein Nebel, kein Schatten (iOS + Android).
- [x] Gemeinsamer Hero-Platz in `SkydownWorldSectionHeader` (iOS + Android): Keylight der jeweiligen Welt, Sucher-Ecken, Inhalt unten bündig, Mindesthöhe 200 bzw. 136 im Workspace; `SkydownScreenHeading` nutzt ihn ebenfalls.
- [x] KI-Tab ausgeloggt und KI gesperrt: statt gefüllter Karte ein eigener Hero-Platz (Welt Intelligence) mit dem Aufruf als Fußzeile.
- [x] Nachweis: statische Checks grün bis auf die 5 bekannten roten (apple_sandbox_client, apple_sandbox_signed_artifact, experience_scenes, skydown_lottie_assets, video_catalog_alias_search); Android `:androidApp:compileDebugKotlin` grün (Nutzer, 03.12. morgens); iOS-Run im Simulator, KI-Hero sichtbar geprüft.
- [ ] Android-Kompilierung nach der KI-Hero-Umstellung steht noch aus.

### KI-Chat über FreeLLMAPI (2026-12-03, lokal, nicht deployed)
- [x] `functions/src/security/freellmapi-text-transport.js`: OpenAI-kompatibler Aufruf `/v1/chat/completions` (model `auto`), Streaming per SSE, 45 s Timeout, max. 1024 Ausgabe-Tokens, keine Provider-Antworttexte in Fehlern/Logs.
- [x] `generateAiText` nutzt FreeLLMAPI, sobald `FREELLMAPI_BASE_URL` (Param, https) und Secret `FREELLMAPI_API_KEY` gesetzt sind; sonst unverändert Vertex/Gemini.
- [x] Nachweis: `node --check functions/index.js`, Transport-Smoke mit gemocktem fetch (JSON, SSE, HTTP 429); statische Checks ohne neue Rotwerte. Keine Testsuite, kein Deploy, kein Secret gesetzt.
- [x] Owner-Entscheidung 03.12. (geändert): Ist FreeLLMAPI konfiguriert, laufen ALLE Bot-Chats darüber (Staff-Sperre entfernt). Vorgabe: Das Gateway darf nicht an Google AI Studio routen (Gemini-API-Bedingungen: im EWR nur Paid Services für App-Nutzer).
- [x] Einwilligungs-/Datenschutztexte angepasst (52 Stellen: 11 iOS-Lokalisierungen, Swift-Fallbacks, 11 Android-`strings.xml`, `site/privacy.html`, `docs/legal/privacy.md`, `docs/legal/AI_USAGE_NOTICE.md`): wechselnde KI-Anbieter über das 22kydwn-Gateway, namentlich Google Gemini, NVIDIA, Mistral, Groq, Cloudflare, OpenRouter, Zhipu. iOS-Build in Xcode erfolgreich; Android-XML gültig.
- [ ] Offen: Android-Kompilierung; neue App-Version mit dem angepassten Einwilligungstext zügig veröffentlichen (Functions sind bereits live).
- [x] Tailscale Funnel läuft (Port 8443 → 127.0.0.1:31415); `functions/.env` (gitignored) enthält `FREELLMAPI_BASE_URL`.
- [x] Nutzer hat am 03.12. ~09:58 `generateAiText` und `generateAiVisual` deployed (us-central1, Node 22, 2nd Gen); `.env` geladen, Secret-Zugriff für das Compute-Service-Konto gewährt. Live-Test in der App steht aus.
- [x] Owner-Entscheidung 03.12.: Der kostenlose FreeLLMAPI-Weg reserviert kein Vertex-Textbudget (`boundedTextRoute: !freeLlmActive`, Kosten 0); Vertex behält die 2-€-Bremse. Nutzer-Tageslimits, Burst-Limit und Plan-Regeln (google_vertex) gelten weiter. `check_ai_funding_admission.mjs` entsprechend angepasst und grün.
- [ ] Offen: KI-Einwilligung nennt nur Google Gemini und muss für Google AI Studio/xAI angepasst werden. Mit `AI_REVENUE_FUNDING_ENABLED=true` würde der FreeLLMAPI-Weg als unbepreist abgelehnt.
- [x] Bilder über FreeLLMAPI (03.12., lokal): `functions/src/security/freellmapi-image-transport.js` (`/v1/images/generations`, model `auto`, b64 oder https-URL, max. 8 MB). `generateAiVisual` nutzt das Gateway, wenn konfiguriert: Kosten 0, kein bezahlter Vertex-Fallback; Nutzer-Kontingente bleiben. Smoke mit gemocktem fetch (b64, URL, 503, leer, http-URL abgelehnt); statische Checks ohne neue Rotwerte.
- [x] Secret `FREELLMAPI_API_KEY` vom Nutzer gesetzt (Version 1) → Projekt läuft auf Blaze.

### KI-Agent über FreeLLMAPI (2026-12-03, deployed)
- [x] Befund: Der Agent-Tab meldete „Agent braucht Aufmerksamkeit / kurz pausiert“. `skydownAgent` lief weiter über Grok (`grok-2-latest`, xAI) mit 110.000–260.000 Mikro-€ Reservierung und Gemini-Fallback; der Fehler kam als `internal` und wird in der App als „kurz pausiert“ angezeigt. Kill-Switches (`adminConfig/aiRuntime` → `bot.killSwitchEnabled`, `bot.agentCore.killSwitch`) stehen auf `false`; Remote Config `ai_enabled = true`.
- [x] `functions/src/security/freellmapi-text-transport.js`: optionaler Chat-Eingang `messages` (system/user/assistant, max. 48.000 Bytes); der bisherige `prompt`-Weg bleibt unverändert.
- [x] Neues Modul `functions/src/security/freellmapi-agent-route.js`: kürzt die ältesten Verlaufsrunden auf das Budget (die aktuelle Frage bleibt immer), max. 1024 Tokens, Temperatur 0,65, 2 Versuche.
- [x] `skydownAgent`: Secret `FREELLMAPI_API_KEY` ergänzt. Ist das Gateway konfiguriert und der Anbieter nicht Manus, antwortet der Agent über FreeLLMAPI. Kosten 0, kein bezahlter Grok/Gemini-Fallback (Owner-Entscheidung 03.12.); scheitert er, kommt `unavailable` („gerade nicht erreichbar“). Manus mit eigenem Key bleibt auf seinem Weg. Nutzer-Kontingente, Burst-Limit und Plan-Regeln bleiben bestehen.
- [x] `check_ai_funding_admission.mjs` hält fest: Nur der FreeLLMAPI-Agentweg ist kostenfrei, Grok/Gemini behalten ihre Schätzung.
- [x] Nachweis: `node --check` (index.js, beide Module), Smoke mit gemockter Erzeugung (Kürzung, Retry nach 429, sauberer Abbruch); statische Checks ohne neue Rotwerte (die 5 bekannten bleiben rot). Keine Testsuite, kein Deploy, kein Commit.
- [x] Nutzer hat am 03.12. ~11:05 `skydownAgent` deployed (us-central1, Node 22, 2nd Gen, „Successful update operation“).
- [ ] Offen: Live-Test im Agent-Tab.
- [ ] Offen: Antworten mit Werkzeugaufruf bzw. Automationen laufen weiter über die bestehenden Activepieces/n8n-Wege; die Modellqualität bei `auto` (Reasoning-Modelle schreiben teils Denktext in `content`) ist nicht abgenommen.

### SKYDOWN Deep – Performance Bildschirmwechsel (2026-12-03)
- [x] Befund: Bildschirmwechsel ruckeln auf dem iPhone. Der gemeinsame Raum-Hintergrund `SkydownAtmosphereBackdrop` (59 Verwendungen) legt Canvas-Licht, vollflächiges Film-Korn mit `.blendMode(.overlay)` (seit Checkpoint 4f154153) und Scrim übereinander; das wurde bei jedem Übergang live über den ganzen Bildschirm neu gemischt.
- [x] iOS: `.drawingGroup()` auf dem Backdrop fasst die Ebenen in eine GPU-Textur zusammen; Aussehen unverändert. Android zeichnet Licht und Korn bereits in einem Canvas, dort keine Änderung.
- [x] iOS-Build per Xcode Run auf „iPhone von Yang D. Nash“ erfolgreich.
- [ ] Offen: Abnahme durch den Nutzer auf dem Gerät (Debug-Build mit Debugger ist grundsätzlich langsamer; echte Messung mit Release-Konfiguration bzw. Instruments).

### SKYDOWN Deep – Kino-Titel-Intro und neutrale Linien (2026-12-03)
- [x] Owner-Entscheidung 03.12.: Intro im Stil „Kino-Titel“; Design „clean, nicht Prototyp“, der bunte Strich soll weg. Stabilität geht parallel vor.
- [x] Neues Modul `SkydownTitleReveal` (iOS `Utilities/Design/SkydownTitleReveal.swift`, Android `component/SkydownTitleReveal.kt`, gleiche Werte): ein linearer Fortschritt über 2,2 s steuert alle Phasen. Ablauf: Schleier hebt sich, Logo wird von links mit weicher Kante und schmalem Lichtband freigelegt, Kamera setzt sich (1,035 → 1), neutrale Haarlinie, Slogan, Letterbox-Balken öffnen sich. Keine Timer, kein `delay`, keine Schleifen; bei Reduce Motion sofort das Endbild.
- [x] `SkydownOpeningStage` und `LaunchArrivalView`/`LaunchArrivalScreen` nutzen das Modul. Das Licht hinter dem Logo ist jetzt neutral (Wolkenweiß statt Markenfarbe). Der Nachthimmel der Ankunft ist auf iOS per `.drawingGroup()` eine statische Textur.
- [x] „Bunter Strich“ ersetzt: `SkydownCinemaHorizon` (19 Verwendungen) ist eine neutrale 1-pt-Haarlinie, auf Wunsch zentriert. Die Raum-Linie im Abschnittskopf (`SkydownWorldEntryLight`) ist statisch und neutral statt Lottie bzw. Farbverlauf. iOS und Android gleich.
- [x] `check_self_explanatory_world.mjs` an die Entscheidung angepasst (statische neutrale Linie statt Lottie-Horizont).
- [x] Nachweis: iOS-Build per Xcode Run auf „iPhone von Yang D. Nash“ erfolgreich; statische Checks ohne neue Rotwerte (die 5 bekannten bleiben rot, `check_device_free_quality` ruft zwei davon auf).
- [ ] Offen: Android-Kompilierung durch den Nutzer; Sichtabnahme des Intros auf dem Gerät.

### SKYDOWN Deep – Interaktion, Tab-Leiste und ruhige Karten (2026-12-03)
- [x] Nutzer-Feedback 03.12.: Buttons reagieren kaum sichtbar, Tab-Wechsel dauert zu lange, die Zeitleiste unten sieht wischbar aus, ist es aber nicht.
- [x] Druck-Feedback (iOS + Android): `pressedScale` 0,982 → 0,965, Abdunkeln beim Drücken 0,985 → 0,82 (`SkydownActionTokens.pressedOpacity` bzw. `skydownPressable`); auf iOS Druck-Animation als kurze Feder (0,18 s).
- [x] Tab-Wechsel: Letterbox-Schnitt entfernt (iOS `MainTabView`, Android `SkydownApp`); animierte Vollbild-Unschärfe beim Szenen-Einstieg entfernt (`SkydownSceneMotion`); `screenTransition` 0,28 → 0,2 s.
- [x] Zeitleiste (`SkydownReelNavigation`, iOS + Android): der Abspielkopf lässt sich ziehen, folgt dem Finger, gibt pro Welt ein Tick-Feedback und wechselt beim Loslassen. Tippen bleibt möglich (Ziehen erst ab 10 pt). Abspielkopf mit schneller Feder statt 0,5-s-Kurve.
- [x] Karten (`SkydownPanelSurface`/`skydownPanelSurface`, 89 Verwendungen auf iOS): neutrale Haarlinie statt farbigem Verlaufsrand, kein farbiger Eckenschein, eine statt zwei Schatten. 50 dekorative Akzent-Ränder auf iOS (≤ 20 % Deckkraft) und 5 auf Android sind jetzt neutral (`AppColors.hairline`); Auswahl- und Aktivränder behalten ihre Farbe.
- [x] Nachweis: iOS-Build per Xcode Run auf „iPhone von Yang D. Nash“ erfolgreich; statische Checks ohne neue Rotwerte.
- [ ] Offen: Android-Kompilierung durch den Nutzer; Sichtabnahme; Eckenradien vereinheitlichen (aktuell 8 verschiedene Literalwerte neben den Tokens 22/14/10).

### Performance – gemessene Hänger behoben (2026-12-03)
- [x] Messung: Time Profiler auf „iPhone von Yang D. Nash“ (Release-Build, 20 s, Enter + Tab-Wechsel; Trace unter `tmp/perf/`). Hauptthread: Severe Hangs von 4,21 s und 3,48 s plus ein Microhang von 0,42 s.
- [x] Ursache 1 (~94 % der Hänger-Zeit): `SkydownVideoHubItem.catalogArtistLabels` hat für jedes Video bei jedem Neuzeichnen des Videokatalogs (`VideoCatalogQuery.results`, `VideoCatalogControls.artists`) 11 Unicode-Regexe neu kompiliert (ICU `UnicodeSet`). Fix: `VideoCatalogTitleCredits` kompiliert die Muster einmal und merkt sich das Ergebnis pro Titel (`NSCache`, max. 4000); Trefferregeln unverändert. Android hat die Muster bereits vorkompiliert (`VideoCatalogQuery.titleAliases`).
- [x] Ursache 2 (~5 %): `HomeViewModel.parsedTrackReleaseDate` hat bei jedem Sortiervergleich fünf Datumsformatierer neu erzeugt. Fix: einmalig erzeugte statische Formatierer, gleiche Reihenfolge und Formate.
- [x] Xcode-Schema: „Run“ startet zum Testen von Tempo und Design jetzt `Release` (`Skydown App.xcscheme`, LaunchAction). Hinweis: Debug ist unoptimiert und hat zusätzlich die Rive-Lichtwelt auf Home aktiv (`SkydownHomeRivePilot` nur in DEBUG).
- [ ] Offen: erneute Messung nach dem Fix; Schema zum Debuggen ggf. wieder auf `Debug` stellen.

### Hero-Momente – Phase 0 (Fundament) und Phase 1 (Videos) (2026-12-03)
- [x] Owner-Freigabe 03.12. („go“): Reihenfolge laut `docs/hero-moments-plan.md`; Android vorher grün kompiliert (nur eine bekannte Warnung in `SkydownPremiumControls.kt`).
- [x] iOS-Modul `Utilities/Design/SkydownHeroTransition.swift`: Tokens (Öffnen 0,38 s / Dämpfung 0,86, Schließen 0,30 s, Reduce-Motion 0,18 s, Wisch-Schwelle 18 %, Quell-Ecken = Kartenradius 22), stabile Quell-IDs, Haptik (leicht beim Öffnen, weich beim Andocken), `skydownHeroScope`/`skydownHeroSource`/`skydownHeroDestination` über `matchedTransitionSource` + `navigationTransition(.zoom)`. Wischen nach unten = System-Geste des Zooms. Reduce Motion: kein Zoom, Standard-Präsentation.
- [x] Android-Modul `component/SkydownHeroScope.kt`: gleiche Tokens (Steifigkeit 273 aus 0,38 s), `SkydownHeroRegistry` merkt Bildschirm-Positionen der Quellen, `SkydownHeroStage` im Dialog wächst per Feder aus der Quelle, schließt über Zurück/Schließen/Wischen nach unten und dockt an. Grund: Vollbild-Viewer sind eigene Dialog-Fenster, `SharedTransitionLayout` reicht nicht über Fenster. Eigene Abdunklung statt animierter Unschärfe; System-Fensteranimation und -Dim im Dialog aus. Reduce Motion: Überblenden.
- [x] Phase 1 Videos: Video-Hub-Bühne (Player-Karte) → Reel, Original-Viewer und YouTube-Player; Video-Hub-Hero → Original; Home-Featured-Video → Vollbild/Original. Beim Schließen wird die Quelle freigegeben. Android-Reel behält vertikales Blättern (kein Wischen-zum-Schließen, Zurück dockt an). YouTube auf Android: erst Position sichern (`afterCapture`), dann andocken.
- [x] Bewusst nicht in Phase 1: Admin-Bibliothekszeilen (liegen im Admin-Sheet, das beim Öffnen schließt → keine stabile Quelle); Song-Videos auf Künstlerseiten (Phase 5, Zeilenbudget 120 in `ArtistVideoCatalogContent`). Eckenradien-Vereinheitlichung verschoben: die Radien sind an Abstands-Tokens gekoppelt (`stackSpacingCompact = tightRadius` usw.), eigener Schritt.
- [x] Neuer Check `scripts/check_hero_moments.mjs` (Token-Parität, Reduce-Motion-Weg, keine Schleifen/Unschärfe/IO, Verdrahtung Phase 1). `check_artist_video_scene.mjs` akzeptiert jetzt auch den Hero-Weg (Sichern → Andocken → `onDismiss`). Statische Checks: keine neuen Rotwerte (nur die bekannten 5).
- [ ] Offen: Android-Kompilierung, Release-Build auf „iPhone von Yang D. Nash“, Time-Profiler-Stichprobe (< 250 ms), Abnahme durch den Owner.

### Lebendig-Schicht Stufe 1 – Scroll-Settle (2026-12-03)
- [x] Owner 03.12.: „jeder screen usw alles muss topnotch werden interaktiv lebendig“. Als Querschnitt in `docs/hero-moments-plan.md` aufgenommen.
- [x] iOS `Utilities/Design/SkydownLiveScroll.swift` (`visualEffect`, Sichtfenster der ScrollView), Android `component/SkydownLiveScroll.kt` (`onGloballyPositioned` + `graphicsLayer`, keine Recomposition). Gleiche Werte: Randzone 120, −4 % Größe, −35 % Deckkraft, 10 pt Aufstieg. Reduce Motion: keine Wirkung. Flächen höher als das Sichtfenster bleiben unverändert.
- [x] Eingehängt in die gemeinsamen Karten (`SkydownPanelSurfaceModifier` iOS, `Modifier.skydownPanelSurface` Android) und wirkt damit in allen Screens mit Karten. Check in `check_hero_moments.mjs` ergänzt; keine neuen Rotwerte.
- [ ] Offen: Android-Kompilierung, Release-Build, Time-Profiler-Stichprobe beim Scrollen, Sichtabnahme.

### Einstieg-Button als eigener Moment (2026-12-03)
- [x] Owner 03.12.: „der erste einstieg button fühlt sich an als ob der nix macht“. Ursache: Der Tipp baut sofort die ganze App-Shell auf (`MainTabView` bzw. Shell in `SkydownApp`); bis die steht, blockiert der Hauptthread und der Druck-Zustand wird nicht sichtbar.
- [x] Fix in der Ankunft selbst (iOS `SkydownLaunchArrivalView`, Android `LaunchArrivalScreen`, gleiche `SkydownEntryTokens`): Tipp → sofort Haptik (mittel), der Inhalt fährt in 0,26 s auf 1,06 und blendet aus, ein weiches Licht öffnet sich; erst danach der Wechsel. Gilt für „Enter“ und die drei Direktwege. Doppeltipps werden ignoriert. Reduce Motion: sofortiger Wechsel mit Haptik. Kein `delay`/`Task.sleep` (Animation mit Abschluss-Callback bzw. `Animatable`).
- [ ] Offen: Shell-Aufbau selbst messen (Time Profiler, Enter) und verkürzen; Sichtabnahme.

### High-End-Durchgang Home + lebendige Interaktion (2026-12-03)
- [x] Owner 03.12.: „das muss wirklich high end werden“, Fokus Look, Bewegung, Screen für Screen; „bei jeder interaktion lebendigkeit spürt“. Sichtung von Home auf dem iPhone über Device Hub.
- [x] Jede Berührung (zentral): Loslassen federt jetzt minimal über die Ruhelage zurück (iOS `SkydownMotion.pressRelease` response 0,34 / Dämpfung 0,52 in `SkydownTactileButtonStyle`, `skydownInteractiveFeedback`, `SkydownBrandActionChrome`; Android `skydownPressable` mit `releaseDampingRatio` 0,52 / `releaseStiffness` 341). Drücken bleibt straff mit Haptik. Reduce Motion unverändert ohne Bewegung.
- [x] Home-Kapitel statt Icon-Zeilen: Film, Pieces, Studio als fotografische Plakate (Bundle-Bilder Live Production, Street Arrival, Music Detail), Bodoni-Titel, Nummern 01–03, wischbar mit Einrasten, Parallax im Bild, Nachbarkarten treten zurück (iOS `HomeChapterRail`, Android `HomeChapterRail.kt`). Große Schrift: bisherige Liste bleibt.
- [x] Musik/Video: System-Segmentsteuerung ersetzt durch Kapitel-Reiter mit federnder Linie und Tick-Haptik (iOS `HomeMediaLaneSwitch`, Android `HomeMediaLaneSwitch.kt`).
- [x] Fehler behoben: Workflow-Knopf in der Home-Leiste war eine leere weiße Kachel (`SkydownBrandActionButton` ohne Titel); jetzt ruhiges Icon wie die Nachbarn.
- [ ] Offen: Release-Karte (größeres Cover, Bodoni), Home-Hintergrund tiefer statt Blauschleier, restliche Screens.
- [x] Owner 03.12.: SKYDOWN-Logo als subtiler Hintergrund → `SkydownBrandWatermark` (iOS/Android, gleiche Werte: Deckkraft 7 % dunkel / 5 % hell, 115 % Breite, Mitte bei 62 % Höhe), auf Home über der Atmosphäre und unter dem Inhalt; statisch, nicht bedienbar, für Screenreader unsichtbar.
- [x] Owner 03.12.: „keine kanten … als ob da 2 screens wären“ → Home ist ein durchgehender Raum: Hero ohne eigene Fläche, Foto löst sich ab 86 % Höhe per Maske in den Hintergrund auf (iOS `dissolveMask`, Android `homeDissolve()`), Übergangsbalken und die zweite Hintergrundfläche unter dem Inhalt entfernt.
- [x] Owner 03.12.: sichtbare Zustände beim Drücken → gemeinsamer Druck-Stil leuchtet unter dem Finger auf (dunkel +10 % Helligkeit) bzw. dunkelt leicht ab (hell), formtreu (iOS `brightness`, Android `SrcAtop` nur auf dem Inhalt). Marken-CTAs bleiben farbtreu (eigener weißer Druck-Rand), wie `check_action_interactions` verlangt.
- [x] Owner 03.12.: neues Material soll überwiegen → Kapitel-Plakate aus der Yotta SSD („22 MAIN“): Film = Plaza-Shooting `Plaza/Send/DSC01861.jpg` (Ausschnitt ohne Kennzeichen), Pieces = SKYDOWN-Hoodie `Main Allstars Tape/Fotos/… DSC00614.JPG`, Studio = `Fotos 22/…/Sutdio/DSC01748.jpg`. Als 960×1280-JPEG (73–148 KB) in iOS (`SkydownChapterFilm/Pieces/Studio`) und Android (`drawable-nodpi/skydown_chapter_*.jpg`); Originale unverändert.
- [x] Owner 03.12.: Logo kleiner und mittig → Wasserzeichen 72 % Breite, exakt Bildschirmmitte (beide Plattformen).
- [x] Owner 03.12.: Home scrollt nicht weit genug, letzter Button wirkt buggy → zusätzlicher Auslauf `SkydownLayout.reelClearance` (56 pt) über der Zeitleiste.
- [x] Owner 03.12.: Einstieg „fühle nichts, der Button verschwindet nur“ → Einstieg v2: kräftige Haptik (iOS heavy, Android Confirm), der Button leuchtet weiß auf, Licht geht aus der Button-Position auf und füllt den Raum (Kreis-Verlauf, 2,4× Bildschirm), Dauer 0,42 s statt 0,26 s, danach der Wechsel. Gleiche Tokens auf beiden Plattformen.
- [x] Home Release-Bühne: Cover 116 statt 52 mit weichem Schatten (bei Wiedergabe leicht vergrößert), Titel in Bodoni 28, Künstler als Barlow-Label; runder Play-Knopf mit sichtbarem Zustand (Lichtring bei Wiedergabe, Symbolwechsel Play/Pause, Fortschritt beim Laden, Haptik beim Zustandswechsel). iOS `HomeReleasePlayButton`, Android `HomeReleaseStage.kt`, gleiche Tokens. Doppeltes „Aktuell“ über den Reitern entfernt (iOS).
- [x] Musik, Songs & Videos: Werke ohne eigene Karte (keine Kästen/Kanten), ruhige Liste mit feiner Trennlinie; Abspiel-Zeile und Versionen unverändert (iOS `MusicCatalogSongRow`, Android `MusicCatalogSongRow.kt`).
- [ ] Offen Musik: Studio-Karte oben, Künstler-Foto mit harter Oberkante, lila Schleier; dann Videos, Shop.
- [x] Owner 03.12.: „tiefer … wirklich premium cinematisch“ → Atmosphäre im Dunkelmodus app-weit tiefer: Key-Licht 0,58→0,36, Rim 0,32→0,20, Architektur 0,07→0,04, Horizont 0,20→0,14 (iOS/Android gleich, `check_spatial_color_contract` grün). Weniger Farbschleier, mehr Nacht.
- [x] Welt-Fotos (Musik-Bühne, Video, Künstler, Studio, Shop) blenden oben weich ein statt mit harter Oberkante: `photoTopFull` 0,01→0,18 (beide Plattformen).
- [x] Musik: Studio-Einstieg als Kino-Plakat mit Studiofoto, Bodoni-Titel und Verlauf statt Icon-Karte (iOS `studioServiceEntry`, Android eigener Baustein `StudioCatalogEntry.kt`; Check auf neue Datei umgestellt). Bleibt einmal über dem Katalog.
- [x] Video: seitliche Perspektivlinien der Atmosphäre entfernt (`darkPerspectiveAlpha`/`lightPerspectiveAlpha` 0, beide Plattformen), sie wirkten als Kanten neben dem Hero. Hauptaktionen im Player („In App abspielen“, „Vollbild öffnen“) hell wie „Eintreten“ statt YouTube-Rot/Lila (iOS + Android). Auslauf über der Zeitleiste auch für Musik, Video und Shop (`reelClearance`).
- [x] Owner 03.12.: Hero-Karte der anderen Screens „luschig, lasch“ → Welt-Hero (`SkydownWorldHeroStage`, genutzt von Video, Musik-Hub, Shop u. a.) mit eigener Kino-Geometrie: Foto 460 statt 320 pt hoch, Titel in Bodoni Display 56 statt 46, Titel steigt direkt aus dem ausblendenden Foto (Bildraum 210 statt 112). Neue paarige Tokens `hero*` (iOS/Android); `check_cinema_contract` prüft sie samt Leseachse.
- [x] Video-Hero randlos: Foto nutzt die volle Breite des Scroll-Containers (`containerRelativeFrame`) statt negativem Innenabstand; keine Seitenkanten mehr.
- [x] Shop-Hero: Kampagnenbild randlos und größer (420 statt 260, Titelabstand 230 statt 120, beide Plattformen), Titel in Bodoni Display 56.
- [x] Shop-Katalog (iOS): Produkte als große Plakate über die volle Breite (Bild ~1,05:1 auf weißer Studio-Matte mit 20 pt Luft, runde Kartenecken), Name in Bodoni 28 statt Daumennagel-Zeile. [ ] Android-Gegenstück `MerchandiseCard.kt` folgt.

### SKYDOWN Deep – Android-Shop-Plakate und Künstler-Hero (2026-12-03)
- [x] Übernommener Arbeitsstand auf `main` (`4f154153`) mit `:androidApp:compileDebugKotlin` erfolgreich kompiliert. Keine Kotlin-Blocker in den übernommenen Änderungen gefunden.
- [x] Android-Katalog: vertikale Produktplakate mit Bild über die volle Kartenbreite, weißer Matte, 20 dp Zonenabstand, Breite/Höhe 1:1,05, Kartenradius 22 dp und umbrechendem Bodoni-Namen bei 28 sp. Galerie, Preis, Verfügbarkeit und Optionsaktion bleiben erhalten.
- [x] Künstlerseiten auf iOS und Android: Foto und begleitende Lichtfläche reichen bis an die Seiten des Scrollbereichs. Beim Foto-Hero steht der Name in Bodoni 56, ohne Foto und bei barrierefreier Schriftgröße bleibt die redaktionelle Größe. Avatar, Text, Künstlerwerke und Aktionen bleiben getrennte Elemente.
- [x] Android nach den Änderungen erneut erfolgreich kompiliert. Statischer Durchlauf: 95 grün, 7 nach Vorgabe ausgelassen, 4 vorbekannte Fehler ausgegeben. Der Artefakt-Check verlangt Pfadargumente, die anderen drei betreffen Videoauswahl, Lottie und Katalogsuche. Shop-, Kino-, Medien- und Modulgrenzen-Checks grün.
- [x] Gemeinsame Editorial- und Workspace-Header auf iOS und Android: Die farbige Lichtfläche fällt innerhalb der Bühne radial auf null ab. Keine sichtbare Maskenkante mehr hinter Titeln in den Ansichten, die den gemeinsamen Header nutzen. Rollen, Aktionen und Beschriftungen bleiben erhalten. Workspace- und Plattformparitäts-Checks grün.
- [x] Nachweis des letzten Quellstands: Android `:androidApp:compileDebugKotlin` und iOS Release für `generic/platform=iOS` ohne Signierung erfolgreich. Statische Prüfbilanz nach dem Header-Schritt unverändert.
- [ ] Offen: Geräte-Sichtung, individuelle Durchgänge für Shop-Admin, Chat, Support, Bestellungen, Einstellungen, Profil und Sheets, Hero-Phasen 2–9 sowie Performance-Recheck.

### SKYDOWN Deep – Store Control und Katalogpflege (2026-12-03)
- [x] iOS und Android: Store Control nutzt den gemeinsamen Workspace-Header im Shop-Lichtraum. Pieces & Kategorien ist die blaue Hauptaktion. Store öffnen/schließen und Katalog aktualisieren stehen als Nebenaktionen mit sichtbarem Ladezustand daneben im Ablauf.
- [x] Katalogpflege: Produkte in ruhigen Zeilen mit spürbarem Druckzustand. iOS behält Kontextmenü, Archiv und Reihenfolge. Android behält Produktfilter, Pagination und Bearbeitung. Bestehende Status-, Berechtigungs- und Bestätigungslogik bleibt unverändert.
- [x] Android-Kompilierung erfolgreich. 95 statische Checks bestanden, 7 nach Vorgabe ausgelassen, dieselben 4 bekannten Fehler. Deutsche und englische Swift-Lokalisierungsdateien syntaktisch geprüft.
- [x] Abschließender iOS-Release-Build für `generic/platform=iOS` ohne Signierung erfolgreich.
- [ ] Offen: Sichtung auf beiden Geräten. Nächste individuelle Durchgänge: Chat, Support, Bestellungen, Einstellungen, Profil und Sheets.

### SKYDOWN Deep – Chat und Support (2026-12-03)
- [x] Support-Eingang iOS und Android: „Neue Anfrage“ als klare Hauptaktion für die eigene Übersicht. „Aktualisieren“ verwendet den gemeinsamen Nebenaktionsstil und zeigt den initialen Ladezustand, E-Mail bleibt als direkter Alternativweg. Teamübersichten behalten ihre vorhandenen Aktionen.
- [x] Chat: iOS-Gesprächszeilen erhalten den bestehenden taktilen Druckstil wie Android. Der Android-Senden-Knopf verwendet denselben Druckzustand und dieselbe Reduce-Motion-Behandlung wie die übrigen App-Aktionen. Entwurfsgrenze, Ladezustand und Versandgates bleiben erhalten.
- [x] Android-Kompilierung erfolgreich. 95 statische Checks bestanden, 7 ausgelassen, dieselben 4 bekannten Fehler. Chat-, Support- und Workspace-Checks grün.
- [x] Abschließender iOS-Release-Build für `generic/platform=iOS` ohne Signierung erfolgreich.
- [ ] Offen: Sichtung auf beiden Plattformen. Danach Bestellungen, Einstellungen, Profil und Sheets; Hero-Phasen 2–9 bleiben offen.

### SKYDOWN Deep – Bestellungen und persönliche Einstellungen (2026-12-03)
- [x] Bestellübersicht iOS und Android: Titel, Statuszahlen und Erklärung stehen gemeinsam im Shop-Header. Kennzahlen umbrechen bei Bedarf. Der Hinweis zur Aussagekraft der geladenen Bestellungen bleibt direkt darunter. Zahlungs- und Versandstatus, Tracking und Verwaltungszugänge werden unverändert aus den vorhandenen Daten dargestellt.
- [x] Persönliche Einstellungen: Der aktive Bereich ist mit größerem Bodoni-Titel und bestehendem Symbol leichter erkennbar. Das Android-Bereichsmenü zeigt Druckfeedback und meldet den aktuell ausgewählten Bereich an TalkBack. Navigation und Kontozugriffe bleiben unverändert.
- [x] Android-Kompilierung und iOS-Release-Build ohne Signierung erfolgreich. 95 statische Checks bestanden, 7 ausgelassen, dieselben 4 bekannten Fehler.
- [ ] Offen: Sichtung auf den Geräten. Profil und Sheets folgen im nächsten Durchgang.

### SKYDOWN Deep – Profil und Anfrage-Sheets (2026-12-03)
- [x] Profil auf iOS und Android: randlose, weich auslaufende Fotobühne mit vorhandenen Hero-Tokens. Der Benutzername nimmt bei Bild-Hero die Bodoni-Hero-Größe an. Ohne Foto und bei barrierefreier Schrift bleibt der kompaktere Titel. Avatar, Rollen-/Planangaben, Medien und Bearbeitungsaktionen bleiben getrennt.
- [x] Chat- und Support-Sheets auf iOS nutzen den gemeinsamen 26-pt-Sheet-Radius. Androids Chat-Anfrage nutzt die vorhandene Sheet-Farbe, den passenden 26-dp-Radius und spürbares Druckfeedback am Sendeknopf. Validierung, Entwurfszustände und Schließsperren während der Übermittlung bleiben erhalten.
- [x] Android-Kompilierung und iOS-Release-Build ohne Signierung erfolgreich. 95 statische Checks bestanden, 7 ausgelassen, dieselben 4 bekannten Fehler.
- [ ] Offen: Gerätesichtung und individueller Durchgang für weitere Sheets. Danach Hero-Phase 2 (Fotos und Galerie).

### SKYDOWN Deep – Hero-Phase 2, Fotos und Galerien (2026-12-03)
- [x] iOS und Android: Profilfotos öffnen aus der gewählten Kachel. Die Galerie startet beim ausgewählten Foto und lässt sich horizontal durchblättern. Der Rückweg verwendet die ursprüngliche Kachel.
- [x] Merch-Vollbildgalerien sind mit der Produktgalerie verbunden. KI-generierte Bilder öffnen aus ihrer Vorschau mit demselben Hero-System. Beide Plattformen berücksichtigen reduzierte Bewegung.
- [x] Android-Kotlin und iOS-Release für ein generisches Gerät ohne Signierung erfolgreich kompiliert. Hero-Guard um Profil, Merch und KI-Bildbetrachter ergänzt. 95 statische Checks bestanden, 7 ausgelassen, dieselben 4 bekannten Fehler.
- [ ] Offen: Geräteabnahme für Öffnen, horizontales Blättern, Wischgeste zum Schließen und Rückkehr zur Kachel. Nächster Umsetzungsschritt ist Hero-Phase 3 für Songs und Mini-Player.

### SKYDOWN Deep – Hero-Phase 3, Hörbühne (2026-12-03)
- [x] iOS und Android: Songzeilen des Musik-Hubs und der Mini-Player öffnen die Hörbühne über eine eigene Aktion. Beim Minimieren führt der Hero-Übergang zum gewählten Einstieg zurück. Die bestehende Aktion zum Beenden der Hörprobe ist weiterhin separat.
- [x] Die Bühne nutzt die bestehende Vorschau-Session und zeigt den echten Wiedergabestatus. Öffnen und Minimieren lösen keine Wiedergabeaktion aus. Das Cover reagiert beim Spielen dezent und bleibt bei reduzierter Bewegung ruhig.
- [x] Android-Kotlin-Kompilierung und unsignierter iOS-Release-Build erfolgreich. 95 statische Checks bestanden, 7 ausgelassen, dieselben 4 bekannten Fehler. Neuer Hero-Guard deckt die Einstiegspunkte und die Trennung von Anzeige und Wiedergabe ab.
- [ ] Offen: Sichtung auf beiden Geräten, besonders Rückkehr zum Einstieg und Fortsetzung einer laufenden Hörprobe. Danach Hero-Phase 4 für Shop und Merch.

#### Nachprüfung vor Hero-Phase 4 (2026-12-03)
- Android-Kotlin und unsignierten iOS-Release-Build der Phase 3 anhand der Build-Protokolle bestätigt. Hero-, Musik-, Medienübergabe-, Komponenten- und Shop-Grenzchecks erneut grün. Codeprüfung bestätigt getrennte Präsentations- und Wiedergabeaktionen.
- Bekannte Befunde: Der Video-Szenen-Guard erwartet eine ältere Variablenform der Auswahlprüfung. Der Lottie-Guard erwartet die alte Darstellung der Ladebedingung vor Reduce Motion. Der Android-Video-Browser überschreitet das Zeilenlimit. Die Prüfung des signierten Apple-Artefakts benötigt ein App-Artefakt und ein Result Bundle.
- Geräteabnahme bleibt offen. Auf iOS und Android je eine laufende Hörprobe im Mini-Player öffnen, pausieren, fortsetzen und minimieren. Zusätzlich eine andere Songzeile ohne Autoplay öffnen und den Übergang bei reduzierter Bewegung prüfen.

#### Klärung der roten Prüfungen vor Hero-Phase 4 (2026-12-03, abends)
- [x] `check_experience_scenes`: Android-Videowechsel vergleicht mit `current.id`. `current` ist der per `singleOrNull { it.id == video.id }` aufgelöste und zuvor validierte Katalogeintrag; nur eine tatsächlich andere Auswahl sichert die Position und pausiert, eine erneute Auswahl des laufenden Videos nicht. Assertion auf diese Form erweitert (prüft zusätzlich, dass die Sicherung erst nach allen Abbruchpfaden steht). Grün.
- [x] `check_skydown_lottie_assets`: Ladedekoration bleibt optional (`nil`/`null` als Standard), erscheint nur bei tatsächlichem Laden und wird bei Reduce Motion unterdrückt (iOS `if isLoading, !reduceMotion, let activityIndicator`, Android `showActivityArtwork = loading && !reduceMotion && activityIndicator != null`; ohne Artwork zeigt die Icon-Fläche weiter den Ladezustand). Gleiches für die Statusdekoration. Assertions erweitert, zusätzliche Reduce-Motion-Prüfung ergänzt. Grün.
- [x] `check_video_catalog_alias_search`: `VideoCatalogBrowser.kt` 182 → 174 Zeilen durch reines Zusammenziehen zweier Ausdrücke (Player-Spalte, Auswahl-Callback), Such-, Filter- und Auswahlverhalten unverändert. Die Seitenbegrenzung klemmt inzwischen erst nach geladenen Videos (`LaunchedEffect(lastPage, videos.isNotEmpty())`), damit eine gespeicherte Seite den leeren Erststand übersteht; Assertion akzeptiert diese Form und prüft weiterhin `current = page.coerceIn(0, lastPage)`. Grün.
- [ ] `check_apple_sandbox_signed_artifact`: nicht verifiziert. Benötigt ein signiertes App-Artefakt und ein Result Bundle (`APP_PATH RESULT_BUNDLE`); beides liegt nicht vor.
- [x] Statischer Durchlauf danach: alle Checks grün außer dem Artefakt-Check (nicht verifiziert). Hinweis: `check_apple_sandbox_client` braucht `/usr/bin/plutil` und läuft nur auf dem Mac, in einer Linux-Umgebung schlägt er technisch fehl.
- [x] Phase 3 Codeprüfung (iOS `MusicPlayerHero`, Android `MusicPlayerHero.kt`): Öffnen/Minimieren ändern nur `showsPlayer`/`expanded`, Wiedergabe ausschließlich über `onActivate`; Bühne liest den Status der gemeinsamen Session. Android: Wischen nach unten schließt erst, wenn der Inhalt oben steht (Scroll verbraucht sonst die Geste). Kein konkreter Blocker gefunden.
- [ ] Offen Phase 3 (Gerät, iOS und Android): laufende Hörprobe im Mini-Player öffnen, pausieren, fortsetzen, minimieren; andere Songzeile ohne Autoplay öffnen; Übergang bei Reduce Motion. Zusätzlicher Randfall: Hörprobe endet bzw. wird gestoppt, während die Bühne aus dem Mini-Player offen ist (die Quelle verschwindet; Bühne muss sauber schließen).
- [ ] Offen: Android-Kompilierung nach der Zeilenstraffung in `VideoCatalogBrowser.kt` (reine Umformatierung).

### SKYDOWN Deep – Hero-Phase 4, Shop und Merch (2026-12-03, abends)
- [x] Produktplakat → Detail mit Bild-Hero: iOS `ShopView` (Quelle je Plakat `SkydownHeroSourceID.shopProduct(id)`, Ziel auf dem Detail-Sheet, Quelle wird beim Schließen freigegeben), Android `ShopScreen` (Plakat als Quelle in `SkydownHeroRegistry`, Detail-Dialog in `SkydownHeroStage`; Zurück, Wischen nach unten und „Weiter stöbern“ docken am Plakat an). Featured-Block öffnet weiter ohne Zoom.
- [x] Warenkorb-Feedback: echter Erfolg nach dem bestehenden, unveränderten Hinzufügen-Pfad wird spürbar (Erfolgs-Haptik iOS/Android); iOS-Erfolgsblock taucht mit Feder auf; Warenkorb-Zähler in der Leiste springt bei steigender Anzahl und wechselt numerisch (iOS). Fehlerfälle unverändert.
- [x] Checkout-Erfolg: Erfolgs-Haptik nur nach vom Server angenommener Bestellübermittlung bzw. bei direkt bestätigter 0-€-Bestellung; beim Start eines bezahlten Hosted Checkouts kein Erfolgsmoment (Zahlung ausstehend). Hinweistexte, Preise, Zahlungszustände und Commerce-Regeln unverändert.
- [x] Checks: `check_hero_moments` um Phase 4 erweitert. `check_cart_media_handoff` toleriert die zusätzliche Einrückung durch die Hero-Bühne und prüft weiter, dass die Kaufleiste neben dem scrollenden Detail steht. Alle Checks grün außer Artefakt-Check (nicht verifiziert).
- [x] iOS-Release-Build per Xcode Run auf „iPhone von Yang D.  Nash“ erfolgreich. Sichtprüfung über Device Hub: MAIN Snapback öffnet aus dem Plakat ins Detail und kehrt per X ans Plakat zurück.
- [ ] Offen: Android-Kompilierung; Geräteabnahme durch den Owner (Wischen nach unten, Haptik, Hinzufügen – Shop ist derzeit pausiert, Hinzufügen daher nicht prüfbar –, Zähler, Reduce Motion, Android komplett). Android-Warenkorbzähler-Animation noch nicht umgesetzt.
- [ ] Befund am Rande: Im Detail erscheinen bei pausiertem Shop englische Texte („Store paused“, „Store is paused. Products stay visible, checkout is unavailable.“) in der deutschen Oberfläche – Lokalisierung prüfen.
- [x] Phase-4-Reste: deutsche Shop-Detailtexte (24 Schlüssel waren englisch, u. a. „Store paused“) in `de.lproj/Localizable.strings` übersetzt; Android war bereits deutsch. Android-Warenkorbzähler springt jetzt wie iOS (`SkydownCartCountBadge`, nur verdrahtet in `SkydownApp`).

### SKYDOWN Deep – Hero-Phase 5, Künstler (2026-12-03, abends)
- [x] iOS: Künstlerbühne im Musik-Katalog und Künstlerkarten der Suche öffnen die Künstlerseite per Zoom aus dem Portrait; Schließen dockt am Ursprung an (`SkydownHeroSourceID.artistPortrait`, `MusicView`).
- [x] Android: Künstlerseite ist ein Ziel in der Musik-Navigation (kein Dialog); sie wächst über `SkydownHeroStage` aus der Bühne bzw. Suchkarte (Registry per `SkydownHeroScope` um `MusicScreen`, nur verdrahtet in `SkydownApp`). Zurück dockt an; ohne bekannte Quelle (z. B. Home-Link, NICMA) blendet sie über. Kein Wischen-zum-Schließen, weil die Seite selbst scrollt.
- [x] `check_hero_moments` um Phase 5 erweitert; alle Checks grün außer Artefakt-Check (nicht verifiziert).
- [ ] Offen: Android-Kompilierung (u. a. `SkydownApp.kt`, `MusicScreen.kt`, `ShopScreen.kt`, `SkydownCartCountBadge.kt`), Geräteabnahme beider Plattformen.
- [x] iOS-Sichtprüfung Phase 5: „Künstlerwelt öffnen“ zoomt aus der Bühne in die Künstlerseite. Befund dabei: Künstlername im Foto-Hero brach bei Bodoni 56 mitten im Wort um („JANN / O“). Fix beide Plattformen: größte Bodoni-Stufe aus 56/46/38/32, die in eine Zeile passt (iOS `ViewThatFits`, Android Textmessung), sonst Umbruch auf kleinster Stufe.
- [x] Künstlerseite Detail-Pass (beide Plattformen): „Hinter dem Sound“ ohne Box um die Aufklappzeile; „Connect“ kantenlos, Untertitel nennt nur vorhandene Kanäle (vorher fest „Instagram, Spotify, YouTube“ bei 2 Links). Android: Titel „Behind the sound“ war hart codiert → `artist_story_title` (de „Hinter dem Sound“); de „Verbinden Sie“ → „Connect“.
- [x] iOS-Gerät: Name „JANNO“ einzeilig, „Hinter dem Sound“ kantenlos und klappt auf, Connect zeigt „Instagram · Spotify“ passend zu 2 Links.
- [ ] Inhalt (nicht Code): Bio von JANNO in Firestore schreibt Umlaute als „ue/oe“ („Gefuehl“, „fuer“, „Hoerer“) – im Artist-Editor korrigieren.
- [ ] Offen: Android-Kompilierung und Geräteabnahme für diesen Pass.
- [x] Produkt-Detail Detail-Pass (beide Plattformen): Galerie-Bühne ohne Haarlinie, Produktfoto mit runden Ecken und weichem Schatten wie ein Print; Titel mit geschütztem Bindestrich (kein „Full- / Zip“); Kaufleiste ohne Trennlinie, blendet nach oben weich aus statt harter Kante. Preise, Zahlungs- und Commerce-Logik unverändert.
- [x] iOS-Gerät Produkt-Detail: Titel „MAIN Full-Zip / Hoodie“ bricht an Wortgrenze; Foto mit runden Ecken; Kaufleiste deckt bis zur Unterkante (Fläche jetzt am `MerchDetailPurchaseViewport`, weil der Footer-Scroll den Hintergrund abschnitt) und blendet 44 pt weich nach oben aus.
- [ ] Offen: Android-Kompilierung (`MerchProductHero.kt`, `MerchDetailPurchaseBar.kt`, `ArtistPageScreen.kt`, `ArtistPageWorldHero.kt` u. a.) und Geräteabnahme.
- [x] Shop-Übersicht Detail-Pass (beide Plattformen): Produktkarten ohne Box/Rahmen/Schatten, Produktfoto ist die Fläche; Abstand zwischen Pieces 44 pt (iOS) bzw. +28 dp (Android). Badges lokalisiert: „Live“, „Ausverkauft“, „%d Bilder“ (iOS `shop.badge.*`, de/en); Android de „Live fallen lassen“ → „Live“. iOS am Gerät geprüft.
- [ ] Offen: Android-Kompilierung inkl. `MerchandiseCard.kt`, `ShopScreen.kt`; Geräteabnahme Android.

## SKYDOWN Deep – Hero-Phase 6, Bestätigungen (Teil 1)
- [x] Zentraler Bestätigungsmoment statt Einzellösungen: iOS `ToastView` – leerer Ring morpht per `symbolEffect(.replace)` ins Status-Symbol, Feder `SkydownToastMoment.settle` (0,42 s / 0,62); Android `ToastHost` – Symbol federt aus 0,6 mit gleicher Dämpfung. Haptik je Status kam schon zentral aus `ToastModifier`/`ToastHost`. Reduce Motion: Symbol sofort, kein Federschlag.
- [ ] Offen: Sheets vereinheitlichen (Ecken, Griff, Höhen), Übergang aus dem auslösenden Button; Geräteabnahme (Speichern/Senden/Löschen auslösen).
- [x] Android `compileDebugKotlin` BUILD SUCCESSFUL (20:27) für Phase 4/5 und die Detail-Pässe (Künstlerseite, Produkt-Detail, Shop-Übersicht). `ToastHost.kt` (Phase 6) wurde zeitgleich geändert – ggf. noch einmal kompilieren. iOS Release-Build mit Phase 6 läuft auf dem iPhone.

## SKYDOWN Deep – Hero-Phase 6, Sheets (Teil 2)
- [x] iOS: neues Sheet-Vokabular `SkydownSheetChrome.swift` – `.skydownSheet(.form | .browse)` (Höhen [.large] bzw. [.medium, .large]) und `.skydownSheetChrome()` (nur Griff + Ecken). Alle bisher einzeln konfigurierten Sheets umgestellt (10 Dateien, 20 Stellen); Ecken jetzt überall `sheetHeroRadius` (26) statt gemischt 26/28; Griff überall sichtbar.
- [x] Android: Sheets nutzten bereits `skydownPremiumSheetShape` (26 dp) + Premium-Griff; einzige Ausnahme `DirectChatInfoSheet` angeglichen.
- [x] Warenkorb-Sheet: rundes X zum Schließen statt gequetschtem „Zurück“-Text-Button; 81 fehlende deutsche Texte ergänzt (vorher englische/umlautlose Fallbacks wie „Cart“, „Review calmly…“, „Waehle…“). Bestell-Mail-Vorlage (`cart.mail.*`) bewusst unverändert; Zahlungs-/Preislogik unverändert. Am iPhone geprüft.
- [ ] Offen: Übergang aus dem auslösenden Button (Zoom-Quelle) für weitere Sheets; Sheets ohne bisherige Konfiguration (≈ 28 `.sheet(`) einzeln prüfen; Android-Kompilierung (`ToastHost.kt`, `DirectChatInfoSheet.kt`).

## SKYDOWN Deep – Hero-Phase 7, Einstellungen (Teil 1)
- [x] Persönliche Bereiche (Profil, Abo, Mitteilungen, Darstellung, Hilfe) als eine ruhige Reihe statt 3+2-Raster mit Kästen; Auswahl als leuchtender Lichtstrich, der per Feder zum neuen Bereich gleitet (iOS `matchedGeometryEffect`, Reduce Motion ohne Animation); große Schrift fällt auf Liste zurück. Android gleich (5 Spalten, Strich unter dem gewählten Bereich). iOS am iPhone geprüft.
- [ ] Offen: Konversation öffnet aus der Zeile (Chat), Bestellung aus der Karte; Inhaltskarten der Einstellungen noch mit Box; Android-Kompilierung (`SettingsPersonalNavigation.kt`, `ToastHost.kt`, `DirectChatInfoSheet.kt`).
- [x] Einstellungen ruhig (Phase 7): Inhaltsgruppen ohne Box – iOS `SettingsSectionCard` eigenständig mit an den Enden auslaufender Lichtlinie (geteiltes `SkydownSectionCard` unverändert, übrige App unberührt); Android neues `SettingsQuietSection.kt`, ersetzt die 10 `SkydownCard`-Gruppen in `SettingsScreen.kt`. Bedienelemente (Auswahlzeilen, Buttons) behalten ihre Flächen. iOS am iPhone geprüft (Profil, Darstellung).
- [ ] Offen: Android-Kompilierung (`SettingsQuietSection.kt`, `SettingsScreen.kt`, `SettingsPersonalNavigation.kt`, `ToastHost.kt`, `DirectChatInfoSheet.kt`).

## SKYDOWN Deep – Hero-Phase 7, Chat und Bestellungen
- [x] iOS: Unterhaltung zoomt aus ihrer Inbox-Zeile auf und dockt beim Zurück wieder an (`SkydownHeroSourceID.chatConversation`, Reduce Motion = Standard-Push). Am iPhone geprüft (öffnen + zurück).
  - 2026-12-04 zurückgenommen: Im Chats-Sheet blitzte beim Zoom kurz das Skydown-Home durch (Owner-Befund am iPhone). Unterhaltungen öffnen wieder per Standard-Push.
- [x] iOS: Ladezeile „Verbinden …“ ohne grauen Listenbalken mit harten Kanten.
- [x] Android: Wechsel Liste ⇄ Unterhaltung federt auf (`DirectChatConversationReveal.kt`, gleiche Feder; Reduce Motion ohne Bewegung). `DirectChatScreen.kt` bleibt unter 300 Zeilen.
- [x] Bestellungen: Details klappen bereits in der Karte auf (`SkydownDisclosureSection`) – „Bestellung aus der Karte“ ist damit erfüllt, keine zusätzliche Navigation eingeführt.
- [ ] Offen: Android-Kompilierung (u. a. `DirectChatScreen.kt`, `DirectChatConversationReveal.kt`, `SettingsQuietSection.kt`, `SettingsScreen.kt`, `SettingsPersonalNavigation.kt`, `ToastHost.kt`, `DirectChatInfoSheet.kt`).

## SKYDOWN Deep – Hero-Phase 8, Gesamtabnahme (läuft)
- [x] Video (iOS, Gerät): Leerzeile mit doppelter Linie zwischen „Equipment & Setup“ und „Kooperationen“ entfernt – Filmproduktion, Equipment und Kooperationen bilden eine durchgehende Zeilengruppe; „Filmproduktion entdecken“ im gleichen Zeilenstil (Versalien, Chevron) und lokalisiert (`video.production.open`). Chip-Streifen im Hero läuft rechts weich aus statt hart abgeschnitten.
- [ ] Offen: restliche Screens (Home, Musik, Merch erneut, Profil/Konto), Time Profiler, Android-Kompilierung und -Abnahme.
- [x] Home (iOS, Gerät): Chats, „Dein Bereich“ und „Welt & Projekte“ als eine Zeilengruppe (vorher Doppelstriche mit Spalt); Chats-Zeile im gleichen Stil (Versalien-Titel, Zusammenfassung, Chevron). Statuszeile unter dem Release konsistent: „Hörprobe bereit“ statt „Vorschau hier.“, „Auf Spotify hören“, „Aktueller Track“, „Hörprobe nicht verfügbar · Erneut versuchen“.
- [x] Musik (iOS, Gerät): „Weitere Songs & Videos“ am Katalogende war nackter Text ohne Zustand → gleicher Mehr-Button wie „Weitere Songs“ (Chevron, gedämpfte Fläche, Druckzustand). `ArtistVideoCatalogContent.swift` bleibt im 120-Zeilen-Budget. Home-Statustexte am Gerät mitgebaut.

## Fehler: App hängt beim Öffnen des Profils (gemeldet 21:37)
- [x] Befund: Xcode meldete „Terminated due to signal 9“ nach dem Tippen auf Profil. Ursache im Code: randloses Profilfoto mit `containerRelativeFrame(.horizontal)` als Layout-Kind im ZStack des Profilkopfs (Änderung aus früherer Hero-Phase) – mögliche Layout-Schleife. Fix: Foto als `.background(alignment: .top)` wie auf der Künstlerseite, nimmt nicht mehr am Layout teil. Am iPhone geprüft: Profil öffnet, scrollt, reagiert.
- [x] Profilname zerfiel in drei Zeilen („Yang / D. / Nash“) → gleiche Bodoni-Stufen wie Künstlername (`ArtistHeroNameSizes`, eine Zeile).
- [x] Android-Profilkopf geprüft (03.12.): kein Schleifen-Muster – Foto mit fester Höhe, Inhalt als Geschwister, `homeCinemaBleed()` ist reiner Layout-Modifier ohne State-Rückkopplung. Zweiter iOS-Befund (Name zerfiel in Wörter) auch auf Android behoben: Name im Foto-Hero einzeilig per `TextAutoSize.StepBased` (Bodoni-Stufen bis 32 sp, `ArtistHeroNameSizes`) – bewusst nicht `BoxWithConstraints`, weil der Name in einer `FlowRow` sitzt (Subcomposition + Intrinsics). Android kompiliert; Gerät offen.

## SKYDOWN Deep – Hero-Phase 9, KI-Seite als ein Chat (gestartet)
- [x] Owner-Entscheidung 03.12.: alles in einem Chat (KI-Chat + Bilder, Agent, Workflows, Verlauf), Absicht automatisch erkannt. Plan: `docs/ki-ein-chat-plan.md`.
- [x] Schritt 1: Absichts-Router `AIIntentRouter.swift` / `AiIntentRouter.kt` (deterministisch, DE/EN, Agent für alle mit KI-Zugang – Owner-Bestätigung 03.12., Bild für alle) + `scripts/check_ai_unified_chat.mjs` (Schlüsselwörter beider Plattformen identisch).
- [ ] Schritt 2–6: ein Einstieg ohne Modus-Leiste, ein Composer mit Chip und drei Wegen, ein Verlauf, Aufräumen, Abnahme.
- [x] Schritt 2/3 iOS: Modus-Leiste (KI-Chat/Agent) und Workflows-Schalter aus der KI-Seite entfernt – die Seite ist ein Chat. Composer fragt beim Senden den Router: Text → Bot-Pipeline, Bild → Visual-Pipeline im selben Verlauf, Agent → Entwurf wird an den Agent übergeben (dort erst nach eigenem Senden ausgeführt), „Zurück zum Chat“ führt zurück. Chip über dem Feld zeigt den erkannten Weg; Antippen = als Text senden. Router-Schalter heißt jetzt `allowsAgent` (heutiger Agent-Zugang, niemandem wird etwas genommen). DE/EN-Texte, Platzhalter jetzt deutsch. Build läuft am iPhone; Mode-Leiste weg verifiziert.
- [ ] Offen: Chip/Wege am Gerät per echter Eingabe prüfen (Tippen über Device Hub kommt nicht sauber an); doppelte „Fertig“-Leiste über der Tastatur (mehrere geladene Screens hängen je eine an, vorbestehend); Guided Tour verweist noch auf die alten Modus-Buttons; Workflows als Startvorschläge; Agent-Antworten im selben Verlauf (Schritt 4); Android-Verdrahtung.
- [x] Schritt 2/3 Android: Modus-Leiste aus `AiHubScreen` entfernt; `AiScreen` routet beim Senden (Text / `generateVisual` / Agent-Übergabe), Chip `AiIntentChip.kt`, „Zurück zum Chat“ über dem Agent. Strings DE/EN. `check_ai_unified_chat.mjs` sichert die Verdrahtung beider Plattformen ab. Android noch nicht kompiliert.
- [x] Android `compileDebugKotlin` BUILD SUCCESSFUL (22:13) – umfasst alle offenen Android-Änderungen: Phase 6 (`ToastHost`, `DirectChatInfoSheet`), Phase 7 (`SettingsPersonalNavigation`, `SettingsQuietSection`, `SettingsScreen`, `DirectChatScreen`, `DirectChatConversationReveal`), Phase 9 (`AiIntentRouter`, `AiIntentChip`, `AiScreen`, `AiHubScreen`). Geräteabnahme Android weiter offen.
- [x] Owner-Entscheidung 22:15: Agent als Panel über dem Chat (nicht im selben Verlauf). iOS `AIHubAgentPanel.swift` (Sheet `.form`, Titel + X), Android `AiHubAgentPanel.kt` (ModalBottomSheet, Premium-Form). Agent-Absicht im Chat öffnet das Panel mit vorbefülltem Entwurf; volle Agent-Funktion (Server-Aktionen, Warteschlange, Doppel-Schutz, eigener Verlauf) bleibt unverändert. „Zur Startseite“-Ziele aus dem Agent schließen das Panel zuerst.

## SKYDOWN Deep – Hero-Phase 9, „Ideen zum Start“ im leeren Chat
- [x] Neue Vorschläge im leeren KI-Chat: „Ein Bild erstellen“ (füllt „Mach ein Bild von “), „Aufgabe & Erinnerung“ (nur mit Agent-Zugang, füllt „Erinnere mich “), „Automationen“ (öffnet die vorhandene Workflow-Karte). iOS `AIView.swift` (`AIWelcomePanel`, Parameter `onOpenWorkflows`) + Verdrahtung in `MainTabView.swift`; Android `AiScreen.kt` (`AiWelcomePanel`) + `AiHubScreen.kt`. Strings DE/EN.
- [x] Am iPhone geprüft (03.12. 22:36): alle sechs Vorschläge erscheinen, der Bereich scrollt.
- [x] Detail-Fix nach Gerätesicht: Beschriftungen gekürzt, damit alle Vorschläge einzeilig bleiben („Erinnerung oder Aufgabe anlegen“ → „Aufgabe & Erinnerung“, „Workflows & Automationen“ → „Automationen“; EN „Task or reminder“, „Automations“). iOS: Inhalt lief sichtbar durch die Eingabeleiste – die Leiste hat jetzt einen weich auslaufenden Hintergrund (wie die Zeitleiste, keine Kante). Android: Eingabeleiste sitzt in der `Scaffold`-`bottomBar`, dort keine Änderung nötig.
- [x] Nach dem Fix am iPhone geprüft (22:40): alle sechs Vorschläge einzeilig und gleich hoch, Inhalt läuft weich unter der Eingabeleiste aus; „Ein Bild erstellen“ füllt „Mach ein Bild von“ und zeigt den Chip „Bild erstellen“.
- [x] Android `compileDebugKotlin` BUILD SUCCESSFUL (03.12. ~22:41, vom Owner, dreimal durchgelaufen) – umfasst `AiHubAgentPanel.kt`, `AiHubScreen.kt`, `AiScreen.kt` und die geänderten `res/values*/strings.xml`.

## SKYDOWN Deep – Hero-Phase 9, App-Tour für den einen Chat (03.12., ~23:00)
- [x] Befund: Die Tour (Schritte 0–2) verlangte ein Antippen der alten Modus-Buttons/des Workflow-Schalters. Die sind seit Phase 9 nicht mehr sichtbar (`AIHubCompactHeader` wird nirgends gerendert) – die Tour blieb bei Schritt 1 hängen.
- [x] Neu (beide Plattformen, iOS + Android kompiliert): drei Übungen im einen Chat – „Fragen“, „Bilder“, „Aufgaben“ – plus Abschluss (`GuidedToolsTour.practiceSteps`/`doneStep` bzw. `PRACTICE_STEPS`/`DONE_STEP`). Ein Übungsfeld je Schritt; der echte Router (`AIIntentRouter`/`AiIntentRouter`, `allowsAgent: true` wie im Hub) zeigt live den Chip (`AIIntentChip`/`AiIntentChip`, nicht antippbar), „Weiter“ erst, wenn der passende Weg erkannt ist; „Beispiel einsetzen“ und Hinweis bei falschem Weg. Weiterhin kein Senden, keine Ausführung, keine Speicherung (`check_quickstart_boundaries` grün). Chip federt ein (Reduce Motion: nur Blende). Abschluss verweist auf „Ideen zum Start“ → Automationen.
- [x] Hub: Tour setzt beim Start auf Chat zurück (kein Wechsel mehr in Agent/Workflow-Ansicht). Einstieg heißt „Den KI-Chat üben“ (Coach + Schnellstart).
- [x] `check_skydown_lottie_assets.mjs` auf den neuen Abschluss-Schritt angepasst (vorher fest `6`).
- [ ] Offen: Geräteabnahme iOS/Android (Tour aus Schnellstart starten, alle drei Übungen, Zurück/Überspringen/Fertig). `tapped(2)` im ungenutzten `AIHubCompactHeader` bleibt bis zum Aufräumen (Punkt 4) stehen, weil `check_experience_scenes.mjs` ihn noch liest.
- [x] Geklärt 03.12.: Agent-Weg für alle mit KI-Zugang (Owner: „agent für alle ist schon cool“) – Code (`onAgentPrompt` im Hub immer gesetzt, Tour mit `allowsAgent: true`) und `docs/ki-ein-chat-plan.md` entsprechen dem bereits; Schritt-1-Eintrag angeglichen.
- [x] Premium-Pass Tour (beide): Coach kantenlos (kein Material-Kasten), Kopf „APP-TOUR · 1 VON 3“ + Titel, federnder Lichtstrich statt System-Fortschritt (iOS `TourProgressLine` in `TourVisuals.swift`, geteilt mit dem Schnellstart; Android gleich gebaut), alle Aktionen über `SkydownBrandActionButton`/`BrandActionButton` (Druckzustand, gesperrter Zustand, Haptik).

## Doppelte „Fertig“-Leiste über der Tastatur (03.12.)
- [x] Ursache: App-Wurzel (`SkydownApp.swift`) und `MainTabView` hängen bereits `skydownPremiumInputSurface()` an; `AIView`, `AgentView` (im Hub) und `VideoHubView` setzten zusätzlich eine eigene Leiste. Entfernt. Das Agent-Panel ist ein Sheet und erbt nichts → dort genau eine (`AIHubAgentPanel`). iOS kompiliert.
- [ ] Gerät: KI-Chat, Agent-Panel und Video-Suche – je genau eine „Fertig“-Leiste.

## Premium-Pass app-weit (Owner 03.12.: „ALLES MUSS PREMIUM ON TOP SEIN … DIE GESAMTE APP“)
- [x] Audit iOS: System-Buttons (`.borderedProminent`/`.bordered`), `ProgressView(value:)`, Material-Kästen. Android: rohe M3-`Button`/`FilterChip`/`LinearProgressIndicator`.
- [x] Produktionspaket (beide): Wahl „Dreh vor Ort / Auf Distanz“ als `SkydownChoiceCard` (iOS) bzw. neue kantenlose `ProductionRouteChoice` (Android, statt `FilterChip`); alle Aktionen als Brand-Buttons („Unverbindlich anfragen“ mit Ladezustand); Trennlinie in der Paketkarte entfernt. Preise, Texte und Sende-Logik unverändert. Android kompiliert.
- [x] Schnellstart iOS: Brand-Buttons, Lichtstrich, Suchfeld ohne Rahmen, Themenzeilen ohne Material-Kasten, Texte auf den einen KI-Chat („3 kurze Übungen …“).
- [x] Schnellstart Android paarweise zu iOS: Brand-Buttons (auch „Schließen“, Einstieg, Suche zurücksetzen), Premium-Suchfeld statt `OutlinedTextField`, Themenzeilen ohne Fläche mit Druckfeder + Chevron, kein Divider, Lichtstrich `TourProgressLine` (jetzt geteilt mit dem Coach), Texte auf den einen KI-Chat. `AppQuickStart.kt` 159/160 Zeilen.
- [ ] Offen: weitere Funde: `MerchGalleryNavigation`/`MerchInspectionControls` (System-Bordered über Fotos), `MerchCatalogAdminView` (Admin), Android `DirectChatScreen`, `ProjectInquiryDraftDialog`, `VideoHubScreen`, `NicmaHubUi`, `OwnerHubScreen`, `MerchCatalogMaintenanceDialog`.

## Plattform-Stand Dezember 2026 (Recherche 03.12., Quellen sekundär – vor Umsetzung offiziell prüfen)
- iOS: Build läuft mit Xcode 27.2 (iOS-27-SDK) → System-Chrome (Toolbars, Sheets, Alerts) bekommt Liquid Glass automatisch. App nutzt 0 × `glassEffect`; eigene Chrome (Zeitleiste/Reel, Composer, Chips, schwebende Pillen) bleibt dadurch „alt“. Deployment-Target 18.5. Ab April 2027 laut Quellen iOS-27-SDK Pflicht (bereits erfüllt).
- Android: `compileSdk`/`targetSdk` 37 (über der Play-Pflicht API 36). Compose-BOM `2026.02.01` veraltet; Material 3 1.5.0 (Expressive: Button-Gruppen, Floating Toolbar, Wavy Progress, Shape-Morphing) laut offizieller Release-Seite am 04.11.2026 erst RC.
- [x] Owner-Entscheidung 03.12.: Liquid Glass hinter `#available(iOS 26, *)` (Mindestversion bleibt 18.5), Compose auf Expressive.

## Plattform-Upgrade: Liquid Glass (iOS) + Material 3 Expressive (Android) – 03.12.
- [x] iOS: neuer Baustein `SkydownGlass.swift` – `.skydownGlass(in:tint:interactive:fallback:)` (ab iOS 26 `glassEffect`, interaktiv; darunter exakt der bisherige Look) und `SkydownGlassGroup` (`GlassEffectContainer`). Regel: nur schwebende Chrome, nie Leseflächen, nie die Zeitleiste (bleibt Film).
- [x] Glas angewendet: Toast (dunkel getönt, gezeichnete Kontur nur noch ohne Glas), Absichts-Chip (Akzent-Tönung), KI-Composer-Feld, KI-Inline-Hinweis, Pillen „Neueste Nachricht(en)“ (KI + Direktchat), Vollbild-Videosteuerung (schwarz getönt). iOS Release-Build mit Xcode 27.2: BUILD SUCCEEDED.
- [x] Android: `material3` + `material3-adaptive-navigation-suite` auf `1.5.0-rc01` gepinnt (Kommentar in `build.gradle.kts`: Pin entfernen, sobald eine stabile BOM 1.5.x enthält). `SkydownTheme` nutzt `MaterialExpressiveTheme` mit `MotionScheme.expressive()` (Reduce Motion → `standard()`). `compileDebugKotlin` BUILD SUCCESSFUL.
- [x] Bewusst nicht: indeterminierte Wavy-Progress-Indikatoren (Endlos-Animation, Regel „kein infiniteRepeatable“); Liquid Glass hat auf Android kein Gegenstück – Parität über Expressive-Motion und die gleichen kantenlosen Flächen.
- [x] Deprecations aus 1.5.0 behoben: neuer zentraler Baustein `SkydownSheetState.kt` – `rememberSkydownSheetState(skipPartiallyExpanded, confirmValueChange)` auf `rememberBottomSheetState` (gleiche Semantik, Signatur aus der AAR gelesen); alle 11 Aufrufe umgestellt (`SkydownApp`, `AiHubAgentPanel`, `AgentScreen` ×4, `AiScreen`, `HomeScreen` ×2, `ProductionCalculatorSheet`). `MerchImageInspector`: neue `rememberTransformableState`-Überladung mit Pinch-Mittelpunkt – Zoom folgt jetzt den Fingern statt der Bildmitte. `compileDebugKotlin` BUILD SUCCESSFUL, ohne Warnungen in den geänderten Dateien.
- [ ] Offen: Geräteabnahme iOS 26+/27 (Glas über hellem/dunklem Inhalt, Reduce Transparency, erhöhter Kontrast, Lesbarkeit weißer Toast-Schrift) und iOS < 26 (Fallback identisch zu vorher); Android-Gerät (Feder von Sheets, Buttons, Menüs; Reduce Motion).
- [ ] Nächste Glas-Kandidaten: `SkydownToolbarAction` nur außerhalb system-eigener Toolbars (sonst doppeltes Glas), Merch-Galerie-Steuerung über Fotos (`MerchGalleryNavigation`, `MerchInspectionControls`).

## Premium-Pass app-weit, Teil 2 (03.12.)
- [x] iOS Merch-Galerie über Fotos: neuer `SkydownGlassIconButton` (in `SkydownGlass.swift`, runder Glasknopf, Fallback helle Kreisfläche, Druckfeder); `MerchGalleryNavigation` + `MerchInspectionControls` in `SkydownGlassGroup` (Knöpfe fließen ab iOS 26 ineinander), Position/Zoomstufe als Glas-Kapsel bzw. mit `numericText`-Übergang. Statt System-`.bordered`. iOS Release BUILD SUCCEEDED.
- [x] Android-Gegenstück: `SkydownScrimIconButton` (dunkel durchscheinende runde Fläche, Druckfeder) in Galerie- und Zoom-Steuerung; Position als Kapsel.
- [x] Android neue geteilte Bausteine: `SkydownChoiceRow` (kantenlose Auswahlzeile, aus dem Produktionspaket herausgelöst; jetzt Produktionspaket + Nicma-Profilwahl statt umrandetem `OutlinedButton`), `SkydownFloatingPill` (schwebende Pille mit weichem Schatten, Gegenstück zur iOS-Glas-Pille; Direktchat „Neueste Nachrichten“ statt `FilledTonalButton`).
- [x] Direktchat Android: Chatprofil anlegen mit Premium-Feldern + Brand-Button (Ladezustand). Projektanfrage Android: „Speichern“ als Brand-Button mit Ladezustand.
- [x] Video-Hub Android: „Filmproduktion entdecken“ als Schiefertafel-Zeile (`VideoSlateLinkRow`, Versalien + Chevron) und mit „Equipment & Setup“ / „Kooperationen“ in einem Eintrag ohne Abstand – einfache Linien statt Doppellinie (`VideoDisclosureSection(drawsTopHairline = false)`; Standard unverändert für die übrigen Verwendungen). Entspricht dem iOS-Fix aus Phase 8.
- [x] Android `compileDebugKotlin` BUILD SUCCESSFUL; `DirectChatScreen.kt` 294/300.
- [ ] Bewusst offen: Leistungs-Auswahl der Projektanfrage bleibt Auswahlknopf (Umstieg auf `SkydownEditorChoiceField` bräuchte eine neue Beschriftung in 12 Sprachen); Admin-Flächen siehe Teil 3.
- [ ] Gerät: Merch-Galerie (Blättern, Zoom, gesperrte Knöpfe), Video-Hub-Zeilengruppe, Direktchat-Pille und Profil-Anlage, Nicma-Profilwahl bei großer Schrift, Projektanfrage speichern.

## Premium-Pass app-weit, Teil 3 – Admin-Flächen (03.12.)
- [x] iOS `MerchCatalogAdminView`: „Reihenfolge wird gespeichert …“ als schwebende Glas-Kapsel statt Material-Kasten; „Serverzugriffe erneut laden“ als Brand-Button (gedämpft, mit Symbol). Rest war bereits SKYDOWN (Welt-Hintergrund, Kopf, Tactile-Zeilen; System-Toolbars/Segmented bekommen unter iOS 26 automatisch Glas).
- [x] Android `OwnerHubScreen`: Kennzahlen-Klappe als Schiefertafel-Kopfzeile (`VideoDisclosureSection`) statt umrandetem Button.
- [x] Android `MerchCatalogMaintenanceDialog`: Kategorie über `SkydownEditorChoiceField` (Regel unverändert: ausgeblendete Kategorien nicht für sichtbare Pieces, aktuelle bleibt wählbar; gesperrt bei `busy`/`invalidated`); „Preise & private Kosten bearbeiten“ und „Piece archivieren“ (Fehlerfarbe) als Brand-Buttons. Preis-/Kostenlogik unverändert.
- [x] iOS Release BUILD SUCCEEDED, Android `compileDebugKotlin` BUILD SUCCESSFUL, Checks grün (außer bekanntem `signed_artifact`).
- [ ] Gerät: Katalogpflege beider Plattformen (Kategorie wählen, Reihenfolge speichern), Owner-Hub Kennzahlen auf/zu.

## Phase 9, Schritt 5 – Aufräumen (03.12.)
- [x] Tote Modus-Leiste entfernt: iOS `AIHubCompactHeader` (MainTabView) + `AIWorkspaceModeButton.swift`; Android `AiHubCompactHeader`, `AiHubModeButton`, `AiHubWorkflowButton` (AiHubScreen) + `AiWorkspaceModeButton.kt`. Nur von der Leiste benutzt; Dateien waren unverändert in Git (Löschung ungestaged wie alle übrigen Änderungen).
- [x] Bleibt: `AIHubBackToChatButton` / Android „Zurück zum Chat“ – der Agent-Modus ist weiter erreichbar, wenn Home einen Agent-Entwurf übergibt.
- [x] Checks angeglichen (Zusicherungen über die tote Leiste ersetzt durch „bleibt entfernt“): `check_experience_scenes` (Token-Paar + Auswahl-/Workflow-Asserts → Leiste darf nicht zurückkehren, Workflow-Karte behält Highlight-Rolle), `check_refined_brand_surfaces` (Rahmen-Assert → Leiste bleibt entfernt), `check_screen_components` (zwei Zeilenbudgets der gelöschten Dateien). Alle Checks grün außer bekanntem `signed_artifact`. Android BUILD SUCCESSFUL.

## Tastatur, Toolbar-Knöpfe und Rap-Co-Writer (04.12.)
- [x] KI-Chat ohne Tastatur behoben: Das Eingabefeld lag in interaktivem Liquid Glas, das den Tipp selbst annimmt → `interactive: false` + Regel im Kopf von `SkydownGlass.swift`. Die übrigen Glasflächen sind Knöpfe/Pillen ohne Textfeld.
- [x] Tastatur im Simulator (iPhone 18 Pro, iOS 27) geprüft: Login öffnet die Tastatur, genau eine „Fertig“-Leiste. KI-Chat selbst nur mit Konto prüfbar → Gerät (Owner).
- [x] Android statisch geprüft: kein Tipp-Abfangen auf Textfeldern, Fokus wird nur nach Aktionen gelöst, alle Textfelder mit IME-Abstand.
- [x] Befund Simulator: Toolbar-Knöpfe ab iOS 26 als leere weiße Fläche (eigener Markenknopf in der System-Glaskapsel gestaucht). Neu `SkydownToolbarActionButton` (gleiche Parameter): ab iOS 26 System-Knopf (primär `.glassProminent`), darunter bisheriger Look; alle 26 Toolbar-Einträge umgestellt. Gerät offen.
- [x] Rap-Co-Writer (Owner-Prompt wörtlich, alle mit KI-Zugang, nur FreeLLMAPI):
  - Server `songwritingCoWriter` (nicht deployt): `functions/src/songwriting/` (Prompt, JSON-Leser, Material, Ablauf, Stil-Profil) + `security/freellmapi-media-transport.js` (Bild lesen über `image_url`, Transkription über `/v1/audio/transcriptions`). Zugang/Kontingent/KI-Freigabe über `authorizeAiUsage`, App-Check, Burst-Limit. Text-Transport: neuer Opt-in `outputTokenCeiling` (bis 2048), Standard bleibt 1024.
  - Stil-Profil unter `users/{uid}/songwriting/styleProfile`, nur Server (keine Client-Regel → verweigert); Kontolöschung räumt rekursiv mit ab.
  - Modi: Reime, Hook, Strophe (BPM/Bars, Reimsilben markiert), Punch, Check, Bild, Material, Mein Stil. Material: Notizen, Fotos (≤ 1600 px), Sprachmemos und Video-Ton (erste 5 min, AAC), 3 Video-Standbilder; max. 4 Bilder + 2 Tonspuren, ~6 MB. Medien werden nicht gespeichert.
  - iOS: `SongwritingCoWriterService/MaterialPreparer/ViewModel`, `Views/AI/CoWriter/*`; Einstieg „Rap-Co-Writer öffnen“ im KI-Start. Android: `SongwritingCoWriterClient/MaterialPreparer`, `SongwritingCoWriterViewModel`, `SongwritingCoWriterSheet/Result`; Einstieg gleich.
  - Check `scripts/check_songwriting_cowriter.mjs` (Modi/Grenzen gepaart, Prompt-Regeln, Zugang, keine Client-Regel). iOS Simulator-Build ok, Android `compileDebugKotlin` ok, alle Checks grün außer bekanntem `signed_artifact`.
- [x] Owner: `firebase deploy --only functions:songwritingCoWriter` – deployt 04.12. (us-central1, „Successful create operation“). Offen: Live-Test aller Modi (FreeLLMAPI muss laufen).
- [ ] Prüfen, ob „auto“ im Gateway für Bilder ein Vision-Modell wählt und Whisper annimmt (sonst greift der Fallback `whisper-large-v3-turbo`; Bild-Fehler erscheinen als „Nicht gelesen“).
- [ ] Datenschutztext ergänzen: Stil-Profil wird gespeichert; Fotos/Audio gehen zur Verarbeitung an das Gateway (nicht gespeichert).
- [ ] Englische Texte für den Co-Writer (derzeit deutsch fest).
- [ ] Einstieg auch im laufenden Chat (heute nur im KI-Start) und Intent-Chip für „Reim/Hook/Strophe“.

## Premium-Audit (04.12.)
Ziel Owner: jeder Screen auf Top-App-Niveau (Stand Dezember 2026). Immer iOS + Android im Paar.

Erledigt (nicht committet):
- [x] Home-Zeilen (Chats / Dein Bereich / Welt & Projekte): nur eine Haarlinie oben, feste Symbolbreite (`SkydownDisclosureTokens.iconWidth = 24`), einheitlicher Chevron, Chat-Symbol „message“. Android: neu `ui/component/SkydownSlateRow.kt` statt gefüllter Karten. Simulator geprüft.
- [x] Obere Leiste iOS 26: weiche Scroll-Kante (`.scrollEdgeEffectStyle(.soft, for: .top)`), `SkydownToolbarIconSurface` ohne eigene Kapsel im System-Glas, „…“-Menü mit „ellipsis“. Simulator geprüft.
- [x] Untere Navigation (Reel): Verlauf ab 20 % deckend – auf Home beim Scrollen im Simulator geprüft, kein Durchscheinen.
- [x] Musik: kein Erfolgs-Toast „Tracks sind bereit.“ mehr.
- [x] Umlaute: ASCII-Ersatz in String-Literalen ersetzt (iOS 344, Android 551 Zeilen; Schlüssel, Vergleiche, Kommentare, `AIIntentRouter`, `AIPromptSettings` und Ländernamen-Schlüssel bewusst ausgelassen).
- [x] KI abgemeldet: Login-Karte im freien Raum zentriert, neuer Hinweistext (`auth.ai.login.hint_signed_in`, iOS + Android de). Simulator geprüft.
- [x] KI abgemeldet: „Den KI-Chat üben“ als ruhiger Textlink (Symbol + Text, Sekundärfarbe, Haptik + Druckzustand) statt dunklem Kasten – iOS `GuidedToolsTour.swift`, Android `GuidedToolsTour.kt`.
- [x] Video: doppelter Titel entfernt – Leistentitel ausgeblendet (iOS `.toolbar(removing: .title)`, `navigationTitle` bleibt für VoiceOver; Android `TopAppBar` ohne Titel), der Hero trägt „Video“.
- [x] Video: Kurzwahl VIDEOS / EQUIPMENT / KOLLABORATIONEN ohne Rahmen als Schiefertafel-Links (Versalien + Pfeil). iOS `MusicBadge` (nur im Video-Hero genutzt), Android neu `ui/component/SkydownSlateLink.kt` statt `BrandPill`.
- [x] Merch/Welt-Fotos: statt leerer Fläche ruhige Weltfarbe beim Laden, danach einmaliger weicher Fade (0,45 s, Reduce Motion = sofort, kein Loop). iOS `SkydownWorldPhoto.swift`, Android `SkydownWorldPhoto.kt`.

Offen (Priorität):
- [ ] P1 Owner-Entscheidung: Toolbar-Glasgruppe pro Welt stark eingefärbt (Musik lila, Merch gold, Video braun). Gewollt oder ruhig wie auf Home?
- [ ] P1 Angemeldete Screens auditieren (Owner meldet sich selbst im Simulator an): KI-Chat auf Claude/ChatGPT/Gemini-Niveau (Composer, Streaming, Fehlerzustände, Tastatur), Co-Writer-Sheet, Profil, Einstellungen, Warenkorb, Bestellungen, Chats.
- [x] Home: „Spotify öffnen“ als kantenloser Textlink statt dunkler Kapsel (iOS `HomeMediaCluster.companionAction`, taktiler Stil); Android war schon `TextButton`, jetzt mit Haptik.
- [x] KI-Chat Scrollen (statisch gefunden, ohne Konto): iOS scrollte bei jedem Stream-Stück mit 0,25-s-Animation (Ruckeln); Android sprang zusätzlich immer nach unten, auch beim Nachlesen weiter oben. Jetzt beide: während des Streamens ohne Animation, nur folgen wenn unten, eigene neue Nachricht holt immer nach unten. iOS `AIView.swift`, Android `AiScreen.kt`. Mit Konto im Simulator/Gerät gegenprüfen.
- [ ] P2 Merch-Platzhalter und Video-Links auf Android-Gerät/Emulator sichten (nur kompiliert).
- [x] Login (ohne Konto prüfbar): doppelte „Jetzt live / Demnächst“-Box entfernt (iOS `LogInView.swift`, Android `LoginScreen.kt` inkl. Kopf-Karte und Pillen), Kopf linksbündig und kantenlos, KI-Untertitel ohne Denglisch: „Melde dich an – deine Chats, Erinnerungen, Aufgaben und Notizen warten auf dich.“ (iOS + Android de). iOS im Simulator geprüft.
- [x] iOS `de.lproj/Localizable.strings`: 11 übersehene ASCII-Umlaute korrigiert (u. a. Produktivitätsleiste, Qualitätsregeln, Dateianhänge, Käufe, Stöbern, Antwortlänge). Android war bereits korrekt.
- [x] Login gestaffelt (Owner-Freigabe 04.12.): „Anmelden“ einzige Hauptaktion, Haarlinien-Trenner „oder“ (neuer Schlüssel `auth.login.or` / `auth_login_or` in allen 10 Sprachen), Apple/Google ruhig, „Registrieren“ als Textlink mit Haptik, Rechtshinweis linksbündig zuletzt. Google-Symbol iOS `g.circle.fill` statt Globus. iOS im Simulator geprüft, Android kompiliert.
- [x] Login-Felder: iOS-Platzhalter als Beispiel statt Wiederholung (`auth.email.placeholder` in 10 Sprachen, Passwort „••••••••“) + `textContentType` `.username`/`.password` (Passwörter-App-Ausfüllen). Android: Formular ohne `SkydownCard`/Zwischenüberschrift, Autofill über `ContentType.Username/EmailAddress/Password` (Material-Labels doppeln nicht).
- [x] Merch: Hinweis „Kollektion entdecken“ (Bestellungen pausiert) kantenlos – iOS `ShopInfoCard` ohne Fläche/Rahmen/„Info“-Pille, Aktion als Textlink; Android `ShopMessageCard` ohne Panel-Fläche und Status-Chip, Aktion als `TextButton`. Gilt für alle Shop-Hinweise. Simulator geprüft (iOS).
- [x] Merch iOS: Auswahl-Knopf auf dem Produktbild rutschte 7 pt aus der Ecke (`.padding` nach `.frame`) und war auf Weiß grau-milchig → Abstand innen, Schwarz 58 %. Android korrekt.
- [x] Merch iOS: eigener zweizeiliger Titel in `ToolbarItem(.principal)` (verrutschte im iOS-26-Glas, Regel „keine eigenen Views in ToolbarItems“) ersetzt durch System-`navigationTitle` + neuen Helfer `skydownNavigationSubtitle` (`Utilities/Design/SkydownNavigationSubtitle.swift`, Untertitel ab iOS 26). Android nutzt bereits `TopAppBar` mit Titel/Untertitel. Musik/Video nutzen Systemtitel. Simulator geprüft.
- [x] Passwort anzeigen auf iOS (Augen-Knopf in `SkydownPremiumTextInput`, Fokus bleibt, Haptik; Login + Registrierung), `auth.password.show/hide` in 10 Sprachen; Feldhöhe gleich wie E-Mail. Simulator geprüft.
- [ ] P3 Direktchat-Kopf (Avatar + Name in `ToolbarItem(.principal)`) mit Konto auf iOS 26 prüfen.
- [x] KI-Chat Diktat (Owner 04.12.: „voice und transkribierung fehlt“): Mikrofon im Composer wie bei ChatGPT/Claude/Gemini – tippen, sprechen, Text erscheint live im Entwurf, bleibt vor dem Senden editierbar, nichts wird automatisch gesendet; ohne Server/Deploy, on-device bevorzugt. iOS: `Services/AI/AIDictationController.swift` (SFSpeechRecognizer + AVAudioEngine, Audio-Session in eigenem Actor abseits des Main-Threads, finales Transkript nach Stopp, Verwerfen beim Senden), `Views/AI/AIDictationButton.swift` (Pegel aus drei Strichen nach echter Lautstärke, Feder/Reduce Motion, Haptik, Hinweis mit „Einstellungen öffnen“), Info.plist `NSMicrophoneUsageDescription` + `NSSpeechRecognitionUsageDescription`. Android: `data/AiDictationController.kt` (SpeechRecognizer, Teilergebnisse, on-device ab Android 12 mit Fallback), `ui/component/AiDictationButton.kt` (Laufzeitberechtigung), Manifest `RECORD_AUDIO` + `<queries>` RecognitionService. Texte `ai.dictation.*` / `ai_dictation_*` in 10 Sprachen. Beide gebaut; Gerätetest (Berechtigungsdialog, Erkennung) durch Owner.
- [x] iOS Tastatur: „Fertig“ stand doppelt (bis dreifach) über der Tastatur – App-Hülle (`SkydownApp.swift`), `MainTabView`, einzelne Screens (`skydownKeyboardDismissToolbar`) und Felder (`SkydownKeyboardDone`) hängten je einen eigenen Knopf an. Neu `Utilities/Design/SkydownKeyboardDoneOwner.swift`: nur der zuletzt angemeldete zeigt „Fertig“ (fokussiertes Feld bzw. Sheet gewinnt, beim Schließen übernimmt der vorherige). Ab iOS 26 schlichter System-Knopf im Glas statt eigener Kapsel (keine Doppelkante). Login im Simulator geprüft. Android hat keine Tastaturleiste.
- [x] Micro-Animation Pass 1 – Ankunft/Intro (Owner 04.12.: „Button nicht animiert, alles soll lebendig sein“): Kopf, „Eintreten“ und Ziele treten gestaffelt mit dem Kino-Titel auf (gemeinsamer endlicher Fortschritt, Fenster 0,30–0,62 / 0,48–0,80 / 0,62–0,94), danach läuft genau einmal ein Lichtstreif über „Eintreten“. Beim Tippen blendet nur der Rest aus; der Button wächst (1,08), leuchtet weiß, ein Pfeil schiebt sich herein, das Licht geht aus ihm auf. Intro-Video: „Schließen“ schwebt nach 0,6 s weich herein, taktiler Druckzustand, Rahmen entfernt. Reduce Motion = alles sofort, keine Schleifen. iOS neu `Views/SkydownArrivalMotion.swift`, Android neu `ui/component/LaunchArrivalMotion.kt`; `SkydownLaunchArrivalView.swift`, `LaunchArrivalScreen.kt`, `LaunchScreenView.swift`, `IntroScreen.kt`. iOS im Simulator geprüft, Android kompiliert.
- [x] Motion-Grundlage Stand 2026/27 (Owner 04.12.: „wirklich high end smooth, Richtlinien recherchieren“). Quellen: Apple HIG Motion + Adopting Liquid Glass (Bewegung zweckvoll, kurz, abbrechbar; häufige Interaktionen dezent; Reduce Motion testen), Compose `MotionScheme` (material3 1.5: expressive für Hero, standard für Wiederkehrendes; spatial-Federn für Position/Größe, effects für Farbe/Alpha). Umsetzung: iOS `SkydownMotion` komplett auf Federn (`smooth` für Screen/Inhalt/Status/Sheet/Scroll, `snappy` für Mikro, Druck response 0,16/Dämpfung 0,86, Loslassen 0,32/0,68 statt wackliger 0,52) – unterbrechbar und geschwindigkeitserhaltend. Android: `skydownTween` ohne Verzögerung = kritisch gedämpfte Feder (gleiche Antwortzeit), `skydownPressTween` gepaarte Feder, Loslassen 0,68/385, Navigations-Slides als räumliche Federn (`SkydownNavigationMotion.kt`), Blenden bleiben kurze Kurven. `check_action_interactions.mjs` pinnt jetzt die gepaarte Druckfeder statt der alten Kurve. Beide gebaut, Simulator gestartet; Feinabnahme auf Gerät durch Owner.
- [x] Micro-Animation Pass 2a – Symbol- und Zustandswechsel: iOS an 16 Stellen `.contentTransition(.symbolEffect(.replace))` + Mikro-Feder (Senden ↔ Stopp im KI-Chat, Passwort-Auge, Auswahlhaken in Auswahlkarten/Warenkorb/Rechner/Künstlerseite/Videoclips, Auf-/Zuklappen, Laden ↔ Status im Zustands-Panel und in Musik-Kacheln, Agent-Ergebnis). `SkydownStatePanel` gleitet zusätzlich weich von Laden zu Ergebnis. Android: neu `ui/component/SkydownAnimatedIcon.kt` (altes Symbol schrumpft/blendet aus, neues federt herein, Reduce Motion = sofort) an 21 Stellen, in jedem `SkydownPremiumIconAction` (z. B. Senden ↔ Stopp) und im `SkydownPremiumStatePanel`. Beide gebaut.
- [x] Launch → Home als Kreis-Reveal (Owner 04.12.: „muss sich steigern … vllt kommt ein Reveal cooler“): Home öffnet sich als wachsender Kreis direkt aus „Eintreten“ (weiche Kante, Lichtsaum, eine Feder 0,85 s); die Ankunft tritt dahinter zurück. iOS `SkydownArrivalMotion.swift` (`.skydownArrivalReveal` / `.skydownArrivalRecede`), Android `SkydownArrivalHandoffReveal` in `LaunchArrivalMotion.kt` (Nacht-Overlay mit DstOut-Loch, in `SkydownApp.kt` nur verdrahtet). Einstiegsdruck 420 → 260 ms (beide). Reduce Motion = einfache Blende / aus. iOS im Simulator per Video geprüft, Android nur kompiliert.
- [x] Home-Aufbau beim Eintreten entlastet: `DeferredView` (MainTabView) baut Tabs erst beim ersten Sichtbarwerden; Home-Abschnitte unterhalb des ersten Bildschirms (Medien, Chats/Bereich/Welt) entstehen gestaffelt nach dem Reveal (`HomeDeferredSection`). Main-Thread-Hänger nach dem Tippen im Release-Simulator 1,45 s → ~0,55 s.
- [x] Home-Hero-Foto: Kollektiv-Bild bleibt liegen, das geladene Foto blendet weich darüber (auch bei Cache-Treffer), iOS `HomeCinemaBackdrop.swift`, Android `HomeCinemaBackdrop.kt`. iOS per Video geprüft.
- [x] Rest-Hänger beim Eintreten auf dem iPhone gemessen (04.12., iPhone 16 Pro, Release, Time Profiler + Hangs): kein Hang ≥ 250 ms; längster Main-Thread-Block um das Tippen 93 ms, der Reveal läuft flüssig. Simulator-Wert (~0,55 s) ist auf dem Gerät nicht vorhanden, Vorwärmen der Shell entfällt.
- [x] Home-Track-Auswahl entlastet: ~2,6 s nach dem Eintreten blockierte `loadLatestTrack()` den Main-Thread 158 ms (iPhone-Messung 04.12.; ~140 ms `parsedTrackReleaseDate`, weil das Datum in jedem Sortiervergleich neu geparst wurde). Jetzt einmal je Track geparst und `min(by:)` / `minWithOrNull` statt Sortieren; Reihenfolge-Regeln unverändert. iOS `MerchandiseViewModel.swift`, Android `HomeViewModel.kt`. iOS Release gebaut, Android kompiliert. Nachmessung iPhone (04.12.): `loadLatestTrack` ~14 ms statt ~140 ms, Block 158 ms weg; weiterhin kein Hang ≥ 250 ms, längster Block 108 ms direkt nach dem Tippen (SwiftUI-Aufbau von Home).
- [x] Android-Reveal im Emulator gesichtet (04.12., Pixel 10 / Android 37, Debug-Build, Software-Rendering): Ablauf korrekt (Druck → Nacht-Overlay → Home mit Hero-Foto, kein Absturz, kein hängendes Overlay). Der Kreis selbst ist bei Software-Rendering nicht zu sehen (Frames fallen weg); Flüssigkeit/Kreis auf echter Android-Hardware bleibt ungeprüft (kein Gerät vorhanden).
  - [x] Android-Reveal mit Host-GPU gesichtet (04.12., Pixel 10 / Android 37.2, Debug, Apple M3 via Metal): Bei 5× Animationsdauer zeigen die Einzelbilder einen wachsenden Kreis aus der Position von „Eintreten“, der Home samt Hero-Foto freigibt. Zweiter Lauf bei Standardtempo nach vollständig aufgebauter Ankunft: Kreisrand und Übergang zu Home sind sichtbar. In der Emulatoraufnahme lagen etwa 3 s zwischen sichtbarem Tastendruck und Reveal-Beginn (Debug-Build mit Bildschirmaufnahme). Im Kontrolllauf ohne Bildschirmaufnahme öffnete Home ebenfalls; `gfxinfo` meldete 8 von 76 Frames als ruckelig, eine einzelne Lücke von rund 1,07 s zwischen vorgesehenen Frame-Zeitpunkten und keine direkte Zuordnung zum Reveal-Beginn. Der Code wartet vor der Navigation auf die 260-ms-Druckanimation; der Reveal startet beim ersten Aufbau der App-Hülle. Ursache der beobachteten Verzögerung und Sichtprüfung auf echter Android-Hardware bleiben offen.
  - [x] Android-Einstieg im Systemtrace gemessen (04.12., derselbe Debug-Emulator, ohne Bildschirmaufnahme): Erster langer UI-Frame begann rund 304 ms nach Zustellung des Loslassens und dauerte 228 ms, davon 187 ms im Compose-Measure. Im folgenden Frame wartete der UI-Thread 116 ms auf den RenderThread. Die mehrsekündige Verzögerung aus der Bildschirmaufnahme trat in diesem Lauf nicht auf. Werte stammen aus einem einzelnen Emulatorlauf.
  - [x] Android-Home trennt die Kapitelkarten vom Hero in eigene LazyColumn-Elemente. Im ersten Measure dekodiert Android damit das Hero-Foto; die Kapitelbilder erscheinen beim Scrollen. Vergleich je eines Debug-Emulatorlaufs ohne Bildschirmaufnahme: erster langer UI-Frame 228 → 192 ms, Compose-Measure 187 → 151 ms; Wartezeit auf den RenderThread im Folgeframe 116 → 127 ms. Home und Kapitelkarten im Emulator gesichtet, Android-Debug-Build und statische Home-/Film-Checks erfolgreich. iOS hat bereits einen gestaffelten Home-Aufbau. Geräteabnahme bleibt offen.
  - [x] Android-Reveal zeichnet die Nacht als radialen Verlauf mit transparentem Zentrum direkt über Home. Der Vollbildpuffer für DstOut entfällt. Weicher Kreisrand, Lichtsaum und Übergang zu Home bei Standardtempo im Host-GPU-Emulator gesichtet. Debug-Build und statische Arrival-, Motion- und Home-Checks erfolgreich. Im separaten Trace ohne Bildschirmaufnahme brauchte der erste lange UI-Frame erneut rund 192 ms. Später wartete der UI-Thread 232 ms auf den RenderThread, davon 230 ms im EGL-Bufferwechsel; parallel lief ein Hardware-Bitmap-Upload (~261 ms). Eine Verbesserung der Flüssigkeit ist damit nicht belegt. Geräteabnahme bleibt offen.
  - [x] iOS und Android halten das lokale Hero-Foto während des Einstiegs-Reveals sichtbar und fordern das konfigurierte Foto nach Abschluss an. Die bestehende Überblendung zeigt es danach; mit Reduce Motion erfolgt die Anforderung direkt. Android-Debug-Trace ohne Bildschirmaufnahme: Hardware-Upload des 1206×635-Fotos begann rund 1,64 s nach Eingabezustellung (vorher 0,68 s), Upload 7 ms (vorher 261 ms). Der lange Home-Aufbau-Frame dauerte in dieser Einzelmessung 262 ms (vorher 192 ms). Ein allgemeiner Flüssigkeitsgewinn ist daraus nicht ableitbar. iOS-Simulator-Debug-Build, Android-Debug-Build sowie statische Arrival-, Motion-, Home- und Film-Checks erfolgreich. Android im Emulator mit geladenem Hero-Foto gesichtet. iOS-Simulator (iPhone 18 Pro, iOS 27.0, Debug): „Eintreten“, wachsender Kreis und Home mit sichtbarem Hero-Foto im Video geprüft. Geräteabnahme auf echter Android-Hardware bleibt offen.
- [x] Intro-Video entfernt (Owner 04.12.: „der Intro Launch kann bei beiden raus“): kein Autostart mehr (Android spielte es beim ersten Start), kein „Watch intro“-Link auf der Ankunft, Intro-Bildschirm, Wiedergabe-Besitz und Videodateien gelöscht (iOS `Intro Launch.mp4`, `IntroVideoSurface`, `IntroPlaybackOwnership`; Android `IntroScreen.kt`, `raw/intro_launch.mp4`). App startet direkt in der Ankunft. Analytics-Ereignisse `onboarding_started`/`onboarding_completed`/`intro_replayed` entfallen (hingen nur am Intro). Checks und UI-Test angepasst. iOS Release gebaut, Android gebaut und im Emulator geprüft.
- [ ] P1 Micro-Animation Pass 2b: Tab-/Screenwechsel, Listen-Auftritte, Reaktionen (Kopieren/Hinzufügen/Warenkorb) – pro Welt sichten, iOS + Android im Paar.
- [ ] P2 Diktat auch im großen Composer-Sheet (`AIPromptComposerSheet` / `AiPromptComposerSheet`) und im Direktchat ergänzen.
- [ ] P2 Optional: Sprachnachricht als Audio an die KI (serverseitige Transkription, z. B. Whisper über das Gateway) – braucht Produktentscheidung und Deploy durch Owner.
- [x] Chats öffnen schneller (Owner 04.12.: „Chats lädt zu lange“): Die Live-Inbox startet jetzt parallel zum Profil-Callable statt danach (iOS `DirectChatStore.startLive(early:)`, Android `DirectChatViewModel.connect(early)`); eine frühe Ablehnung durch die Rules bleibt still, nach dem Profil verbindet der normale Weg. Bestätigte Zeilen dürfen vor dem Profil erscheinen (Rules erlauben `list` nur für freigeschaltete Konten). Platzhalter-Zeilen statt zwei blockierender Spinner (`DirectChatInboxSkeleton`, iOS + Android). Server: `profile` umgeht das globale Tagesbuch `directChatOperations/dailyCapacity` (pro Nutzer weiter gemessen) und liest das eigene Konto in derselben Transaktion – kein Hot-Document-Schreiben pro Öffnen, eine Runde weniger. Beide Plattformen kompiliert, Checks grün; funktional nicht geprüft.
- [x] Chats instant aus dem Gerätespeicher (Owner-Entscheidung 04.12.: „muss wirklich immer instant sein“, Cache freigegeben): Ein nicht leerer Firestore-Cache desselben Kontos erscheint sofort als `cached`-Seite (Inbox und Unterhaltung), zählt aber nie als bestätigte Live-Verbindung; Timeout und Rules-Ablehnung räumen ihn weiterhin ab. Ein leerer Cache wartet auf den Server (kein falsches „Keine Chats“). Bewusst in Kauf genommen: Ein gesperrtes Konto sieht kurz seine eigenen alten Chats. iOS `FirebaseDirectChatLiveService` / `DirectChatStore`, Android `FirebaseDirectChatRepository` / `DirectChatViewModel`.
- [ ] P1 App-weit „keine Wartezeiten“ (Owner 04.12.): KI-Chat (Zeit bis erstes Token, Abbrüche), Tab-/Screenwechsel und übrige Ladepfade messen und nach Wirkung abarbeiten.
- [x] KI-Chat stabiler: Gateway-Limit war 25 s für die ganze Antwort (lange Antworten brachen mitten im Satz ab) → erstes Token 15 s, danach nur 15 s Stille zwischen Teilen, Gesamtgrenze 50 s unter dem 60-s-Funktionslimit (`freellmapi-text-transport.js`); dauerhafte Fehler (z. B. Kontextlimit) werden nicht mehr sinnlos wiederholt. App: angefangene Antworten bleiben bei Abbruch stehen, nur ein kurzer Hinweis folgt (kein Toast dazu); verschobener Kontext (Stufe/Sitzung) lässt den Composer nicht mehr auf „Stopp“ hängen (iOS `AIChatViewModel.releaseStaleRequest`, Android `AiViewModel.releaseStaleRequest`). Android: stabile Nachrichten-IDs aus dem Verlauf (vorher bei jedem Snapshot alle Zeilen neu). `ai.reply.interrupted` in 10 Sprachen. Beide kompiliert, Checks grün; Server wirkt erst nach Deploy von `generateAiText`.
- [x] KI-Server vor dem Modellaufruf entlastet (Owner-Freigabe 04.12.: „reduzieren“): `assertAiAccess` liest Lifecycle, `users/{uid}`, Entitlement und Feature-Config parallel in einer Runde statt vier nacheinander (gilt für alle KI-Callables); `generateAiText` lädt Lifecycle und Runtime-Settings parallel und überspringt die doppelte Lifecycle-Lesung (`accountWritesChecked`, die Kontingent-Transaktion liest sie weiterhin transaktional). Kontingent-, Finanzierungs- und Zahlungslogik unverändert. Syntax und Checks grün; wirkt nach Deploy von `generateAiText` (und den übrigen KI-Callables).
- [ ] P2 Weitere Einsparung nur mit eigener Entscheidung: `users/{uid}` wird für Burst-Limit (Rolle) und Zugang je einmal gelesen; die Kontingent-Transaktion schreibt pro Anfrage globale Tages-/Monats-/Burn-Zähler und liest in `ai-funding-admission.js` nacheinander – beides berührt Kontingent/Finanzierung.
- [ ] P1 Owner-Entscheidung: `minInstances` für `generateAiText` und `directChat` (Kaltstart, laufende Kosten).
- [ ] P2 iOS: KI-Antwort geht verloren, wenn `AIView` beim Moduswechsel (Workflow/Agent/Tour) abgebaut wird – Anfrage an eine längerlebige Instanz binden.
- [ ] P2 KI-Verlauf: iOS lädt für den leeren neuen Chat server-only nach (Ladehinweis), Snapshot-Metadaten bauen alles neu inkl. Bild-Lesen auf dem Main-Thread; Android: unbegrenzte Listener, ungebremstes Komplett-Pruning nach jeder Nachricht, Hydration wird sofort abgebrochen.
- [x] Owner hat `directChat` und `generateAiText` am 04.12. deployt (Projekt skydown-a6add, us-central1); Server-Teil von Chats und KI-Chat ist live.
- [ ] P2 Owner-Entscheidung: `minInstances: 1` für `directChat` gegen Kaltstart (laufende Kosten); langfristig `functions/index.js` entflechten (Genkit/Vertex/Stripe werden bei jedem Kaltstart geladen).

Premium-Audit Teil 2 – abgemeldete Screens (04.12., Owner: „Premium Master Super Branding … UI und UX“, nicht committet):
- [x] Recherche-Stand Dezember 2026: iOS 27 (Liquid Glass mit systemweitem Klar/Getönt-Regler, größere Bedienelemente, weiche Scroll-Kanten) und Material 3 Expressive (Federn, ruhigere Varianten, Barrierefreiheit zuerst). Daraus für SKYDOWN: weniger eigene Flächen und Rahmen, Inhalt statt Kartenstapel, ein Titel pro Screen, Zustände nur an einer Stelle.
- [x] Einstellungen: Hero-Pillen → ruhige Statuszeile („Gast · System“, Owner-Zusatz), Bereichswahl nur bei mehr als einem Bereich (Gast sah eine Einzelbox „Mein Konto“), Bereichsknopf ohne Rahmen (Kontur nur bei erhöhtem Kontrast), Titel einzeilig, Kontextkopf ohne zweiten Serifentitel (Leistentitel immer „Einstellungen“), „App kennenlernen“ in Markenfarbe statt Systemblau. iOS `SettingsHeroCard/RootNavigation/AreaButton/PersonalContext/View`, `AppQuickStartView`; Android `SettingsHeroCard/AreaNavigation/AreaButton/PersonalContext.kt`, `SettingsScreen.kt`. iOS im Simulator geprüft.
- [x] Darstellung (Hell/Dunkel/System): Auswahl als kantenlose Listenzeilen mit Haarlinie, Akzent-Haken (Feder, Reduce Motion), Haptik, Druckzustand; „Tippen zum Wechseln/Aktiv“-Untertitel entfallen. iOS `AppearanceChoiceCard`, Android `SettingsAppearanceChoice.kt` (`AppearanceChoiceRow`, Role.RadioButton).
- [x] Home-Hero randlos bis unter Statusleiste und Toolbar (`HomeOpeningSceneTokens.topBleed` = 120 pt/dp; mehr zoomt das Foto zu stark). iOS im Simulator geprüft, Android (`Modifier.homeTopBleed()`) nur kompiliert.
- [x] Merch-Detail: Produktfoto füllt die Bühne (vorher weiße Karte in dunkler Karte), keine zweite „Gesamt“-Spalte ohne Preis, Auswahlzeile einzeilig. Drei Statuskarten „Überblick“ (Anmelden/Login/Auswahl – doppelt, teils Englisch) und die Hinweiskarten unten entfernt: Konto-, Pause- und Variantenhinweise stehen nur noch in der Kaufleiste (iOS ergänzt dort „Variante nicht verfügbar“). Story als ruhiger Abschnitt ohne „Live/Sichtbar“-Pillen, Kaufhinweise ohne Box und Zweit-Titel. Android gleich: Signalkarten, generische Badges („Verfügbar“, „Produktansicht“) und doppelter Pause-Text entfernt, Trust-Modul kantenlos. iOS `MerchandiseDetailView.swift` (−227 Zeilen), Android `ShopScreen.kt`, `MerchDetailPurchaseBar.kt`, `MerchProductHero.kt`. Preise, Zahlungszustände und Commerce-Regeln unverändert.
- [x] Merch-Auswahl: Box um Farbe/Größe/Anzahl entfernt, Chips einzeilig (lange Farbnamen wie „Charcoal Grey“ bekommen breitere Spalten statt Silbentrennung über drei Zeilen), Ruhezustand ohne Rahmen (Fläche 8 %), Auswahl mit Kontur; „Größe: Größe wählen“ → „Größe“. iOS `MerchBuyerSelection.swift`, `MerchBuyerChoiceButton.swift`; Android `MerchBuyerPickers.kt`, `MerchBuyerChoiceButton.kt` (Animation der anderen Sitzung erhalten). iOS im Simulator geprüft.
- [x] Shop-Start: Vorschaukarten quadratisch, Foto füllt die Karte (vorher weißes Bild in dunklem Rahmen), Titelbild mit abgerundeten Ecken; Pausen-Hinweis Text kleiner als sein Titel. iOS `ShopEditorialArtwork`, `ShopLandingCuratedModule`, `ShopView.ShopInfoCard`; Android `ShopEditorialArtwork.kt`, `ShopLandingCuratedModule.kt`. Token `thumbnailHeight` entfällt.
- [x] Deutsch statt Englisch: 42 iOS-Texte in `de.lproj` korrigiert (u. a. „Login/Sign in to order“, „5 sizes • 3 colors“, Größe/Farbe/Menge, „Adding…“, Mitgliedschafts- und Composer-Hinweise, Admin-Status „Published/Draft“). Android `values-de`: zwei Texte von „Sie“ auf „du“.
- [ ] P2 „Konto nötig“ (deaktivierter `SkydownBrandActionButton`) zeigt eine Kontur – gemeinsamer Baustein, app-weit entscheiden.
- [ ] P2 Merch-Liste: Kategorie „House line“ kommt aus den Katalogdaten (Englisch) – im Katalog pflegen, nicht im Code.
- [ ] P2 Android: Merch-Detail, Shop-Start, Einstellungen und Home-Hero im Emulator sichten (nur kompiliert).

Premium-Audit Teil 3 – KI-Bildschirm, Warenkorb, Profil, Einstellungen, Bestellungen, Chats, Co-Writer, Rechtschreibung (04.12., Owner angemeldet, nur Sichtprüfung ohne Senden/Bestellen, nicht committet):
- [x] KI-Bildschirm wie ChatGPT/Claude/Gemini 2026: vier Bedienzeilen über dem Chat → eine Kopfzeile. „Den KI-Chat üben“ (Tour), App-Hilfe und „KI-Zugang und Hinweise“ liegen im „?“-Menü; der Hinweis öffnet ein eigenes Blatt (iOS mit Weg zu den KI-Mitgliedschaften wie vorher, Android wie vorher ohne). Die Tour-Zeile erscheint nur noch für Gäste/ohne KI-Zugang. Doppelter Seitenrand im KI-Hub (20 + 20 pt) beseitigt. Eingabe als eine abgerundete Fläche: Text oben, Werkzeuge darunter (Einstellungen links, Diktat und Senden rechts), Platzhalter nicht mehr abgeschnitten („Was hast du vor?“, jetzt in allen 10 Sprachen; Android-Deutsch zeigte Englisch). iOS `AIView.swift`, neu `AIAccessNoticeSheet.swift`, `GuidedToolsTour.swift` (`showsEntry`), `MainTabView.swift` (nur Verdrahtung, Klappzeile entfernt); Android `AiScreen.kt`, `AiHubScreen.kt`, `GuidedToolsTour.kt`, neu `component/AiAccessNoticeSheet.kt`. iOS im Simulator geprüft (Menü, Blatt, Fokus), Android kompiliert.
- [x] Anbieter-Hinweis: Pfeil „->“ in allen Sprachen durch „›“ ersetzt.
- [x] „ss“ → „ß“ in 17 sichtbaren deutschen Texten (u. a. „Straße, PLZ Ort“, „abschließen“, „Schließen“) auf iOS und Android, UI-Test-Kandidat „Schließen“ angepasst. `AiPromptSettingsRepository.kt` bewusst nicht (Prompt-Text, kein UI).
- [x] Warenkorb: ein Titel statt zwei (iOS Leistentitel nur für VoiceOver wie Video, Android statt Leistentitel + Untertitel + Serifentitel nur noch der Serifentitel), dekorativer Taschenkreis weg, gerahmte Pillen → ruhige Statuszeile („0 Artikel · Konto aktiv · 12,00 €“; iOS Betrag jetzt mit Währungsformat, Android Format unverändert). Leer und Gast ohne Box: Überschrift, Satz, eine Aktion; der zweite Titel „Deine Auswahl“ über „Dein Warenkorb ist leer.“ entfällt. Android zeigte bei leerem Warenkorb Prüf-, Zahlart- und zwei „Ihre Auswahl“-Karten – jetzt wie iOS erst mit Konto und Auswahl. Gast-Überschrift „Bereit für den nächsten Schritt“ → „Warenkorb sichern“ (10 Sprachen, vorher teils Fehlübersetzungen wie „Gotowy do wymeldowania“). Leertexte und „Deine Auswahl“ fehlten in iOS außer Deutsch (Englisch sah deutschen Fallback) – ergänzt; Android-Deutsch „Sie“ → „du“. iOS `CartView.swift` (`CartPlainSection`), Android `CartScreen.kt`. Preise, Zahlungszustände, Commerce-Regeln und `cart.mail.*` unverändert.
- [x] Profil: Rolle/Plan-Kacheln (Englisch „Role/Plan“) und „0 Bilder / 0 Links“-Kacheln → eine Zeile „Owner · Unlimited“ unter dem Namen. „Profil bearbeiten“ stand doppelt (Kopf + Box „Profilaktionen“ mit Meta-Untertitel) – Box entfernt; „Bild hinzufügen“ stand doppelt – nur noch an der Galerie, einzeilig. Aktionen, Galerie, Leerzustand („Noch keine Bilder“ ohne verschachtelte Box) und „Hilfe und Konto“ (vorher „Vertrauen / Konto“, Japanisch/Italienisch als „Treuhandkonto“ fehlübersetzt; 10 Sprachen) ohne Kartenrahmen. Aktivität als eine ruhige Liste (Mitgliedschaft, KI, Zuletzt erstellt, Mitglied seit) statt Dashboard- und Verlaufskarte. Avatar und Name bündig mit dem Rest (vorher 24 pt weiter innen). 9 fehlende deutsche Profiltexte ergänzt (u. a. „No activity yet“ → „Noch nichts“). iOS `ProfileView`, `ProfileHeaderActions`, `ProfileIdentityComponents` (`ProfileMetaPill` entfällt), `ProfileStatusComponents` (`ProfileMetricCard` entfällt), `ProfileGalleryGrid`; Android `ProfileScreen.kt` (`ProfileQuickActionsCard`, `ProfileDashboardCard`, `ProfileHistoryCard`, `ProfileHeroInfoPill`, `ProfileDashboardMetric` entfallen), `component/ProfileHeaderActions.kt`. `check_account_experience_boundaries` prüft jetzt „Aktionen ohne Panel“. iOS im Simulator geprüft, Android kompiliert.
- [x] Einstellungen: Bereichswahl als eine Segmentzeile „Konto · Werkzeuge · Verwaltung“ (vorher drei Kacheln mit Symbolen und Fachbegriffen wie „Studio/Command“; 10 Sprachen), Textsegment mit getönter Kapsel, Feder ohne Reduce Motion, bei großer Schrift untereinander. Kopf bündig am 20-pt-Rand (neuer Parameter `flush` an `SkydownWorldSectionHeader`, iOS + Android). Kontrollzentrum: „KI-Service“, „1 Checkout-Route“/„n Checkout-Routen“, „Agent-Service öffnen“, Pillen einzeilig (Symbol fällt weg, sonst untereinander), „Orders“ → „Bestellungen“ (auch Android-Chip). iOS `SettingsAreaButton`, `SettingsRootNavigation`, `SettingsHeroCard`, `SettingsView`, `SettingsStatusComponents`; Android `SettingsAreaButton.kt`, `SettingsAreaNavigation.kt`, `SettingsHeroCard.kt`, `SettingsScreen.kt`. `check_experience_scenes` kennt die neuen Segment-Tokens. iOS im Simulator geprüft, Android kompiliert.
- [x] Bestellungen: ein Titel (iOS Leistentitel nur VoiceOver, Android leer), Kopf bündig, „0 · 0 · 0“-Pillen entfallen (Statuszeile nur mit Bestellungen), Leerzustand ohne Box und ohne doppelten Titel („Noch keine Bestellung“ + Satz + Support-Hinweis). iOS `OrderView.swift`, `OrdersOverviewComponents.swift`; Android `OrderScreen.kt` (`OrdersInlineStatusStrip` entfällt), `OrdersOverviewCard.kt`. iOS im Simulator geprüft, Android kompiliert.
- [x] Chats: Fehlerhinweis ohne roten Kasten; Ladefehler heißt „Chats nicht geladen“ statt „Aktion nicht bestätigt“ und trägt keinen Sende-Hinweis mehr; iOS-„Details anzeigen“ entfällt (wiederholte nur den sichtbaren Satz), Android behält es hinter der begrenzt scrollbaren Meldung. „Erneut versuchen“ als echter Button statt nackter Listenzeile. Chat-Info ohne graue Listenkästen, Markenton statt System-Blau, „FAQ-Helfer“ nicht mehr als einziger blauer Eintrag; Android-Hilfeziele als Zeilen mit Symbol und Chevron statt nackter Textbuttons. iOS `DirectChatNotice`, `DirectChatView`, `DirectChatInfoSheet`, `DirectChatSupportLinks`; Android `DirectChatNotice.kt`, `DirectChatScreen.kt`, `DirectChatSupportLinks.kt`. `check_conversation_navigation` angepasst (Details folgt der Meldung, kein Rahmen). iOS im Simulator geprüft, Android kompiliert.
- [x] Co-Writer: Schließen zeigte abgeschnitten „S…“ → X wie in Chats/Einstellungen. Material-Pillen „Foto o…“/„Sprac…“ → volle Namen, sonst „Medien · Memo · Notizen“ (VoiceOver behält die vollen Namen), sonst untereinander. iOS `SongwritingCoWriterView`, `SongwritingCoWriterControls`; Android hatte X und scrollbare Zeile bereits. iOS im Simulator geprüft.
- [ ] P2 Android: KI-Bildschirm, Warenkorb, Profil, Einstellungen/Kontrollzentrum, Bestellungen, Chats im Emulator sichten (nur kompiliert).
- [ ] P2 Chats im Simulator nicht ladbar: `directChat` hat `enforceAppCheck: true`, der Simulator hat kein registriertes App-Check-Debug-Token → Firebase antwortet `unauthenticated`, die App zeigt „Bitte melde dich erneut an“, obwohl das Konto angemeldet ist. Für die Sichtprüfung des Posteingangs Debug-Token in der Firebase-Konsole registrieren (Owner) oder auf Gerät prüfen. Text-Zuordnung in `FirebaseDirectChatService.presentationError` bewusst nicht geändert.
- [x] Kontrollzentrum: „System aktiv“ ohne Kasten (Symbol + Titel + Statuszeile; Füllsatz „zentral im Blick“ entfällt, `SettingsInlineStatusStrip` ohne `SkydownStatusCard`). KI-Steuerung: gerahmte, abgeschnittene Badges („SkyOS Owner Activepieces F…“) und der Hinweis „Hauptaktion: Automation Control …“ (Android fest englisch „Primary action …“) → eine ruhige Statuszeile („Workflow bereit · SkyOS Owner Activepieces Flow · Manus BYOS aus“, Teile brechen nicht in sich um); Android hatte vier Badges ohne Umbruch in einer Reihe. Workflow-Status deutsch („Erinnerungen + Push“, „Aufgaben“, „Notizen“). Übersetzungen: „Workflow open“ hieß „geöffnet“ (de, es, fr, it, ja, nl, pl, pt, tr) → „noch offen/zu konfigurieren“, „Workflowbereit“ → „Workflow bereit“, es/fr „Push“ als „Drücken“ übersetzt → „push“. Android zeigt unter der Bereichswahl nur noch den Untertitel wie iOS (doppelter Bereichsname weg). iOS `SettingsView`, `SettingsStatusComponents`, 10 `Localizable.strings`; Android `SettingsScreen.kt`. iOS im Simulator geprüft, Android kompiliert.
- [x] Profil bearbeiten: Formular ohne Kartenrahmen (iOS `skydownPanelSurface` mit Schatten, Android `SkydownCard`), Überschrift als Abschnittstitel. Bug behoben: die Zeile „KI-Datenfreigabe erlauben“ brach je Buchstabe um – `SkydownPremiumToggleStyle` zeichnet `configuration.label` trotz `labelsHidden()`, der `.fixedSize()`-Schalter nahm so die ganze Breite. `SkydownToggleRow` übergibt jetzt ein leeres Label (VoiceOver behält Titel und Hinweis); wirkt auf alle 17 Schalterzeilen. iOS `ProfileView`, `SkydownToggleRow`; Android `ProfileScreen.kt`. iOS im Simulator geprüft, Android kompiliert.
- [x] Shop-„…“-Menü (iOS Mini-Modus): „Warenkorb“ stand neben der Tasche doppelt – Menüeintrag entfernt (`MainTabView`, nur Entfernen). Android bleibt: dort hat der Mini-Modus kein Taschen-Symbol, der Menüeintrag ist der einzige Weg.
- [ ] P3 Profil bearbeiten: Feldtitel und Platzhalter sind identisch („Kurzinfo“/„Kurzinfo“) – eigene Platzhalter bräuchten neue Texte in 10 Sprachen. Android-Formular hat keinen Schalter für die KI-Datenfreigabe (iOS schon) – Produktentscheidung, wo Android ihn anbietet.
- [ ] P3 Bodoni-Titel: sichtbare Lücke nach „W“ („W arenkorb“, „Co-W riter“). Schrift hat GPOS-Tabellen; ob das Kerning-Paar beim Subsetting verloren ging, mit fontTools prüfen (Schrift nicht ohne Owner tauschen).

## Kosten- und Effizienz-Audit (04.12.)

Drei Lese-Audits (App-Firestore, KI-Kosten, Functions-Infrastruktur). Schätzungen aus dem Code, nicht gemessen. Realistisch heute: ~600–1.200 Lesezugriffe pro aktivem Nutzer/Tag (Gratis-Kontingent reicht für ~40–80 aktive Nutzer); ein KI-aktiver Android-Nutzer allein 8.000–13.000.

Welle 1 – ohne Produktentscheidung umsetzbar:
- [x] Android KI-Verlauf (`AiConversationSyncRepository.kt`): Listener und Abrufe nur noch für die eigene Quelle (`source`-Filter, vorhandene Indizes) und begrenzt auf das, was das Gerät ohnehin behält (40 Sitzungen / 360 Einträge); Pruning prozessweit höchstens alle 15 min je Konto/Quelle (Bot und Agent teilen die Sperre) und in 450er-Batches statt eines Batches über 500. Kompiliert. Offen: TTL-Policy/Server-Aufräumen, doppelte Hydration in `AiViewModel`/`AgentViewModel`. Erledigt 04.12.: Server-Job `sweepAiHistoryRetention` (montags 03:30 UTC, `src/ai/history-retention-sweep.js`) löscht `aiEntries`/`aiSessions` älter als 30 Tage (längste wählbare Aufbewahrung; kürzere Wahl kürzen die Apps beim Benutzen) seitenweise, gedeckelt je Lauf; dafür zwei Collection-Group-Indizes in `firestore.indexes.json` (Functions- + Index-Deploy nötig). Statt TTL-Policy, weil diese ein Ablauffeld in den App-Schreibzugriffen, eine Regeländerung und eine Cloud-Konsolen-Freigabe bräuchte. Notizen werden bewusst nicht automatisch gelöscht (Nutzerinhalt). Hydration: die Migration liefert den Remote-Stand schon, der zweite Vollabruf entfällt; nur wenn `pruneHistory` (gibt jetzt `Boolean` zurück) gelöscht hat, wird neu geladen.
- [x] `processDueReminders`: Scan nur noch über Erinnerungen der letzten 24 h (gleicher Index, Bereich auf `scheduledAt`), bereits verarbeitete werden vor der Claim-Transaktion übersprungen (1 statt 4 Lesezugriffe). Zustellung älter als 24 h entfällt bewusst. Offen: eigenes Queue-Feld als spätere Migration.
- [x] Kaltstart: `@genkit-ai/firebase`/`enableFirebaseTelemetry()` entfernt (kein Prompt-/Antwort-Export ins Log mehr), `genkit`/Vertex nur bei Bedarf (`src/ai/lazy-genkit.js`), `z` direkt aus `zod` (als Abhängigkeit eingetragen, Lockfile-Root ergänzt), `nodemailer` beim ersten Versand. Lokal: `index.js` lädt alle Exporte, RSS nach dem Laden ~119 MB statt ~168 MB laut Audit. Offen: Pakete `@genkit-ai/firebase` und `pdfkit` per `npm uninstall` aus package.json entfernen (Image ~300 MB kleiner). Erledigt 04.12.: `@genkit-ai/firebase` aus `package.json`/Lockfile entfernt (`index.js` lädt). Die Image-Ersparnis bleibt aus, weil `@genkit-ai/core` es als optionale Abhängigkeit mitzieht. `pdfkit` bleibt, es erzeugt die Rechnungs-PDFs (`src/payments/paid-order-invoice-pdf.js`).
- [x] Kostendeckel: `setGlobalOptions({maxInstances: 20})`; `generateAiText` mit 512 MiB, 1 vCPU, Konzurrenz 40, max. 10 Instanzen (Streaming ist I/O, eine Instanz bedient viele Chats). Eigene engere Grenzen bleiben.
- [x] Deaktiviertes wird nicht mehr deployt: 5 Notification-Trigger nur mit `NOTIFICATIONS_V1_ENABLED=true` (Callable `notificationsV1` bleibt für die Apps), `processProjectInquiryNotifications` nur mit `PROJECT_INQUIRY_NOTIFICATIONS_ENABLED=true`, `debugTriggerWorkflowAutomation` nur mit `SKYOS_ENABLE_DEBUG_FUNCTIONS=true`. `startMerchCheckout` bleibt für ältere App-Versionen. Beim nächsten vollen Deploy fragt die CLI, ob die 7 Funktionen gelöscht werden sollen.
- [x] P2 Owner: Artifact-Registry-Aufräumregel `npx firebase functions:artifacts:setpolicy` (keine im Repo gefunden). Geprüft vom Owner 04.12.: Regel existiert bereits (löscht Images älter als 1 Tag), keine Änderung nötig.

Welle 2 – berührt KI-Kontingent, braucht Owner-Freigabe:
- [x] P1 Phantom-Kosten (Bug): kostenlose FreeLLMAPI-Anfragen melden 0, `estimatedAiUnitCost` bucht trotzdem den Mindestpreis (`src/security/estimated-ai-cost.js:12-13`, index.js `resolveEstimatedCostMicros`) → Owner-Budget 15 €/Monat nach ~37 Agent-Aufrufen leer, globale Tagesgrenze 35 € nach ~87 Agent-Aufrufen, Creator-Workflows immer abgelehnt. Behoben (Owner-Freigabe 04.12.): `authorizeAiUsage` hat den rein serverseitigen Schalter `zeroCostRoute` (gesetzt von `generateAiText`, `generateAiVisual`, `skydownAgent` bei aktivem Gateway und immer vom Co-Writer). Dann wird 0 gebucht, Owner-Budget, Tagesbrenngrenze und Funding-Reservierung werden nicht berührt, das Burn-Dokument wird nicht geschrieben; Tageszähler pro Nutzer, Level-Grenzen und Burst-Schutz gelten weiter. Bezahlte Routen behalten den Mindestpreis. `check_ai_funding_admission` sichert das ab (Flag nie aus Client-Eingaben).
- [x] P1 Pro KI-Nachricht ~9 Lese-/6 Schreibzugriffe, drei davon auf globale Zähler in der Transaktion; Burst-Dokument doppelt zu `recentBurstCount`; `aiUsageEvents` wird abgewartet → Zähler aus der Transaktion (Increment/Sharding), Telemetrie bei Gratis-Route sparen.
  - [x] Umgesetzt 04.12.: Die Transaktion liest nur noch das Tagesdokument des Nutzers (plus Burn-Dokument nur auf bezahlten Routen). Globale Tagesgrenze ist eine weiche Grenze (einmal außerhalb gelesen, nur bei aktivem Kostenschutz; gleichzeitige Anfragen können sie um wenige überschreiten), Tages-/Monatsmetriken werden danach in einem Batch per `FieldValue.increment` geschrieben. Burst-Fenster pro Callable liegt jetzt als `callableBursts` im Tagesdokument (eigenes `aiBurst_*`-Dokument und zweite Transaktion entfallen; Limits 48/16/36 pro Minute, Admin ×4, Owner frei). Erfolgs-Event in `aiUsageEvents` nur noch auf bezahlten Routen (dient der Kostenabstimmung), im selben Batch. Gratis-Nachricht: ~2–3 Lese- und 2 Schreibzugriffe statt ~9/6. Sharding erst bei Last (>1 Schreibzugriff/s auf das Tagesdokument).
- [x] P1 FAQ-Route: Erkennung läuft über den ganzen Verlauf (fast jede Nachricht wird FAQ), Prompt ~19–21 KB + Verlauf → Gateway-Grenze 32 KB, dann „nicht erreichbar“; zwei unbegrenzte Bestellabfragen und ein abgewarteter Intelligence-Schreibzugriff vor dem Modell. Umgesetzt 04.12.: Erkennung und Intelligence nur auf der aktuellen `Nutzeranfrage` (Format der beiden `AiTextContextBuilder`), der FAQ-Prompt kürzt nur den Verlauf schrittweise, bis er unter 30.000 Byte bleibt; Bestellungen `orderBy(timestamp desc).limit(3)` je Feld mit zwei neuen Indizes in `firestore.indexes.json` (bis zum Index-Deploy Rückfall auf die alte Abfrage); Intelligence-Schreibzugriff läuft parallel zum Modell. Owner: `npx firebase deploy --only firestore:indexes`.
- [x] P2 Bezahlte Ausweichwege abschalten (Vertex-Text/Bild ohne Gateway, Agent Grok/Manus/Gemini) → Flag `ALLOW_PAID_AI_FALLBACK=false`; Android `firebase-ai` ungenutzt. Umgesetzt 04.12. (Owner: alles über FreeLLMAPI): ohne `ALLOW_PAID_AI_FALLBACK=true` lehnen `generateAiText`/`generateAiVisual`/`skydownAgent` ohne Gateway vor der Kontingent-Buchung ab, der letzte Gemini-Rückfall des Agenten (auch nach Manus-Fehler) ebenso. Eigener Manus-Key (BYOS) bleibt. Offen: Android `firebase-ai` entfernen, andere Vertex-Nutzer (Briefing, Founder) separat. Erledigt 04.12.: `firebase-ai` aus `androidApp/build.gradle.kts` entfernt (kein Code nutzte es, `compileDebugKotlin` ok). Geprüft: Founder-Briefing ruft kein Modell auf; Vertex (`lazyGenkit`) nutzen nur `generateAiVisualWithRetries` und der Agent-Flow, beide hinter `ALLOW_PAID_AI_FALLBACK`.
- [x] P2 `generateAiText` 256 MiB/Konzurrenz-Default prüfen (Streaming bis 50 s je Instanz), Kontingent bei Fehler nicht doppelt verbrauchen.
  - [x] Live 04.12.: Owner hat Indexe und Functions deployt (`sweepAiHistoryRetention` neu angelegt, alle Updates erfolgreich; einzelne 429-Kontingentfehler hat die CLI selbst wiederholt).
  - [x] 04.12.: Speicher/Konzurrenz schon in Welle 1 (512 MiB, 1 vCPU, Konzurrenz 40, max. 10). Neu: `runAuthorizedAiText` kennt einen `refund`; `generateAiText` bucht bei Fehler die Anfrage im Tagesdokument zurück (Zähler der Art, der Stufe und `totalRequests` je −1), aber nur wenn noch kein Text gestreamt wurde (Teilantworten bleiben gezählt, Metriken behalten den Versuch). Braucht Functions-Deploy.

Welle 3 – App-Datenbank (iOS + Android):
- [x] P1 Home-Refresh ~157 Lesezugriffe, nach jedem Anlegen/Ändern/Löschen erneut → gezielte Abfragen (~25), lokal patchen; Android-Signale lesen das älteste statt neueste Dokument (fehlendes `DESCENDING`).
  - [x] Code iOS + Android (04.12.): Erinnerungen `scheduledAt >= jetzt` sortiert, Limit 20; Aufgaben `status == open`, Limit 20; Notizen `updatedAt desc`, Limit 12 (≤52 statt bis 140/160 Dokumente; alle Schreiber setzen diese Felder, Einzelfeld-Indizes reichen). Titel ändern patcht lokal ohne Neuladen; Anlegen/Löschen lädt nur die Produktivitätslisten neu (eigene Generation, Track/Video/Signale bleiben). Android-Signale `agentRuns`/`aiUsage`/`orders` jetzt `DESCENDING`. iOS `swiftc -parse` ok, Checks grün.
  - [x] Android `compileDebugKotlin` BUILD SUCCESSFUL (04.12.). Der alte Gradle-Cache (`~/.gradle/caches` → BuildCache-Volume) war defekt (Keystore nicht lesbar, Kotlin-DSL-Accessors fehlten); gebaut mit frischem `GRADLE_USER_HOME=/Volumes/SkyOS-Workspace/BuildCache/gradle-fresh-20261204`, `ANDROID_HOME=~/Library/Android/sdk`, `JAVA_HOME` = Adoptium 21 aus `~/.gradle/jdks`. Umbenannte Reste `*.sandbox-broken-20261204*`/`*.broken-2` in `~/.gradle/caches/9.3.1` sind löschbar.
  - [x] Hinweis: `users/{uid}/aiUsage` hat weder `createdAt` noch `warningLevel`, das Home-Signal dazu ist auf beiden Plattformen wirkungslos (1 Lesezugriff je Refresh) → entfernen oder Tagesdokument direkt lesen. Erledigt 04.12.: Lesezugriff auf beiden Plattformen entfernt (Tagesdokument speichert nur Zähler; die KI-Screens zeigen das Live-Kontingent vom Server).
- [x] P1 Video-Katalog unbegrenzt und mehrfach (Video-Tab, Musik, Künstlerseite, bei jedem Erscheinen neu) → ein geteilter Store; Shop liest ganze `merchandise`-Sammlung inkl. Archiv; `artistPages` app-weit unbegrenzt.
  - [x] Video-Katalog (04.12.): `SharedVideoCatalogFeed` (iOS `Services/Music/SharedVideoCatalogFeed.swift`, Android `data/SharedVideoCatalogFeed.kt`) hält einen Listener je Bereich (öffentlich/Admin) für alle Video-Screens; neue Screens bekommen den letzten Stand sofort, statt neu zu lesen. Öffentlicher Listener bleibt nach dem letzten Screen 10 min warm (Rückkehr ohne neuen Vollabruf), Admin stoppt sofort; ein Fehler verwirft den Listener, Retry startet frisch. Eingehängt in `FirebaseSkydownVideoHubService.observeVideoSnapshots` bzw. `VideoHubService.observeSnapshots`, ViewModels unverändert. Katalog bleibt bewusst unbegrenzt (Künstlerseiten/Suche brauchen ihn vollständig); Home liest weiter begrenzt (1 bzw. 13). iOS `swiftc -parse` ok, Android `compileDebugKotlin` ok, Checks grün; nicht auf Gerät geprüft.
  - [x] Shop (04.12.): Kundenshop liest `merchandise` nur noch mit `isArchived == false` (iOS `FirebaseMerchandiseService.observeItems`, Android `AndroidMerchandiseRepository.loadItems`). Live-Audit (öffentlich lesbar, nur Feldmaske): 75 Dokumente, alle mit `isArchived`/`isVisibleInApp`; 58 archivierte Shopify-Altbestände, 17 aktive → 17 statt 75 Lesezugriffe je Shop-Laden. Verhaltensgleich, weil beide Shops Archiviertes für jede Rolle verwerfen und alle Schreiber (iOS Produkt-/Archiv-/Seed-Writer, Android Wartung) das Feld setzen. Admin-Katalog (`MerchCatalogReader`, Android-Wartung) bleibt vollständig. Kein `isVisibleInApp`-Filter, weil Admins im Shop Entwürfe sehen. Achtung: neue Schreiber müssen `isArchived` setzen, sonst bleibt das Piece im Shop unsichtbar.
  - [x] `artistPages` geprüft (04.12.), kein Umbau nötig: beide Plattformen nutzen schon einen einzigen app-weiten Listener (iOS `ArtistPagesStore.shared`, Android `object ArtistPagesStore`), und die Sammlung hat live 12 Dokumente (11 zweizwei, 1 nicma; öffentlicher Lesezugriff, nur Feld `brand`). Eine Begrenzung würde die Künstlerauflösung über alle Marken brechen und spart praktisch nichts.
- [x] P2 `refreshCurrentUser` bei jedem Tools-/KI-Tab und Profil (3 Lese- + 1 Schreibzugriff, Android zusätzlich Claims-Callable ohne Cooldown); `userProfiles` wird immer geschrieben → nur bei Änderung.
  - [x] 04.12.: `refreshCurrentUser(maxAge:)` (iOS `AuthManager`, Android `AppContainer`, Millisekunden): passive Aufrufer (iOS Tools-Tab in `MainTabView` und Profil, Android KI-Tab in `SkydownApp.kt`) nutzen einen Abruf derselben Sitzung bis 2 min wieder; nach Kauf, Wiederherstellung, Login und Profiländerung bleibt es ein frischer Abruf. Öffentliches Profil wird nur geschrieben, wenn sich ein Feld unterscheidet; Owner-Erzwingungen in `syncUserDocument` schreiben nur noch bei Abweichung (vorher jeder Refresh ein Schreibzugriff + Token-Refresh). iOS liest das `users`-Dokument nicht mehr doppelt (unverändertes Snapshot wird weitergereicht). Android-Claims-Callable höchstens stündlich je Konto, sofort nach Login oder Reparatur (wie iOS). Ergebnis: passiver Refresh 0, sonst 2 Lese- und 0 Schreibzugriffe.
- [x] P2 Analytics als Firestore-Schreibzugriffe (3–4 je Kaltstart), Push-Token doppelt registriert, Kauf-Gate-Callable bei jedem Vordergrund.
  - [x] Analytics (04.12.): `MembershipAnalyticsTracker` (iOS + Android) spiegelt nur noch Funnel-Events (Mitgliedschaft, Plan, Kauf, Wiederherstellung, Upgrade) an `recordAiMembershipEvent`; `app_open`, Onboarding, Signup, `first_value_moment` gehen nur noch an Firebase Analytics (das Owner-Dashboard wertet sie nicht aus; `intro_replayed` lehnte der Server ohnehin ab). Folge: `eventsByType` im Dashboard zählt diese Events nicht mehr.
  - [x] Push-Token (04.12.): `upsertPushToken` (aktueller Versandweg `users/{uid}/pushTokens`) merkt sich den gesendeten Stand dauerhaft (iOS UserDefaults, Android `PushTokenRegistry`) und sendet nur bei Token-/Konto-/Versionswechsel oder nach 7 Tagen erneut statt bei jedem Kaltstart. Die V1-Registrierung (`notificationsV1`) bleibt einmal je Kaltstart, weil ihr Generationsprotokoll (Schutz gegen veraltete Registrierungen/Abmeldungen) bei jedem Start bewusst hochzählt; ein Umbau lohnt erst, wenn V1 wieder aktiviert wird.
  - [x] Kauf-Gate (04.12.): neuer Grund `foreground` in `MembershipRecoveryReason` (iOS + Android): ohne offenen Kauf (Phase `none`) prüft ein Vordergrundwechsel höchstens alle 5 min; Kauf-, Store- und Sitzungsereignisse prüfen weiter sofort. `check_membership_recovery.mjs` auf `Foreground` angepasst.
- [ ] P3 Öffentlicher Katalog/Config als Firestore-Bundle bzw. JSON über Hosting; 5–8 Config-Dokumente zu einem zusammenlegen.
  - Zurückgestellt (Owner-Entscheidung 04.12.): Infrastruktur-Umbau (Hosting/Bundle plus Build- und Deploy-Schritt), bei heute 75 Produkten und 12 Künstlerseiten kaum Ersparnis. Wieder aufnehmen ab ~1.000 aktiven Nutzern oder wenn Config-Lesezugriffe im Firebase-Verbrauch spürbar werden.
- [ ] P3 Owner-Ansichten: ganze `users`-Sammlung, alle Bestellungen, `orderFinancials` unbegrenzt → paginieren/Aggregat.
  - Zurückgestellt (Owner-Entscheidung 04.12.): Kosten entstehen nur, wenn der Owner die Screens öffnet. Ein einfaches Limit wäre falsch: die Finanzkarte summiert alle `orderFinancials` (Limit = zu niedrige Summen → braucht Server-Aggregat), Nutzersuche/Rollen laufen über die geladene Liste (braucht Server-Suche). Nur Owner-Bestellungen wären direkt seitenweise ladbar. Wieder aufnehmen ab ~1.000 Nutzern oder ~2.000 Bestellungen; dann zuerst das Server-Aggregat für die Finanzkarte.

## App-weite filmische Gestaltung und Interaktion (04.12.)

Owner-Auftrag: SkyOS soll in allen Bereichen lebendig und unmittelbar bedienbar wirken. Das umfasst Einstieg und Hauptaktion genauso wie Auswahl, Medien, Shop, Chat/KI, Produktivität, Konto und Owner-Ansichten. Der Kreis-Reveal wird durch einen leichteren Übergang abgelöst. Grundlage sind der [Experience-Masterplan](design/skydown-experience-masterplan-2026-11-05.md), die [Referenzszenen](design/reference-scenes-action-matrix-2026-11-05.md), die [Experience-Prinzipien](design/SKYOS_EXPERIENCE_PRINCIPLES.md) und die [Ablauf-Inventur](quality/whole-app-flow-audit-2026-11-04.md).

Gestaltungs- und Abnahmekriterien für jede Reise auf iOS und Android:

- Motiv, Typografie, Licht und Hauptaktion bilden eine verständliche Szene. Die Hauptaktion muss innerhalb von zwei Sekunden erkennbar sein. Kleines Display, lange Texte und große Schrift prüfen.
- Berührung antwortet am betroffenen Element. Auswahl und Zurückweg behalten Bezug zum Objekt. Laden, Erfolg, Fehler und Wiederholung folgen dem tatsächlichen Zustand. Häufige Aktionen bleiben schnell und unterbrechbar.
- Reduce Motion, Kontrast, Licht-/Dunkelmodus, Screenreader, Tastatur und Fokus gehören zum gleichen Ablauf. Zustände müssen auch ohne Animation und Haptik eindeutig bleiben. [Apple HIG Motion](https://developer.apple.com/design/human-interface-guidelines/motion) · [Material 3 in Compose](https://developer.android.com/develop/ui/compose/designsystems/material3)
- Statische Checks, Kompilierung, native Sichtprüfung, Geräteabnahme und Messungen getrennt protokollieren. Für den Einstieg die Zeit vom Antippen bis zur bedienbaren Home-Ansicht und lange Frames erfassen.

Umsetzung nach Nutzerreisen:

- [ ] Ankunft → Home → Navigation. Einstieg sofort bedienbar, tastbarer Hauptbutton, kurze filmische Lichtblende, klarer aktueller Tab, Rücksprung zum erhaltenen Zustand.
- [ ] Home → Musik/Video → Werk/Künstler → Wiedergabe → zurück. Auswahl, Filter und Position erhalten. Lade-, Pause-, Fehler- und Anbieterzustände verständlich halten. Eigene Bildmotive und sichtbare Hauptaktion je Szene abgleichen.
- [ ] Kollektion → Piece → Variante → Warenkorb → Bestellungen. Produktfoto und Auswahl zusammenführen. Menge, Hinzufügen und Entfernen direkt am betroffenen Gegenstand rückmelden. Zahlungsstatus aus dem bestehenden autoritativen Ablauf zeigen.
- [ ] KI/Co-Writer, Direktchat und Produktivität. Eingabe und Entwurf stabil halten. Senden, Streaming, Stopp, Kopieren, Wiederholung, Reconnect und gespeicherte Änderungen am jeweiligen Element rückmelden. Angemeldete Zustände mit den vorhandenen Konten abnehmen.
- [ ] Studio, Profil, Einstellungen, Support und Owner. Primäraktionen, Formfokus, Dialoge, Rollen- und Speicherzustände sowie Rückwege je Bereich prüfen. Hell/Dunkel und barrierefreie Varianten paarweise abnehmen.

Erster lokaler Umsetzungsschnitt:

- [x] iOS und Android: „Eintreten“ bleibt während der Titelsequenz sichtbar und reagiert mit Druckfeder und Haptik. Navigation startet beim Loslassen. Eine 360-ms-Tonblende verbindet Ankunft und Ziel, bei reduzierter Bewegung erfolgt der Wechsel direkt. Die frühere Kreisabnahme entfällt. Geräteabnahme für den neuen Übergang bleibt offen.
- [x] Reel-Navigation: taktile Tabs und reagierender Playhead beim Ziehen. Home: Auswahlmarkierung folgt dem Wechsel zwischen Musik und Video. Reduzierte Bewegung wird berücksichtigt.
- [x] KI: „Kopiert“ erscheint mit Häkchen direkt an der jeweiligen Antwort. Warenkorb: Die Ziffer reagiert auf die tatsächlich geänderte Anzahl. Angemeldete KI- und Warenkorbabläufe bleiben zur Sichtprüfung offen.
- [x] Statische Arrival-/Motion-/Interaktions-/Home-/Film-/KI-/Shop-Checks und beide Debug-Builds erfolgreich. Ankunft → Home und Tabwechsel im iOS-Simulator und Android-Emulator gesichtet. Android zusätzlich Musik → Videos innerhalb von Home und Einstieg mit reduzierter Bewegung gesichtet. Die Aufnahme zeigt auf Android eine dunkle Phase vor Home. Zur Dauer auf echter Hardware liegt keine neue Messung vor.

Zweiter lokaler Umsetzungsschnitt:

- [x] Musik: Das Porträt bestätigt die Auswahl mit einem Häkchen. Der Künstlername auf der Hörbühne wechselt separat. Die Wiedergabesteuerung bleibt an ihrem Platz. Künstlerwechsel von JANNO zu Tangajoe007 im iOS-Simulator und Android-Emulator gesichtet.
- [x] Shop: Farb- und Größenwahl reservieren den Platz für den Auswahlhaken. Die Beschriftung behält beim Wechsel ihre Position. Der Haken erscheint bei reduzierter Bewegung direkt. Farbwechsel Black → Rice Apricot und Größe M im iOS-Simulator und Android-Emulator gesichtet. Auf iOS umfasst die Tippfläche die gesamte Auswahlkachel.
- [x] Direktchat: Kopieren wird kurz an der betreffenden Nachricht bestätigt. Haptik und Screenreader ergänzen die Rückmeldung. Erneutes Tippen startet die Dauer neu. Die bestehende Kopierschutzregel und die Zustellanzeige bleiben wirksam.
- [x] Home-Verwaltung: Das Titelfeld erhält beim Bearbeiten den Fokus. „Fertig“ auf der Tastatur speichert. Der Speicherstatus erscheint an der bearbeiteten Zeile. Android schließt den Editor erst nach bestätigtem Schreiben und behält bei einem Fehler den Entwurf; eine Antwort nach Kontowechsel wird verworfen.
- [x] Gezielte statische Checks für Home, Musik/Medien, Shop, Chat und Komponenten sowie Android-Debug- und iOS-Simulator-Debug-Builds bestanden. Angemeldete Direktchat-/Speicherabläufe und Geräteabnahme bleiben offen.

### KI-Chat-Verlauf aufgeräumt (2026-12-04, Commit 0fa7ed88, gepusht, nicht deployed)
- [x] iOS + Android: Verlauf als flache Zeilen (Titel → erste Frage → „Chat vom …“, relative Zeit), eine Suchzeile erst ab 5 Chats, alle geladenen Chats in einer Liste (pageSize 40), leere „Neuer Chat“-Einträge ausgeblendet und beim Neustart wiederverwendet statt neu angelegt/synchronisiert.
- [x] Kopfzeile: Umschalter, „Neuer Chat“, genau ein „…“-Menü (Aktualisieren, **Alle Chats löschen**, Tarif & Nutzung, Hilfe). Einzelne Chats per Gedrückthalten im Verlauf löschen; jeweils mit Rückfrage. „Alle löschen“ entfernt in der Cloud auch nicht geladene Chats (`deleteAllSessions`, Zeitgrenze schützt einen währenddessen begonnenen Chat).
- [x] Statische Checks grün (außer `check_apple_sandbox_signed_artifact`, braucht Argumente); iOS-Simulator-Build + Sichtprüfung (Menü, Rückfrage, Gedrückthalten-Löschen; nichts tatsächlich gelöscht). Android `assembleDebug` grün; Android-KI-Chat im Emulator nicht sichtbar geprüft (Gastmodus).
- [ ] Offen: Agent-Chat (`AgentViewModel`/`AgentView`) hat weiter nur „aktiven Chat löschen“; bereits synchronisierte leere Chats bleiben serverseitig, werden aber nicht mehr gelistet. Toolbar-Parität und Übersetzung von `ai.history.delete_error` sind im folgenden lokalen Paket umgesetzt.
- [x] KI-Startseite (iOS + Android): Startvorschläge direkt als Chips statt „Ideen zum Start“-Klappe; Chips brechen nur als Ganzes um (iOS `AIChipFlowLayout`, Android `FlowRow`); kurze Chip-Titel in 10 Sprachen („Text verfeinern“, „Release planen“, „Video-Idee“, „Bild erstellen“, „Erinnerung“). „Rap-Co-Writer öffnen“ und „Automationen“ als ruhige Zeilen statt lila Hauptknopf; Co-Writer-Titel jetzt in 10 Sprachen übersetzt. iOS-Simulator gesichtet (Chip füllt nur den Entwurf), Android `assembleDebug` grün, Android-Sichtprüfung offen (Gastmodus).
- [x] Direktchats (iOS + Android, angemeldet im iOS-Simulator geprüft, nachdem der App-Check-Debug-Token in Firebase eingetragen war): „Neuer Chat“ ohne doppelten Titel und Feldüberschriften – ein Feld „Chatname“, ein Hinweis, Senden sofort sichtbar. Senden-Knopf bei leerem Feld sichtbar gedämpft. iOS-Eingabeleiste als Systemleiste (`.bar`) statt harter schwarzer Kante. Ist man angemeldet, scheitert aber die App-Bestätigung beim Chatdienst, heißt die Meldung nicht mehr „neu anmelden“. Suche „Chats durchsuchen“. iOS-Simulator-Build + Sichtprüfung (Liste, Gespräch, Menü, Neuer-Chat-Blatt; keine Nachricht gesendet), Android kompiliert, Android-Sichtprüfung offen (Gastmodus).
- [ ] Offen Direktchat: Inbox zeigt keine letzte Nachricht (bräuchte Server-Feld); eigene Blasen (Akzent 12 %) wirken blasser als fremde – Gestaltungsentscheidung offen.

### Premium UI/UX: aktuelle Recherche und gemeinsame Bedienebene (04.12.2026, nach Übergabe `4172ae58`)

Diese Fortschreibung ist aktueller als frühere Hinweise „nicht committet“: Bei Übernahme
standen `main` und der lokale Ref `origin/main` auf `4172ae58`, ohne versionierte Änderungen.
`43096c25`, `0fa7ed88` und `4172ae58` gehören damit zum übernommenen Commitstand.
Die folgenden Änderungen sind neu, lokal und uncommittet. Kein Push, Deploy oder Installieren
der neuen Prüfbinaries. Ungetrackte Release-/PDF-/tmp-/Env-Dateien bleiben ausgeschlossen.

- [x] [Appweiter Qualitäts- und Ausführungsplan](design/skyos-premium-ui-ux-2026-12-04.md): Markenrichtung, UI-Hierarchie, fachliche Zustände, Sprache, Barrierefreiheit, Leistung und konkrete Abnahmefälle für alle Hauptbereiche einschließlich Studio, Support und Owner. Offizielle Referenzen vom 17./18.11. und 03.12.2026; ältere ergänzende Quellen ausdrücklich datiert. Eine vollständige native Sichtung aller Unteransichten ist damit nicht behauptet.
- [x] Gemeinsame Toolbar: Android-KI zeigt wie iOS keine direkte Warenkorbaktion. Der Warenkorb bleibt im „…“-Menü erreichbar, auch bei regulärer/Tabletbreite. iOS bekommt dort ebenfalls das Menü, wenn der Direktknopf ausgeblendet wird. Android-Konto- und Anmeldeaktion haben mindestens 48 dp; Kontoaktion trägt Rolle, Ziel und Kontoname für Screenreader.
- [x] Menü, Kontonavigation und zugängliche Beschriftungen in allen zehn vorhandenen Sprachen angeglichen. Englische Resttexte („Profile“, „Settings“, „Guest“, „Sign in“) sowie falsche/akzentlose Begriffe in den betroffenen Ressourcen korrigiert. `ai.history.delete_error` ist jetzt ebenfalls in allen zehn Sprachen vorhanden. Dies ist keine vollständige Übersetzungsabnahme der gesamten App.
- [x] Agent-Verlauf: Android meldet jetzt einen nicht bestätigten Löschvorgang über das vorhandene Fehlerfeedback; Fehler haben Vorrang vor vorherigem Erfolgs-/Kopierfeedback. Fehler nach Kontowechsel werden anhand der Kontogeneration verworfen; Coroutine-Abbruch bleibt ein Abbruch. iOS ergänzt den Sitzungsepochen-Schutz zur vorhandenen Fehlermeldung. Keine neue Löschfunktion und kein echter Chat gelöscht.
- [x] Material 3: offizieller stabiler Stand `1.5.0` vom 18.11.2026 verifiziert; Android-Abhängigkeiten `material3` und `material3-adaptive-navigation-suite` von RC auf stable angehoben. Bestehende Expressive-Konfiguration bleibt bestehen. Ältere Aussagen in dieser Checkliste „nur RC“ sind überholt.

**Statische Checks:** 100 bestanden; der bekannte `check_apple_sandbox_signed_artifact`
scheitert ohne `APP_PATH RESULT_BUNDLE`. Sieben Skripte wurden nach dem vorgegebenen
Headerfilter (`firebase-tools|--apply|deploy`, erste 40 Zeilen) übersprungen:
`check_apple_current_status`, `check_device_free_quality`, `check_google_play_rtdn`,
`check_hero_moments`, `check_operating_cost_policy`, `check_owner_net_review`,
`check_youtube_sync_boundaries`. Nach der Agent-Fehlerkorrektur vier betroffene Checks
erneut grün (`admin_feedback_boundaries`, `ai_boundaries`, `feature_session_reset`,
`screen_components`); `git diff --check` sauber. Keine Testsuiten ausgeführt.

**Kompilierung:** Android `:androidApp:assembleDebug` erfolgreich, auch nach der
Agent-Fehlerkorrektur. iOS-Simulator-Debug-Build für iPhone 18 Pro ebenfalls nach der
Agent-Korrektur erfolgreich. Logs unter
`tmp/premium-ui-20261204/`.

**Nachprüfung bei Übernahme (04.12.2026, abends, unveränderter lokaler Änderungssatz):**
Statische Checks erneut 100 grün, nur `check_apple_sandbox_signed_artifact` rot, dieselben
sieben Skripte übersprungen, `git diff --check` sauber. iOS-Simulator-Debug-Build erneut
erfolgreich (`ios-build-takeover.log`). Android `:androidApp:assembleDebug` erfolgreich
(`android-build-takeover.log`); `compileDebugKotlin` UP-TO-DATE, Gradle hat die
unveränderten Quellen also gegen den Build von 18:50 bestätigt. Gebaut nur mit dem Rezept
aus dem Eintrag oben: `GRADLE_USER_HOME=/Volumes/SkyOS-Workspace/BuildCache/gradle-fresh-20261204`,
`JAVA_HOME` = Adoptium 21 aus `~/.gradle/jdks`, `ANDROID_HOME=~/Library/Android/sdk`.
Der Standardcache `~/.gradle/caches` (Symlink auf das BuildCache-Volume) bleibt unbrauchbar
(„Could not open Gradle Configuration Cache keystore“, ohne CC „Unresolved reference
'android'“), auch nach vollständigem Neuanlegen. Der alte Stand liegt unter
`~/.gradle/caches/9.3.1.broken-20261204`, verschoben, nicht gelöscht. Android-Builds
daher nur mit obigem `GRADLE_USER_HOME`.

**Sichtprüfung:** Aktuelle Baseline der schon laufenden Installation gelesen: iOS-Direktchat
und Android-KI als Gast. Keine Installation oder Sichtabnahme des neu erzeugten Builds.
Angemeldeter Android-KI-/Direktchat, große Schrift, TalkBack/VoiceOver, Light/Dark und
Fehlerauslösung der neuen Rückmeldung bleiben offen.

**Geräteabnahme:** Owner-Entscheidung 04.12.2026: Es ist kein Android-Gerät vorhanden. Die
Android-Abnahme erfolgt im Emulator, wie bisher durch den Owner. Prüfungen auf echter Android-Hardware
entfallen und sind kein offener Punkt mehr. Das gilt auch für die Ankunfts-Tonblende und die älteren
Hardware-Vermerke oben. Eine Emulatorsichtung ist weiter kein Leistungsbeleg für echte Geräte. Der frühere
Kreis-Reveal ist entfernt und kein aktueller Abnahmepunkt.
Die Blasenfarbe und die serverseitige Inbox-Vorschau warten weiter auf Owner-Entscheidungen.
Agent-Einzel-/Alle-Löschen bleibt ein gesondertes offenes Arbeitspaket. Diktat im
Composer-Sheet und zurückgestelltes Kosten-Audit wurden nicht aufgenommen.

### Marke: App-Name und App-Icon „Skydown“ (04.12.2026)

Owner-Entscheidung: Die offizielle Marke ist **Skydown**. ZweiZwei/22 ist Inhalt der App,
kein App-Name. Lokal, uncommittet. Kein Store-Upload und kein Listing-Wechsel.

- [x] Sichtbarer App-Name auf iOS (`CFBundleDisplayName`, `CFBundleName`) und Android (`app_name`) von „22kydwn“ auf „Skydown“. Die drei iOS-Berechtigungstexte (Mikrofon, Fotos, Spracherkennung) nennen jetzt Skydown. `release_identity_check.sh` erwartet standardmäßig „Skydown“.
- [x] App-Icon: Skyline-Motiv aus `docs/assets/skydown-logo-original.png`, ohne Schriftzug und ohne ZweiZwei-Siegel (Owner-Wahl, Variante B). Master `docs/assets/skydown-app-icon-1024.png` (opak, schwarz). Alle iOS-/macOS-Größen im `AppIcon.appiconset`, Android-Legacy-`mipmap`-PNGs und der transparente Adaptive-Icon-Vordergrund innerhalb der 66-dp-Schutzzone wurden neu erzeugt. Hintergrundfarbe und Monochrom-Drawable sind unverändert. Das Play-Store-Icon `docs/assets/google-play/skydown-play-icon-512.png` lädt der Owner selbst hoch.
- [x] Unverändert und nicht änderbar: Bundle-ID `com.skydown.ios`, `applicationId` `com.nash.skyos`. Store-Name im App Store und Play-Titel ändert der Owner in den Konsolen.
- [x] App-Texte: „22kydwn“ → „Skydown“ in 580 Stellen in 83 Dateien. Betroffen sind iOS-Swift und `Localizable.strings` (10 Sprachen), Android-Kotlin und `strings.xml` (10 Sprachen), Shared-Prompt, Funktionstexte in `functions/` (Bot-/Agent-Meldungen, Benachrichtigungen, FAQ, Briefings) sowie die dazugehörigen UI-/Instrumented-/Shared-Testerwartungen. FAQ, Bot-/Agent-Namen und KI-Prompts lauten jetzt Skydown. Der Home-Intro-Satz (DE/EN, iOS/Android) wurde neu formuliert: „Skydown verbindet die Musik von ZweiZwei mit …“. Geänderte `functions/`-Texte wirken erst nach einem Deploy durch den Owner.
- [x] Rechtstexte und Einwilligungen (Owner-Freigabe 04.12.2026): „22kydwn“ → „Skydown“ in `PrivacyPolicy.swift`, `LegalContentStore.swift`, `LegalContentRepository.kt`, den `legal_*`-, Disclosure-, Opt-in- und Consent-Texten (iOS/Android, 10 Sprachen), `DEFAULT_LEGAL_CONTENT_SETTINGS.brandName`, `docs/legal/` und den Website-Seiten `site/` (Start, Impressum, Datenschutz, Nutzungsbedingungen, Support). Doppelnennungen wie „22kydwn / Skydown“ wurden zu „Skydown“ zusammengezogen. Das Impressum nennt als Produkt- und Markenbezeichnungen „Skydown, Skydown x 22, Skydown Entertainment und ZweiZwei“. „Skydown x 22“ bleibt dort und auf der Startseite, solange der App-Store-Name so lautet. Wirksam wird das erst nach Deploy (Hosting, Functions) und einem App-Update. Ein im Owner-Bereich gespeicherter Markenname in den Rechtstext-Einstellungen hat Vorrang vor dem Standard und muss dort ggf. angepasst werden. Das „Stand“-Datum der Rechtstexte wurde nicht geändert.
- [ ] Bewusst unverändert: technische Kennungen (`X-22kydwn-Automation-Key`, Marker `22kydwn Memory Context`, Standardname „22kydwn Owner Activepieces Flow“), Review-Zugang in `functions/scripts`, `store-assets/`, Store-/Release-Doku, README und historische Doku.

**Nachweis Textumstellung:** 100 statische Checks grün (nur `check_apple_sandbox_signed_artifact` rot), `git diff --check`,
`node --check functions/index.js`, JSON, `plutil` und `xmllint` sauber. iOS-Simulator-Build erfolgreich
(`ios-build-rebrand.log`), Android `assembleDebug` und `:shared:compileKotlinMetadata` erfolgreich
(`android-build-rebrand.log`). Keine Testsuiten ausgeführt, keine Sichtprüfung, kein Deploy.

**Statische Checks:** 100 grün, nur `check_apple_sandbox_signed_artifact` rot, sieben Skripte
per Headerfilter übersprungen. `git diff --check` sauber, `plutil -lint` OK. Keine Testsuiten.
**Kompilierung:** iOS-Simulator-Debug-Build erfolgreich, Bundle-Anzeigename „Skydown“
(`ios-build-brand.log`). Android `assembleDebug` erfolgreich mit `GRADLE_USER_HOME` aus dem
Eintrag oben. `aapt` meldet Label „Skydown“ (`android-build-brand.log`).
**Sichtprüfung:** Icon-Vorschau am Mac, auch mit runder Android-Maske. Homescreen im Simulator
bzw. Emulator noch nicht gesichtet. Android-Abnahme laut Owner nur im Emulator.

**Nachweis Rechtstexte:** 100 statische Checks grün (nur `check_apple_sandbox_signed_artifact` rot), `git diff --check`,
`node --check`, `plutil` und `xmllint` sauber. iOS-Simulator-Build erfolgreich (`ios-build-legal.log`), Android
`assembleDebug` erfolgreich (`android-build-legal.log`). Keine Testsuiten, keine Sichtprüfung, kein Deploy.
Eine juristische Prüfung der Inhalte ist damit nicht verbunden.

### Release Skydown 1.1.0 Alpha vorbereitet (04.12.2026)

Owner-Entscheidung: Der Release heißt „Alpha“. Im App Store sind nur Zahlen erlaubt, deshalb:

- [x] Version `1.1.0`, Build `10061` auf iOS (`MARKETING_VERSION`, `CURRENT_PROJECT_VERSION`) und Android (`versionName`, `versionCode`). `VERSION` steht auf `1.1.0`. Der geschützte Build 10060 bleibt unverändert.
- [x] `RELEASE_NOTES.md`: Abschnitt „Skydown 1.1.0 Alpha“ mit Änderungen seit 1.0.8 und Prüfstand.
- [x] GitHub-Tag `v1.1.0-alpha` und GitHub-Release als Vorabversion (Owner-Freigabe 2026-12-04).
- [ ] Owner: Archiv/Upload, Store-Name und Icon in den Konsolen, Deploy von Hosting und Functions.

**Nachweis:** 100 statische Checks grün (nur `check_apple_sandbox_signed_artifact` rot), `git diff --check` sauber.
iOS-Simulator-Build erfolgreich, gebaute App meldet `1.1.0` / `10061` / „Skydown“ (`ios-build-alpha.log`).
Android `assembleDebug` erfolgreich (`android-build-alpha.log`). Keine Testsuiten, keine Sichtprüfung.
`release_identity_check.sh` nicht ausgeführt, weil es kein `check_*.mjs` ist.

### Graffiti-Typografie app-weit (04.12.2026)

Owner-Entscheidung: Graffiti-/Brush-Typografie app-weit nach Vorgabe, Inter für alle übrigen Texte. Umsetzung nativ
(Jetpack Compose `res/font` + Material-3-`Typography`, SwiftUI mit registrierten Fonts), nicht Compose Multiplatform.

- [x] Fonts aus github.com/google/fonts (main): Sedgwick Ave Display, Rubik Spray Paint, Caveat Brush, Permanent Marker,
  Inter Regular/Medium/SemiBold (statische Instanzen der Variable Font, opsz 14, mit fontTools erzeugt). Identische Dateien
  auf beiden Plattformen, Lizenztexte in `res/raw` bzw. `Resources/Licenses`.
- [x] Mapping: display*/headlineLarge → Sedgwick, headlineMedium/Small/titleLarge → Caveat Brush, sonst Inter;
  `AppTextStyles.spray`/`.marker`. Zentrale Tauschstelle: `SkydownFonts.kt` / `SkydownFonts.swift`.
- [x] Preise, Beträge, Produkt-, Track- und Videotitel auf Inter; Display-Texte ohne `maxLines = 1`/Ellipse.
- [x] Screen „Open-Source-Lizenzen“ in Einstellungen → Hilfe/Rechtliches (beide Plattformen), `TypographyPreview` (Light/Dark × 1.0/2.0).
- [x] Guard `scripts/check_graffiti_typography.mjs` (Floors, Zeilenhöhe, Mapping, Zwei-Font-Budget pro Datei, Inter-Default).
- [ ] DirectChat-Views (iOS) nutzen noch 28× System-Textstile: erst nach Abschluss der laufenden Chat-Session umstellen.
- [ ] Owner: Sichtprüfung im Simulator/Emulator bei 100 % und 200 % Schrift, Light und Dark.

**Nachweis:** statische Checks grün (nur `check_apple_sandbox_signed_artifact` rot), Android `assembleDebug` und
iOS-Simulator-Build erfolgreich. Keine Testsuiten, keine Geräte- oder Sichtabnahme. Zeilenhöhe 1.1–1.2 auf iOS erst ab iOS 26.

## Chats öffnen schneller und ohne Ruckler (2026-12-04)
- [x] Eigenes Chatprofil pro Konto auf dem Gerät gemerkt (iOS `DirectChatProfileCache` in UserDefaults, Android in
  SharedPreferences): Chats öffnen ohne Warten auf das `directChat`-Profil-Callable, die Serverantwort bestätigt im
  Hintergrund und ersetzt den Cache. Nur Handle, Name und Sperrstatus, nichts über andere Personen.
- [x] Antippen eines Gesprächs wird nicht mehr verschluckt, während eine Prüfung oder ein Senden läuft
  (`open()` ohne `busy`-Sperre): kein Hängenbleiben bei „Gespräch wird aktualisiert …“.
- [x] Kein Aufblitzen beim Öffnen: Ladekarte erst nach 0,6 s, Verbindungsleiste erst nach 1,5 s ohne Verbindung
  (Fehler sofort), erste Nachrichtenseite ohne Scroll-Animation (iOS); Chats-Sheet und Navigation mit deckendem Hintergrund.
- [x] iOS: Unterhaltung öffnet per Standard-Push statt Zoom (Home blitzte im Sheet durch).

**Nachweis:** statische Checks grün (nur `check_apple_sandbox_signed_artifact` rot), Android `assembleDebug` und
iOS-Release-Build erfolgreich, auf dem iPhone installiert. Owner-Abnahme am iPhone: Aufblitzen beim Öffnen des Chats
mit Dari behoben. Android nur kompiliert (Abnahme im Emulator durch den Owner). Keine Testsuiten.

## Songwriting-Co-Writer auf Home und ruhiger KI-Wechsel (2026-12-04, lokal, nicht committet)

**Co-Writer-Karte (iOS + Android):**
- [x] Eigene Hero-Karte unter der Kapitel-Leiste (schwarz, Kapitel-Plakat-Stil, Höhe 236, Ecke 22): „KI · SONGWRITING“, „Co-Writer“, Sinnzeile „Du schreibst den Song. Die KI liefert Reime, Hooks und ehrliches Feedback.“, zwei Beispielzeilen mit hervorgehobenem Reimwort.
- [x] Zustand aus `allowsAIAccess` (`CoWriterHomeEntry`): KI aus/pausiert/nur Team → ausgeblendet; Gast → Anmeldung; Einwilligung fehlt → KI-Seite mit Freischaltung; sonst direkt in den Co-Writer.

**Anleitung:**
- [x] Kurzanleitung beim ersten Öffnen (drei Schritte, „Mit Beispiel starten“ mit Reimen auf „Nacht“, „Verstanden“), über das ?-Symbol erneut erreichbar. Nur lokal gespeichert (iOS `@AppStorage`, Android `CoWriterGuidePreferences`).

**Übergang in die KI:**
- [x] Ein gemeinsamer Tab-Weg (iOS `selectTab`/`openAITools`, Android `pendingCoWriterOpen`); die Reel-Leiste gleitet in der KI weg statt zu springen; kein doppelter Seitenschub mehr (iOS); Android reserviert den Leistenplatz pro Ziel, Home springt nicht mehr um die Leistenhöhe. Co-Writer öffnet 320 ms nach dem Wechsel (bei „Bewegung reduzieren“ sofort).

**Nachweis:**
- Statische Checks: alle `check_*.mjs` grün, nur `check_apple_sandbox_signed_artifact` rot (Ausgangsstand).
- Kompilierung: iOS-Simulator-Debug BUILD SUCCEEDED, Android `assembleDebug` erfolgreich.
- Sichtprüfung iOS (Simulator, Gast): Karte rendert, Tipp öffnet die Anmeldung, Home → KI → zurück mit richtigen Endzuständen; Bewegung nicht beurteilt.
- Sichtprüfung Android (Emulator, Gast): Karte rendert sauber, Tipp öffnet „Willkommen bei Skydown“ (Anmeldung). Wechsel Home → KI per Aufnahme geprüft: Home bleibt beim Überblenden an Ort und Stelle, die Leiste blendet aus. Rückweg per Pfeil: Home mit erhaltener Scrollposition und Leiste; die Bewegung selbst ist aus der Aufnahme nicht beurteilbar.

**Offen:**
- [x] Owner-Abnahme iPhone (04.12., Release-Build `4f6d621e`, angemeldet): Karte → KI → Co-Writer und Anleitung funktionieren.
- [ ] Angemeldeter Weg auf Android (nur Emulator, dort niemand angemeldet).
- [x] Owner-Entscheidung (04.12.): Die KI bleibt ein Vollbild-Tab ohne Reel-Leiste, zurück über den Pfeil. Weder sichtbare Leiste in der KI noch KI als Ebene über Home.

## KI-Credits (2026-12-04, committet `deafeedd` und gepusht, nicht deployed)

Plan und Marktvergleich: [ki-credits-modelle-cowriter-plan-2026-12-04.md](ki-credits-modelle-cowriter-plan-2026-12-04.md).

- [x] Server: `functions/src/ai/credits.js` (reine Regeln) in `authorizeAiUsage` eingebunden. Chatfragen 0 Credits mit Fair Use (100/300/600 pro Tag), Co-Writer 5/10, Agent 5/10, Bild 10. Gratis 50/Tag, Creator 1.500/Monat, Studio 4.000/Monat; Monatstopf nur serverseitig unter `users/{uid}/aiCredits/{monat}`. Owner und Crew (admin → `internal_team`) unbegrenzt. Abschaltbar per `adminConfig/aiRuntime.creditsEnabled = false`.
- [x] FAQ-Fakten der KI nennen Credits statt Anfragen je Art.
- [x] iOS + Android: Anzeige „x von y Credits heute / diesen Monat“, „Unbegrenzt“ für Owner/Crew; Co-Writer zeigt „Kostet 5/10 Credits“ (spiegelt den Serverpreis).
- [x] Statische Checks grün (neu `check_ai_credits.mjs`; nur `check_apple_sandbox_signed_artifact` rot). Kompilierung: Android `assembleDebug`, iOS-Simulator-Debug BUILD SUCCEEDED. `node --check functions/index.js` ok.
- [x] Deploy der Functions durch den Owner (04.12.2026, zusammen mit der KI-Seitenleiste).
- [ ] Sichtprüfung angemeldet (Anzeige, Co-Writer-Kosten, Grenze erreicht). Keine Sichtprüfung bisher: im Simulator/Emulator ist niemand angemeldet.
- [ ] Bestehende Tagesnutzung: Am Umstellungstag zählen bereits verbrauchte Anfragen nicht als Credits (Topf startet leer).

## KI-Seitenleiste: Projekte und eigene Assistenten (2026-12-04, committet `7f056bc5` und gepusht, deployed)

Owner-Auftrag: Seitenleiste wie bei ChatGPT/Claude/Gemini, damit Nutzer mehr machen können (Projekte, „eigener GPT“).
Owner-Entscheidungen: alles in einem Schritt; Name „Eigene Assistenten“; Grenzen Projekte 3/10/50 und Assistenten
1/5/20 (Gratis/Creator/Studio), Owner und Crew unbegrenzt.

- [x] Server: reine Regeln `functions/src/ai/workspace.js`, Speicher `workspace-store.js`, Logik `workspace-handler.js`;
  Callable `manageAiWorkspace` (Liste, Projekt/Assistent sichern und löschen, Chat einem Projekt zuordnen). Daten nur
  serverseitig unter `users/{uid}/aiProjects`, `aiAssistants`, `aiWorkspace/assignments` (keine Firestore-Regel,
  Standard verweigert). Anlegen zählt in einer Transaktion gegen die Tarifgrenze; Löschen behält die Chats.
- [x] `generateAiText` nimmt optional `sessionId`, `projectId`, `assistantId`, liest die Anweisungen selbst aus dem
  eigenen Konto (höchstens 6.000 Zeichen Kontext) und merkt sich die Zuordnung des Chats. Chatten bleibt credit-frei.
- [x] iOS: Seitenleiste (Symbol links in der Kopfzeile, Schublade, Wischen/Antippen daneben schließt) mit Neuer Chat,
  Suche, Co-Writer, Projekten (Antippen filtert, Gedrückthalten: neuer Chat, Bearbeiten, Löschen), eigenen Assistenten
  (Antippen startet Chat), Chatliste (Gedrückthalten: in Projekt verschieben, löschen); Editoren mit Symbol,
  Anweisungen (max. 4.000 Zeichen) und bis zu vier Startfragen; Startfragen über leerem Chat.
- [x] Android: gleiche Seitenleiste, Editor als Blatt, Zurück-Taste schließt die Leiste.
- [x] Texte de/en (iOS `Localizable.strings`, Android `strings.xml`); andere Sprachen zeigen bis zur Übersetzung den Rückfall.
- [x] Statische Checks: neu `check_ai_workspace.mjs`. Kompilierung: iOS-Simulator-Debug BUILD SUCCEEDED, Android
  `assembleDebug` erfolgreich, `node --check functions/index.js` ok.
- [x] Deploy durch den Owner am 04.12.2026: `manageAiWorkspace` (neu), `generateAiText`, `songwritingCoWriter`,
  `generateAiVisual`, `skydownAgent`, `authorizeAiUsage` – alle erfolgreich. Firestore-Regeln unverändert.
- [x] Release-Build auf dem iPhone des Owners installiert und gestartet (04.12.2026).
- [x] Owner-Rückmeldung auf dem iPhone: „find ich gut“ (04.12.2026). Einzelne Prüfpunkte (Grenze erreicht, Anweisungen in der Antwort) nicht gesondert bestätigt.
- [ ] Sichtprüfung angemeldet auf iPhone und Android (Schublade, Editoren, Grenze erreicht, Anweisungen wirken in der Antwort).
- [ ] Offen: Rand-Wischen zum Öffnen (bewusst weggelassen, um die Reel-Tab-Gesten nicht zu stören), Übersetzung in
  weitere Sprachen, Assistenten mit Crew teilen.

## Co-Writer-Bibliothek „Dein Gedächtnis“ (2026-12-04, committet `73999add` und gepusht, deployed)

Plan: [ki-credits-modelle-cowriter-plan-2026-12-04.md](ki-credits-modelle-cowriter-plan-2026-12-04.md), Abschnitt 3.

- [x] Server: reine Regeln `functions/src/songwriting/cowriter-library.js` (Grenzen 25/250/1.000, Owner/Crew unbegrenzt;
  Arten Eigener Text, Idee, Notiz, Transkript, Szene; Text höchstens 4.000 Zeichen, 8 Tags), Speicher
  `cowriter-library-store.js` unter `users/{uid}/songwritingLibrary` (keine Firestore-Regel, nur Server; Anlegen zählt in
  einer Transaktion). Neue Aktionen im bestehenden Callable `songwritingCoWriter`: `library_list`, `library_save`,
  `library_delete`, `library_clear`, `save_profile`. Kosten keine Credits.
- [x] Pro Co-Writer-Anfrage höchstens 6 passende Einträge / 6.000 Zeichen aus den jüngsten 200 (Wort- und Tag-Treffer,
  Aktualität; kein zusätzlicher KI-Aufruf, ohne Treffer nichts). Antwort nennt die genutzten Einträge.
- [x] Stil-Analyse schreibt das vorhandene Profil fort (bisheriges Profil geht mit dem Hinweis „fortschreiben“ in den
  Prompt), statt es zu ersetzen.
- [x] iOS + Android: Blatt „Dein Gedächtnis“ (Profil ansehen, bearbeiten, löschen; Bibliothek suchen, anlegen,
  bearbeiten, löschen, alles löschen; Zähler „x von y“), „In meine Bibliothek“ am Ergebnis, Schalter „Passendes aus
  meiner Bibliothek nutzen“, Hinweis „Aus deiner Bibliothek: …“ am Ergebnis.
- [x] Datenschutz: `docs/legal/privacy.md` Abschnitt 5 nennt KI-Projekte/Assistenten und die Co-Writer-Bibliothek.
- [x] Statische Checks: neu `check_cowriter_library.mjs`. Kompilierung: iOS-Simulator-Debug BUILD SUCCEEDED, Android
  `assembleDebug` erfolgreich, `node --check` ok.
- [x] Deploy durch den Owner am 04.12.2026: `songwritingCoWriter` erfolgreich. Firestore-Regeln unverändert.
- [x] Release-Build auf dem iPhone des Owners installiert und gestartet (04.12.2026).
- [ ] Sichtprüfung angemeldet (iPhone, Android): Ergebnis sichern, Eintrag anlegen, Bibliothek in Antwort genutzt,
  Profil bearbeiten, Grenze erreicht.
- [ ] Offen: Memo-Transkripte direkt speichern (Server gibt Transkripte bisher nicht an die App zurück), Einbettungen
  mit `bge-m3` für bessere Auswahl, In-App-Datenschutztexte angleichen.


## KI-Antwortqualität, Markdown und Datenschutz-Hinweis im Chat (2026-12-04, committet `f9840e6f` und gepusht, deployed)

Owner: „der Umfang und das, was die KI kann – wie gut die insgesamt wird“, plus Hinweise zu privaten Daten im Chat.

- [x] Kern-Assistent statt Caption-Bot (`functions/src/ai/text-quality.js`): Allround-Fähigkeiten, Sprache des Nutzers, Datum (Europe/Berlin), Markdown-Regeln, Datenschutz-Regeln; Owner-/Markenanweisung bleibt als Kontext.
- [x] Echte System-Nachricht an das Gateway statt Fließtext-Prompt; die internen „Bot Runtime“-Zeilen sind raus. Vertex-Fallback bekommt denselben Inhalt als Text.
- [x] Antwortlänge: Standard 4.096 Tokens (vorher ~550), ausführlich/Profi bis 8.192; Floors gelten auch bei kleineren gespeicherten Runtime-Werten. Kosten-Bremse bei kritischer Auslastung kürzt weiter auf 1.024.
- [x] Streaming darf 170 s laufen, `generateAiText` hat 180 s. Gateway-Standard bleibt 1.024 Tokens/50 s für alle anderen Aufrufer.
- [x] Default-Anweisung: kein „immer Deutsch“, kein Verweis „frag den Agent“, „Modus Allgemein“ ohne Pflicht-Varianten.
- [x] Markdown-Antworten auf iOS (`AIMarkdownText`) und Android (`AiMarkdownText`): Überschriften, Listen, Zitate, Codeblöcke mit Kopieren, nur https-Links antippbar. Nutzernachrichten bleiben reiner Text.
- [x] Datenschutz-Zeile unter dem Eingabefeld auf beiden Apps; erkennt im Gerät IBAN, Kartennummern (Luhn) und Passwörter und warnt sichtbar. Antippen öffnet „Deine Daten im KI-Chat“ (gesendet/gespeichert/nie teilen/Kontrolle/Fehler).
- [x] Statische Checks grün (`check_ai_answer_quality.mjs` neu), erwartet rot nur `check_apple_sandbox_signed_artifact`. iOS-Simulator und Android assembleDebug kompilieren.
- [x] Deploy durch den Owner am 04.12.2026: `generateAiText` erfolgreich.
- [x] Release-Build auf dem iPhone des Owners installiert (04.12.2026); Start per devicectl abgelehnt (Gerät gesperrt), App öffnet von Hand.
- [ ] Sichtprüfung angemeldet auf iPhone und Android (Simulator ist ohne Anmeldung, kein KI-Chat erreichbar).
- [x] Co-Writer auf 4.096 Tokens (05.12.2026, committet `8f2965c3` und gepusht): Zeitbudget 165 s ab Anfrage, ein Versuch bis 120 s, zweiter nur mit ≥ 30 s Rest; passt in die 180 s von Funktion und Apps.
- [x] Deploy durch den Owner am 05.12.2026: `songwritingCoWriter` erfolgreich.
- [ ] Offen: Texte nur de/en; gespeicherte Owner-Textanweisung in Firestore (falls vorhanden) ersetzt die neue Markenanweisung – der Kern-Assistent gilt trotzdem; kostenlose Anbieter im Gateway können Anfragen je nach deren Bedingungen weiterverwenden (Prüfung pro Anbieter offen).

## „Das weiß die KI über dich“ und Einsteiger-Karten (2026-12-05, lokal, nicht committet)

- [x] Neuer Eintrag in der KI-Seitenleiste (iOS `AIKnowledgeView`, Android `AiKnowledgeSheet`): Chatverlauf (Anzahl, Speicherdauer laut Tarif, „Alle Chats löschen“), Projekte, eigene Assistenten (antippen → bestehender Editor), Co-Writer-Gedächtnis (Stil-Profil, Bibliothek → „Dein Gedächtnis“), KI-Datenfreigabe mit „Was passiert mit meinen Daten?“ und „KI ausschalten“ (nicht für den Owner).
- [x] Vier Einsteiger-Karten oben: Einfach fragen, Projekte, Eigene Assistenten, Co-Writer.
- [x] Löschen und Ausschalten nur nach Bestätigung; Ausschalten auf Android an die Konto-Sitzung gebunden.
- [x] Korrektur Datenschutz-Sheet: Verlauf „je nach Tarif 1 bis 30 Tage“ statt „so lange, wie du es gewählt hast“ (die Dauer legt der Tarif fest).
- [x] Statische Checks grün (`check_ai_knowledge.mjs` neu), erwartet rot nur `check_apple_sandbox_signed_artifact`. iOS-Simulator und Android assembleDebug kompilieren. Kein Server-Deploy nötig.
- [ ] Sichtprüfung angemeldet auf iPhone und Android.
- [ ] Offen: Texte nur de/en; Einsteiger-Karten nur in dieser Ansicht, nicht beim ersten Öffnen des Chats.

## KI-Anbieter: Datennutzung geprüft (2026-12-05, lokal, nicht committet)

- [x] Bewertung je Anbieter in `docs/compliance/KI_ANBIETER_DATENNUTZUNG_2026-12-05.md` (Web-Recherche, keine Rechtsberatung, Gateway-Konfiguration nicht eingesehen).
- [x] Owner-Entscheidung 05.12.2026: Gateway und Anbieter bleiben unverändert. Folge: App und `privacy.md` sagen kein „kein Training auf deinen Eingaben“ zu; der Hinweis „keine sensiblen Daten teilen“ bleibt wichtig. Restrisiko vor öffentlichem Start mit dem Anwalt klären.

## Öffentliche Künstlerprofile im KI-Chat (05.12.2026, lokal)

- [x] Chat und FAQ erhalten bei passenden Künstlernamen ausschließlich ausgewählte öffentliche Profilfelder aus `artistPages`. Namen und Katalogaliasse werden für die Auswahl verwendet. Biografien und die vorhandenen Spotify-, YouTube- und Instagram-Links werden begrenzt übergeben. Die Abfrage ist je Functions-Instanz fünf Minuten zwischengespeichert.
- [x] Gemeinsame KI-Anweisung präzisiert gewünschte Länge, Prüfung von Terminplänen, zurückhaltenden SKYDOWN-Ton und den Umgang mit Profilfakten.
- [ ] Freigabe und Live-Abnahme durch den Owner. Weitere öffentliche App-Quellen sowie Credit-Anzeige stehen offen.

## KI-Restkontingent im Chat (lokal)

- [x] iOS und Android zeigen das vorhandene Restkontingent beim Chat-Eingabefeld. Antippen öffnet „Tarif & Nutzung“. Die Anzeige nutzt dieselben Daten und dieselbe Formatierung wie die Detailansicht.
- [ ] Angemeldete Sichtprüfung auf iOS und Android. Separate Anzeige im Co-Writer steht offen.
- [x] Statische Komponenten- und KI-Chat-Checks sowie `git diff --check` bestanden. Kompilierung: iOS Simulator Debug und Android `assembleDebug` erfolgreich.

- [x] iPhone-Sichtung nach gemeldetem Owner-Deploy: JANNO-Spotify-Link stimmt mit dem App-Katalog überein. Bei JANNO oder TANGAJOE007 fragte der Bot nach und gruppierte beide Profile. Für JANNO nannte er keinen unbestätigten TikTok-Link. Seine Formulierung zum Ergänzen des Links lässt offen, ob er den Katalog ändern kann. Die wiederkehrende 30-Sekunden-Meldung neben fertigen Antworten bleibt offen.
- [x] Lokal: Bei fehlenden oder zu korrigierenden Künstlerlinks verweist der Chat auf die konfigurierte SKYDOWN-Support-Mail und bittet um Künstlername und offiziellen Link. Der Chat bietet keinen Profileintrag an. Live-Abnahme nach Owner-Deploy offen.

## 30-Sekunden-Hinweis und Co-Writer-Credits (05.12.2026, lokal, `generateAiText` + `songwritingCoWriter` deployed)

- [x] Ursache des Hinweises „in rund 30 s erneut versuchen“ neben fertigen Antworten (statisch belegt, nicht live reproduziert): `buildGuardrailHints` in `functions/index.js` setzte auch bei freigegebenen Anfragen `retryAfterSeconds: 30` und den allgemeinen Ablehnungstext. Beide Apps zeigen den Hinweis, sobald der Wert größer als 0 ist.
- [x] Server: Freigegebene Anfragen tragen jetzt `retryAfterSeconds: 0` und keinen Ablehnungstext. Die Owner-Budgetwarnung bleibt erhalten. Wirksam erst nach Owner-Deploy der KI-Functions (u. a. `generateAiText`, `songwritingCoWriter`).
- [x] Apps (wirkt ohne Deploy): iOS `AIChatServicing`/`AgentServicing` und Android `AiUsageSnapshot` setzen beim Lesen von Erfolgsantworten die Wartezeit auf 0. Ablehnungen kommen als Fehler und behalten ihre Wartezeit.
- [x] Co-Writer zeigt Kosten und Rest in einer Zeile, z. B. „Kostet 5 Credits · 120 von 150 Credits heute“. Vor der ersten Anfrage erscheint nur der Preis. Quelle ist das schon vorhandene `usage` der Co-Writer-Antwort. Der Server liefert zusätzlich `creditPeriod`; vor dem Deploy zeigen Creator-Monatstöpfe „heute“.
- [ ] Angemeldete Sichtprüfung auf iOS und Android nach Owner-Deploy. Prüfen, dass neben fertigen Antworten kein Wartehinweis mehr steht und die Co-Writer-Zeile den Rest zeigt.
- [x] Owner-Deploy 05.12.2026 von `generateAiText` und `songwritingCoWriter` erfolgreich. Mitdeployt wurde der damalige Arbeitsstand der LiteLLM-Session (`ai-gateway-route.js`, Transport-Änderungen, Secret-Bindung `AI_GATEWAY_API_KEY`). Da `AI_GATEWAY_BASE_URL` leer ist, laufen Chat und Co-Writer live unverändert über FreeLLMAPI. Ebenfalls live ist die Mail-Korrektur für Künstlerlinks.

## LiteLLM-KI-Gateway vor FreeLLMAPI (05.12.2026, committet, live über Owner-Deploy)

- [x] Owner-Freigabe 05.12.2026: Gratis-Notfall-Anbieter nur bei Ausfall von FreeLLMAPI. FreeLLMAPI selbst bleibt unverändert. Google AI Studio steht nur deaktiviert in der Konfiguration: Die Gemini-Gratisstufe darf keine EWR-, UK- oder CH-Nutzer bedienen, und es gilt die Owner-Entscheidung vom 03.12.
- [x] `ops/ai-gateway/`: LiteLLM v1.112.2 und Postgres per Docker Compose, Secrets nur in `.env`. Aliase `skydown-chat` (FreeLLMAPI → Groq → Cloudflare) und `skydown-image` (FreeLLMAPI → Cloudflare FLUX → Pollinations). Hook `skydown_guard.py`: Login-Pflicht, 30 Chats und 5 Bilder pro Tag, 5 Anfragen pro Minute (`limits.yaml`), Admin-IDs aus `.env` ohne Limit, harte 0-$-Sperre. README auf Deutsch.
- [x] Quellcode-Fund: `max_budget: 0` schaltet das globale LiteLLM-Budget ab. Gesetzt ist deshalb `0.000001`; die eigentliche Sperre ist der Hook.
- [x] Functions: `src/security/ai-gateway-route.js`. Chat, Bild, Co-Writer-Text und Agent laufen über LiteLLM, sobald `AI_GATEWAY_BASE_URL` gesetzt ist, und senden die Firebase-UID als `user`. Es gibt deutsche Meldungen für Tageslimit (mit Reset-Zeit), Minutenlimit und „ausgelastet“. Co-Writer-Bild und -Audio bleiben auf FreeLLMAPI.
- [x] Statische Checks (`scripts/check_*.mjs` grün, außer dem erlaubten `check_apple_sandbox_signed_artifact`), `node --check`, `git diff --check`.
- [x] Deploy-Blocker behoben (final): Die Firebase-CLI analysiert den Code, bevor sie `functions/.env` lädt. Eine vom `.env` abhängige Deklaration ließ das Secret deshalb ungebunden und verursachte kurz „KI nicht verfügbar“. Jetzt wird `AI_GATEWAY_API_KEY` immer deklariert und gebunden (das Secret existiert seit 05.12.2026). Zur Laufzeit entscheidet `AI_GATEWAY_BASE_URL` über die Route, und eine leere URL schaltet zurück auf FreeLLMAPI.
- [x] Owner hat Homebrew, Colima 0.10.3, Docker 29 und Compose 5.8.1 installiert. Colima gibt den Gateway-Ordner schreibgeschützt frei und startet per `brew services`. `.env` ist angelegt, Master-Key, Salt-Key und DB-Passwort sind zufällig erzeugt. Gateway läuft (healthy).
- [x] Abnahme ohne Anbieter-Keys: `check-zero-cost.sh` meldet alle 6 Modelle mit 0 $. Minutenlimit (6. Anfrage 429 `minute_limit`), Tageslimit (429 `daily_chat_limit` mit deutscher Meldung und Reset-Zeit) und Login-Pflicht (401 ohne `user`) greifen. Kein Gateway-Key in App-, Web- oder Functions-Dateien. Ein vorübergehend eingetragenes Bezahlmodell wurde gesperrt: am App-Key durch LiteLLM (422 `budget_exceeded`), mit Master-Key durch den Hook (403 `model_not_free`). Danach wieder entfernt, Testzähler und Testschlüssel aufgeräumt.
- [x] `FREELLMAPI_API_KEY` hat der Owner selbst aus dem Firebase-Secret in `.env` übernommen. Über FreeLLMAPI laufen Chat, Streaming und Bild (`smoke-test.sh chat image`: 4 von 4 OK). Die Notfall-Gruppe Pollinations, direkt angesprochen, liefert ein Bild. `mock_testing_fallbacks` bleibt in LiteLLM gesperrt; der Fallback-Test prüft die Gruppen deshalb einzeln.
- [ ] Owner trägt `GROQ_API_KEY`, `CLOUDFLARE_API_KEY`, `CLOUDFLARE_ACCOUNT_ID` und `SKYDOWN_ADMIN_USER_IDS` ein. Danach `smoke-test.sh fallback` und ein echter Fallback-Test mit beendeter FreeLLMAPI-App.
- [x] Tailscale Funnel auf Port 10000 läuft, öffentlich nur `/v1` (Admin-UI und Key-Verwaltung bleiben lokal). Chat über die öffentliche Adresse: 200.
- [x] Key in Secret Manager `AI_GATEWAY_API_KEY`, `AI_GATEWAY_BASE_URL` setzen, Deploy von `generateAiText`, `generateAiVisual`, `songwritingCoWriter` und `skydownAgent` mit dem finalen Stand (Owner, nach Diff-Freigabe). Erledigt 05.12.2026.

## Öffentliche Shop- und Video-Inhalte im KI-Chat (05.12.2026, lokal, `generateAiText` deployed)

- [x] Neues Modul `functions/src/ai/public-catalog-context.js`. Chat und FAQ in `generateAiText` erhalten passende sichtbare Shop-Produkte (Name, Preis mit Währung, verfügbar, Kurzbeschreibung) und öffentliche Videos (Titel, Song, Künstler, Datum, geprüfter YouTube-Link).
  - Auslöser: Produkt-, Künstler- oder Songname in der Anfrage oder Shop-/Video-Begriffe. Sonst wird nichts mitgeschickt.
  - Shop-Sichtbarkeit wie in der App: sichtbar, nicht archiviert, Kategorie sichtbar, kein Shopify-Altimport.
  - Varianten, Kosten, E-Mails, Uploader und Speicherpfade werden nie gelesen. Je Instanz 5 Minuten zwischengespeichert.
- [x] Anweisung an die KI: nur diese Produkte, Preise und Links nennen; Preise ohne Versand; Verfügbarkeit und Endpreis zeigt der Shop; keine erfundenen Produkte, Rabatte oder Links.
- [x] Neuer statischer Check `scripts/check_ai_public_context.mjs` (nur ausgewählte öffentliche Felder, Cache, Sichtbarkeitsregeln, Verdrahtung).
- [x] Statische Checks grün (nur `check_apple_sandbox_signed_artifact` rot), Functions-Syntax und `git diff --check` grün. Reine Auswahlfunktionen lokal mit Beispieldaten geprüft, keine Testsuite, kein Firestore-Zugriff.
- [x] Owner-Deploy von `generateAiText` (05.12.2026). Erster Versuch blockiert durch die Abfrage nach `AI_GATEWAY_API_KEY`; die Gateway-Session legt das Secret jetzt nur bei gesetzter `AI_GATEWAY_BASE_URL` an, der Deploy lief danach ohne Abfrage durch. Damit ist auch der aktuelle Gateway-Code in `generateAiText` live (ohne URL inaktiv).
- [ ] Live-Abnahme, z. B. „Was kostet der Hoodie?“ und „Gibt es ein Video von JANNO?“. Musik-Releases (Songs ohne Video) sind noch nicht angebunden; die Quelle dafür muss erst geklärt werden.
- [x] Live geschaltet 05.12.2026: Secret `AI_GATEWAY_API_KEY` (Version 1, App-Key `skydown-functions` mit Budget 0 $) und `AI_GATEWAY_BASE_URL` gesetzt, vier Functions vom Owner deployt. Erster Deploy ohne Wirkung: Die CLI analysiert index.js vor dem Laden von `functions/.env`, deshalb griff die bedingte Secret-Bindung nicht und die KI meldete kurz „nicht erreichbar“. Behoben durch feste Bindung und zweiten Deploy.
- [x] Live-Nachweis: Eine Chat-Nachricht vom iPhone des Owners lief über das Gateway (`skydown-chat`, FreeLLMAPI, success, 0 $), mit der Firebase-UID als `user`, Tageszähler 1. Owner-UID als Admin ohne Limits in `.env` eingetragen.
- [x] Owner-Wunsch: Crew ohne Gateway-Limits per Schalter in der App. Lösung über das vorhandene Kontingentmodell (Rolle Admin + „Internal Team“, Owner = „Owner Unlimited“): `authorizeAiUsage` liefert `gatewayUnlimited`. Chat, Bild, Co-Writer und Agent senden dann `metadata.skydown_unlimited`, und der Gateway-Hook zählt nicht. Login- und 0-$-Prüfung gelten weiter. Gateway lokal geprüft (volles Tageslimit: ohne Markierung 429, mit Markierung 200, bei `false` 429). Functions-Teil am 05.12.2026 vom Owner deployt (generateAiText, generateAiVisual, songwritingCoWriter, skydownAgent: alle erfolgreich). Live-Sichtung einer Crew-Anfrage steht noch aus. Es braucht keine neue App-Version.
- [ ] Offen: Bild, Co-Writer und Agent live über das Gateway sichten. Groq- und Cloudflare-Keys für den Chat-Notfall eintragen (optional). Code committen nur nach Owner-Ja.

## Bereinigung, Code-Hygiene und Übergabe 06 (05.12.2026, committet, nicht gepusht)

- [x] Lokaler Speicher: Neu erzeugbare Build- und Cache-Ordner gelöscht (`androidApp/build`, `build/`, `shared/build`, `tools/motion/rive-home/build`, `.gradle`, `.kotlin`, Firestore-Debug-Logs, `.DS_Store`, ~0,8 GB). Testreste in den Volume-Papierkorb verschoben: `tmp/android-reveal-host`, `tmp/perf`, `tmp/premium-ui-20261204`, `tmp/litellm-functions.diff` (~3 GB). `.local-preserved-artifacts/` bleibt bis zur externen Archivierung.
- [x] Code: 22 nirgends referenzierte SwiftUI-Typen entfernt (~1.200 Zeilen). Ungenutzte Imports in `functions/index.js` (5) und `src/security/bootstrap-registered-user.js` (1) entfernt; `require("./index.js")` lädt.
- [x] `AIDictationController`: Der Start-Task fängt `self` schwach, bis die Berechtigungen erteilt sind (vorher Compilerwarnung „implicit strong capture“). Unbenutztes `try?` in `AuthServicing` markiert. iOS-Simulator-Build (`generic/platform=iOS Simulator`, ohne Signatur) danach mit 0 Fehlern und 0 Warnungen. Android nicht gebaut, weil kein Kotlin geändert wurde. Keine Testsuite, keine Sichtprüfung.
- [x] Speicherprüfung ohne Befund: iOS-Listener/Observer werden abgemeldet, NSCache begrenzt; Android-`ListenerRegistration`s werden entfernt oder sind lifecycle-gebunden; Functions-Modulcaches begrenzt.
- [x] Vorbereitete, nicht verdrahtete Module bewusst behalten und in Übergabe 06 aufgelistet (Rechnungs-PDF, Kunden-Outbox, YouTube-Sync, Store-Nettoimporte, Android-Titel-Writer).
- [x] Doppelte Android-Build-Notiz im Agenten-Gedächtnis zusammengeführt.
- [x] Übergabe 06 als neuer Einstieg (`docs/handoffs/2026-12-05-uebergabe-06.md`), README und `docs/README.md` verweisen darauf.
- [x] KI-Gateway unabhängig von der externen Platte: `ops/ai-gateway/scripts/install-runtime.sh` kopiert Compose, Config, Hooks und Scripts nach `~/.skydown/ai-gateway` (Laufzeit-`.env` wird nie überschrieben) und startet dort. Colima-Mount von `/Volumes/SkyOS-Workspace/…/ops/ai-gateway` auf `~/.skydown/ai-gateway` umgestellt (Sicherung der alten `colima.yaml` lag im Scratchpad), Colima neu gestartet (~1 Minute KI-Ausfall), beide Container aus der Kopie neu erstellt. Nachweis: Zähler und App-Key erhalten, alle 6 Modelle 0 $, Smoke-Test Chat/Streaming/401 grün, öffentlicher Funnel 401 ohne bzw. 200 mit Key, Compose-Projekt verweist nur noch auf `~/.skydown/ai-gateway`. Der Smoke-Test-Schritt „bundle“ überspringt sich außerhalb des Repos. README entsprechend aktualisiert.
- [x] Notfall-Keys: Owner hat `GROQ_API_KEY`, `CLOUDFLARE_API_KEY` und `CLOUDFLARE_ACCOUNT_ID` selbst in `~/.skydown/ai-gateway/.env` eingetragen (verdeckte Eingabe, Werte nicht angezeigt). Nachweis: Format geprüft, alle Modelle 0 $, `smoke-test.sh fallback`: Groq und Cloudflare-Chat antworten, Pollinations 429 (Anbieterdrosselung). Cloudflare FLUX direkt: Bild 200. Testzähler entfernt. Die Keys standen kurz im Chatverlauf; Neuerstellung beim Anbieter empfohlen.
- [x] Agent „nicht erreichbar“ behoben: Lieferte Manus keine Antwort (nicht freigeschaltet, Key fehlt oder Fehler), fiel `skydownAgent` auf das gesperrte bezahlte Gemini zurück und warf `unavailable`, ohne das Gateway zu erreichen. Jetzt antwortet in diesem Fall das kostenlose Gateway (`functions/index.js`, Bedingung des FreeLLMAPI-Agent-Zweigs). Statische Checks grün, `skydownAgent` vom Owner deployt. Live 05.12.2026: Agent antwortet auf dem iPhone (Gateway: success, 0 $). Ebenfalls live gesehen: Bild (`skydown-image`, success) und Co-Writer-Text über das Gateway.

## Owner-KI-Einstellungen auf das Gateway ausgerichtet (05.12.2026)

- [x] iOS `SettingsView.swift` und Android `SettingsScreen.kt` gemeinsam: oben Statuskarte „KI läuft über das Skydown-Gateway“ (`SettingsAIGatewayStatusCard` bzw. neue Datei `SettingsAiGatewayStatus.kt`). Agent-Anbieter reduziert auf „Skydown“ oder „Manus“, gespeichert als `grok` bzw. `manus` (der Server behandelt alles außer Manus als Gateway). Die Fallback-Auswahl ist ausgeblendet. Gemini- und Bildmodelle sowie der Kostenwächter liegen eingeklappt unter „Erweitert: nur ohne Gateway wirksam“. Manus-Details sind nur bei gewähltem Manus sichtbar. Antwortlängen-Felder und Google-Drive-Wissen ausgeblendet, weil der Server sie nicht liest. Gespeicherte Werte werden unverändert zurückgeschrieben.
- [x] Neue Texte DE/EN (iOS `Localizable.strings`, Android `values`/`values-de`); weitere Sprachen fallen auf den Standardtext zurück.
- [x] Nachweis: iOS-Simulator-Build ohne Fehler und Warnungen, Android `compileDebugKotlin` grün, statische Checks grün (außer dem erlaubten Apple-Check). Keine Testsuite, keine Sichtprüfung. Sichtbar erst mit einer neuen App-Version; kein Functions-Deploy nötig.

## Feste UI-Texte in die Sprachdateien übernommen (05.12.2026, lokal)

- [x] iOS: 541 fest eingebaute deutsche Texte in 88 Swift-Dateien (`Text`, `Button`, `Label`, `Toggle`, `Section`, `TextField`, `.alert`, `.navigationTitle`, `.accessibilityLabel` u. a.) laufen jetzt über `AppLocalized.text(key, fallback:)`. Texte mit Platzhaltern laufen über das neue `AppLocalized.format(key, fallback:, args…)` mit `%@`/`%1$@`. 446 neue Schlüssel in `de.lproj` und `en.lproj`; 32 Texte nutzen vorhandene Schlüssel mit gleichem deutschen Wortlaut.
- [x] Android: 321 `Text("…")`-Literale in 54 Kotlin-Dateien laufen jetzt über `stringResource(R.string.…)`. Templates werden zu `%1$s`-Formaten. 249 neue Einträge in `values` (EN) und `values-de`; 28 nutzen vorhandene Schlüssel.
- [x] Bewusst nicht umgestellt: Markennamen (SKYDOWN, NICMA, 22KYDWN, Co-Writer), Design-Vorschauen in `Utilities/Design`, Entwickler-Kennzahlen, Literale mit deutschem Text in Ausdrücken oder Pluralbastelei (z. B. „Editor/Editoren“, „Ja/Nein“-Ternaries) und durch `+` zusammengesetzte Android-Texte. Nicht erfasst: Strings in Variablen und Modellen sowie Android-Komponentenparameter wie `label = "…"`. Diese zeigen weiterhin den Code-Text.
- [x] Nachweis: iOS-Simulator-Build ohne Fehler und Warnungen, Android `compileDebugKotlin` ohne Fehler und Warnungen, `plutil -lint` und `xmllint` OK, keine doppelten Schlüssel, Shop-Boundary-Guard und `git diff --check` grün. Keine Testsuite, keine Sichtprüfung.
- [ ] Offen: ES, FR, IT, JA, NL, PL, PT und TR auffüllen (Schritt 2). Bis dahin zeigen diese Sprachen für die neuen Schlüssel den englischen Text (Android) bzw. den deutschen Fallback (iOS).

## Acht weitere Sprachen aufgefüllt (05.12.2026, lokal)

- [x] ES, FR, IT, JA, NL, PL, PT (Brasilien) und TR: Alle Schlüssel, die fehlten oder nur englisch kopiert waren, sind jetzt übersetzt, gemeinsam für iOS (`*.lproj/Localizable.strings`) und Android (`values-*/strings.xml`). Grundlage waren 3.291 eindeutige englische Texte, die maschinell übersetzt wurden (je Sprache ein KI-Helfer, informelle Anrede). Platzhalter (`%@`, `%1$@`, `%d`, `%1$s`) wurden vor der Übersetzung geschützt und automatisch auf Vollständigkeit geprüft.
- [x] Nicht übersetzt, weil verbindliche Rechtstexte ohne fachliche Prüfung nicht maschinell übersetzt werden: Android `legal_privacy_*`, `legal_tc_*`, `legal_tos_*`, `legal_subscription_*`, `legal_imprint_*` und `legal_ai_notice_*`. Sie bleiben in allen Sprachen deutsch, wie bisher (die Standarddatei `values` enthält sie ebenfalls deutsch). Ebenfalls nicht übersetzt: der iOS-Text „30 % sind ein veränderbares Planungsziel…“, der wegen des Prozentzeichens falsch zerlegt wurde, und Markennamen.
- [x] Alte kaputte Übersetzungen mit fehlenden oder verstümmelten Platzhaltern repariert (`PH_0__`, fehlendes `%d`/`%@`): JA (8 Schlüssel), ES (3), IT, FR und NL (je 1). Ein veralteter doppelter Android-Eintrag `agent_social_spotify_helper` in ES, IT, PT und TR entfernt.
- [x] Nachweis: `plutil -lint` und `xmllint` OK, je Sprache 0 fehlende Schlüssel auf Android und 1 auf iOS (der ausgelassene Planungstext), keine Platzhalter-Abweichung außer einem Fehltreffer im reinen Text („19 % de…“), keine doppelten Schlüssel. iOS-Simulator-Build ohne Fehler und Warnungen, Android `processDebugResources` und `compileDebugKotlin` ohne Fehler und Warnungen. Keine Testsuite, keine Sichtprüfung.
- [ ] Offen: Sprachprüfung durch Muttersprachler, vor allem der Kundenbildschirme. Prüfung auf abgeschnittene Labels in längeren Sprachen (DE/NL/PL). Rechtstexte bei Bedarf fachlich übersetzen lassen. App-Store-Texte (Schritt 4) und die KI-Antwortsprache (Schritt 3).

## KI antwortet in der App-Sprache (05.12.2026, lokal, Deploy offen)

- [x] Apps: iOS (`AppLocalized.languageCode` = tatsächlich angezeigte Lokalisierung) und Android (neues `util/AppLanguage.kt`; nicht unterstützte Gerätesprachen → `en` wie die Standardressourcen) senden `appLanguage` an `generateAiText` (normal und Streaming), `skydownAgent` und `songwritingCoWriter`.
- [x] Server: neues Modul `functions/src/ai/response-language.js` (reine Textregeln). Die Schemas von `generateAiText` und `skydownAgent` nehmen `appLanguage` optional an. Chat, FAQ und Agent hängen eine Sprachzeile an den Systemprompt; feste „Antworte auf Deutsch“-Vorgaben (auch gespeicherte Owner-Prompts) werden dafür nur bei abweichender App-Sprache neutralisiert. Co-Writer: Hinweise und Feedback in der App-Sprache, Songzeilen weiter in der Sprache der Eingabe bzw. des Stil-Profils. Schreibt der Nutzer erkennbar in einer anderen Sprache, folgt die KI ihm. Ohne `appLanguage` (ältere App-Versionen) bleibt alles unverändert.
- [x] Nicht umgestellt: die Ein-Zeilen-Bildbeschreibung von `generateAiVisual` (bleibt deutsch) und Server-Fehlermeldungen (deutsch).
- [x] Nachweis: `node scripts/check-syntax.mjs` OK (162 Module), `require("./index.js")` lädt, Modul-Probelauf (Sprachzeile, Normalisierung `pt-BR` → `pt`, unbekannt → unverändert, Co-Writer ohne Sprache = Originalprompt), Shop-Boundary-Guard und `git diff --check` grün, iOS-Simulator-Build und Android `compileDebugKotlin` ohne Fehler und Warnungen. Keine Testsuite.
- [x] Owner-Deploy 05.12.2026: `generateAiText`, `skydownAgent` und `songwritingCoWriter` erfolgreich aktualisiert. Release-Build mit `appLanguage` auf dem Owner-iPhone installiert. Live-Probe in einer anderen App-Sprache durch den Owner steht noch aus.

## Übergabe 07 an Codex (05.12.2026)

- [x] `docs/handoffs/2026-12-05-uebergabe-07.md` als neuer Einstieg (Regeln, Git- und Betriebsstand, Mehrsprachigkeit, offene Punkte nach Priorität, Builds). README und `docs/README.md` verweisen darauf; Übergabe 06 bleibt für den KI-Betrieb gültig.
- [x] Übersetzungs-Pipeline aus der Sitzung ins Repo übernommen: `scripts/l10n/` (`build.py`, `check.py`, `apply.py`, `common.py`, README). Arbeitsordner `tmp/l10n-work`. Platzhalter-Erkennung ohne Leerzeichen-Flag korrigiert. Probelauf von `build.py`: 357 Resttexte, absichtlich gleich oder Rechtstexte.

## Restliche feste App-Texte – Punkt 2, erster Durchgang (05.12.2026)

- [x] iOS und Android: Feste Komponentenbeschriftungen und Ansagetexte in vorhandene Sprachressourcen überführt. Die KI-Textmodi und Eingabehinweise verwenden lokalisierte Anzeigetexte bei unveränderten Modus-IDs. Editor-Zählungen verwenden die nativen Pluralregeln, und Chat-Status sowie die Zusammenfassung des KI-Composers verwenden lokalisierte Werte bzw. vollständige Formate.
- [x] 22 neue iOS- und 51 neue Android-Stringschlüssel in allen zehn Sprachen hinterlegt, zusätzlich der Editor-Plural auf beiden Plattformen. Eindeutigkeit und Platzhalter der neuen Stringschlüssel, `plutil`, `xmllint`, Shop-Grenzcheck und `git diff --check` geprüft. iOS-Simulator-Build, Android-Ressourcen und Kotlin erfolgreich kompiliert.
- [ ] Weitere feste Texte u. a. in Modell- und ViewModel-Meldungen, Produktionsrechner und KI-Beispielprompts inventarisieren und lokalisieren. App-Store-Texte, Rechtstexte und Functions-Texte gehören zu separaten Punkten der Übergabe.
- [ ] Sichtprüfung und Geräteabnahme offen. Keine Testsuite, Installation oder Bereitstellung ausgeführt.

### KI-Chat: Beispielprompts in zehn Sprachen (05.12.2026)

- [x] Alle 28 Textbeispiele des KI-Chats in sieben Modi in die Sprachdateien übernommen. Deutsch und die bisherige Reihenfolge bleiben je Plattform erhalten. Android löst die Texte erst im Composer anhand des gewählten Modus auf. Das Antippen übernimmt den angezeigten Text weiterhin als Entwurf.
- [x] 28 von 28 Schlüsseln je Plattform und Sprache eindeutig vorhanden. Sprachdateien syntaktisch gültig, Shop-Grenzcheck und `git diff --check` grün. iOS-Simulator-Build, Android-Ressourcen und Kotlin-Kompilierung erfolgreich.
- [ ] Offen: Beispieltexte des Agents und der Bild-Presets, weitere Modellmeldungen, Produktionsrechner und Sichtprüfung. Keine Testsuite, Installation oder Bereitstellung ausgeführt.

## Artist-Referenzen für Bild-KI – Vorprüfung (05.12.2026)

- [x] Lokale Sichtung auf Yotta. 15 Bildkandidaten für zehn Personen mit Auswahlstatus und Herkunft im Desktop-Ordner „SkyOS – Artist-Referenzen zur Sichtung“. Yang D. Nash ist der erste Pilot.
- [x] Die installierte FreeLLMAPI-App meldet 0.16.55. Ihre laufende OpenAPI-Spezifikation listet bei Bildgenerierung nur `model`, `n`, `prompt`, `response_format` und `size`. Die erste bestätigte Upstream-Version mit `image` im Bildrequest ist [v0.16.64](https://github.com/tashfeenahmed/freellmapi/releases/tag/v0.16.64). Der aktuell angebundene SkyOS-Pfad sendet ausschließlich Text.
- [ ] Owner-Entscheidung zum Upgrade von FreeLLMAPI und zum passenden Bildanbieter. Danach Fotoaufnahme tatsächlich nachweisen, Kostenpfad prüfen und iOS/Android gemeinsam anbinden. Kein Foto übertragen, keine App- oder Gateway-Änderung und kein Deploy.
- [x] Nach ausdrücklicher Owner-Freigabe FreeLLMAPI auf 0.16.65 aktualisiert. Installationsdatei gegen GitHub-SHA-256 und App-Signatur geprüft, 0.16.55 gesichert. FreeLLMAPI `/health` und LiteLLM `/health/liveliness` antworten lokal. Die OpenAPI des laufenden FreeLLMAPI-Dienstes weist jetzt `image` im Bildrequest aus.
- [ ] Offen nach Upgrade: authentifizierter Bildtest über einen bestätigten kostenfreien Bearbeitungspfad sowie die SkyOS-Anbindung. Die laufende SkyOS-Funktion sendet weiterhin Text. Kein Referenzfoto übertragen.
- [x] Nach Owner-Eingabe des Unified Keys liefert die lokale FreeLLMAPI-Bild-API ein Bild aus dem synthetischen Test. Visuell grünes Quadrat, blauer Kreis und weißer Hintergrund an den erwarteten Stellen. Das Ergebnis wurde neu gerendert, keine Pixelgleichheit. Der Test lief direkt gegen FreeLLMAPI, ohne SkyOS oder LiteLLM.
- [x] Nash-Fotopilot vom Owner lokal gestartet. Die direkte FreeLLMAPI-Bild-API hat aus dem gewählten Frontalfoto eine Studiofassung erzeugt, die der Owner visuell abgenommen hat. Ergebnis lokal unter „SkyOS – Artist-Referenzen zur Sichtung/NASH-REFERENZTEST-ERGEBNIS.jpg“.
- [ ] Derselbe Bildbearbeitungsweg über das SkyOS-Gateway, Kostenpfad und App-Anbindung auf iOS und Android bleiben offen.
- [x] Transportprobe mit der installierten LiteLLM-Version 1.112.2 und einer lokalen simulierten Gegenstelle: `aimage_generation` leitet `image` bei `drop_params=true` weiter. Sowohl direktes `image` als auch `extra_body.image` wurden am Testziel empfangen. Kein echtes Foto, kein externer Dienst und keine Gateway-Authentifizierung in dieser Probe.
- [ ] Der Live-Gateway-Test braucht einen Bildbearbeitungspfad ohne Text-zu-Bild-Fallback sowie einen autorisierten SkyOS-Zugang. Die bestehenden Notfallmodelle sind für Text-zu-Bild konfiguriert.

### Owner: fremde Konten löschen (05.12.2026, nicht committet)

- [x] Server: `functions/src/security/account-deletion.js` – eine Löschkette für Selbstlöschung und Owner-Löschung (Bestell-Sperre, Chats, Mitteilungen, Checkout-Anfragen, Abo-Cleanup, Daten, Auth). Neues Callable `ownerDeleteUserAccount` (nur Owner; Owner-Konto und eigenes Konto gesperrt). `deleteCurrentUserAccount` nutzt dieselbe Kette, Verhalten unverändert.
- [x] Apps: Knopf „Konto löschen“ mit Bestätigung in der Kontokarte (iOS `SettingsAdminAccountDeleteAction.swift`, Android `SettingsAdminAccountDelete.kt`), nur für Owner sichtbar. Texte in 10 Sprachen.
- [x] Statisch: Functions-Syntax und Laden ok, Shop-Boundaries ok, Strings-Lint ok.
- [x] Owner-Deploy 05.12.2026: `ownerDeleteUserAccount` neu angelegt, `deleteCurrentUserAccount` aktualisiert (us-central1, Deploy complete).
- [x] Owner hat in der App gelöscht (05.12.2026): Liste von 30+ auf 15 Konten. Löschen über die App funktioniert damit in der Praxis.
- [ ] Noch übrig von den 17 bestätigten: John Apple (`tdsf67tjvz@privaterelay…`) und Devin Quinn (`devinquinn.37405@…`). Nicht auf der Löschliste, aber ebenfalls verschwunden: Ngoc Anh ×2, Skydown, Sandra Schul. Vom Owner prüfen lassen.

### Künstlerseiten aufräumen (05.12.2026)

- [x] 12 öffentliche `artistPages` gelesen (nur lesen). Doppelt: `yang-d-nash` (alte Kopie, in der App durch Slug-Zusammenführung unsichtbar), `zweizwei-dangu61` (gleiche Spotify/Instagram wie `zweizwei-dangu`), `zweizwei-mave` (zweites Spotify-Profil „MAVE“; Code führt alles auf `zweizwei-mave040`). Owner hat Löschen dieser drei bestätigt.
- [x] Owner hat die drei Doppelten per `firebase firestore:delete` gelöscht (05.12.2026); live jetzt 9 Seiten für 9 Künstler. Im Simulator geprüft: MAVE040 und Dangu erscheinen wieder in der Künstlersuche.
- [ ] Offen: iOS hat keinen Einstieg in den Artist-Bereich der Einstellungen (`SettingsAdminWorkspaceSection.artists` wird nirgends geöffnet), daher ist das Löschen von Artist-Seiten auf iOS nicht erreichbar. Bearbeiten (Texte, Bilder, Links) geht über den Stift auf der Künstlerseite; der hat keinen Löschknopf.
- [x] Folge der Doppelten im Simulator bestätigt: Suche „Mav“ und „Dan“ im Musik-Tab findet keinen Künstler. `ArtistCatalogIdentity.key` führt Mave→mave040 und dangu61→dangu zusammen; zwei Seiten pro Schlüssel ergeben `.ambiguous`, dann blendet `orderedNames` beide aus. Löschen der Doppelten behebt das ohne Build.
- [x] Entwürfe für Slogan und Bio: 6 neue Seiten (Adnan, Dangu, J3r-ry, MAVE040, ThaDude, NICMA MUSIC), dazu die Bios von JANNO und TANGAJOE007 mit echten Umlauten. Nur Spotify-Songtitel/Features und Crew-Zugehörigkeit, nichts erfunden; offene Fragen je Künstler markiert. Grenzen 80/600 Zeichen eingehalten. Datei: `docs/content/artist-bios-entwurf-2026-12-05.md`. Nichts live geschrieben.
- [x] Entwürfe nachgeprüft (05.12.2026): ThaDude „Baddest“ fälschlich als Feature mit Yang D. Nash geführt (laut Spotify nur Chill'n Bars), korrigiert. Nicht belegte Aussagen entfernt (MAVE040 „auf fast jedem Crew-Release“, „persönliche Seite“; NICMA „Sound hinter ZweiZwei“, „NICMA Studio“; Dangu „Solo“). Texte ohne er/sie, da nicht belegt. Zeichenzahl je Künstler in der Datei.
- [x] Owner-Antworten eingearbeitet (05.12.2026): Namen wie auf Spotify; Dangu bleibt „Dangu“ (neue Spotify-Seite, nicht DANGU61); zweites Profil „MAVE“ wird nicht erwähnt; NICMA produziert; Adnan und J3r-ry sind unabhängig, nicht in der ZweiZwei-Crew; Yang D. Nash gehört zu Skydown, nicht zu ZweiZwei.
- [x] Marke geprüft (05.12.2026, Code und Live-Daten, nicht im Simulator): `zweizwei-adnan`, `zweizwei-j3r-ry` und `zweizwei-yang-d-nash` haben live `brand: "zweizwei"`. Damit steht „22“ auf der Künstlerseite: iOS in der Meta-Zeile („22 · N Songs“, `ArtistPageView.heroMetaLine`) und als Ersatz-Slogan „22 Profil“, solange kein Slogan da ist (Adnan, J3r-ry); Android in der Titelzeile und im Ersatz-Slogan (`ArtistPageScreen.kt`). Alle drei stehen außerdem in `zweizweiCanonicalArtists` (Liste im ZweiZwei-Tab).
- [x] Owner-Entscheidung 05.12.2026: Marke in Firestore bleibt, statt „22“-Text zeigt die Künstlerseite das Original-Logo der Crew. ZweiZwei-Crew (Dangu, JANNO, MAVE040, TANGAJOE007, ThaDude) → ZweiZwei-Logo, Yang D. Nash → Skydown-Logo, Adnan und J3r-ry → kein Logo (eigene Logos in Arbeit). Kein Kollaborations-Logo. Zuordnung im Code: iOS `artistAffiliationMark` (`MusicSharedComponents.swift`), Android `artistAffiliation` (`MusicArtistCatalog.kt`); Abzeichen `ArtistAffiliationBadge` in beiden `ArtistPageWorldHero`. Ersatz-Slogan „22 Profil“ und Android-Titelzeile „22 Künstlerseite“ entfernt (Nicma unverändert). Keine Live-Daten geändert.
- [x] Geprüft 05.12.2026: iOS-Simulator-Build und Android `compileDebugKotlin` ohne Fehler. Im Simulator: Yang D. Nash zeigt Skydown-Logo + „5 Songs“, Dangu ZweiZwei-Logo + „1 Songs“, Adnan nur „4 Songs“ ohne Logo und ohne „22 Profil“. Android nur kompiliert, nicht im Emulator angesehen.
- [ ] Offen (vorher schon da): „1 Songs“ statt „1 Song“ in der Meta-Zeile (iOS).
- [x] Musik-Tab-Überschrift: Standardtext von „22KYDWN / SOUND“ auf „22 / SKYDOWN SOUND“ geändert (Owner-Wunsch, zuerst „& GS“, dann so) (`MusicView.swift`, `MusicScreen.kt`). Live-Feld `appConfig/screenHeaders.musicHubEyebrow` ist leer, deshalb greift der Standardtext. Wirkt erst mit neuem Build; sofort geht es über Einstellungen → Header → „Music hub eyebrow“. Im Simulator bestätigt.
- [x] Live eingetragen 05.12.2026 (auf Owner-Wunsch „mach du das“, über den Stift im iOS-Simulator, Owner angemeldet): Slogan und Bio für Adnan, J3r-ry, ThaDude, MAVE040, NICMA MUSIC; Bio für JANNO und TANGAJOE007 (alte Bios ohne Umlaute ersetzt). Mit öffentlichem Firestore-GET gegen die Entwurfsdatei verglichen: alle 7 stimmen.
- [x] Dangu-Speicherfehler behoben (06.12.2026): `zweizwei-dangu` hatte drei alte Felder `instagram`, `instagramUrl`, `instagramURLString` (Werte gleich wie `instagramURL`). `validArtistPagePayload` erlaubt nur feste Felder (`keys().hasOnly`), der Writer speichert mit `merge: true`, daher lehnte die Regel jedes Speichern ab. Owner-Entscheidung: Code anpassen. Der Writer liest das Dokument in der Transaktion und löscht beim Speichern alle Felder außerhalb der Regel-Liste per `FieldValue.delete()` (Ziel- und NICMA-Spiegeldokument). iOS `ArtistPageMutationPayload.allowedKeys/removingLegacyFields` + `FirebaseArtistPageMutationWriter.swift`, Android gleichnamig in `ArtistPageMutationPayload.kt` + `FirebaseArtistPageMutationWriter.kt`. Die Feldliste muss mit `firestore.rules` gleich bleiben. iOS-Simulator-Build erfolgreich; Android `compileDebugKotlin` lokal nicht gelaufen (offline kein Android-Gradle-Plugin), also ungeprüft. Dangu im Simulator gespeichert, öffentlicher GET bestätigt: Kurzzeile und Bio wie Entwurf, die drei Altfelder entfernt, `instagramURL` unverändert.
- [x] Ursache Storage-403 gefunden (06.12.2026): Storage-Regeln dürfen laut Firebase-Doku höchstens zwei Firestore-Dokumente pro Prüfung lesen. `uploadsAllowed()` las seit fe138872 (15.10.2026) zusätzlich `accountCommerceLifecycle/{uid}`, mit `system/runtimeConfig` und `uploadSlots/{id}` also drei. Folge: jeder Upload nach `users/{uid}/profile|gallery|assets` abgelehnt („User does not have permission“), im Simulator reproduziert.
- [x] Owner-Entscheidung 06.12.2026: Kontostatus-Abfrage aus `storage.rules` entfernt (Regel liest nur noch `runtimeConfig` und Slot). Ersatz: `beginAccountDeletion` (`functions/src/security/account-commerce-lifecycle.js`) setzt in derselben Transaktion alle `approved`-Slots des Kontos auf `revoked`; Slot-Vergabe prüft den Kontostatus weiter. Nur Syntax-/Diff-/Boundary-Checks, keine Tests, Regeln nicht lokal kompiliert.
- [x] Owner-Deploy 06.12.2026: `deleteCurrentUserAccount` und `ownerDeleteUserAccount` aktualisiert, danach `storage.rules` kompiliert und veröffentlicht. Im Simulator hochgeladen und gespeichert: Profilbild Dangu („Dangu-MoonRocks-2“) und J3r-ry („J3RRY - Base look“). Öffentlicher GET bestätigt neue `profileImageURL` unter `users/{uid}/assets/`, Kurzzeile und Bio unverändert. Slot-Entzug bei Kontolöschung nicht funktional getestet.
- [x] Release-Build (Stand `a74065a7` plus lokale, nicht committete Änderungen an `project.pbxproj`/Scheme) auf „iPhone von Yang D. Nash“ installiert (06.12.2026); devicectl bestätigt `com.skydown.ios`, Sequenz 7456. Keine Deinstallation, kein Start, keine Funktionstests.
- [x] KI-Chat „kann keine Bilder machen“ (Gerätebefund 06.12.2026): Router erkennt freiere Bildwünsche (Bildwort plus Erstell-Verb, iOS `AIIntentRouter` und Android `AiIntentRouter` gleich); der Text-Chat verweist auf die Bild-KI, statt Bilder abzulehnen (`DEFAULT_AI_TEXT_INSTRUCTION`; ein Owner-Override in Firestore hat Vorrang). Personenbilder scheiterten immer mit „Diese Modellklasse ist in deinem Plan nicht freigeschaltet“, weil der Provider `freellmapi` in keiner Plan-Provider-Liste steht. `authorizeAiUsage` überspringt diese Liste jetzt bei serverseitigen `zeroCostRoute`-Anfragen; Kontingente und Limits gelten weiter. Statisch geprüft (node --check, diff --check, Shop-Guard), iOS-Build erfolgreich; Android offline nicht kompilierbar. Owner-Deploy `generateAiText,generateAiVisual` am 06.12.2026 erfolgreich. Offen: App-Neuinstallation, Funktionstest.
- [ ] Personenbilder mit mehreren Referenzen (Owner-Entscheidung 06.12.2026, Stufen A+B+C, kostenlos): pro Person bis zu fünf Winkel (`front` Pflicht mit Vorschaubild, `left`, `right`, `profile`, `body`) in `references.<slot>`; ältere Einträge mit nur `reference` gelten als frontal und werden beim nächsten Upload übernommen. Merkmale-Text (`traits`, max. 300 Zeichen) fließt in den Auftrag; ältere App-Versionen leeren ihn beim Speichern nicht. Mehrere Fotos werden serverseitig mit `sharp` (neue Functions-Abhängigkeit) zu einem Referenzblatt zusammengesetzt, weil der kostenlose Bearbeitungsweg nur ein Quellbild annimmt; der Prompt verbietet Raster/Collage im Ergebnis. Jedes neue oder entfernte Foto setzt die Freigabe zurück. `generateAiVisual` bekommt 512 MiB. iOS- und Android-Verwaltung mit Winkel-Zeilen und Merkmale-Feld (Texte de/en; andere Sprachen fallen zurück). Statisch geprüft (node --check, diff --check, Shop-Guard, Localization-Guard), Server-Logik per Wegwerf-Skript gegen Fake-Speicher geprüft; Android offline nicht kompilierbar. Owner-Deploy `generateAiVisual,manageAiPersonas,listAiPersonas` am 06.12.2026 erfolgreich. Offen: App-Installation, Fotos je Person hochladen und neu freigeben, Funktionstest der Bildqualität (Risiko: Modell gibt trotz Anweisung eine Collage zurück).
- [ ] Personen mit Maske freigebbar (Owner-Entscheidung 06.12.2026, MAVE040 trägt immer Maske): Bildart `wardrobe` heißt in der App jetzt „Mit Maske“ und ist mit Frontalfoto freigebbar; der Auftrag an die Bild-KI verlangt dann Maske und Outfit wie in der Referenz und verbietet, ein Gesicht zu zeigen oder zu erfinden. Personen-Vorlage ohne NICMA MUSIC, FiRa Beatz und Ray Joker (für Personenbilder nicht nötig; vorhandene Entwürfe archiviert der Owner in der App). Texte de/en angepasst; die übrigen Sprachen zeigen für diese Schlüssel noch die alte Formulierung. Statisch geprüft, Server-Logik per Wegwerf-Skript. Owner-Deploy `generateAiVisual,manageAiPersonas,listAiPersonas` am 06.12.2026 erfolgreich (aus dem noch nicht committeten Arbeitsstand). Offen: App-Installation, Funktionstest.
- [x] Personen-Referenzfotos (06.12.2026, im iOS-Simulator, Owner angemeldet): alle 10 Personen mit echtem Frontalfoto, alle „Freigegeben“. Fünf Winkel: Kazzal, JANNO, TangaJoe007, DACO27 (überall Sonnenbrille), Adnan. Vier: ThaDude und Yang (ohne „schräg rechts“), j3rry (ohne Profil). Drei: MAVE040 (Maske, gewollt), DANGU (ohne „schräg rechts“ und Profil). Quellen: eigene Kamera-Rohdaten und Videostandbilder; Kopien unter `~/Desktop/Skydown Personen-Referenzen/`, nicht in git. Spotify-Profilbilder taugen nicht (Schriftzug/Maske/Hinterkopf); Instagram braucht einen Login.
- [x] Android `compileDebugKotlin` auf dem Mac (06.12.2026, Stand `fb775748` plus Xcode-Projektdateien): BUILD SUCCESSFUL, 0 Fehler. Deckt den Dangu-Speicherfix, den KI-Bild-Router und die Personen-Winkel/Maske ab, die oben als „offline nicht kompilierbar“ vermerkt sind. Nur Kompilierung, keine Emulator- oder Funktionsabnahme.
- [x] DANGU ergänzt (06.12.2026): „schräg rechts“ und „Profil“ als Standbilder aus `22 MAIN/ZweiZwei Sampler/Moon Rocks/MoonRocks.mp4` (21,3 s und 11,0 s, aufgehellt), hochgeladen und neu freigegeben, jetzt 5/5. DACO27: alle 15 Clips unter `NASH/Raw Bewerbung/Daco` mit je 12 Standbildern geprüft, überall Sonnenbrille. Die echten ThaDude- und Nash-Fotos auf der Yotta sind dieselben, die schon hochgeladen sind.
- [x] Yang D. Nash ergänzt (06.12.2026): „schräg rechts“ aus der Park-Serie der Fotos-Mediathek (16.03.2023, ohne Ortsdaten exportiert), hochgeladen und neu freigegeben, jetzt 5/5. In der Mediathek kein ThaDude- und kein j3rry-Material. Offen bleiben ThaDude „schräg rechts“, j3rry Profil und DACO27 ohne Sonnenbrille.
- [ ] Offen: fehlende Winkel über Instagram ergänzen, sobald der Owner am Rechner ist (Login im App-Browser oder verbundenes Claude in Chrome).

### Personen-Auswahl für Bild-KI – Umsetzung (05.12.2026, nicht committet)

- [x] Server: `functions/src/ai/personas/` (Regeln, Vorlage mit 15 Entwürfen, Store mit Revisions-Prüfung, Owner-Callable `manageAiPersonas`, Auswahl `listAiPersonas`). `generateAiVisual` nimmt optional `personaId`; der Server löst das freigegebene Referenzbild auf und schickt Bild plus Szene an `skydown-image-edit`. Kein Text-zu-Bild-Fallback: fehlende Referenz, gesperrte Person oder nicht erreichbarer Bearbeitungsweg liefern klare Fehler (`persona_reference_missing`, `persona_blocked`, `persona_edit_unavailable`). Fehler vor der Quotenbuchung.
- [x] Referenzbilder privat unter `private/aiPersonaReferences/` (Storage, ohne Download-Token) und Daten in `aiPersonaReferences` (Firestore); beide Regeln explizit gesperrt. Keine Dateien oder URLs im Artist-Katalog oder in git. App-Profil, Projektcredit und Bildfreigabe getrennt; Freigabe nur mit Gesichtsfoto, ein neues Bild setzt auf Entwurf zurück.
- [x] Gateway: Alias `skydown-image-edit` (0 $, ohne Fallbacks), Guard erzwingt Bild nur auf diesem Alias und Kette der Länge 1. `scripts/allow-image-edit.sh` ergänzt den Alias am App-Key, `smoke-test.sh edit` prüft das Testquadrat.
- [x] iOS und Android: Personen-Auswahl im Bild-Composer, Namensvorschlag („Nash“ → Yang D. Nash, mehrdeutig → Rückfrage), Chip im Bild-Chat, Owner-Verwaltung in den Einstellungen. Texte in DE/EN und über `scripts/l10n`-Logik in 8 weiteren Sprachen.
- [x] Statisch geprüft: Functions-Syntax, `require(index.js)`, Shop-Grenzen, Guard `py_compile`, Shell `bash -n`, YAML, `plutil`/`xmllint`, keine doppelten Schlüssel. Kompiliert: iOS-Simulator-Build und Android `processDebugResources` + `compileDebugKotlin` ohne Fehler. Modulprobe der Handler mit In-Memory-Store bestanden. Keine Testsuite, kein Funktionstest.
- [x] Owner-Lauf 05.12.2026: Laufzeitkopie installiert, LiteLLM neu erstellt, `allow-image-edit.sh` für den Functions-Key ausgeführt. `smoke-test.sh edit` über das Gateway: Ergebnis zeigt das Quadrat grün, Kreis blau an gleicher Stelle, Hintergrund weiß, also kam die Vorlage an (kein Pixelvergleich). Ablehnungen laut Gateway-Log korrekt (`image_required`, `image_edit_route_required`); die Testauswertung las den 400-Code nicht und ist angepasst. Wiederholung: 3 OK, 0 Fehler, Ergebnisbild erneut visuell geprüft.
- [x] Owner-Deploy 05.12.2026: `manageAiPersonas` und `listAiPersonas` neu angelegt, `generateAiVisual` aktualisiert (us-central1, Deploy complete). Live in der App noch nicht aufgerufen.
- [x] Owner-Rules-Deploy 05.12.2026: `firestore.rules` und `storage.rules` kompiliert und veröffentlicht (explizite Sperre für `aiPersonaReferences` und `private/aiPersonaReferences`).
- [x] Simulator (Release-Build, Owner angemeldet) 05.12.2026: Vorlage übernommen, Nash-Gesichtsfoto (Frontal) hochgeladen, Yang D. Nash auf „Freigegeben“ (nur Owner). TENJU und MELF archiviert (gibt es laut Owner nicht) und aus `persona-seed.js` entfernt; `manageAiPersonas` am 05.12.2026 neu deployt.
- [ ] Owner: Abnahme: „Dunkles Studio, kühles Seitenlicht“ mit Yang D. Nash, Gesicht erkennbar. Die übrigen Personen bleiben Entwürfe.
- [ ] Commit und Push erst nach ausdrücklichem „Ja“.

### Direktchat: weniger kastig (06.12.2026)

- [x] iOS + Android als Paar: Bubbles derselben Person innerhalb von 3 Minuten werden gruppiert (enge Ecke zur Absenderseite). Eigene Bubbles in voller Akzentfarbe mit geprüftem Kontrast und weichem Licht; Bubbles der Gegenseite als ruhige Fläche mit Haarlinie. Uhrzeit/Häkchen nur unter der letzten Bubble der Gruppe. Tageslabel als leise Versalzeile statt Pille. Eingabe als schwebende Kapsel mit innenliegendem Senden-Knopf (36 pt sichtbar, 44 pt Tippfläche) statt Vollbreiten-Leiste.
- [x] Statisch: `check_shop_boundaries` OK, `git diff --check` OK. Android `compileDebugKotlin` erfolgreich. iOS-Simulator-Build (Release) erfolgreich; Gespräch mit Dari im Simulator visuell geprüft (Dunkelmodus).
- [ ] Owner: Abnahme auf Gerät, Hellmodus und große Schrift; Android nur kompiliert, nicht im Emulator angesehen.

### KI-Chat: offen statt kastig, Nutzungsring, „Skydown Godai“ (06.12.2026)

- [x] iOS + Android: Eigene Nachrichten als kompakte Akzent-Bubble ohne „Du“-Label. KI-Antworten offen auf dem Hintergrund mit kleinem Sparkle-Zeichen und Absendername. Kopieren/Teilen (Android zusätzlich Vollbild/Speichern bei Bildern) nur als kleine Symbole mit Tooltip beim Gedrückthalten. iOS: Kontextmenü auf der Antwort. Neue Nachrichten gleiten ein, Verlauf blendet oben/unten weich aus (iOS). Startseite unverändert (Owner: „die ist schon gut“).
- [x] Kontingent: Ring (verbleibender Anteil, Farbe nach Warnstufe) + Zahl + Prozent neben der Eingabe; großer Ring mit Prozent und verbleibender Zahl in „Tarif & Nutzung“. Kein Ring bei „unlimited“ oder unbekanntem Limit.
- [x] Titel der KI-Seite in allen Sprachen „Skydown Godai“ (`nav.title.ai`, `ai_topbar_title`; Owner-Entscheidung 06.12.2026, verworfen: „Intelligence System“, „Zenit“ wegen Fraunhofer-Marke, „Kū“ als Gesamtname). Stufen nach Tarif, aufsteigend: Gratis = Chi 地, Creator = Sui 水, Studio = Ka 火, Team = Fū 風, Owner = Kū 空 (`AIGodaiTier` / `AiGodaiTier`, nur Anzeige, keine Berechtigung). Absender im Chat zeigt die Stufe statt „Skydown Bot“; Agent bleibt „Skydown Agent“. Tab-Leiste, Profil- und Home-Kurzlabel bleiben „KI“ (Platz; Labels dürfen nicht umbrechen).
- [x] Statisch: `check_shop_boundaries` OK, `git diff --check` OK. Android `compileDebugKotlin` erfolgreich. iOS-Simulator-Build (Release) erfolgreich; KI-Verlauf und Titel im Simulator geprüft.
- [ ] Owner: Nutzungsring im Simulator nicht sichtbar, weil ohne neue Anfrage keine Nutzungsdaten vorliegen (Owner ist ausgenommen). Abnahme mit einem Gratis-Konto; Android nur kompiliert.
- [ ] Owner: Markenlage (TMview, 06.12.2026, keine Rechtsberatung): „ZENIT“ ist für Fraunhofer-Gesellschaft in Klassen 9, 35, 42 eingetragen (DPMA 3020211080882, EUIPO 018592089), dazu weitere „Zenit/Zenith“-Marken in Klasse 9. „SKYDOWN PARADISE“ ist beim DPMA eingetragen (3020220006266, Klassen 9, 14, 16, 24, 25, 35, 41; Inhaber Dritter). Vor öffentlicher Nutzung von „Skydown Zenit“ und vor einer eigenen Markenanmeldung „Skydown“ Fachanwalt fragen. Suche nach „Downlink“ lieferte nur einen Serverfehler (nicht aussagekräftig). „Godai“ am 06.12.2026 geprüft (EUIPO eSearch, DPMAregister Basisrecherche; ob dort internationale WIPO-Marken enthalten waren, ist nicht verifiziert): nur „COLLECTION GODAÏ“ (EU, Kl. 3, Kosmetik) und „CASA GODAI“ (EU, Kl. 37/43) eingetragen; 17 deutsche „Godai-Ryu“-Marken (Kampfkunst) alle „Akte vernichtet“. Keine Marke in Kl. 9/38/41/42. Elementnamen (Chi, Sui, Ka, Fū, Kū) nicht geprüft. Keine Rechtsberatung.

### Godai – Android- und Marken-Nachprüfung (06.12.2026)

- [x] Android `assembleDebug` auf `293add22` erfolgreich. APK in `Skydown_Check` und `Pixel_10` installiert, App-Aktivität gestartet. Keine Testsuite.
- [ ] Android-Sichtung offen. Beide Emulatoren blieben bei schwarzer Ausgabe mit aktivem Sperrbildschirm. Die App-Aktivität startete, der KI-Chat und sein Kontingentring waren visuell nicht erreichbar. Free-/Creator-Kontoprüfung offen.
- [x] WIPO Madrid Monitor im Modus „mark only“ geprüft. GODAI, GODAÏ und 五大 ohne Treffer in dieser Suche. Die Kurzformen der Elementnamen haben aktive Treffer, darunter Ergebnisse in den interessierenden Klassen. DPMAregister bestätigt die eingetragene Wortmarke SKYDOWN PARADISE samt Software in Klasse 9. [Nachweise und Fragen für die anwaltliche Prüfung](handoffs/2026-12-06-godai-marken-vorpruefung.md).
- [ ] Offen: Ähnlichkeit, Schutzgebiet und konkrete Waren/Dienstleistungen vertieft prüfen und anwaltlich einordnen. Kein Kontakt versendet, kein Commit, Push oder Deploy.

## Releaseprüfung und iOS-/Android-Parität (293add22)

Ziel für die gesamte App: identische sichtbare Funktionen, Rollenrechte, Bedienabläufe, Inhalte und Ergebnisse. Für native Systemdialoge gilt derselbe Funktionsumfang und dasselbe Ergebnis.

- [x] iOS Release für ein generisches Gerät erfolgreich kompiliert, ohne Signierung. Android Release-Ressourcen und Kotlin erfolgreich kompiliert. main und origin/main standen auf 293add22.
- [ ] Statische Prüfung: 100 bestanden, 13 fehlgeschlagen, 2 ausgelassen (aggregierter Doppelcheck und signiertes Apple-Artefakt). Die objektbezogenen Fehler unten jeweils gegen den aktuellen Vertrag prüfen. Signierte Store-Artefakte, Installation und funktionale Abnahme stehen aus.
- [ ] Home und Navigation: Einstieg, Kreis-Reveal, Hero, Tabs, Deep Links, Wiederaufnahme und Reduce Motion zu zweit am Gerät abnehmen. Der Design-Paritätsguard ist grün. Benachrichtigungs- und Quickstart-Guards sind rot.
- [ ] Musik, Film und Creator: identische Kataloge, Artist-/Song-Verknüpfungen, Filter, Player, Speicheraktionen und Leer-/Fehlerzustände abnehmen. Cinema-Guard meldet eine Android-Komponentengrenze.
- [ ] Direktchat und Agent: Verlauf, Ein- und Ausgabe, Tastatur, Senden, Kopieren/Teilen sowie Löschen mit gleichen Konten abnehmen. Guards für Chat-Grenzen, Navigation, Screen-Komponenten und Experience-Szenen sind rot.
- [ ] Godai: identischer Serveraufruf für Artist-Bilder vorhanden. Behoben (06.12.2026, kompiliert, nicht am Gerät abgenommen): Android zeigt die Inline-Vorschau jetzt wie iOS vollständig im Originalformat (max. 340 dp) und teilt Text plus Bild über einen FileProvider (cache/ai_share); Teilen-Titel „Skydown Godai“. Generierung mit Referenz für Nash, Bearbeitung mit Bildanhang, Verlauf nach Wiederöffnung, Fehler/Retry und Free-/Creator-Kontingent auf beiden Geräten abnehmen. Owner-Stufe auf iOS sichtbar. KI-Grenzen statisch grün, Typografie-Guard nach Inter-Korrektur der Godai-Stufenzeile in AIView grün. Ein Meldeweg für KI-Antworten auf Android ist im KI-Screen noch nachzuweisen. Vor Store-Freigabe auch Einwilligung und Drittanbieter-Offenlegung im tatsächlichen Bildfluss prüfen.
- [ ] Konto, Verwaltung und Support: Rollen, Anmeldung, Profil, Einstellungen, Kontowechsel, Löschung und Support mit normalen und Owner-Konten abnehmen. Guards für Account Experience, Catalog Account World und Support Editor Experience sind rot.
- [ ] Shop und Abos: Katalog, Warenkorb, Bezahlung, Wiederherstellung, Bestellhistorie und Owner-Aktionen durchgängig abnehmen. Shop-Grenzen statisch grün. Store Category Parity und Owner Fulfillment World sind rot.
- [ ] Geräteabnahme mit gleichwertigen Konten, identischen Daten und je derselben Sprache durchführen. In diesem Durchgang keine Testsuite, keine Installation und kein Deployment.

### Lokale Referenzbild-Bearbeitung auf Yotta

- [x] FLUX.2 Klein 4B (komprimiert) und mflux auf Yotta eingerichtet. Lokaler Offline-Einzeltest mit 512 × 512 erfolgreich: rotes Quadrat wurde grün, blauer Kreis und weißer Hintergrund blieben erkennbar. Gesamtlauf rund 46 Sekunden, MLX-Spitze 6,08 GiB, Prozess-Spitzenfußabdruck rund 11,5 GiB. Keine Messung mit DaVinci unter Last.
- [ ] Gemeinsame Godai-Anbindung: iOS und Android übergeben `personaId` an dieselbe Firebase-Funktion `generateAiVisual`. Ein lokaler authentifizierter Bilddienst und eine isolierte LiteLLM-Testkonfiguration liegen auf Yotta. Freigabe und Sichtung erst mit identischen Eingaben auf beiden Clients, einschließlich vollständiger Vorschau, Teilen und Fehlerzuständen. Keine produktive Gateway-Umstellung, kein Deployment.
- [x] Erledigt (06.12.2026, siehe unten): Der lokale Bilddienst meldete sich über den Colima-Loopback-Tunnel als bereit. Der separate LiteLLM-Testcontainer wurde beim Start mit `OOMKilled=true` beendet. Es liegt kein Bildresultat über LiteLLM oder aus einem der beiden App-Clients für diese lokale Route vor.
  Ursache des OOM: Die Colima-VM hat 2 GiB; Live-LiteLLM (~1,2 GiB) und Postgres laufen dort schon. Kein zweiter Container mehr nötig.
- [x] Lokale Route im Live-Gateway: `skydown-image-edit` hat zwei Deployments mit Quellbild, `order: 1` lokales `godai-flux-local` (ops/ai-gateway/local-image, Loopback 127.0.0.1:8765, Bearer-Token nur in der Laufzeit-.env, Erreichbarkeit aus dem Container über host.docker.internal belegt), `order: 2` FreeLLMAPI. Kein Text-zu-Bild-Fallback. `check-zero-cost.sh`: alle Modelle 0 $. LiteLLM über `install-runtime.sh` neu gestartet (healthy).
- [x] Dienst lädt das Modell bei Bedarf und entlädt es nach 10 min Leerlauf. MLX-Arbeit läuft in einem einzigen Worker-Thread (zuvor RuntimeError beim zweiten Bild aus einem neuen HTTP-Thread). Direkt gemessen: 1. Bild 43,7 s (Laden 3,6 s), 2. Bild 56,6 s, 512 × 512, Testquadrat korrekt grün.
- [x] Ausweichen geprüft: Bei nicht laufendem lokalem Dienst lieferte `smoke-test.sh edit` über FreeLLMAPI ein korrektes Bild (3 OK, 0 Fehler).
- [ ] LaunchAgent `com.skydown.godai-local` ist eingerichtet, startet aber erst nach der macOS-Freigabe für den Zugriff auf das Wechsellaufwerk Yotta (Dialog offen, nur der Owner entscheidet). Danach `smoke-test.sh edit` erneut und im Log prüfen, dass `godai-flux-local` antwortet.
- [x] Nachbesserung 06.12.2026 abends: LiteLLM 1.112 wertet `order` bei simple-shuffle nicht aus (Anfragen gingen zufällig an FreeLLMAPI). Jetzt eigene Gruppe `skydown-image-edit` (nur lokal) mit Ersatz `skydown-image-edit-freellm`; `skydown_guard.py` erlaubt in der Kette nur Gruppen mit `skydown_image_edit: true`. Functions-Key um die Ersatzgruppe ergänzt. LaunchAgent ohne Background/LowPriorityIO (sonst Lesen von Yotta gedrosselt, Dienst hing). Lokaler Timeout 55 s. Modell wird pro Auftrag geladen und danach entladen.
- [ ] iOS-Simulator (Owner, Kū): Namensvorschlag „Yang D. Nash“ erscheint, Bild wird erst nach Antippen mit Referenz erzeugt (sonst Text-zu-Bild, so gewollt). Normale Bilder kommen und werden vollständig angezeigt. Personenbild mit Referenz scheiterte in der App dreimal mit „Bildbearbeitung mit Personen ist gerade nicht erreichbar“: Der lokale Dienst brauchte bei starker Speicherauslastung des Macs (bis 21 GB Swap) 91–104 s statt ~44 s, das Functions-Budget ist 100 s. Der FreeLLMAPI-Ersatz meldete zuletzt „No image provider that can edit a source image (Cloudflare FLUX.2 or AI Horde) has a usable key“. Über das Gateway direkt (smoke-test) lief der lokale Weg in 58 s korrekt.
- [ ] Android: nicht am Gerät getestet. Emulator lief nur als Gast; die Anmeldung muss der Owner selbst vornehmen.
- [x] Mit freiem Arbeitsspeicher (Simulatoren, Emulator und Xcode beendet) lieferte der lokale Weg über das Gateway zwei Testbilder in je 31 s (Laden 0,8 s, Rechnen 29,5 s).
- [x] Ursache der langsamen App-Bilder: Die echte Personen-Referenz kam mit bis zu 1024 px an (Smoke-Test 256 px) und kostete 106,8 s. Der Dienst verkleinert die Referenz jetzt auf die Ausgabegröße (512 px): 36,9 s Rechenzeit.
- [x] iOS-Simulator (06.12.2026, Owner-Konto, freier Speicher): „Mach ein Bild von Nash in einem dunklen Studio mit blauem Seitenlicht“ mit gewähltem Vorschlag „Yang D. Nash“ lieferte ein erkennbares Personenbild über den lokalen FLUX-Weg. Kaltstart nach Dienst-Neustart: Laden 36,9 s + Rechnen 36,9 s, trotzdem erfolgreich. Android-Gegenprobe steht aus (Owner-Login im Emulator).
- [ ] Ähnlichkeit: Owner fand das erste Ergebnis „sieht gar nicht aus wie ich“. Ursache: Das Referenzblatt (bis 5 Fotos, ~2000 px) wurde ganz auf 512 px verkleinert, das Gesicht war nur noch ~50 px groß. Der lokale Dienst nimmt jetzt nur die erste Kachel (frontal, 640×800). Zweites App-Bild 22:31 (Laden 33,9 s + Rechnen 36,3 s): Owner „etwas“ ähnlicher. Danach Kopf-und-Schultern-Ausschnitt um das größte Gesicht (Apple Vision, `local-image/face_box.swift`, von start.sh nach ~/Library/Caches/skydown-godai übersetzt; ohne Xcode-Werkzeuge läuft der Dienst ohne Ausschnitt), kleine Ausschnitte auf 512 px hochskaliert. Drittes App-Bild 22:45 (Laden 37,5 s + Rechnen 38,4 s): Owner „nicht ich“. Diagnose (einmalig gespeichert, danach gelöscht): Vorlage war korrekt (Owner-Frontalfoto, Gesicht groß), Grenze ist das 4B-Modell mit nur einer Vorlage. Jetzt zerlegt der Dienst das Blatt und gibt FLUX bis zu 3 Gesichtsausschnitte (Pixelbudget wie eine 512er-Vorlage, Gesichter < 60 px und Fotos ohne Gesicht entfallen). Viertes App-Bild 23:53 („Vorlagen: 3 Gesicht(er) aus 6 Foto(s)“, Laden 36,5 s + Rechnen 42,8 s); Owner-Urteil steht aus. Lizenz-Recherche: InsightFace-basierte Gesichts-ID-Adapter (InstantID, PuLID, InfiniteYou, inswapper) sind kommerziell nicht frei; FLUX.2 Klein 4B ist Apache 2.0.
- [x] Owner-Urteil 06.12.2026 zu Yang D. Nash und DANGU (je 3 Gesichtsausschnitte): „das sind wir nicht“. Personenbilder für das Release ausgeblendet: `AIPersonaSelectionStore.isAvailable` (iOS) / `AiPersonaSelectionController.AVAILABLE` (Android) = false. Die App lädt keine Personas, zeigt weder Vorschlag noch Auswahl und sendet nie eine Referenz; Bilder ohne Person bleiben. Persona-Verwaltung in den Einstellungen, Function, Gateway und lokaler Dienst bleiben bestehen. Wiedereinschalten erst mit treffsicherer Lösung (z. B. LoRA pro Person).
- [ ] Vor dem Wiedereinschalten beheben: Die gewählte Person bleibt hängen, wenn der Entwurf eine andere Person nennt (iOS gesehen: „DANGU“ im Text, „Yang D. Nash“ blieb ausgewählt). Android-Verhalten prüfen.
- [ ] Functions vorbereitet, nicht deployt: Personenbilder warten bis 108 s auf das Gateway (`PERSONA_EDIT_TIMEOUT_MS`, Transport-Obergrenze 110 s; übrige Bilder weiter 100 s). Callable 120 s, Clients 130 s. Nach dem Owner-Deploy kann der lokale Gateway-Timeout von 55 auf 70 s steigen.
- [ ] Gesichtstreue mit echten freigegebenen Referenzen (Nash, Tangajoe007) aus beiden Apps sichten; 512 px ggf. erhöhen, solange das Bild unter dem 100-s-Transport-Timeout bleibt.
## Nächstes Update: Skydown als einzige App-Marke (15.12.2026)

- [x] Sichtbare Markenlabels in Einstieg, Studio, KI, Konto, Owner und Bestellansicht sowie Shop-Übersetzungen auf iOS und Android vereinheitlicht. Technische Kennungen, Workflow-Header, Bestandsdaten und Produktnamen bleiben unverändert.
- [x] Asset-Zuordnung geprüft: Einstieg und Home nutzen auf beiden Plattformen das bytegleiche Skydown-Logo. Der Shop-Kollektionskopf nutzt jetzt ebenfalls dieses Logo; historische Assets bleiben im Projekt.
- [ ] Logo-Darstellung, Home-Hierarchie sowie Chat-Kaltstart und Godai-Fehlerzustände auf beiden Plattformen visuell bzw. funktional abnehmen.
- [ ] App-Store-Name im nächsten bearbeitbaren Update auf Verfügbarkeit prüfen. Store-Screenshots erst aus dem abgenommenen Build erstellen; die veröffentlichte Version bleibt unverändert.

## SKYDOWN-Videopreiskatalog (Fundament 19.12.2026)

- [x] iOS, Android und Anfrage-Backend nutzen denselben öffentlichen Videokatalog: 15 Pakete mit bestehenden IDs, davon Event individuell mit Nullwert im Datenmodell und ohne bepreisten Betrag. Foto, interne Angebote und die erst nach bezahltem Pilot angebotene Creator-Serie sind nicht im neuen Katalog.
- [x] Anfragefelder und bestehender Server-Snapshot unverändert; der Backend-Vertrag akzeptiert nur den mitgelieferten aktuellen Katalogstand.
- [ ] Vor Rollout Reihenfolge und Mindestversion für beide Plattformen klären. Ältere Builds können nach dem Backendwechsel keine neue Paketanfrage mit dem alten Katalogstand senden. Bestehende Anfragen bleiben unverändert.

## App-weite Mindestversion

- [x] iOS und Android: lokaler Update-Bildschirm am jeweiligen App-Einstieg, standardmäßig inaktiv und an einen plattformspezifisch bestätigten Store-Build gebunden.
- [ ] Native Abnahme, Veröffentlichung des Builds mit Update-Bildschirm und verifizierte Store-Verfügbarkeit vor jeder Aktivierung. Siehe [Rollout und Rücknahme](release/app-minimum-build.md).

## SKYDOWN Website und App

- [x] Öffentlichen Stand und lokale Verträge verglichen, Abweichungen priorisiert. Profil und Produktionsstandard in den passenden Home-Kapiteln auf die offiziellen Quellen verlinkt; iOS-Paketansicht für große Schrift angepasst.
- [x] Paketbezogener Link lokal von der generierten Website bis zur nativen Vorauswahl verdrahtet; bestehende Web-Anker und E-Mail-Fallback bleiben erhalten.
- [ ] Native und Web-Abnahme einschließlich selektiver iOS-Host-Zuordnung, Android-Signaturverifikation und geprüfter öffentlicher Projektion für Merch/Portfolio. Domainwechsel erst nach DNS, HTTPS und Geräteabnahme. Siehe [Abweichungsmatrix](design/skydown-ecosystem-audit.md).

## Website · 19.12.2026
- [x] Lokaler Anfragebereich mit Filmreferenz, E-Mail-Entwurf und Kopieroption. Statische Verweise und Darstellung bei 320, 390 und 1440 px geprüft.
- [ ] Freigabe durch den Inhaber, Mail-App und Zwischenablage auf Zielgeräten, Domainbestätigung und Hosting separat offen.
- [x] Filmseiten mit Galerie, Hochkantvorschauen, Abschnittsmenü und App-Bereich mit eigenen Motiven. Lokale Chrome-Ansichten bei 320, 390 und 1440 px geprüft.
- [ ] Echte iPhone-Wiedergabe, YouTube nach Klick, Tastatur- und Touchablauf sowie Ladeverhalten unter Mobilfunk vor Freigabe prüfen.

### Website · Zugänglichkeit · 19.12.2026
- [x] Lokaler Stand auf main. Alle 13 HTML-Seiten mit Sprunglink, sichtbarem Fokus, Regeln für reduzierte Bewegung und Systemkontrast. Schriftvergrößerung und Umbruch nachgebessert. Produktzoom mit Pfeiltasten und benannte Paketlinks ergänzt.
- [x] Chrome-Layout bei 320 und 1440 CSS-Pixeln sowie 320 mit 200 % Grundschrift auf horizontales Seitenüberlaufen geprüft. Stichprobe der Textkontraste auf opaken, einfarbigen Flächen. Keine Aussage zu allen Videoframes oder Interaktionszuständen.
- [ ] Manuelle Abnahme mit Tastatur und VoiceOver auf Safari und iPhone. Reihenfolge und Fokus nach Dialogen, Pfeiltasten im Zoom, Schieberegler, Pausieren, Mail-Entwurf, Kopierhinweise und YouTube prüfen.
- [ ] Systemkontrast, Textabstände, 400 % Browserzoom und Text auf Film- und Verlaufsflächen am Gerät prüfen. Untertitel, Transkripte, Audiodeskription und Lichtblitze anhand der tatsächlichen Filme einzeln bewerten. PDF mit Screenreader prüfen. Keine Konformitätsfreigabe.

### Website · Produktionsportfolio
- [x] Startseite in zwei Bereiche gegliedert. Filmproduktion mit direkten Paketwegen, Arbeiten, Einblicken, Grading, Profil und Anfrage. Danach Musik, Merch und App. Alle Filme führen direkt zur Filmauswahl zurück.
- [x] Lokale Chrome-Vorschau mit vollständigen Bildressourcen am Desktop und Breitenprüfung bei 320 und 1440 Pixeln, einschließlich doppelter Grundschrift bei 320 Pixeln.
- [ ] Redaktionelle Abnahme und Bedienprüfung der neuen Wege am Gerät.

### SKYDOWN · Filmwechsel und Filmauswahl
- [x] Skyline im Kopfbereich der Portfolioseiten, animierter Pinselstrich, richtungsabhängige Filmwechsel und vier auswählbare Bildserien mit je drei Originalbildern. Ohne JavaScript bleiben sämtliche Filmverweise sichtbar.
- [x] Lokale Chrome-Ansichten bei 320, 390 und 1440 Pixeln, zusätzliche Prüfung der Seitenbreite bei doppelter Grundschrift und Vorschau mit reduzierter Bewegung. Statische Verweis- und Syntaxprüfungen.
- [ ] Auf dem Gerät schnelle Wischfolgen, Tastaturwechsel, Navigation zurück, Anfragereferenz sowie Safari mit VoiceOver vor Freigabe prüfen.

### SKYDOWN · Schrift und Bewegung
- [x] Vier individuelle Titelzeichnungen, drei davon auch auf der Startseite. Brush-Akzente in den Überschriften, gestaffelte Bewegungen der seitlichen Filmbilder, Systempräferenz für reduzierte Bewegung berücksichtigt.
- [x] Lokale Chrome-Vorschauen für Einstieg und Galerie, 320 bis 1440 Pixel. Alle 13 Seiten ohne horizontales Seitenüberlaufen bei 320 Pixeln und doppelter Grundschrift.
- [ ] Animationen, Filmwechsel und Wiedergabe in Safari auf dem iPhone abnehmen.

### SKYDOWN · Reduzierte Typografie
- [x] Überarbeitete Fassung ersetzt Titelzeichnungen und Brush-Zusätze in den Abschnittstiteln. Kleinere Filmtitel in Inter, reduzierte Bewegung und kompaktere Vorschau-Steuerung. Die SKYDOWN-Wortmarke bleibt bestehen.
- [x] Chrome-Vorschauen für Startseite, Galerie und Filmseiten. Breitenkontrolle aller 13 Seiten bei 320 und 1440 Pixeln sowie 320 Pixeln mit doppelter Grundschrift.
- [ ] Native Abnahme für Touch, Wiedergabe und VoiceOver offen.

### Website · Dezente Bewegung
- [x] Filmauswahl, Schallplatte und App-Motive bewegen sich beim ersten Eintritt in den sichtbaren Bereich. Die Großansicht blendet erst zum nächsten geladenen Bild über.
- [x] Chrome-Vorschau für den App-Bereich mit und ohne reduzierte Bewegung bei 320, 390 und 1440 Pixeln. Zweites Bild der Inlitore-Galerie bei 390 und 1440 Pixeln sichtbar.
- [ ] Mobile Safari und Wischen auf dem iPhone vor Veröffentlichung prüfen.

### Website · Recherche und Anwendung
- [x] [Referenzen und Entscheidungen je Bereich](skydown-website-referenzen.md). Inlitore in Texten, Metadaten und Social Card vereinheitlicht. Vorhandener URL-Pfad bleibt erhalten.
- [x] Vier VideoObject-Datensätze mit Laufzeiten, Profilzuordnung, E-Mail-Vorschau, getrennte Entwürfe je Paket im offenen Dokument und Vorder-/Rückseiten als Vorschaubilder.
- [ ] Bedienprüfung auf Zielgeräten, Freigabe der Texte und Medien, Domain- und Indexierungsprüfung sowie Felddaten offen.

### Website · Filme auf der Startseite
- [x] Direktstart über YouTube nach Klick, separater Weg zu Credits, Inlitore als Ausschnitt ausgewiesen. Vier verlinkte Arbeiten vor den Leistungen, ruhender Bildwechsel bei reduzierter Bewegung.
- [x] Lokale Chrome-Vorschauen für 320, 390 und 1440 Pixel sowie statische Website- und Shop-Prüfungen.
- [ ] Externe Wiedergabe, Bedienung auf echten Mobilgeräten und Abnahme offen. Keine Veröffentlichung.

### Website · Hero-Filme
- [x] Lokale Vorschauen aus den Mastern neu geschnitten. Zweifel in Full HD mit eigener Hochkantkadrierung, Inlitore und Crumble in 1080 × 1920. Poster jeweils aus dem ersten Videoframe gewonnen. Gemeinsamer Bildübergang von der Filmauswahl zur Detailseite für kompatible Browser.
- [x] Vier MP4s vollständig dekodiert, Schlussbilder gesichtet, lokale Browseransichten in 390, 768 und 1440 Pixeln geprüft. Statische JavaScript-, Website- und Shop-Prüfungen durchgeführt.
- [ ] Freigabe und Sichtung der Bewegungen auf dem Zielgerät offen.

### SKYDOWN · Leistungstransparenz
- [x] Vorproduktion, Dreh, Postproduktion und App-Entwicklung als gegliederte Listen. Bildvergleich 16:9 / 9:16. Angebotsgrenzen und Zusatzaufwand erläutert.
- [x] Drei lokale Paketdateien abgeglichen. Der Generator erhält die zugänglichen Linknamen, erzeugt 15 Pakete mit Listen und synchronisiert Preise für sechs Vergleichspositionen. Die erläuternden Kurztexte des Vergleichs bleiben redaktionell zu prüfen.
- [x] Drei IHK-Zertifikate und sieben Modulabschlüsse anhand privater Unterlagen abgeglichen. Die Unterlagen bleiben außerhalb des Webordners. Das Angebotsfundament und der Katalogauftrag liegen im Firmenmanifest auf Yotta.
- [ ] A1/A3-Original und Gültigkeit, veröffentlichte App-Stände, aktuelle Steuerbasis, Rechte sowie Live-Bedienung vor Freigabe prüfen. Kein Deployment.

### SKYDOWN · Typografie und Leistungen
- [x] Startseite und Produktion mit lokalem Barlow Condensed SemiBold für die Filmtitel, Brush für die Marke und Inter für den Lesetext. Lizenz im Webordner. Eigener Bildausschnitt aus dem lokalen 4K-Master „Zweifel“.
- [x] Die drei Produktionsphasen stehen vor den Arbeitsproben. Listen behalten ihre semantische Struktur ohne sichtbare Punkte. Preise und Umfang bleiben am vorhandenen Paketgenerator angebunden.
- [x] Lokale Chrome-Ansichten bei 320, 390, 768 und 1440 Pixeln kontrolliert. Bei 320 Pixeln und doppelter Schrift bleibt die Dokumentbreite 320 Pixel. Kamerabewegung innerhalb des beschnittenen Titelbilds. Bedienung auf realen Geräten und Veröffentlichung offen.

### SKYDOWN · Drehgenehmigungen und Rechte
- [x] Startseite, Vorproduktion und Produktionsplanung verknüpft. Zuständigkeiten und Kosten im Angebot beschrieben. Beide Anfrageentwürfe berücksichtigen optionale Angaben zu Nutzung und Freigaben.
- [x] Lokale Chrome-Vorschauen mit 320, 768 und 1440 Pixeln erstellt. Titel bei 320 Pixeln nachjustiert. Statischer Paketabgleich, JS-Syntax und lokale Referenzen geprüft.
- [ ] Umfang der Behördenkoordination vor Veröffentlichung bestätigen. Geräte- und Funktionstest sowie Veröffentlichung offen.

### SKYDOWN · Navigation, Projekte und Buchung
- [x] Kapitelsteuerung für Startseite und Filmproduktion zusammengeführt. Einstieg nach Projektart, Preisnavigation nach Dreh und Schnitt aus den bestehenden Paketdaten. Optionale Details im Paketentwurf.
- [x] Für Zweifel, Crumble und Realtalk den Rückweg zur passenden Songauswahl hinterlegt. Statischer Abgleich prüft zusätzlich die Zuordnung zwischen Filmseite und Track.
- [x] Lokale Chrome-Vorschauen für Produktionsseite, Preisbereich und Projektwahl bei 320, 768 und 1440 Pixeln. Paketabgleich und lokale Verweise geprüft.
- [ ] Interaktive Geräteprüfung, Abnahme und Veröffentlichung offen.

### SKYDOWN · Arbeiten und Artists
- [x] Eigenständige Portfolioseite mit 21 Einträgen, Suche und Artist-Auswahl. Quelle für Videoziele sind öffentlich gelistete App-Einträge, bestehende Filmseiten und redaktionell dokumentierte Posts. Keine privaten Daten oder Laufzeitabfrage des Katalogs.
- [x] Skydown x 22 mit App-Icon, Godai, Entwicklung, Qualifikationen und App Store aufgenommen. Einstieg im Hero und Abgleich der Anzahl im statischen Website-Check ergänzt.
- [x] Lokale Chrome-Vorschauen bei 320, 768 und 1440 Pixeln erstellt. Prüfung der externen Abspielbarkeit und der interaktiven Filter auf Geräten offen. Keine Veröffentlichung.

### SKYDOWN · Produktionsstandard und Fachbereiche
- [x] Eigener Standard 1.0 mit acht Prüfschritten für Film und Ton sowie sechs Bereichen der App-Entwicklung. Neben den Qualifikationen als HTML-Seite verlinkt. Die PDF-Fassung liegt intern auf Yotta außerhalb des Webordners.
- [x] iOS und Android verwenden in der Leistungsübersicht nummerierte Bildmotive aus dem eigenen Bestand. Texte auf Deutsch und Englisch konkretisiert. Swift- und Kotlin-Syntax sowie Sprachdateien statisch geprüft.
- [ ] Native Builds, Bedienung und Darstellung auf Geräten, weitere Sprachfassungen und fachliche Abnahme offen. Keine Installation oder Veröffentlichung.

### SKYDOWN · Qualifikationen in der Website
- [x] Startseite und Profil zeigen die drei IHK-Zertifikate, A1/A3, Aussteller und sieben aufklappbare Lehrmodule. Gemeinsamer Inhaltsabgleich im statischen Website-Check. PDF auf Yotta außerhalb des Webordners abgelegt.
- [x] Anfragewege für Musikvideo, Livefilm und Postproduktion sowie Preisübersicht für Werbung integriert. Chrome-Vorschauen bei 320, 768 und 1440 Pixeln, einschließlich geöffneter Modullisten.
- [ ] Interaktive Abnahme auf Geräten und Veröffentlichung offen.

### SKYDOWN · Kundenwege und Veröffentlichung
- [x] Einheitliche Navigation auf 15 Seiten, Projektfilter und filmbezogene Anfragen. Grading und individueller Schnitt vom Reel-Paket getrennt. Referenzen für Leistungsphasen, Portfolio und Studioumfeld waren Alexblitzz, Pulse Films und Lyrical Lemonade.
- [x] 954 lokale Verweise und 15 Pakete statisch geprüft. Chrome-Ansichten bei 320, 768 und 1440 Pixeln gesichtet.
- [x] Nach Freigabe ausschließlich Firebase Hosting (skydown-a6add) mit 133 Dateien veröffentlicht. Alle 15 öffentlichen HTML-Seiten, studio-nav.css und sitemap.xml stimmen bytegenau mit dem lokalen Stand überein.
- [ ] Interaktive Geräteabnahme und separate Prüfung der eigenen Domain offen.

- [x] Startseite ohne Zähler bei „Alle Arbeiten“ über Firebase Hosting veröffentlicht. Live-HTML abgeglichen und Portfolio-Link geprüft.
- [x] Öffentliche Projektanfrage mit dreisprachigem Preisrechner im Website-Quellstand, in der allgemeinen Navigation und in der Sitemap verankert. Auf Firebase Hosting veröffentlicht. [Projektanfrage](https://www.skydown.de/anfrage)
- [x] Direktversand der Website-Projektanfrage über eine separate Firebase-Funktion mit bestehendem SMTP-Zugang, Anfrage-ID und Begrenzung wiederholter Anfragen. [Betriebsdokumentation](website-architecture.md#öffentliche-projektanfrage)
- [x] Kundenbestätigung mit Anfrage-ID auf Deutsch, Englisch und Französisch nach Annahme der internen Mail. HTML- und Textfassung, Versandstatus und erneute Übermittlung mit simuliertem Mailversand geprüft.
- [x] Strukturierte Anfrage-E-Mail mit Projektart und Wunschpaket im Betreff sowie Paket, Bildformaten und Wunschtermin im Kopf sowie getrennten Abschnitten für Projekt, Kreativbriefing, Produktion und Kontakt. Browser-Vorschau und Textfassung geprüft.

### Godai · Android-/iOS-Parität
- [x] Beim Senden erscheint der neue Antwortplatzhalter auch aus einem älteren Verlaufsausschnitt. Im großen Eingabefenster wechselt die primäre Aktion während der Anfrage zu „Antwort stoppen“. Danach zeigt der Chat den Abbruch und behält bereits sichtbaren Text.
- [x] Ein weiterer Sendeversuch aus demselben geöffneten Eingabefenster bleibt nach einem Fehler in der gestarteten Unterhaltung. Die Aktion wird bei wiederholbaren Fehlern als neuer Versuch dargestellt; der Text verspricht keine Fortsetzung der alten Generierung. Kein automatischer Neuversuch durch die App.
- [x] Lokale Android-Debug-Kompilierung und unsignierter iOS-Simulator-Debug-Build erfolgreich. Siehe [Godai-Abnahme](release/godai-parity-acceptance.md).
- [x] Lokale, datensparsame Godai-Timingdiagnose für Debug auf beiden Plattformen implementiert und kompiliert. Android-Release-Recorder nachweislich ohne Logger/Timer.
- [x] Kalt-/Warm-Auswertung für lokale Debug-Logs erstellt. Median, p95 und getrennte Behandlung von Abbrüchen und fehlenden Zeitpunkten mit synthetischen Logzeilen geprüft.
- [x] Debug-Recorder beider Plattformen isoliert auf den Host kompiliert: Streaming, Komplettantwort und Abbruch liefern bei gleicher künstlicher Uhr dieselben drei Debugzeilen; keine zusätzliche Zeile nach dem Stopp.
- [x] Separate native Probe auf iOS-Simulator und Android-Emulator mit synthetischen Antworten durchlaufen. Erste Fragmente, vollständige Antworten und Abbruch protokolliert; iOS zusätzlich mit erneuter Messung im selben Prozess. Keine produktive App oder Live-Anfrage.
- [x] Godai-Backend-Messpunkte für den explizit aktivierten lokalen Functions-Emulator verdrahtet. Isolierte synthetische Probe einschließlich deaktiviertem Pfad, Ablehnung und Abbruch bestanden.
- [x] Gemeinsamer modularer Godai-Callable über Firebase-v2-HTTP auf Loopback mit simulierten Ports geprüft: getrennte Streamfragmente, identischer JSON-Abschluss und Ablehnung vor Generierung bzw. vor kostenpflichtigem Fallback.
- [ ] Bedienprüfung und signierte Release-Builds offen. Antwortzeiten mit der Debug-Diagnose erheben; Abbruch bis zum Gateway und Wiederholung anschließend prüfen.

### SKYDOWN · Nächster Storeauftritt
- [x] Neuer lokaler DE/EN-Entwurf mit gemeinsamer Bildregie für Apple und Google; Anbieterangaben sind separat zur Verifikation vorgemerkt. Siehe [Store-Releaseakte](release/skydown-next-store-refresh.md).
- [x] Read-only-Check für Feldlängen und zuordenbare Apple-/Google-Nachweise vorhanden. Erwarteter Entwurfszustand: noch nicht vollständig.
- [ ] Kandidat, verifizierte Anbieterangaben, native Screenshots und Konsolenabnahme offen. Keine Uploads oder Storeänderungen.

### SKYDOWN · Portfolio und App-Verweis
- [x] App-Store-Link ohne fest eingetragene Versionsnummer, teilbare Auswahl nach Artist und Format, strukturierte Daten und Vorschautexte für Arbeiten, Produktion und Standard lokal vorbereitet. PDF-Hinweis entfernt.
- [x] Statischer Abgleich von 15 Seiten, 11 Linkvorschauen und 15 Produktionspaketen. Deutscher App Store bei Prüfung am 20.12.2026 noch auf 1.1.0.
- [x] Startseiteneinstieg mit direkter Anfrage und Preisliste. Lokale HTTP-Vorschau und statische Website-Prüfungen erfolgreich.
- [ ] Bedienprüfung der Auswahl auf HTTPS, Freigabe und Hosting-Update offen. Eigene Domain erst nach STRATO-Freigabe umstellen.

### SKYDOWN · Filmauswahl und Kanalnavigation
- [x] Filmauswahl mit Vorschaubildern und Tastatursteuerung, sichtbaren Status für Portfolio-Filter, Projektbilder und direkte Sprünge zu den fünf Kanalprofilen lokal ergänzt.
- [x] 983 lokale Verweise, 15 Seiten und 15 Pakete statisch geprüft. Neun Kanalverweise sowie Inlitore-Credits und Live-Set-Hinweis mit der Website-Matrix abgeglichen. Chrome-Vorschauen bei 320, 390 und 1200 Pixeln gesichtet.
- [ ] Abnahme der Bedienung und Bestätigung aller externen Konten im eingeloggten Zustand offen. Hosting-Update nach Abnahme.

### SKYDOWN · Drei Hero-Entwürfe
- [x] Eine Slideshow mit Zweifel, Inlitore und Crumble. Je Projekt eine Vorschau, drei zugehörige Standbilder, Kurzbeschreibung und Filmcredits.
- [x] Editorial als lokaler Standard, Brush und Filmfenster über die Vorschau vergleichbar. Statische Website-Prüfung und Sichtung in Chrome abgeschlossen.
- [ ] Bedienabnahme auf Geräten und Veröffentlichung offen.

### SKYDOWN · Brush und Übergänge
- [x] Brush als Hero-Standard und für sichtbare Filmtitel, Karussellbeschriftungen, zentrale Startseitenabschnitte und Seiteneinstiege eingesetzt.
- [x] Standbilder im Hero blenden bei direkter Auswahl ein. Projektwechsel verwenden den vorhandenen Filmschnitt. Auswahlfeedback für Bedienelemente ohne Positionsänderung.
- [x] Mobile Ansichten auf 320 Pixel gesichtet. Umbruch für den Produktionsstandard korrigiert und statische Prüfung erfolgreich.
- [ ] Geräteabnahme und Veröffentlichung offen.

### SKYDOWN · Projekt-Cards im Hero
- [x] Pro Slide eine vollständige Projekt-Card mit Brush-Titel oben sowie Filmframe, Beschreibung, Standbildern und Film-CTA. Wechsel verschiebt die gesamte Card innerhalb des Rahmens. Projektauswahl und Vorschau-Steuerung liegen außerhalb.
- [x] Lokale Chrome-Ansichten bei 320 und 1440 Pixeln gesichtet. Statische Website-Prüfung mit 996 lokalen Verweisen erfolgreich.
- [ ] Interaktive Geräteabnahme und Hosting-Update offen.

### SKYDOWN · Ein Projekt pro Hero
- [x] Die Startseite zeigt pro Slide ein zusammenhängendes Filmbild mit Artist, Brush-Titel, Format und Wiedergabe. Die Standbildauswahl liegt auf der jeweiligen Projektseite. Projektwechsel erfolgt per Pfeilen, Tastatur oder Wischen.
- [x] Chrome-Vorschau für Zweifel bei 360 und 1280 Pixeln gesichtet. Die Bildausschnitte der zwei Hochkantprojekte wurden in separaten Desktop-Vorschauen geprüft.
- [ ] Interaktive Abnahme und Hosting-Update offen.

### SKYDOWN · Filmtitel im Hero
- [x] Großformatiger Brush-Titel mit animiertem Pinselstrich, filmbezogene Akzentfarben und an die stumme Vorschau gekoppelte Fortschrittsanzeige. Reduzierte Bewegung berücksichtigt.
- [x] Lokale Chrome-Ansichten bei 360 und 1280 Pixeln gesichtet. Navigation, 15 Produktionspakete, Skriptsyntax und 981 lokale Verweise statisch geprüft.
- [ ] Interaktive Abnahme und Hosting-Update offen.

### SKYDOWN · Filmrolle und Projektwechsel
- [x] Startseite lokal um eine drehbare Auswahl aus zwölf vorhandenen Filmstills ergänzt. Das verlinkte Raster bleibt als Alternative und ohne JavaScript erhalten.
- [x] Projektwechsel im Hero mit gemeinsamer Bild- und Textmaske. Statische Website-, Syntax- und Shop-Prüfungen sowie Desktop- und Mobilansicht in Chrome.
- [ ] Bedienung und Bewegungsqualität auf echten Geräten abnehmen. Keine Veröffentlichung in diesem Schritt.

### SKYDOWN · Startseite mit einem Filmeinstieg (ersetzt die Filmrolle)
- [x] Zweite Projektauswahl entfernt. Die Vorschau im Hero hat eine Zeitachse mit Abspielposition. Das vollständige Portfolio bleibt unter Arbeiten erreichbar.
- [x] Studio und Leistungen zusammengeführt, Grading direkt zur Anfrage verlinkt, Projektanfrage hinter Musik, Merch und App verschoben. Kapitelreihenfolge aktualisiert.
- [x] Lokale Chrome-Ansichten bei 375 und 1280 Pixeln sowie statische Prüfungen. Bedienung, Timing und reale Geräte bleiben zur Abnahme offen.

### SKYDOWN · Räumliche Filmauswahl im Archiv
- [x] Die Filmspirale ersetzt die statische Kopfleiste von Arbeiten. Zwölf Standbilder, vier Filme, Credits aus dem Verzeichnis, direkter Sprung zur Liste. Der Hero behält die einzelne Filmvorschau.
- [x] Mobile Archivverknüpfung sowie Navigation mit Fokus- und Bewegungseffekten. Statische Checks und lokale Chrome-Ansichten bei 375 und 1280 Pixeln.
- [ ] Touch, Trackpad, Tastatur, Bewegungsqualität und Filter im Betrieb abnehmen. Keine Veröffentlichung.

### SKYDOWN · Filmeinstieg und Anfrage aus einer Bildreferenz
- [x] Die Startseite zeigt einen stummen Schnitt mit 217 Bildern bei 25 fps je Format. Zweifel, Inlitore und Crumble starten an den Bildern 0, 86 und 165. Der Schnitt und die Vorschaubilder sind mit `scripts/render_studio_reel.py` aus den vorhandenen Filmvorschauen reproduzierbar.
- [x] Einzelbildwahl und Farbvorschau sind mit der Anfrage verbunden. Das Bild bleibt lokal. In den Entwurf kommen Filmtitel und Bildnummer mit Format oder die gewählte Farbreferenz. Manuelle Leistungsauswahl bleibt bei einem Referenzwechsel bestehen.
- [x] Lokaler Browsercheck mit Freigabe. Chrome hat bei beiden automatischen Durchläufen (1440 × 900 und 390 × 844) je 217 Bilder ohne verworfene Frames gemeldet. Projekt, Credits und Schnittmarken stimmten. Bedienung per Tastatur, Maus und simuliertem Touch, Spulen, Drehen, reduzierte Bewegung, verzögerter oder blockierter Videoabruf, Filter, Spirale und Anfrage bis zur E-Mail-Vorschau geprüft. Layoutkontrolle des Filmeinstiegs an 18 verschiedenen Fenstergrößen.
- [x] Website-Prüfung einschließlich Filmzuordnung und interner Verweise, statische Shop-Grenzen, Syntax und Diff-Leerraum geprüft.
- [ ] Abnahme auf realen Mobilgeräten und in Safari offen. Externe Player und Mailversand waren vom lokalen Test ausgenommen. Kein App-Build und keine Veröffentlichung.

### SKYDOWN · Filmleistungen und interaktiver Bildausschnitt
- [x] Die Startseite unterscheidet Dreh vor Ort und Bearbeitung von vorhandenem Material. Sieben Wege zu Paketen oder Anfrage. Der Interviewfilm hat im Formular seine eigene Preiszuordnung. Alle 15 Pakete mit den lokalen Datenquellen abgeglichen.
- [x] Ein Standbild aus „Zweifel“ lässt sich in 16:9 oder mit verschiebbarem 9:16-Rahmen vergleichen. Das Formular zeigt den Ausschnitt lokal. Die Nachricht beschreibt Motiv, Format und bei Hochformat die horizontale Position der Bildmitte. Der Film bleibt unverändert.
- [x] Plattformangaben und Bildausschnitte bei „Hinter der Kamera“ sowie Brush-Titel für Musik, Kollektionen und App angepasst.
- [x] Lokale Chrome-Prüfungen mit Maus, Tastatur, simuliertem Touch und reduzierter Bewegung. Bildausschnitt im Formular mit dem Quellbereich verglichen, vertikales Scrollen und alle sieben Ziele geprüft. Zehn Fensterbreiten von 320 bis 1920 Pixeln ohne horizontalen Seitenüberlauf.
- [ ] Safari und echtes Mobilgerät bleiben offen. Keine externe Nachricht und keine Veröffentlichung.

### SKYDOWN · Musik, Kollektionen und App-Motive
- [x] Zum aktiven Song wechseln Plattencover, Filmstill, Lichtfarbe und Filmziel gemeinsam. Die Auswahl startet keinen externen Player.
- [x] Die Startseite zeigt drei Kollektionen mit wechselnder Produktansicht. Im Katalog sind die 17 Designs je Kollektion von vorne und hinten vergleichbar. Die Detailansicht öffnet auf der ausgewählten Seite. Der Verkauf bleibt pausiert.
- [x] Die drehbare App-Präsentation nutzt eigene Fotomotive. Das mittlere Motiv öffnet den zugehörigen Bereich auf der Website. Es handelt sich um eine Webgestaltung, keine Abbildung der aktuellen Bedienoberfläche der App.
- [x] Lokal in Chrome mit Maus, Tastatur, simuliertem Touch und reduzierter Bewegung geprüft. Alle 34 Katalogansichten mit ihrer jeweiligen Detailansicht abgeglichen, einschließlich Bildquelle und Produktname. Katalog an neun Breiten zwischen 320 und 1920 Pixeln geprüft. Die Website-Prüfung gleicht Produkte, Bildpaare und Anzahl auf beiden Seiten ab.
- [ ] Abnahme auf einem echten iPhone und in Safari offen. Externe Dienste ausgenommen. Kein App-Build und keine Veröffentlichung.

### SKYDOWN · Filmseiten und Bildreferenz für die Anfrage
- [x] „Zweifel“, „Inlitore“, „Crumble“ und „Realtalk“ zeigen neben dem Player je vier eigene Motive. Der Bildstreifen folgt dem Filmformat. Die Auswahl ist per Tastatur, Wischen und in der Vollbildansicht bedienbar. „Nächster Film“ zeigt eine Vorschau des Folgeprojekts. „Arbeiten & Artists“ führt zur jeweiligen Archivzeile.
- [x] Die Bildanfrage übernimmt Film, Motiv, Nummer und Format in die Vorschau und den E-Mail-Entwurf. Das Foto selbst wird nicht angehängt. Bild entfernen, Projekttyp wechseln und Rückweg zum genauen Motiv sind lokal geprüft. Die statische Prüfung gleicht Reihenfolge, Dateien und Motivnamen ab.
- [x] Chrome lokal mit vier Filmen an zwölf Fenstergrößen von 320 bis 1920 Pixeln geprüft. Alle 16 Bildzuordnungen, mobile Wischgesten, schnelle Bildwechsel, reduzierte Bewegung, Rückwege und die Folge aller vier Filmseiten geprüft. Ein abgebrochener Browserübergang in früheren Testläufen trat beim Wiederholen mit getrennten Wechseln des Geräteprofils und beim Durchklicken der Seiten nicht erneut auf.
- [x] Statische Prüfung von 997 lokalen Verweisen, 15 Leistungspaketen, Shop-Grenzen, JavaScript-Syntax und Leerraum im Diff.
- [ ] Safari und echtes iPhone offen. Externe Dienste waren blockiert. Player öffnen und schließen wurde lokal geprüft, die YouTube-Wiedergabe und das öffentliche Teilen bleiben offen. Kein Versand, App-Build, Installieren oder Veröffentlichen.

### SKYDOWN · Kanäle und Hauptdomain · 20.12.2026
- [x] Die Kanäle liegen vor den Filmen auf `links.html`. Fünf über ihre bisherigen Sprungmarken erreichbare Profile mit neun Plattformlinks. Ohne JavaScript bleibt das vollständige Verzeichnis lesbar.
- [x] Lokales Chrome mit 13 Fenstergrößen von 320 bis 1920 Pixeln, fünf Profilen je Breite, Tastatur, simulierter Touchbedienung, Direktlinks, reduzierter Bewegung und Vorschaupause geprüft. 88 Prüfungen bestanden. 25 zusätzliche Prüfungen mit simulierter Teilen-Funktion und Zwischenablage. Es wurde nichts geteilt.
- [x] Direkte Weiterleitungen für `/index.html`, `/index` und die vier bisherigen Rechtsseiten-Aliasse lokal vorbereitet. 18 Aufrufe im Firebase-Hosting-Emulator einschließlich Kampagnenparametern geprüft. Die lokale Änderung ist noch nicht auf dem Server.
- [x] Gemeinsame Prüfung für Sitemap, robots.txt, Canonicals, strukturierte Daten und Social Cards. Der bestehende Host und eine getrennte Testkopie für skydown.de bestehen die statische Prüfung mit 11 Seiten in der Sitemap und 1.000 lokalen Verweisen.
- [x] Bei Firebase Hosting ist skydown.de dem bestehenden Hosting-Angebot zugeordnet und www.skydown.de als Weiterleitung auf skydown.de eingetragen. DNS-Bestand auf Yotta gesichert.
- [ ] STRATO-DNS, Eigentumsbestätigung, HTTPS und öffentliche Weiterleitung mit Pfad und Parametern prüfen. Erst nach Freigabe den Webstand und die Hauptadresse in der Website veröffentlichen. Safari und echtes iPhone offen. Kein App-Build und keine Veröffentlichung der lokalen Gestaltung.
- [x] Startseite, Profil und Kanalübersicht nennen Yang D. Nashs Betreuung des ZweiZwei-YouTube-Kanals. Interaktive Projektauswahl lokal in Chrome von 320 bis 1440 px mit Tastatur, simulierter Touch-Eingabe und reduzierter Bewegung geprüft. Ohne JavaScript bleiben vier Links sichtbar. Einmaliger Abbruch der Seitenanimation zum App-Abschnitt, Ziel beim Nachtest erreicht. Safari und echtes iPhone offen. Keine Veröffentlichung.
- [x] Lokale Navigation, Fußbereich, Touch-Bedienung, Galerie und vier Filmseiten überarbeitet. Seitenwechsel nutzen einen kurzen Einstieg im ersten Motiv ohne seitenübergreifende Snapshots. Chrome-Prüfung mit 16 Seiten bei 320, 393, 820 und 1280 px, separate Nachtests für App, Preise, Archiv und vier Bildgalerien mit Vollbild. Safari im iOS-Simulator für Hero, Menü, Profil und Direktlinks geprüft.
- [ ] Erster Profilwechsel im iOS-Simulator mit vereinzelten längeren Frame-Abständen (52 ms im letzten Durchlauf). Auf physischem iPhone mit kaltem Cache und Mobilfunk nachprüfen. Keine Veröffentlichung.
- [x] Profilgalerie auf Touch-Geräten mit nativem Scroll Snap und ruhender Vorschauleiste. Safari im Simulator, erster Wechsel in zwei abschließenden Läufen mit maximal 32 bzw. 35 ms zwischen Animationsframes, zuvor 54 ms. Keine Messung am physischen iPhone. Chrome mit Wischgeste, Rotation, Pfeiltasten und reduzierter Bewegung geprüft. Nach der visuellen Angleichung 16 Ansichten auf vier Breiten auf Überläufe und Menüposition geprüft.
- [ ] Öffentliche DNS-Abfrage liefert 217.160.0.132 für skydown.de und www. HTTPS für beide Adressen beim Nachtest fehlgeschlagen. Design lokal, kein Deployment.
- [x] Hauptadresse www.skydown.de lokal in Canonicals, Social Cards, strukturierten Daten, Sitemap und robots.txt vorbereitet. Website-Prüfung bestanden. Kein Deployment.
- [ ] Alte 301-Antworten aus dem Cache abwarten, dann skydown.de auf www.skydown.de umleiten und HTTPS inklusive Pfad und Parametern prüfen.
- [x] SKYDOWN lokal – zwölf Archivmotive und die Spirale verweisen auf das jeweilige Galeriebild. Der Website-Check vergleicht Motiv, Beschriftung und Ziel. Ungefiltertes Archiv ohne Gesamtzahl. Verlinkter Credit bei Zweifel unverändert.
- [x] Chrome lokal – 16 Ansichten auf 320, 393, 820 und 1280 px auf horizontale Überläufe und Menüposition geprüft. Bei 390 und 1280 px alle Szenenziele, schnelles Spulen, Songwechsel und Produktzoom geprüft. Bei 390 px zusätzlich Bild 85 in Anfrage übernommen und Spirale geprüft. Für MP4-Spulen lokalen Server mit HTTP-Range-Unterstützung verwenden. Kein Versand, kein Deployment, kein Test am physischen iPhone.
- [x] SKYDOWN – Einstieg „Zweifel“ mit parallelem Blaulichtmotiv, Kamerafahrt und Brush-Titel. Chrome lokal bei 320, 390 und 1200 px gesichtet. Reduzierte Bewegung und Übergabe an laufende Vorschau geprüft. Keine Veröffentlichung, kein physischer iPhone-Test.
- [x] Überarbeitung „Zweifel“ – Seitenbild entfernt, langsame Öffnung mit weichem Randlicht und ruhigerem Titel. Lokaler Chrome in Desktop- und Mobilansicht. Bei 390 px 72 Messpunkte während Scrollen und Videostart ohne Zoomumkehr. Reduzierte Bewegung geprüft. Kein Deployment.
- [x] SKYDOWN – Im Desktop-Hero weiche Übergänge an den Hochkantkanten von Inlitore und Crumble. Titel folgen den Schnitten bei Bild 86 und 165, vollständig sichtbar bei 98 und 177 sowie manueller Auswahl. In lokalem Chrome geprüft. Crumble-Ausschnitt bei 360 und 390 px mit sichtbarem Logo geprüft. Kein Deployment.
- [x] Inlitore – Yang Movies × Jojee B2B Directa im Hero, Projektbeschreibung und Metadaten angeglichen. Renee Ramond bleibt unter Gesang. Namenskonflikt zwischen Profilgalerie und Hero beseitigt. Manueller Wechsel ohne Autoplay in Chrome und Textbreite von 320 bis 1280 px geprüft. Lokal.
- [x] 20.12.2026 um 22:34 Uhr – Abgenommene Website über Firebase Hosting skydown-a6add veröffentlicht. HTTPS www.skydown.de, 54/54 Dateien im Vergleich, beide MP4-Teilabrufe HTTP 206. Keine App-, DNS- oder Datenbankänderungen.
- [x] Lokaler Designentwurf nach der Veröffentlichung – einzeilige mobile Navigation, Titelpositionen und Filmsteuerung, Bildaufteilung Leistungen, Preisnavigation und Anfrage. 16 Ansichten in 4 Breiten lokal geprüft, Hero zusätzlich bis 1920 px. Menü, Escape, Paketöffnung, Rotation und Bildübernahme in Chrome getestet. Kein Mailversand, kein Deployment, kein physischer iPhone-Test.
- [x] Lokale Website auf main – Filmvorschau in sechs ES-Module aufgeteilt, Schnittprüfung mit gemeinsamer Zeitachse, Animationen und Projektstile entkoppelt, gemeinsame statische Navigation für 15 Seiten. Anleitung docs/website-architecture.md. Statische Checks und lokale Chrome-Prüfungen mit vier Breiten, Schnittwechseln, reduzierter Bewegung und Anfrage ohne Versand bestanden. Keine Veröffentlichung und kein physischer iPhone-Test.
- [x] Lokaler Szenenübergang Archiv → Film mit nativer View Transition, ruhiger Kopfzeile und getrenntem Textwechsel. Chrome bei 390 und 1280 px getestet, zwölf Bildziele geprüft. Ohne sichtbares Ziel normaler Seitenwechsel. Kein Gerätetest oder Deployment.
- [x] Lokale App-Präsentation mit drehbaren Film-, Merch- und Musikmotiven. Chrome bei 320, 390 und 1280 px mit Touch-Emulation bzw. Maus, Pfeiltasten und Schaltflächen geprüft, bei 320 px mit reduzierter Bewegung. Keine aktuellen App-Screens bestätigt, kein physischer iPhone-Test, kein Deployment.
- [x] Startseite gestrafft. Projektgalerie und zusätzliche Anfragewege bleiben im ausführlichen Profil. Nachweise bleiben auf beiden Seiten abgeglichen. Gemeinsame Studio-Fußzeile für elf Seiten. Alle 15 Seiten lokal in Chrome bei 390 und 1280 px auf Breite, Hauptüberschrift, interne Sprungziele und doppelte Ziele im unteren Menü geprüft. Keine Veröffentlichung.
- [x] Lokaler Film-Hero mit App-Link im Handyrahmen und projektbezogenen Standbildern. Unterer Bereich mit rahmenlosen Themenkarten. Alle drei Projekte und Sprung zur App in Chrome bei 320, 390, 667 und 1280 px geprüft. Kein Gerätetest oder Deployment.
- [x] Interaktiver 9:16-Sucher im Hero über denselben Videodecoder. Chrome mit 390 px Touch-Emulation und 1150 px Maus sowie Pfeiltasten, Escape und Link zur App geprüft. Kein physischer Gerätetest oder Deployment.
- [x] Lokale Übergabe vom 9:16-Sucher zur Projektanfrage. Chrome bei 390 und 1150 px mit Touch-Emulation bzw. Maus, Pfeiltasten, Escape, Vorschautext und Entfernen der Referenz geprüft. Statische Website- und Syntaxprüfungen bestanden. Kein Versand, Gerätetest oder Deployment.
- [x] Website lokal nach sieben Funktionsbereichen geordnet, Anfrage-ViewModel und gemeinsame Adapter ergänzt, Wiedergabe und Anzeige getrennt. Statische Modulprüfung ergänzt. 15 Seiten lokal auf zwei Breiten geprüft, Projekt- und Paketentwürfe sowie Übernahme von 9:16-Ausschnitten getestet. Kein Mailversand, kein Deployment, kein App-Build.
- [x] Designsystem für alle 15 Seiten mit zentraler Schriftregistrierung, Farben, Typografie, Abständen, Bewegungen und statischen Regeln. Fünf Komponentenstyles ausgelagert. Vorher-Nachher-Vergleich ausgewählter berechneter Stile bei 390 und 1280 px. Ausschließlich die beabsichtigte Änderung an der Mindesthöhe des Filmdialogs blieb übrig. Dialoge, Anfrage und Sucher lokal in Chrome geprüft. Keine externe Wiedergabe oder Veröffentlichung.
- [x] Interaktiver Filmstreifen und Sucher mit lokaler Einzelbildvorschau. Chrome bei 390 und 1150 px mit Touch-Emulation, Maus, Tastatur, Bildwechsel, Escape und Übergabe an die Anfrage geprüft. Kein Deployment oder Gerätetest.
- [x] Gemeinsame Scrollanimationen auf 15 Seiten eingebunden. Lokale Chrome-Prüfung von Einstiegen, Kapitelmenü und reduzierter Bewegung bei 390 und 1150 px sowie Seitenprüfung bei 390 und 1280 px. Kein Gerätetest oder Deployment.
- [x] Geräteansicht für Film, Merch und Musik sowie einzeln aufklappbare Filmleistungen und App-Details lokal bei 390 und 1150 px in Chrome geprüft. Keine Veröffentlichung.
- [x] SKYDOWN-Themenwechsel mit eigener Bildwelt, Text und Licht. Technische Details auf Wunsch und über Direktlinks. Schnelle Themenwechsel, Aufklappen und Direktaufruf lokal bei 390 und 1150 px in Chrome geprüft. Kein Deployment.
- [x] Startseite mit acht Themen statt langer Abschnittsfolge. Lokal in Chrome bei 390 und 1150 px Themenwechsel, Verlauf, Eingabeerhalt und Bildübernahme geprüft. Zusätzlich Direktlinks, Tastatur und App-Querverweise bei 390 px geprüft. Kein Deployment.
- [x] Kapitellicht und Themenanimationen sowie mobiler Backstage-Filmstreifen lokal geprüft. Chrome mit fünf Breiten von 360 bis 1150 px, Touch-Wischgeste bei 390 px, reduzierte Bewegung, Direktlinks und Übergabe an die Anfrage. Kein Test am physischen Gerät, kein Deployment.
- [x] SKYDOWN-App-Name, Store-Link, Icon und Vorlagen auf 15 Seiten lokal abgeglichen. Navigation, 15 Pakete, Linkvertrag und Website-Prüfungen bestanden. Chrome bei 390 und 1280 px. Offene native Textstellen in docs/website-app-abgleich.md. Kein App-Build oder Deployment.

### SKYDOWN · Android-Beta und native Parität · 21.12.2026

- [x] Website live: eigener Android-Beta-Einstieg mit Google-Gruppe zuerst, dann offiziellem Play-Testlink für dasselbe Konto. Desktop und Android-Ansicht geprüft. Keine APK, keine Änderung der Play-Freigaben.
- [x] Lokale Android-Paketansicht an iOS angeglichen: feste Navigation, Rückkehr zum konkreten Paket auch nach Linkeinstieg, Prüfung an der Zusammenfassung, ruhige Preiskarten und eindeutige TalkBack-Aktionen. Daten und Server unverändert. Details: [Plattformabgleich](skydown-platform-sync.md#android-an-ios-angleichen-leistungspakete).
- [ ] Auf Geräten Paketlink, Rückkehr, Entwurf, große Schrift und Navigation abnehmen. Keine Installation oder Store-Freigabe aus diesem Arbeitsschritt; vollständige App-Parität nicht bestätigt.
- [x] Android-Bestellhinweise öffnen die Bestellansicht innerhalb des Benachrichtigungsverlaufs. Rückweg ohne Verlust von Verlauf und Filter; Öffnen und als gelesen markieren bleiben getrennt. Bestehende Kontoprüfungen und normaler Bestelleinstieg unverändert.
- [ ] Auf Geräten Filter, Position, System-Zurück, TalkBack und Kontowechsel im Benachrichtigungsablauf abnehmen.
- [x] SKYDOWN als Einzelunternehmen mit bestätigtem Inhabernamen und Geschäftskontakten in der lokalen Website vereinheitlicht. Verweise auf iOS und geschlossenen Android-Test, Impressum, Profil und strukturierte Daten geprüft. 15 Seiten lokal in Chrome bei 390 und 1280 px auf Überbreite, interne Sprünge, Hauptüberschriften und doppelte Fußlinks geprüft. Katalog und Redaktion auf Yotta aktualisiert. Keine Live-Veröffentlichung, keine Änderung an App oder WhatsApp.
