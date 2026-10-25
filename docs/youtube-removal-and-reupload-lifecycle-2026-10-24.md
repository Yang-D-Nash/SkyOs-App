# Entfernte Videos, Beschränkungen und Reuploads

Nachtrag 25.10.2026: BADMEN-Full (`3ZJETr5N7f0`) auf ausdrücklichen Ownerauftrag gezielt live reversibel archiviert. Die allgemeine automatische Lebenszyklus-/Reupload-Orchestrierung bleibt nicht live. Nachweis: [briefing-and-badmen-live-fix-2026-10-25.md](briefing-and-badmen-live-fix-2026-10-25.md).

## In der Backend-Planung ergänzt – nicht live

Die SDK-freie Verfügbarkeitspolicy ist in die bestehende, standardmäßig ausgeschaltete Syncvorschau eingebunden. Sie erzeugt Vorschläge, keine öffentlichen Mutationen. Ein zweites Policy-Modul erzeugt einen separat bestätigten Reupload-Plan. Kein Serverendpunkt, Scheduler, dauerhafter Statuswriter oder nativer Owner-/Kundenzustand wurde dadurch aktiviert.

| Beobachtung | Vorschlag | Nicht erlaubt |
| --- | --- | --- |
| Netz-, Quota-, Authfehler oder unvollständige Metadaten | Unbekannt; vorherigen Zustand behalten | Als entfernt behandeln |
| Erfolgreiche exakte Video-ID-Abfrage ohne Ergebnis | Zunächst `suspected_unavailable` | Aus fehlender Upload-Playlistseite auf Löschung schließen |
| Zweite solche Prüfung mindestens 24 Stunden nach erster | `unavailable_review` | „Gelöscht“ behaupten oder automatisch löschen |
| Metadaten melden privat/nicht gelistet | `not_public_review` | Rechte-/Privatsphärenänderung als normalen neuen Upload veröffentlichen |
| Öffentlich, aber `embeddable: false` | `embedding_restricted` | Weiterhin funktionierende In-App-Wiedergabe zusagen |
| Nach Einschränkung wieder öffentlich/einbettbar | `restored_review` | Owner-Archivierung rückgängig machen oder automatisch wieder veröffentlichen |

`metadata_available` besagt nur, dass diese Metadatenprüfung positiv war, nicht dass Wiedergabe für alle Geräte, Regionen, Altersgruppen und Konten garantiert ist. Die öffentliche API kann privat/gelöscht/andere nicht auflösbare Fälle nicht immer unterscheiden. Regionale oder altersabhängige Playerfehler brauchen zusätzliche native Rückmeldung; keine globale Ausblendung aus einem einzigen lokalen Playerfehler.

Unbekannte Abrufe verändern weder Fehlzähler noch Verfügbarkeit. Wiederholte identische Vorschläge ohne neue Evidenz erzeugen keinen erneuten Zustandswechsel. Der Abstand ist echte verstrichene Zeit, nicht nur ein UTC-Datumswechsel. Die erste Missing-Beobachtung plus frühestens 24 Stunden später eine zweite erfolgreiche exakte ID-Prüfung ergeben zwei Bestätigungen; mehrere fehlgeschlagene HTTP-Abrufe zählen nicht.

Die ganze Vorschau liefert nur dann Ergebnisse, wenn alle erforderlichen API-Abfragen erfolgreich abgeschlossen sind. Bei Providerfehlern gibt es keine partielle „verschwunden“-Liste. Ein zukünftiger Writer muss Vorschläge samt vorheriger Version transaktional speichern und veraltete Run-Ergebnisse verwerfen. Derzeit ist dieser Persistenz-/Autorisierungspfad noch offen, daher sind Zähler nicht live aktiv.

## Kosten

Verfügbarkeit wird aus den ohnehin gebündelten `videos.list`-Antworten für die Bestands-IDs ermittelt, nicht durch zusätzliche Watch-/oEmbed-Abrufe. Maximal 30 Statusänderungsvorschläge je Lauf; weitere IDs werden ausdrücklich zurückgestellt. Die Tagesreservierung enthält dafür eine eigene Schreibreserve. Bei 31 ausgeschöpften Tagesläufen sind das höchstens 930 **vorgesehene Statusdokument-Schreibvorgänge zusätzlich** zu Draft-/Budget-/Freigabeoperationen. Statuslesen, Run-Zusammenfassung, Transaktionswiederholungen und Owneranzeige sind separat zu kalkulieren. Keine Behauptung eines schon aktiven Billingdeckels.

Ein erfolgreich unveränderter Zustand wird nicht jeden Tag neu geschrieben. Das gespeicherte Beobachtungsdatum ist dann der Zeitpunkt der letzten Zustandsänderung; den Zeitpunkt des letzten Gesamtlaufs muss eine zukünftige Run-Zusammenfassung getrennt anzeigen.

## Bestätigter Reupload statt Titelraten

Der geplante Weg ist „Dieser neue Upload ersetzt dieses bestehende Video“. Er verlangt die alte Video-ID, erwartete aktuelle Datensatzversion, frischen Draft-Fingerprint und gültigen Freigabeplan. Dieselbe ID kann sich nicht selbst ersetzen. Die Quelle wird aus dem bestätigten neuen Video erzeugt, nicht aus frei eingebbaren Weiterleitungslinks.

Der Plan erhält die bestehende Dokument-/Werkidentität, Song-ID, kuratierten Titel, Credits, Kategorie, Sichtbarkeit und Hervorhebung. Er schlägt ausschließlich neue Quellen-/Formatfelder und eine vorherige Quellenreferenz vor. Vor Schreiben sind erneute Providerprüfung und Duplicate-/Versionsprüfung zwingend. Der eigentliche atomare Writer samt Historie, Behandlung eines inzwischen separat importierten Reuploads und native Ownerbestätigung fehlen noch.

Ein alter Katalogname wie `youtube-ALTE_ID` darf bei einer Quellenersetzung als stabile Dokument-ID erhalten bleiben. Neue Importe müssen deshalb auf `sourceFileID` deduplizieren, nicht nur auf Dokumentnamen. Ein späterer Sync darf weder einen abgelehnten Upload noch eine manuell archivierte Quelle ungefragt wiederherstellen.

## Native UX noch umzusetzen

- Kunde: kein aktiver Play-Button mit bekannt ungültigem Ziel; verständlicher Hinweis statt leerem Player. Song und weiterhin verfügbare Clips bleiben auffindbar. Die konkrete Ausblend-/Sperraktion erfolgt erst im autorisierten Bestätigungsablauf.
- Owner: Grund, Prüfzeit, betroffene Verknüpfungen und Aktionen „Prüfen“, „Vorübergehend ausblenden“, „Ersetzt durch …“ sowie bewusste Wiederfreigabe. Status nicht mit definitiver YouTube-Löschung verwechseln.
- Keine automatischen Löschungen, kein Überschreiben von Credits, keine weiteren Wiedergabeversprechen. BADMEN-Full und die anderen zwei auffälligen Links sind durch dieses reine Quelltextpaket noch nicht live verändert.

Verifikation: neue Policies und Syncadapter syntaktisch sowie gezielte Sourcegrenzen prüfen; keine funktionalen Tests, Provideraufrufe oder Deployment aus diesen Änderungen.
