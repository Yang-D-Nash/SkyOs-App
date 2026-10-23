# Update-Kandidat 1.0.6 (10057) – 2026-10-23

## Umfang und Grenzen

Betreiberauftrag: beide Plattformen sauber aktualisieren, Google zunächst im bestehenden geschlossenen Test. Keine automatische öffentliche Veröffentlichung und keine Änderung des Shop-Öffnungsstatus. Der Owner entscheidet darüber in der App.

Quelle: interner Checkout `SkyOs-App-local-20261021`, GitHub `main`. Das wieder erreichbare externe Checkout enthält zahlreiche lokale Änderungen und wird nicht überschrieben oder als Releasequelle verwendet.

Android: native Angleichung von Medienkatalog, Such-/Filterzuständen, Einstellungen, Käuferauswahl und kontogebundener Checkout-Wiederaufnahme. iOS bleibt die Designreferenz. Vollständige visuelle/funktionale 1:1-Parität ist nicht bestätigt; insbesondere Android-Nutzerchat und vollständige Owner-Funktionsparität bleiben offen. Keine Cloudbereitstellung in diesem Auftrag.

## Live gelesener Konsolenstand vor Vorbereitung

- Apple: 1.0.5 (10056), Ready for Distribution.
- Google: Produktion inaktiv; geschlossener Test eingerichtet; 1 von mindestens 12 erforderlichen Testern angemeldet, 14-Tage-Kriterium noch offen. Änderungen noch nicht zur Überprüfung gesendet. Interner Track ersetzt den geschlossenen Test nicht.

## Geplante Identität

- Apple: `com.skydown.ios`, 1.0.6 (10057).
- Google: `com.nash.skyos`, 1.0.6 (10057).

## Nachweise

- Gerätefreie statische Prüfungen erfolgreich nach Versionsanpassung.
- Store-Builds gestartet; Erfolg, Signaturen und Upload separat nachtragen.
- Keine funktionalen Tests ausgeführt (Betreiberentscheidung). Keine neue Geräteabnahme.
- Kein Upload oder Review durch das Starten eines lokalen Builds bestätigt.

## Entwurf Änderungsnotizen

Überarbeitete Musik- und Videokataloge mit besserer Suche und übersichtlicheren Filtern. Verbesserte Einstellungen sowie klarere Farb-, Größen- und Mengenauswahl im Shop. Stabilere Wiederaufnahme offener Checkouts und zusätzliche Verbesserungen für große Schrift und Bedienungshilfen.
