# GODAI · Antwortprüfung und Rückfragen

30.12.2026 · main auf Basis 8a320e73 · lokale Entwicklung. Keine Freigabe für einen Store.

## Verhalten

- Explizite DE/EN-Satzübersetzung mit unterstütztem Befehl und Doppelpunkt: Modellvorschau bis zur Prüfung zurückhalten. Kurze Fragmente, verdächtige Zahlenänderungen und erkennbare Wechsel der Verneinung lösen maximal einen zweiten lokalen Versuch ohne Gesprächshistorie aus. Einfache 12/24-Stunden-Umrechnung wird berücksichtigt. Bei leerem ersten Ergebnis bleibt der bisherige Fehlerpfad. Direkte Wörterbuchantworten und SDK-Werkzeuge nutzen nicht die Modellprüfung.
- Für die Wiederholung werden bekannte Fachbegriffe vorgegeben und im Rückgabewert gesucht. Passt der zweite Entwurf nicht, wird um kürzere Sätze gebeten. Keine zusätzliche Modellinstallation, kein externer Dienst. Die Wartezeit kann sich verlängern. Normale Antworten streamen weiterhin.
- Bei fehlendem Text bzw. fehlender Sprache in unterstützten Befehlen kommt eine Rückfrage. Ebenso bei verschiedenen Werten für dasselbe beschriftete Feld (Drehort, Treffpunkt oder Zimmer und englische Entsprechungen, getrennt durch Zeilenumbruch oder Semikolon). Keine automatische Auflösung widersprüchlicher Angaben. Keine Erkennung beliebiger Widersprüche über mehrere Nachrichten.
- Rückfragen sind keine Modellwahrheiten: Der vorherige Verlauf bleibt erhalten, verworfene Antworten werden nicht angehängt. Der ursprüngliche Entwurf kann ergänzt werden. Kein separater Dialogzustand zum automatischen Zusammenführen eines losgelösten Folgeworts.

## Prüfung und Grenzen

[24 Entwicklungsfälle](../../scripts/godai-bench/phase04-review.json) · [Wiederholungsaufträge](../../scripts/godai-bench/phase04-retry.json) · [Einzelurteile](godai-phase04-review.json)

Die aus den App-Dateien extrahierten Swift- und Kotlin/JVM-Regeln lieferten auf dem Mac identische Entscheidungen und Texte für 55 Eingaben. Die 24 gezielten Sollfälle bestanden auf beiden Seiten. Kein unabhängiger Blindtest.

Aus dem [vorigen Lauf](godai-phase04-themenwechsel.md) wurden je sechs vorhandene Antworten von Chi, Ka, Kū und Apple erneut geprüft. Von 24 waren 16 unauffällig, sieben nichtleere Antworten auffällig, eine Apple-Antwort leer. Die isolierte Regel markiert auch leer als verdächtig; der App-Fehlerpfad greift vorher. Nur die sieben Wiederholungen wurden neu generiert (lokaler GGUF-Host, Chi fünf, Ka zwei; Vorschaugrenze 120 UTF-8-Bytes). Alle sechs vorbereiteten Auftragstexte stimmen mit den von beiden Plattformen erzeugten überein. Fünf neue Ausgaben wurden abgelehnt, zwei angenommen. „The room tone is missing.“ ist vollständig. „Wir benötigen eine Kameraschwenk.“ enthält trotz erhaltenem Begriff einen falschen Artikel. Die Annahmequote ist kein Qualitätswert.

Das Verfahren ist eine Plausibilitätsprüfung, keine semantische Garantie. Es kann Synonyme, kurze korrekte Sätze oder umformatierte Zahlen zurückweisen und falsche Rollen, Grammatik oder vertauschte Zahlen übersehen. Vor der Freigabe fehlen unabhängige mehrsprachige Fälle, echte Geräteprüfungen einschließlich Abbruch, Entwurfswiederherstellung und Messung der zusätzlichen Wartezeit.

Swift-Typprüfung betroffener SKYDOWN-Dateien für das Simulatorziel, Offline-Kotlin-Release-Kompilierung beider Android-Hosts, statische Projektprüfungen und 450-Zeilen-Grenze erfolgreich. Keine vollständige iOS-Einzel-App-Kompilierung, keine UI- oder ONNX-Laufzeitabnahme.
