# Projekt vorbereiten → bewusst weitergeben

## Tatsächlich umgesetzt

Der lokale Home-Projektentwurf besitzt jetzt einen separaten SDK-freien Präsentationsbaustein zum Prüfen und Weitergeben. Die Vorschau zeigt Leistung, Beschreibung und ausgefüllte optionale Projekt-/Kontaktfelder als lesbaren auswählbaren Text. Leere Felder werden ausgelassen; keine technische Client-ID, Kontokennung oder privaten Verwaltungsdaten werden exportiert.

Der native ShareLink übergibt ausschließlich nach Benutzeraktion den Text an das System. Dort wählt der Benutzer eine verfügbare App und den Empfänger und bestätigt den Versand selbst. Die Oberfläche erklärt ausdrücklich: Öffnen des Teilen-Menüs ist weder Versand noch Buchung oder Empfangsbestätigung. Kein automatisches Clipboard-Schreiben, kein erzwungener Empfänger und keine selbst erfundene Kontaktadresse. Teilen bestätigt kein serverseitiges Kontakt-Opt-in und löst `submitAppRequest` nicht aus.

Voraussetzungen: lokaler Entwurf erfolgreich geladen, nicht eingefroren/gesperrt, Textgrenzen eingehalten, Beschreibung nicht leer und unveränderter Kontokontext. Der bereits bestehende Kontowechsel schließt den Entwurf. Teilen speichert den Entwurf nicht automatisch; der bestehende explizite lokale Speicherweg und dessen Dirty-/Discard-Logik bleiben erhalten. Bei gesperrter früherer Übermittlung kein erneuter Share-Button, um unkontrollierte Doppelanfragen nicht zu fördern.

Deutsche Schlüssel ergänzt; englische Fallbacks im neuen Baustein. Andere Übersetzungen offen. Baustein im statischen Screen-Guard auf Größe und fehlende Infrastruktur geprüft.

## Grenzen

Dies ist ein bewusst manueller Übergabeweg, kein vollständiger automatischer Anfrageprozess. Die App kennt weder den gewählten Empfänger noch externen Versanderfolg oder Empfang. Deshalb bleibt Auditbefund F01 für Server-/Empfangsabschluss offen. Empfänger muss dem Nutzer bekannt sein; eine bestätigte servicebezogene Kontaktziel-Konfiguration ist weitere Produktarbeit. WhatsApp/Mail werden nur angeboten, soweit das System eine entsprechende Share-Erweiterung bereitstellt. Keine externe Nachricht wurde bei der Umsetzung versendet. Keine Serverkonfiguration, Cloudkostenfreigabe, Shopöffnung oder Veröffentlichung geändert.

Keine Testsuiten/Installation und keine funktionale Geräteabnahme. Arbeit auf main ohne Commit/Push. Screen-Komponentengrenzen, `git diff --check` und deutsche Strings-Syntax erfolgreich. Signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-project-handoff-20261016.log`, `BUILD SUCCEEDED`).
