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
- Android Store-Build erfolgreich (bundleRelease/assembleRelease, 4m 7s). APK-Metadaten und aapt2 bestätigen 1.0.6 (10057); apksigner-Verifikation erfolgreich. AAB-SHA256: `42f44d2c4fa78e3eff1ac07d3c506806c6af86d15b841b733913186b59fda088`. APK-SHA256: `b925963f91e0c058048cb86c204d48a3873c96003c928658e0394608fb765fb9`.
- Google: AAB im neuen Alpha-Entwurf hochgeladen, Vorschau erkennt Versionscode 10057. Zwei Warnungen: keine zugeordnete Testergruppe im Track; native Debug-Symbole fehlen. Keine angezeigten blockierenden Fehler. Speichern bestätigt: Veröffentlichungsübersicht zeigt Alpha 1.0.6 (10057) unter noch nicht zur Überprüfung eingereichten Änderungen. Verwaltete Veröffentlichung aktiv. Zusätzlich bereits vorgemerkte Änderung „Tester – E-Mail-Liste entfernen“ sichtbar: nicht durch diesen Auftrag angelegt, nicht gemeinsam eingereicht. Testerzuordnung vor Review klären; keine fremde Änderung zurückgesetzt.
- iOS: erster Archiv-/Exportlauf erfolgreich, aber Artefaktprüfung fand festes CFBundleVersion 10056 trotz Projektwert 10057. Uploadprozess beendet; kein erfolgreicher Upload bestätigt. Info.plist nutzt nun `$(CURRENT_PROJECT_VERSION)`. Korrigiertes Archiv unter `~/.cache/skyos-release-10057/Skydown-corrected.xcarchive` gestartet. Erstes IPA nicht verwenden.
- Korrigiertes iOS-Archiv erfolgreich; Archiv-Info.plist bestätigt 1.0.6 / 10057. Upload erfolgreich: `Uploaded Skydown App`, `EXPORT SUCCEEDED`. Warnungen zu fehlenden Drittanbieter-dSYMs (Firebase/gRPC) bleiben; Upload wurde akzeptiert.
- Apple am 2026-10-23: Store-Version 1.0.6 erstellt, deutsche Änderungsnotizen gespeichert, Build 10057 zugeordnet. Bestehende Listing-/Reviewinformationen übernommen, keine neuen Zugangsdaten ausgegeben. Manuelle Veröffentlichung vor Einreichung geprüft. Nach explizitem Betreiberauftrag zu Apple erfolgreich zur Prüfung eingereicht: direkt gelesener Status `Waiting for Review`, `1 Item Submitted`, `Draft Submissions (0)`. Noch keine Freigabe/öffentliche Veröffentlichung.
- Keine funktionalen Tests ausgeführt (Betreiberentscheidung). Keine neue Geräteabnahme.
- Kein Upload oder Review durch das Starten eines lokalen Builds bestätigt.

## Entwurf Änderungsnotizen

Überarbeitete Musik- und Videokataloge mit besserer Suche und übersichtlicheren Filtern. Verbesserte Einstellungen sowie klarere Farb-, Größen- und Mengenauswahl im Shop. Stabilere Wiederaufnahme offener Checkouts und zusätzliche Verbesserungen für große Schrift und Bedienungshilfen.
