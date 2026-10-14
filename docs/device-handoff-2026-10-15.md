# Lokaler iPhone-Stand – 15. Oktober 2026

- Ziel für die GitHub-Sicherung: `main`, ausdrücklich vom Betreiber gewählt.
- iOS Debug für das physische „iPhone von Yang D. Nash“ erfolgreich gebaut und als `com.skydown.ios` installiert. Keine Deinstallation und kein automatischer App-Start durchgeführt.
- Beim ersten Build fehlte der Spotify-Zielhelfer der Künstler-Mini-Player-Leiste. Ergänzt: Track-Link bei gültiger Spotify-ID, sonst URL-kodierte Suche. Der anschließende Build war erfolgreich.
- Keine Tests ausgeführt. Der Sicherungscommit überspringt CI; ein erfolgreicher Build ersetzt weder Funktionstests noch einen vollständigen Qualitätsnachweis.
- Kein App-Store-Upload, keine Firebase-Functions-/Rules-/Hosting-Veröffentlichung und keine echte Bestellung ausgelöst.
- Die installierte App verwendet weiterhin die vorhandenen konfigurierten Dienste. Nur lokal vorbereitete Backend-Sperren, Kostenkontrollen und Benachrichtigungswege sind dadurch nicht produktiv aktiviert.
- Offene Freigaberisiken bleiben bestehen: insbesondere direkte PODpartner-Abwicklung, durchgängig wirksames KI-Kostenlimit und Nachweis der Bestell-/Zahlungs-/Löschabläufe. Siehe Risiko-Register und jeweilige Fachkonzepte.

Buildprotokoll dieser Sitzung: `/tmp/skyos-iphone-20261015.QGZGEM/build-retry.log` (temporär, nicht im Repository).
