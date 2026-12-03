# Plan: Hero-Momente für jede Aktion (SKYDOWN Deep, ab 03.12.2026)

Ziel: Jede Aktion, die Inhalt öffnet oder bestätigt, bekommt einen eigenen, klaren Moment. Ein Vorschaubild
wächst ins Vollbild und kehrt beim Schließen an seinen Platz zurück. Ein Song wird zur Bühne, ein Produkt zur
Detailseite, eine Bestätigung wird spürbar. Clean, schnell und stabil, auf iOS und Android gleich.

Ausgangslage (Code-Inventur 03.12.): 0 Zoom-/Shared-Element-Übergänge. 8 Vollbild-Viewer, 48 Sheets (iOS),
130 Dialoge/Bottom-Sheets (Android). Alles öffnet mit der Standard-Systemanimation.
Technik: iOS 18 `matchedTransitionSource` + `navigationTransition(.zoom)`; Android Compose (BOM 2026.02)
`SharedTransitionLayout` / `sharedElement`.

## Regeln für jede Phase
- iOS und Android in derselben Phase, gleiche Werte (Tokens), gleiche Reihenfolge.
- Leistungsbudget: kein Hauptthread-Hänger > 250 ms (Time Profiler auf dem Gerät), keine animierte Unschärfe,
  keine Dauerschleifen, Bilder in Vorschaugröße wiederverwenden statt neu zu laden.
- Bei „Bewegung reduzieren“: kurzes Überblenden statt Zoom; alle Aktionen bleiben sofort bedienbar.
- Schließen per Wischen nach unten: das Bild folgt dem Finger und schrumpft an seinen Platz zurück.
- Pro Phase: Release-Build auf „iPhone von Yang D. Nash“, statische Checks ohne neue Rotwerte, Android-Kompilierung,
  Eintrag in `docs/modernization-execution-checklist.md`, Abnahme durch den Owner, erst dann die nächste Phase.
- Kein Commit, kein Push, kein Deploy ohne Auftrag.

## Querschnitt: Lebendig-Schicht (Owner 03.12.: „jeder screen usw alles muss topnotch werden interaktiv lebendig“)
- Jeder Screen bekommt Leben über gemeinsame Bausteine statt Einzelfälle, damit iOS und Android gleich bleiben.
- Stufe 1 (erledigt 03.12.): Scroll-Settle auf allen gemeinsamen Karten (`SkydownLiveScroll`): Karten klingen am Rand
  sanft aus (−4 % Größe, −35 % Deckkraft) und steigen beim Eintreten 10 pt auf. Nur Zeichenebene, Reduce Motion aus.
- Weitere Stufen je Phase: Parallax auf Hero-Bildern, Zahlen-/Symbol-Übergänge, Druck-Feedback auf allen Zeilen,
  Pull-Gesten. Gleiche Regeln: keine Dauerschleifen, keine animierte Unschärfe, kein Hänger > 250 ms.

## Phase 0: Fundament
- Gemeinsames Hero-System: iOS `SkydownHeroTransition` (Namespace, Quell-/Ziel-Helfer, Wisch-zum-Schließen),
  Android `SkydownHeroScope` (SharedTransitionLayout um die App-Navigation).
- Bewegungs-Tokens: Öffnen ~0,38 s Feder, Schließen ~0,30 s, Haptik beim Öffnen (leicht) und Andocken (weich).
- Statischer Check `check_hero_moments.mjs`: gepaarte Tokens, Reduce-Motion-Weg, keine Schleifen/Unschärfe.
- Nebenbei: Eckenradien auf 3 Werte (Karte 22, Button 14, Pille 10), Pillen/Badges auf ein ruhiges Set.

## Phase 1: Videos
- Videokarte im Video-Hub → Player (Zoom aus dem Thumbnail), Reel-Viewer, Original-Viewer.
- Home: Featured-Video → Vollbild.
- Beim Schließen landet das Video wieder auf seiner Karte.

## Phase 2: Fotos und Galerie
- Profil-Galerie, Merch-Vollbildgalerie (Produktbild → Galerie, Wischen zwischen Bildern, Wischen nach unten schließt).
- KI-Bildbetrachter (nur Übergang; die KI-Seite selbst ist Phase 9).

## Phase 3: Songs
- Song-Zeile/Cover → Hörbühne; Mini-Player (`MusicActivePreviewBar`) wächst zum großen Player und zurück.
- Play/Pause mit klarer Bestätigung (Cover reagiert, Haptik).

## Phase 4: Shop und Merch
- Produktkarte → Detailseite (Bild als Hero).
- „In den Warenkorb“: Produkt fliegt zum Warenkorb, Zähler springt; Checkout-Erfolg als eigener Moment.

## Phase 5: Künstler
- Künstler-Portrait in der Leiste → Künstlerseite (Portrait als Hero, `ArtistPageWorldHero`).

## Phase 6: Bestätigungen und Sheets
- Einheitliche Erfolgsmomente (Speichern, Senden, Löschen): Häkchen-Morph + Haptik, gleiches Timing.
- Sheets vereinheitlichen (Ecken, Griff, Höhen), Übergang aus dem auslösenden Button.

## Phase 7: Chat, Support, Bestellungen, Einstellungen
- Leichtere Momente: Konversation öffnet aus der Zeile, Bestellung aus der Karte, Einstellungen ruhig.

## Phase 8: Gesamtabnahme
- Durchgang durch alle Bereiche auf iOS und Android, Messung mit Time Profiler, Restliste.

## Phase 9 (offen, am Ende): KI-Seite komplett überarbeiten
- Bot, Agent, Visuals und Einstellungen neu denken und gestalten; Umfang wird zu Beginn der Phase festgelegt.
