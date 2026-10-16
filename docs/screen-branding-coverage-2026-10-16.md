# Markenintegration pro Screen

Gesamtauftrag bleibt die ganze App. Geteilte Komponenten sind eine Grundlage, keine visuelle Abnahme aller Screens.

| Screenfamilie | Bestehende Grundlage | Noch gezielt durchzugehen |
| --- | --- | --- |
| Home / Entdecken | Markenwelt, Kapitel, Mediennavigation | Alle aufgeklappten Zustände, Owner-Aktionen |
| Musik / Artist / Producer | Medienwelt, Suche, native Player | Artistdetails, Player-, Embed- und Fehlerzustände |
| Video / Galerie | Medienwelt, Vorschau, Statuskarten | Upload-/Edit-/Reel- und Adminflächen |
| Shop / Produkt | Katalog, Markentypografie, gemeinsame Felder | Varianten, Warenkorb-Übergang, alle Bestandszustände |
| Warenkorb / Checkout / Bestellungen | Gemeinsame Felder, Bestellkarten und Status | Vollständige Kaufstrecke und lange Inhalte |
| KI / Agent | Status-/Abo-Komponenten, Notizeditor | Composer, Anhänge, Task-/Socialflächen |
| Profil / Auth | Gemeinsame Felder, Galerie-/Identitätskomponenten | Authfehler, Upload, Kontolöschung |
| Produktion / Support | Kontaktformular und Anfragebausteine | Sämtliche Rechner-Schritte und Fehlerzustände |
| Settings / Owner / Verwaltung | Komponentenfamilien und Navigation | Umfangreiche verbleibende Adminformulare |
| Rechtliches | Markenüberschrift, ruhige Flächen, Administration-Lichtwelt | Lesbarkeit mit großen Schriften auf Gerät |
| Launch | Lokales Markenintro | Start-/Reduced-Motion-Geräteabnahme |

Dieses Paket: neue wiederverwendbare Screenüberschrift; gemeinsame SectionCard-/StatePanel-Typografie und kontrastfähige ruhige Statusflächen; konkrete Integration in Rechtliches, Video-Kollaborationen, Video-Ladefehler und Shop-Featured. Keine neuen Netzwerkanfragen, Assets, Videoloops oder Timer. Rechtstexte und Zahlungslogik unverändert.

## Zweiter, breiter iOS-Durchlauf

Die Screenfamilien wurden nicht auf einen generischen Hero reduziert. Bestehende Home-/Musik-/Video-/Shopkompositionen bleiben erhalten, Nebenflächen nutzen die gemeinsame Hierarchie:

- Anmeldung, Social-Einwilligung und Registrierung: lokale Lichtwelt, Titel-/Paneltypografie. Einwilligungstexte unverändert.
- Profil und Einstellungen: Identitäts-/Heroüberschriften auf Markentypografie.
- Owner-Hub: gemeinsame Screenüberschrift; Kennzahlenraster wechselt bei Accessibility-Schrift auf eine Spalte. Platzhalter bleiben Platzhalter, keine erfundenen Kennzahlen.
- KI-Hub, gesperrter KI-Zustand und Automation Studio: konsistente Abschnittstitel.
- Bot-/Agent-Composer: gemeinsame ruhige Paneloberflächen, markante Titel und Abschnittslabels; Fortschrittsmeldungen ohne Zeilenlimit oder künstliches Schrumpfen.
- Chatverwaltung und Mitgliedschaft: Intelligence-Lichtwelt. Chatumbenennung über gemeinsames Eingabefeld, während laufender Aktion gesperrt; gebrandeter Leerzustand. Auswahl-/Lösch-/Kaufcallbacks unverändert.
- Agent-Aufgaben/-Notizen: konsistente Abschnittstitel, Social-Handlefelder mit gemeinsamem Fokus-/Kontraststil; keine Änderung an Sendegates. Notizeditor mit Intelligence-Hintergrund.
- Musikdetails: Künstler-Tagline und YouTube-Titel auf Markentypografie. Spotify ohne unterstützten Embed erhält gebrandeten Hinweis; Webplayer nicht verändert.
- Video: Clip-, Equipment- und Detailtitel an dieselbe Hierarchie angebunden. Overlaytitel bleiben für Bildkontrast weiß.
- Produktdetails: Abschnittskarten verwenden gemeinsame SectionCard. Mengen und Preise bleiben native, lesbare Zahlen, Bildplatzhalter behalten Symboltypografie.
- Bestellübersicht und Admin-Produktzeilen: Markentitel statt isolierter Systemüberschriften.
- Katalog-, Produkt-, Kategorie-, Bestell- und Fulfillmentverwaltung: Shop-Lichtwelt, native Formulare/Listen bleiben erhalten, gemeinsame Navigationsdarstellung.
- Zahlungsprüfung und Projektbenachrichtigungen: Markenüberschrift, Administration-Lichtwelt und Navigationsdarstellung. Nur lesende Funktion und Zugriffsgates unverändert.
- Projektentwurf, Erinnerungs-/Aufgaben-/Notizerfassung, Support und Produktionsanfrage: gemeinsame lokale Lichtwelt. Produktivitätsverwaltung mit gemeinsamem Leerzustand.
- Founder-Briefing: Ergebnisüberschriften auf Markentypografie.

SkydownScreenBackground bündelt lokale Grundfarbe und bestehende atmosphärische Darstellung ohne Markenlogo hinter Formulartext. Es nutzt die vorhandenen Reduce-Motion-/Reduce-Transparency-Pfade, besitzt keinen Timer und erzeugt keine Medien-/Firebaseabrufe. Das ist keine vermessene Performancegarantie.

Noch offen bleiben insbesondere die visuelle Abnahme sämtlicher Zustandskombinationen, die umfangreichen verschachtelten Settings-/Admininhalte und Android-Parität. Dieser Durchlauf ist keine vollständige visuelle Neugestaltung jeder einzelnen Unteransicht. Kein Anspruch auf fehlerfreie Gesamt-App.

Verifikation des zweiten Durchlaufs: generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/all-screen-brand-pass-verified-ios.log`, BUILD SUCCEEDED); alle sechs statischen Boundaryguards, DE-/EN-Stringprüfung und Git-Whitespaceprüfung erfolgreich. Keine funktionale Testsuite, keine Geräteinstallation, keine Android-Kompilierung, kein Commit/Push oder Cloud-Rollout. Lokaler Arbeitsstand auf main.

Die Tabelle ist eine Arbeitsübersicht, keine vollständige Route-/Zustandsinventur. Android-Parität und visuelle Abnahme bleiben gesonderte Arbeit. Keine Installation, Veröffentlichung oder Git-Übertragung.
