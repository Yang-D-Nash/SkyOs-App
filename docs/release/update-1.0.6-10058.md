# Update-Kandidat 1.0.6 (10058)

Vorbereitung 24./25. Oktober 2026, Europe/Berlin. Keine öffentliche Veröffentlichung und keine Änderung des Shop-Öffnungsstatus.

## Quelle und Artefakte

- Hauptcheckout: `SkyOs-App-local-20261021`, Branch `main`; Produktstand `0a8a902` vor Versionsanpassung. Dieser Produktstand wurde erfolgreich zu GitHub gepusht.
- Beide Plattformen: Version 1.0.6, Build/Versionscode 10058. Release-Identitätsprüfung und `git diff --check` erfolgreich.
- iOS: Release-Archiv erfolgreich; Archiv-Info.plist bestätigt Build 10058. App-Store-Connect-Upload bestätigt durch `Uploaded Skydown App` und `EXPORT SUCCEEDED`. Warnungen zu fehlenden Drittanbieter-dSYMs bleiben bestehen.
- Android: signierter Release-Build (`assembleRelease`, `bundleRelease`) erfolgreich. Artefaktprüfung einschließlich APK-Metadaten/aapt2 bestätigt 1.0.6 (10058).
- AAB SHA-256: `6d29cb4fc57c5fc46032b04f5b2f02565d3c3af8ff49fe0eb3647a739fe88f16`.
- APK SHA-256: `1c205096fc7294da07cec2d61e0f77a5578205019c4b4222001aef268a49de15`.
- Gesichert außerhalb erzeugbarer Build-Verzeichnisse: `/Users/yangd.nashblank/.cache/skyos-release-10058/` mit iOS-Archiv/dSYMs, Uploadprotokoll, AAB, APK und Android-R8-Mapping.

## Konsolenstand

- Apple: Betreiber hat das Ersetzen der freigegebenen, aber nicht veröffentlichten Version ausdrücklich bestätigt. „Cancel Release“ bestätigt; unmittelbar danach Status `Developer Rejected` gelesen. Build 10058 wurde erfolgreich hochgeladen. Zu diesem Zeitpunkt enthielt die Build-Auswahl noch ausschließlich 10057. Der ASC-Tab wurde anschließend geschlossen; erneutes Öffnen erforderlich. Zuordnung von 10058 und erneute Review **noch nicht bestätigt**. Ein kurz gelesener initialer Seitenzustand beim Wiederöffnen zeigte wieder `Pending Developer Release`; daher Rücknahme vor Abschluss erneut serverseitig verifizieren, nicht aus dem optimistischen UI-Zustand ableiten.
- Google: bestehender Alpha-Track 10057 ist für ausgewählte Tester verfügbar. Neues AAB 10058 hochgeladen; Review-Vorschau nennt ausdrücklich Versionscode 10058. Eine Warnung: native Debug-Symbole fehlen. Änderungsnotizen zum Offline-FAQ eingegeben. Speichern durch Konsole bestätigt: „Die Änderung wurde gespeichert“ mit Angebot zur Veröffentlichungsübersicht zu wechseln. Noch nicht zur Prüfung gesendet. Keine öffentliche Veröffentlichung und keine Testerlistenänderung vorgenommen.

## Bewusste Produktgrenzen

### Erneute Konsolenprüfung am 25. Oktober 2026

- Apple: angemeldete Versionsseite leitet auf `/distribution/ios/version/deliverable` weiter und zeigt `1.0.6 Ready for Distribution`; zugeordneter Build **10058**, zweimal nachgelesen. Der vorher dokumentierte offene Zuordnungs-/Reviewstand ist damit überholt. Die zwischenzeitliche Zuordnung, Review und Veröffentlichung wurden in diesem Prüfschritt nicht vom Agenten ausgelöst; aus dem aktuellen Status allein lässt sich der Akteur nicht bestimmen. Store-Auslieferung auf einem Endgerät nicht geprüft.
- Google: Veröffentlichungsübersicht zeigt unter „Änderungen, die überprüft werden“ den geschlossenen Alpha-Test **10058 (1.0.6)**. Verwaltete Veröffentlichung aktiviert. Die zwischenzeitliche Einreichung wurde in diesem Prüfschritt nicht vom Agenten ausgelöst. Nicht mit einem öffentlichen Produktionsrelease gleichsetzen.
- GitHub vor dieser Dokumentationsänderung sauber und synchron auf `6609a0d`.

- Neuer nativer, durchsuchbarer Offline-FAQ-Helfer mit kuratierten Antworten; keine kostenpflichtige KI-Abfrage für die lokale FAQ-Suche.
- Nutzerchat wurde separat begrenzt live bereitgestellt; Aktionsgrenzen sind kein garantierter Euro-Kostendeckel.
- Vollständige Android-/iOS-Chat- und Owner-Parität ist nicht bestätigt.
- Support-Anfragen sind im Quellcode vorbereitet, aber nicht live freigeschaltet; erforderliche Backend-/Indexbereitstellung ist separat offen.
- Briefing-Datenkorrekturen und serverseitige FAQ-Prompt-Anpassungen sind nicht als live bereitgestellt bestätigt. Keine pauschale Functions-Bereitstellung durchgeführt.
- Keine neuen funktionalen Tests oder Geräteabnahme in diesem Release-Schritt; Kompilierung und statische Identitätsprüfung sind keine vollständige Funktionsabnahme.

## Bereinigung

Zwei genaue SkyOS-Xcode-DerivedData-Verzeichnisse (zusammen etwa 11 GB) wurden nach Archiv-/Uploadabschluss mit Finder in den Papierkorb verschoben. Wiederherstellbar; Platz wird erst nach Leeren des Papierkorbs dauerhaft frei. Keine Schlüssel, Fotos, Projekte, Release-Archive oder fremden App-Caches gelöscht.
