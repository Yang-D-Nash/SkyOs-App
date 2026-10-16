# Owner-Briefing: Lesbarkeit und Export

Weiteres UI-Qualitätspaket: ungenutzte Root-Share-Sheet-States, Callbackparameter und doppelte
WhatsApp-Hilfsfunktion entfernt. Export wird ausschließlich im Ergebnissheet koordiniert.
Kopieren zeigt „Kopiert“ mit lokalem Erfolgsfeedback (kein Nachweis einer externen Zustellung).
Markdown-Überschriften der Ebenen 2–6 sowie Stern-/Punktlisten werden erkannt; Überschriften
erhalten Screenreader-Headermerkmale. Wartende Status werden ausdrücklich als noch laufend
erklärt statt als abgeschlossener Fehler. Kein Polling/automatischer Neustart hinzugefügt.
Buildnachweis: `/tmp/skyos-iphone-20261015.QGZGEM/briefing-ui-quality-build.log`.

iOS: Body-Schrift statt Footnote, Textauswahl, bei Accessibility-Schriftgröße vertikale
Exportaktionen. Fehler-/Leerausgaben nicht teilbar. Privater Export verlangt Bestätigung.
Export enthält Titel und vorhandene Metadaten, entfernt Markdown-Heading-/Inlinezeichen.
Keine neue KI-Zusammenfassung oder inhaltliche Umarbeitung beim Teilen.

Share Sheet wird von der Ergebnisansicht selbst präsentiert. WhatsApp erhält URLQueryItem-
Kodierung statt urlQueryAllowed; lange URLs (>7000 Bytes, konservative eigene Grenze, kein
behauptetes WhatsApp-Limit) oder fehlende App nutzen die normale Teilen-Auswahl. Empfängerwahl
und tatsächliches Senden bleiben beim Betreiber. Nichts automatisch versendet.

App lehnt wartende Workflowstatus als fertiges Briefing ab. Team-Ausgabe darf nicht mehr aus
privatem Fallbacktext oder generischem Raw Body ergänzt werden. Backend index.js: alle sechs
direkten Privat-zu-Team-Fallbacks entfernt, einschließlich Raw-Response-Rescue, Firestore-Merge
und direktem Ausfall-Fallback. Änderungen sind nicht deployt; live gilt weiterhin der alte Stand.
Expliziter Teamtext ist keine Garantie, dass sein Inhalt frei von vertraulichen Informationen ist.
Konto-/Ownerstatus wird vor Darstellung verspäteter Ergebnisse und Fehler erneut geprüft.
Anfragegeneration ist nun im iOS-Quelltext ergänzt: UUID pro Anfrage, beim UID-/Ownerwechsel
Invalidierung samt Ergebnis-/Exportdaten. Retry nach Claims-Sync und Antwort-/Fehlerdarstellung
prüfen dieselbe Generation erneut. Alte Completion darf neue Ladezustände nicht zurücksetzen.
Die serverseitige Ausführung wird dadurch nicht abgebrochen; vollständige Async-Statusbehandlung
und Geräteabnahme bleiben offen. Bereits extern geteilte Texte können nicht zurückgerufen werden.

Activepieces rein lesend geprüft: Run 15.10.2026 21:28 Europe/Berlin kam von iOS-Ownerbuttons,
enthielt UID/Ownerkontext und alle Schritte meldeten Erfolg (ca.12s). Inhalt der finalen Antwort
noch nicht verifiziert. Gespeicherte ältere Schrittausgabe meldete fehlende UID; nicht mit dem
aktuellen Run gleichsetzen. Keine Secrets/Webhook-URLs in diesem Protokoll.

Kein Flow bearbeitet, gestartet oder veröffentlicht, kein Backend ausgerollt, kein WhatsApp-
Versand. Betreiberabnahme für lange Texte, Sonderzeichen, große Schrift, private Bestätigung,
fehlendes WhatsApp und Share-Sheet-Abbruch bleibt offen. Keine automatisierten Tests.
