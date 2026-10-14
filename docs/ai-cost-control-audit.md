# KI-Kostenkontrolle: lokaler Code-Audit

Stand: 14. Oktober 2026. Keine Prüfung der produktiven Firebase-Einstellungen, keine Veröffentlichung, keine Modellaufrufe.

## Kritische Integrationslücke

iOS (`AIChatServicing.swift`) und Android (`AiChatClient.kt`) erzeugen Text direkt über Firebase AI Logic / Google AI. Sie verwenden nicht die vorhandene Callable-Funktion `generateAiText` in `functions/index.js`.

Diese Backend-Funktion prüft Callable-Sicherheit, Runtime-Sperrschalter, Burst-Rate-Limit und `authorizeAiUsage`, bevor sie die Modellanfrage startet. Ihre Antwort enthält Quoten-/Usage-Metadaten. Der direkte Clientpfad liefert dagegen keine serverseitige Usage-Snapshot-Antwort. Die Existenz der Backend-Prüfungen schützt daher diesen direkten Textpfad nicht. Ob und wie App Check, Provider-Quoten und Budgets produktiv konfiguriert sind, wurde nicht geprüft.

Beide Clients begrenzen aktuell die Ausgabe auf 1.024 Tokens und die Anfragezeichen. Das reduziert einzelne Anfragen, ist aber kein Gesamtbudget und keine verlässliche Umsatz-/Kostenkontrolle. Ein lokaler Stop ist kein Nachweis, dass Provider-Abrechnung sofort endet. Blaze-Aktivierung allein ist keine Kostenabsicherung.

## Nächster Implementierungsschritt

1. Servergestützten Textadapter mit identischem Chat-Service-Vertrag und isoliertem Transport-Mock ergänzen. Keine automatische Aktivierung oder stiller Rückfall auf den direkten Providerpfad.
2. Antworttext, Quoten, Retention und Bot-Entscheidung validieren; Auth-/Quota-/Sperrfehler verständlich darstellen. Ein stabiler Request-Identifier darf nicht mit blindem Retry verwechselt werden; serverseitige Idempotenz muss vorher geprüft werden.
3. Backend-Ausgabe-/Eingabelimits, Budgetreservierung und Abrechnung bei Fehlern/Fallbacks gezielt mit lokalen Tests prüfen. Die derzeitige Kostenschätzung im Callable ist kein Nachweis tatsächlicher Kosten.
4. Streaming-Vertrag entscheiden: die vorhandene Callable antwortet nach Abschluss als Ganzes. Sie kann nicht unverändert das bereits implementierte echte Client-Streaming ersetzen. Kein künstliches Streaming als vermeintlich echtes ausgeben.
5. Erst nach Prüfung der Regeln/Quoten und lokaler Tests den App-Pfad umstellen; Bereitstellung und echte Kosten-/Providerprüfungen bleiben getrennte Schritte.

## Kleine Korrektur dieses Durchgangs

Die irreführende Fehleraussage, der Text-Bot funktioniere kostenlos und Visuals benötigten zwangsläufig einen bestimmten bezahlten Tarif, wurde auf iOS sowie in Android Deutsch/Englisch durch einen Verfügbarkeits-/Konfigurationshinweis ersetzt. Diese Textkorrektur schließt die Integrationslücke nicht.

## Vorbereiteter iOS-Textadapter

`ServerBackedAITextService` implementiert den vorhandenen Chat-Service-Vertrag mit injizierbarem Transport. Ein explizit übergebenes Functions-Objekt verwendet `generateAiText`; der lokale Testtransport greift auf kein Backend zu. Der Adapter ist nicht mit dem aktiven ViewModel verdrahtet. Er erzeugt eine Request-ID je Aufruf, versucht aber nicht automatisch erneut anzufragen und besitzt keine nachgewiesene Backend-Idempotenz.

Antworttext muss nichtleer sein, Speicherfrist eine nichtnegative ganze Zahl bis 3.650 Tagen, Usage muss nichtnegative ganzzahlige Quoten enthalten (Rest nicht über Limit). Fehlende/ungültige Felder werden abgelehnt statt als Nullquota oder Standardfrist ausgegeben. Vor und nach dem Transport wird lokale Cancellation geprüft; das garantiert keinen Abbruch einer bereits laufenden Cloud-Anfrage. Bot-Entscheidung verwendet den bestehenden optionalen Parser und ist noch nicht strikt schemavalidiert.

Der Adapter liefert eine vollständige Antwort. Der bestehende Protokoll-Fallback kann diese einmal an den Partial-Callback weitergeben; dies ist kein echtes Streaming. Visuals werden von diesem Textadapter nicht unterstützt. Vor Aktivierung braucht es einen kombinierten Text-/Visual-Service beziehungsweise Routing, Android-Parität, getestete Fehlerübersetzung und eine ausdrückliche Streaming-Architekturentscheidung.

Lokale Tests decken vollständige Antwort/Quoten/Frist/Request-ID, fehlende Quoten und unveränderte Fehlerweitergabe ohne Retry ab. Sie bestätigen keine produktive Sicherheits-, Budget- oder Abrechnungswirkung.

Die iOS-Suite `AIStreamingServiceTests` ist nach Ergänzung des Adapters erfolgreich, einschließlich der zwei neuen Adaptertests und der bestehenden Kontext-/Cancellation-/Kompatibilitätstests. Keine Modellaufrufe, keine Veröffentlichung. Der aktive Direktpfad und damit die Kostenkontrolllücke bestehen weiterhin.

## Vorbereiteter Android-Textadapter

`ServerBackedAiTextClient` nutzt einen injizierten suspending Transport; nur bei expliziter Übergabe von `FirebaseFunctions` wird die Callable aufgerufen. Keine Verdrahtung mit `AiViewModel`, keine automatische Aktivierung und kein Rückfall auf Firebase AI Logic. Der Functions-Transport ruft direkt einmal auf, ohne den bestehenden App-Check-Retry-Wrapper, damit keine unbewiesene kostenpflichtige Wiederholung entsteht. Fehlerübersetzung und App-Check-Verhalten müssen vor Aktivierung geprüft werden.

Er validiert Antwort, ganze nichtnegative Speicherfrist bis 3.650 Tage und Quoten im Int-Bereich, prüft Cancellation und erzeugt eine UUID je Anfrage. Der optionale Callback heißt bewusst `onComplete`: er wird nur einmal nach vollständiger Antwort und Validierung aufgerufen. Bot-Entscheidungen verwenden den bestehenden optionalen Parser; keine vollständige Schemavalidierung. Lokale Tests prüfen Antwort/Quoten/Callback/Request-ID, fehlende oder ungültige Metadaten und weitergegebene Cancellation ohne Retry/Callback. Backend-Idempotenz und tatsächliche Kostenabsicherung sind weiterhin nicht nachgewiesen.

Android-Build einschließlich Instrumentierungstest-Kompilierung und alle elf Unit-Tests erfolgreich (acht bisherige, drei neue Adaptertests). Keine Modellaufrufe oder Cloud-Schreibzugriffe. Die aktiven Textpfade beider Plattformen bleiben direkt; nächste Schritte sind ein gemeinsamer Service-Vertrag, Auth-/Quota-/Sperrfehlerübersetzung und die Streaming-Architekturentscheidung, bevor Routing umgestellt wird.

## Service-Vertrag und explizite Antwortart

Android erhält `AiTextService`, implementiert durch den bisherigen Direktclient und den vorbereiteten Serveradapter. `AiViewModel` akzeptiert jetzt den Textservice als Konstruktorparameter mit unverändertem Default aus AppContainer; AppContainer liefert weiterhin den direkten Firebase-AI-Logic-Client. Andere ViewModel-Abhängigkeiten sind damit noch nicht isoliert: History/Sync und Visuals brauchen eigene Injektion für vollständige ViewModel-Tests.

Beide Plattformen kennzeichnen die Antwortart ausdrücklich als Streaming oder CompleteResponse. Androids gemeinsamer Callback heißt jetzt `onPartial`, aber der Serveradapter publiziert nur die einmalige vollständige Antwort. iOS nutzt dasselbe Prinzip über `textDelivery` und den bestehenden Protokoll-Fallback. Diese Kennzeichnung ist noch nicht mit der UI-Statusanzeige verdrahtet. Kein Routingwechsel, keine Änderung des aktiven Modells und keine Serveraktivierung. Android-Build/Testkompilierung und elf Unit-Tests erfolgreich; der neue Android-Vertrag wird im Adaptertest über den Interface-Typ geprüft.

iOS-KI-Suite nach Ergänzung der Antwortart ebenfalls erfolgreich (sechs Tests). Der Adaptertest bestätigt explizit `completeResponse`. Keine Modellaufrufe oder Veröffentlichung.

## Verständlichere Callable-Fehler

iOS klassifiziert bekannte Firebase-Functions-Fehler über Domain und Code, nicht allein über Text oder Zahlenwert. Zugang verweigert wird nicht mehr pauschal einem nicht verfügbaren KI-Level zugeordnet; der lokalisierte Hinweis nennt Zugriff oder pausierten Dienst, ohne eine konkrete Ursache vorzutäuschen. Anmeldung, Nichterreichbarkeit, Timeout und interner Fehler haben eigene deutsch/englische Texte. Quotenfehler behalten die vorhandene detailliertere Behandlung. Ein Timeout bestätigt keinen Serverabbruch; der Hinweis warnt vor sofortiger Wiederholung.

Android erhält in diesem Durchgang den gleichen deutsch/englischen Zugriffshinweis; weitere zentrale Fehlermeldungen sind dort noch nicht angeglichen. Android-Build/Testkompilierung und elf Unit-Tests erfolgreich, kein separater UI-Test des neuen Fehlertexts. Der zusätzliche iOS-Klassifikationstest prüft fünf Functions-Codes, ignoriert dieselben Codes in fremden Domains und belässt Quotenfehler bei der vorhandenen Behandlung. Der aktive Serverpfad bleibt deaktiviert. Keine Modellaufrufe oder Veröffentlichung.

iOS-KI-Suite mit nun sieben Tests erfolgreich; beide iOS-Lokalisierungsdateien syntaktisch gültig. Visuelle Fehlermeldungsprüfung noch offen.

### Android-Fehlertexte angeglichen

Android nutzt für die fünf zentralen Callable-Fehler jetzt ebenfalls deutsch/englische Ressourcen. Interne Serverfehler zeigen keinen rohen Backend-Text mehr; Quoten- und Precondition-Behandlung bleibt beim bisherigen separaten Pfad. Die reine Zuordnung erhält den Namen des Firebase-Enums nur nachdem der Fehler als `FirebaseFunctionsException` erkannt wurde, nicht beliebigen Exception-Text.

Der erste lokale Test mit direkter Firebase-Enum-Abhängigkeit scheiterte an dessen Android-`SparseArray`-Initialisierung. Die Zuordnung wurde daher vom SDK-Typ entkoppelt. Ihr lokaler Test prüft fünf Namen sowie unveränderte Behandlung von Quoten, Precondition, ungültiger Anfrage und unbekanntem Code. Das ist kein SDK-/UI-Integrationstest. Keine Serveraktivierung oder Modellaufrufe.

Android-Build einschließlich Instrumentierungstest-Kompilierung und alle zwölf Unit-Tests nach dieser Anpassung erfolgreich. Visuelle Fehlermeldungsprüfung und vollständige Fehlerlokalisierung bleiben offen.

## Antwortart im Chatstatus

Beide Text-ViewModels starten jetzt im vorhandenen Status Sending/Sendet und wechseln erst beim ersten nichtleeren Update eines als Streaming gekennzeichneten Dienstes zu Streaming. CompleteResponse-Dienste setzen auch bei ihrer einmaligen finalen Callback-Antwort kein Streaming-Flag. Leere Updates werden ignoriert; die bestehenden Kontext-/Cancellation-Prüfungen bleiben erhalten. Der ausstehende Platzhalter verwendet weiterhin das bisherige Pending/Streaming-Feld, bis Inhalt oder Abschluss eintrifft, damit Stop-/Cleanup-Logik nicht geändert wird.

Je ein reiner Test prüft die Antwortart bei finaler Serverantwort, Leertext und echtem Streaming-Text. iOS-KI-Suite mit acht Tests erfolgreich. Das ist noch kein kompletter ViewModel- oder visueller Status-/Stop-Test mit injiziertem Serveradapter. Der aktive Direktdienst bleibt unverändert; keine Serveraktivierung oder Modellaufrufe.

Android-Build/Testkompilierung und alle dreizehn Unit-Tests ebenfalls erfolgreich.

## Adapter-Grenzfälle und spätes Cancellation-Signal

iOS lehnt jetzt explizit JSON-Wahrheitswerte als Zahlenmetadaten ab; Foundation bridgt sie sonst zu `NSNumber`. Quoten sind wie auf Android auf nichtnegative ganze Zahlen bis Int32.max begrenzt. Speicherfrist behält die separate Obergrenze 3.650. Tests verwenden Boolean, negative/gebrochene Zahlen, Infinity, NaN und Werte über der Obergrenze; ungültige Antworten dürfen keinen Callback veröffentlichen.

Neue Tests auf beiden Plattformen lösen Cancellation erst innerhalb des lokalen Transports aus und lassen ihn dennoch eine gültige Antwort zurückgeben. Damit wird die Prüfung nach dem Transport getestet, nicht bloß ein früh geworfener Cancellation-Fehler. Kein finaler Callback, kein zweiter Aufruf. Das beweist weiterhin keinen Abbruch der Provider-Verarbeitung oder Abrechnung. Android-Build/Testkompilierung und vierzehn Unit-Tests erfolgreich. Serveradapter bleiben deaktiviert, keine Cloud-/Modellaufrufe.

iOS-KI-Suite mit zehn Tests ebenfalls erfolgreich.

## Abgleich mit dem Backend-Eingabevertrag

Die lokale `aiTextRequestSchema` in `functions/index.js` erwartet bereinigten Text mit maximal 12.000 JavaScript/UTF-16-Einheiten, sieben definierte Textmodi und standard/advanced/pro. Beide vorbereiteten Serveradapter validieren dies jetzt vor dem Transport und senden den bereinigten Prompt. iOS verwendet für diesen Serverpfad ausdrücklich `utf16.count` statt Graphemzahl, damit 6.001 zweieinheitige Emoji nicht versehentlich passieren. Die Kontextbuilder und aktiven Direktpfade wurden nicht verändert.

Je ein lokaler Test prüft Leertext, unbekannten Modus, unbekanntes Level und Emoji-Überlänge; der Transport darf dabei nullmal aufgerufen werden. Android-Build/Testkompilierung und fünfzehn Unit-Tests erfolgreich. Die neue iOS-invalidRequest-Variante wurde auch als nicht wiederholbarer Fehler in der bestehenden Visual-Retry-Zuordnung ergänzt. Kein automatischer Retry, keine Serveraktivierung, keine Modellaufrufe. Sprache der Serverantwort bleibt gemäß bestehender Backend-Instruktion Deutsch; Sprachrouting ist weiterhin offen.

iOS-KI-Suite mit elf Tests nach der Fehlerzuordnungs-Korrektur erfolgreich.

## Owner-/Unlimited-Vertrag und Budget-Ausnahmen

Der lokale Backend-Code setzt bei `isOwnerUnlimitedUsage` die zurückgegebene Kind-Quote auf `Math.max(1_000_000, baseLimit)`; Rest ist `Math.max(limit - nextCount, 0)`. Kein negativer Unlimited-Sentinel und kein Infinity. Beide Adapter sollen sowohl die Millionengrenze als auch eine erfolgreiche Antwort mit Rest null akzeptieren: Die letzte zulässige Antwort darf nicht fälschlich als ungültig verworfen werden. Je ein lokaler Regressionstest deckt diese beiden Fälle ab.

Sicherheits-/Kostenbefund: Owner-/Unlimited-Nutzung ist im vorhandenen `authorizeAiUsage` unter anderem von normalem Kind-/Level-Limit und der geprüften `dailyBurnCapMicros`-Sperre ausgenommen. Die globale Rückgabequote ist für diese Nutzung null. Der Adapter übernimmt nur die Kind-Quote und kann diese Backend-Politik nicht in ein hartes Owner-Kostenlimit verwandeln. Ob die produktiven Einstellungen dieselbe Wirkung haben, wurde nicht geprüft. Diese Ausnahme wird nicht stillschweigend geändert; vor Freigabe muss explizit entschieden und getestet werden, ob auch Owner ein hartes Kostenbudget bekommen sollen.

Request-IDs werden im Backend an Usage-Aufzeichnung weitergereicht; daraus folgt noch keine nachgewiesene Deduplizierung eines wiederholten Modellaufrufs oder eine Rückerstattung bei Fehlern. Kein Retry aktivieren, bevor Reservierung/Abschluss/Fehlerpfad gesondert getestet sind. Kein Deployment oder Modellaufruf.

iOS-KI-Suite mit zwölf Tests und Android-Build/Testkompilierung mit sechzehn Unit-Tests erfolgreich. Dies sind Adapter-Vertragstests, keine Backend-Budgettests.

## Keine automatischen Wiederholungen für KI-Generierung

Die vorhandene Visual-Generierung wiederholte auf beiden Plattformen nach bestimmten Fehlern automatisch; auch Timeout/interne Fehler konnten einen zweiten Generatoraufruf auslösen. Diese äußeren Retry-Schleifen wurden entfernt. Visuals rufen die Callable jetzt einmal auf und propagieren Fehler. Android propagiert Cancellation ausdrücklich vor der Fehlerübersetzung und prüft sie vor/nach der Generierung.

Auch die Callable-Transport-Wrapper konnten nach App-Check-Fehlern erneut aufrufen. KI-Visuals auf beiden Plattformen und der vorbereitete iOS-Servertextadapter umgehen nun diesen Wiederholungswrapper mit einem einmaligen Callable-Aufruf; andere App-Funktionen behalten ihren bisherigen Wrapper. App Check wird dadurch nicht serverseitig deaktiviert: fehlende Validierung muss als Fehler behandelt werden. Keine garantierte automatische Token-Reparatur in diesen KI-Pfaden. Die inaktive alte Retry-Klassifikation bleibt als ungenutzter Code zur späteren Bereinigung vorhanden.

iOS-KI-Suite mit zwölf Tests, Android-Build/Testkompilierung und sechzehn Unit-Tests erfolgreich. Diese Tests decken den tatsächlichen Firebase-Visual-Transport nicht mit einem Mock ab; „ein Aufruf“ ist hier Codebefund, kein verifizierter Provider-/Abrechnungsnachweis. Manuelles erneutes Senden, SDK-interne Netzwerkwiederholungen und Backend-Fallbacks sind damit nicht dedupliziert. Owner-Budget-Ausnahmen und der aktive direkte Textpfad bleiben offen. Keine Modellaufrufe oder Veröffentlichung.

## Autorisiertes Owner-Monatsbudget: 15 EUR, Warnung ab 10 EUR

Der Nutzer hat 15 EUR pro Monat bestätigt. Lokal ergänzt: `src/security/owner-ai-budget.js` und Einbindung in `authorizeAiUsage` für Owner-/Unlimited-Nutzung. Die zusätzliche Monatsreservierung wird innerhalb derselben Firestore-Transaktion gelesen, geprüft und geschrieben wie die vorhandene Usage. Dokumentpfad: `users/{uid}/aiBudget/{monthKey}`. Unberechtigte Client-Schreibzugriffe sind durch die bestehenden Default-Deny-Regeln nicht freigegeben; es gibt keine neue Client-Schreibregel.

Die nächste gewichtete Schätzung darf die 15.000.000 EUR-Mikroeinheiten nicht überschreiten; exakt 15 EUR ist zulässig, die nächste positive Reservierung wird gesperrt. Ab 10.000.000 Mikroeinheiten wird die Usage-Warnstufe mindestens warning und der bestehende `guardrailHints.userFacingReason` enthält den Budgethinweis. Monatswechsel nutzt den vorhandenen Backend-Monatsschlüssel und ein separates Dokument. Der neue Owner-Budgetcheck hängt nicht am bisherigen allgemeinen `costGuardEnabled`-Schalter. Er ist eine zusätzliche Sperre, keine Änderung aller übrigen Owner-Ausnahmen.

Wichtiger offener Konfigurationspunkt: Bestehende `estimatedCostMicros` sind nicht als EUR verifiziert. Der neue Schutz verlangt daher explizit `AI_ESTIMATE_CURRENCY=EUR`; ohne diese Erklärung, bei unklarer/anderer Währung, ungültigen Beträgen oder beschädigtem Monatsledger werden Owner-Anfragen fail-closed abgewiesen. Diese Variable darf erst nach Prüfung der tatsächlichen Schätzungsgrundlage gesetzt werden, nicht bloß um eine Sperre zu umgehen. Es wurde kein Wert in einer produktiven Umgebung gesetzt. Keine FX-Umrechnung oder erfundene Wechselkurse.

Dieses Limit gilt für reservierte Schätzungen, nicht für garantierte Providerkosten oder die gesamte Firebase-Rechnung. Keine Rückerstattung fehlgeschlagener Reservierungen: Der Provider könnte die Anfrage schon verarbeitet haben. Fallback-Modelle, mögliche Mehrkosten über der Schätzung, EUR-Kostenbasis und tatsächliche Abrechnung müssen noch geprüft werden. Alte Monatskosten werden nicht rückwirkend aus einem ungeklärten Währungsledger übernommen; eine Bestandsmigration bleibt nötig, bevor das Limit im laufenden Monat aktiviert wird. Der direkte Textpfad der Apps umgeht diese Backend-Sperre weiterhin.

Lokale Backend-Node-Suite: 54 Tests erfolgreich, darunter drei neue Budgettests für Warnschwelle/exakte Grenze, gewichtete Reservierung und ungültige Währungs-/Zahlenwerte. Syntaxprüfung erfolgreich. Kein Emulator-Parallelitätstest der integrierten Transaktion, keine UI-Warnprüfung, kein Deployment, keine Modellaufrufe. Die Grenze ist vorbereitet, nicht live wirksam.

## Lokaler Budget-Parallelitätstest

Budget-Lesen und Ledger-Erzeugung sind jetzt gemeinsame Helfer, die sowohl `authorizeAiUsage` als auch der Emulator-Test verwenden. Der Test läuft ausschließlich im lokalen Firestore-Emulator mit Projekt `demo-skydown-budget`; ohne Emulator-Umgebungsvariable bricht er ab. Er importiert keine deploybaren Functions und startet keine KI-Anfrage.

Zwei parallele Transaktionen beginnen bei 14,98 EUR reserviert und wollen jeweils 0,012 EUR reservieren. Genau eine ist erfolgreich; die zweite sieht nach Konflikt-Wiederholung den neuen Stand und wird abgewiesen. Endstand 14,992 EUR, nicht 15,004 EUR. Der Folgemonat nutzt einen neuen Ledger und startet bei null. Zusätzlich verifizieren die bestehenden Firestore-Regeln, dass ein authentifizierter Client mit Owner-Rolle weder das Ledger zurücksetzen noch löschen darf.

Beide Emulator-Tests sind im abschließenden Lauf erfolgreich. Die lokale Node-Suite bleibt mit 54 Tests grün, Syntaxprüfung ebenfalls. Das testet den Budget-Helfer innerhalb echter Emulator-Transaktionen, nicht den gesamten `authorizeAiUsage`-Aufruf mit Entitlements/anderen Usage-Dokumenten oder Providerkosten. Monatsschlüssel-Berechnung, vorhandene Monatskosten-Migration, EUR-Kostengrundlage und App-Routing bleiben offen. Kein Deployment und keine produktiven Dokumente verändert.

## Backend-Streamingpfad vorbereitet

Die vorhandene `generateAiText`-Callable akzeptiert lokal nun auch Streaming-Requests. Sicherheit, Runtime-Sperre, Burst-Limit und Usage-/Owner-Budgetreservierung werden weiterhin vor dem Aufruf von `generateAiTextReply` ausgeführt. Nur bei `request.acceptsStreaming` wird ein Callback an den Generator übergeben; Genkit `generateStream` liefert echte Delta-Textstücke als `{delta: string}` über `response.sendChunk`. Die abschließende Callable-Antwort bleibt unverändert mit reply, Usage und Retention. Normale CompleteResponse-Requests verwenden weiterhin den bisherigen Pfad.

Im neuen Streamingpfad ist automatischer Textmodell-Fallback deaktiviert: weder Client-Zustellfehler noch Providerfehler starten einen zweiten Modelllauf. Das ist keine Garantie für Provider-Abbruch/-Abrechnung nach einem Verbindungsverlust. Nicht-streamende Textfallbacks und Backend-Visual-Retries sind weiterhin separat zu prüfen. Die generische Stream-Hilfsfunktion beobachtet die finale Promise auch bei frühzeitigem Iteratorfehler und verwirft leere Abschlussantworten.

Primärquellen: [Firebase Callable-Streaming](https://firebase.google.com/docs/functions/callable), [Firebase Genkit-Streaming](https://firebase.google.com/docs/functions/oncallgenkit). Das lokal vorhandene iOS-SDK enthält den typisierten Callable-Streaming-Vertrag; die aktuelle Dokumentation nennt andere Mindestversionen, daher vor App-Anbindung die tatsächlich verwendeten SDKs und APIs prüfen, nicht blind aktualisieren.

Drei neue lokale Generator-Mocktests erfolgreich: Delta-Reihenfolge vor finaler Antwort, Zustellfehler ohne zweite Generierung, leerer Abschluss nicht erfolgreich. Sie starten keine Provider-/Callable-Aufrufe. Kein end-to-end Stream-/Auth-/Budgettest, keine App-Anbindung, keine Veröffentlichung. Der aktive Textchat ist noch direkt und nicht durch das neue Budget geschützt.

Gesamte lokale Backend-Node-Suite nach Ergänzung: 57 Tests erfolgreich; Syntaxprüfung und Diff-Whitespace-Prüfung ebenfalls erfolgreich.

## Client-Verarbeitung für Server-Streaming

### Visual-Cleanup ohne Testlauf

Auf ausdrücklichen Nutzerwunsch keine Tests oder Builds ausgeführt: Die ungenutzte Android-Visual-Retry-Klassifikation und ihr Delay-Import wurden entfernt. Android prüft Cancellation nun direkt nach der Callable-Antwort und erneut nach Bilddecodierung; iOS erneut nach Bilddecodierung. Dadurch sollen spät abgeschlossene Visual-Anfragen nach lokalem Stop nicht mehr als Ergebnis weitergereicht werden. Die Änderungen sind noch ungetestet. Backend-Visual-Retries und Provider-Abrechnung sind dadurch nicht verändert; aktives Chat-Routing und Live-Konfiguration ebenfalls unverändert.

### Lokaler Stop nach erstem Textstück

Neue native Adaptertests brechen die Request-Task direkt im ersten Partial-Callback ab. Der iOS-Test legt weitere Textstücke und die Abschlussantwort bereits gepuffert bereit; Android liefert weitere Events aus dem Mock-Flow. Erwartung: genau ein Partial-Update, Cancellation statt erfolgreicher Abschlussantwort und genau ein Transportstart. Damit wird der Abbruch innerhalb der Adapter geprüft, nicht der Stop-Button/ViewModel, die reale SDK-Verbindung oder Provider-Abrechnung. Android-Build und 23 Unit-Tests erfolgreich, darunter fünf Streaming-Adaptertests. Aktiver Chat unverändert.

Abschließender iOS-Simulatorlauf: alle 18 KI-Tests erfolgreich (`TEST SUCCEEDED`). Die neuen Tests verwenden ausschließlich Mock-Transport. Der bestehende App-Testhost startet aber weiterhin Firebase-Dienste und zeigt unter anderem einen `recordAiMembershipEvent`-Aufruf sowie App-Check-/Keychain-Fehler; der gesamte Simulatorlauf ist deshalb nicht vollständig cloud-isoliert. Kein KI-Modellaufruf durch diese Tests und kein Deployment. Testhost-Isolation bleibt ein eigener QM-Punkt.

### Echte Callable-Protokollprüfung im getrennten Emulator

Zusätzliche HTTP-Prüfungen: Zwei parallele Callable-Anfragen können die letzte Reservierung nicht doppelt ausgeben; nur eine startet den simulierten Generator. Ledger mit falscher Währung, falschem Monat, negativem Betrag oder fehlendem Betrag werden ohne Generierung abgelehnt und nicht zurückgesetzt.

Abschließender Lauf: neun Integrationstests erfolgreich, darunter die ausdrücklich diagnostischen Auth-/Disconnect-Tests. Die grüne Gesamtzahl bestätigt nicht, dass Tokenvalidierung oder Runtime-Abbruch erfolgreich nachgewiesen wären.

**Weitere Emulator-Grenze:** Der lokale Functions-Emulator akzeptierte im Test sogar `Bearer not-a-valid-id-token`. Der Test protokolliert dieses Verhalten als Diagnose, nicht als erfolgreiche Auth-Sicherheitsprüfung. Ablehnung fehlender Anmeldung ist nachgewiesen, kryptografische Tokenvalidierung dagegen nicht. Dies ist kein Beleg für eine Produktionslücke und darf ebenso wenig als Nachweis produktiver Auth-Sicherheit verstanden werden. Die Fixture ersetzt nicht die vollständige produktive Security-Pipeline.

Abschließender Lauf: alle sechs HTTP-/Callable-Integrationstests erfolgreich; lokale Node-Suite mit 60 Tests erfolgreich. Zwei ergänzende Prüfungen bestätigen die CompleteResponse-Kompatibilität ohne Streaming (eine Generierung, eine Reservierung, keine Chunk-Zustellung) und die exakte Budgetgrenze: 14,988 EUR plus 0,012 EUR werden angenommen; die Folgeanfrage wird ohne weitere Generierung abgewiesen. Das sind reservierte Schätzbeträge in der Fixture, keine verifizierten Provider-Rechnungsbeträge. Der Disconnect-Test beobachtet weiterhin zwei Zustellungen; er garantiert keinen Runtime-Abbruch. Native SDK-End-to-End und vollständige produktive Security-Pipeline bleiben offen.

Die neue Konfiguration `firebase.ai-stream-test.json` startet ausschließlich die separate Fixture `functions/tests/fixtures/ai-stream` mit Demo-Projekt `demo-skydown-stream`, Auth, Functions und Firestore. Die Fixture verweigert ihren Start außerhalb dieser Emulator-Umgebung, importiert weder das produktive Functions-Entryfile noch Modell-SDKs und simuliert zwei Delta-Textstücke. Testbenutzer und Budgetdaten werden nur lokal erzeugt. Auth wird über echte Emulator-ID-Tokens geprüft; die Fixture bildet jedoch nicht die vollständige produktive Rollen-, Burst-, Kill-Switch- oder App-Check-Prüfung ab.

Der HTTP-Test prüft das echte Callable-SSE-Protokoll `{message: {delta}}` gefolgt von `{result: ...}`, Ablehnung ohne Anmeldung, Budgetablehnung ohne Generierung und Client-Abbruch ohne erneute Generierung oder Rückerstattung. Der produktive Chunk-Callback prüft nun das SDK-Abbruchsignal vor und nach Zustellung. `sendChunk=false` wird nicht pauschal als Abbruch interpretiert, weil es auch Transport-Backpressure bedeuten kann.

**Erkannte Einschränkung:** Der lokal installierte Firebase-Tools-Proxy (`functionsRuntimeWorker.js`) leitet den HTTP-Client-Abbruch nicht zuverlässig zum Runtime-Response weiter. Im ersten Lauf wurden nach Client-Abbruch insgesamt beide Chunks serverseitig zugestellt. Der Test berichtet diesen beobachteten Wert ausdrücklich und bestätigt nur genau eine Generierung und die erhaltene Reservierung; er beweist keinen Provider-/Runtime-Abbruch. Keine entsprechende Stop-Garantie ableiten. Auch Content-Type fehlt im lokalen Callable-SDK-Streaming-Response; das Protokoll wird deshalb über tatsächliche SSE-Daten geprüft.

Wiederholung vom Repository-Root nach Installation der Fixture-Abhängigkeiten (lokal wurde der vorhandene temporäre Dependency-Ordner verlinkt): `firebase emulators:exec --config firebase.ai-stream-test.json --project demo-skydown-stream --only functions,firestore,auth 'node --test functions/tests/integration/ai-callable-stream.emulator.js'`. Die Integrationsdatei endet bewusst nicht auf `.test.js`, damit sie nicht mit anderen Emulator-Konfigurationen versehentlich startet. Die lokale Runtime nutzt Node 24 statt des angeforderten Node 22; Node-22-Verifikation bleibt offen. Native SDK-End-to-End, produktive Security-Pipeline und App Check ebenfalls offen. Kein Deployment, keine Modellkosten, aktiver Chat unverändert.

### Budget-/Streaming-Grenze im Firestore-Emulator

Die produktive Callable verwendet lokal jetzt den gemeinsamen `runAuthorizedAiText`-Helfer: erst Usage-/Budgetreservierung vollständig abwarten, anschließend genau einen Generator starten. Bestehende Security-, Kill-Switch-, Schema- und Burst-Prüfungen bleiben davor. Der Helfer wird für Streaming und CompleteResponse verwendet und enthält keine Retry-Logik.

Zwei zusätzliche Emulator-Tests verwenden echte lokale Firestore-Transaktionen und denselben Budget-/Streaming-Helfer, aber einen simulierten Generator. Bei vollständig verbrauchtem Monatsbudget bleibt die Generierungszahl null und das Ledger unverändert. Bei Zustellfehler nach dem Start ist die Reservierung vorher bereits gespeichert, genau eine Generierung gestartet und die Reservierung danach weiterhin vorhanden. Kein zweiter Modelllauf und keine automatische Rückerstattung potenziell entstandener Providerkosten.

Verifikation: 59 Node-Tests und alle vier Budget-Emulator-Tests erfolgreich; Syntaxprüfung erfolgreich. Dies ist **kein vollständiger Callable-/SDK-End-to-End-Test**: Auth/App Check, tatsächliche HTTP-Streaming-Verbindung, kompletter `authorizeAiUsage` und Geräte-Abbrüche müssen noch zusammen geprüft werden. Keine Modellaufrufe oder produktiven Firestore-Änderungen, kein Deployment. Aktiver direkter Chat weiterhin nicht budgetgeschützt.

### Separat einschaltbarer Android-Transport

`ServerStreamingAiTextClient` nutzt die vorhandene `HttpsCallableReference.stream`-API aus Firebase Functions 22.1.0. Ein Subscriber übersetzt Message/Result in einen Coroutine-Flow, sammelt Delta-Text und prüft die finale Antwort über den gemeinsamen CompleteResponse-Validator. Das lokale Abonnement wird bei Flow-Terminierung abgebrochen. Der Kanal ist ausdrücklich auf 64 Events begrenzt; Überlauf meldet einen Fehler statt Text stillschweigend zu verwerfen. Keine automatische Wiederholung oder Provider-Fallback. Lokales Cancel bedeutet weiterhin keine Garantie für Provider-Abbruch oder Abrechnung.

Vier neue Mock-Flow-Tests prüfen aufeinanderfolgende Textstücke, fehlenden Abschluss, ungültige Quota, widersprüchlichen Abschluss, verspätete Events, Cancellation vor Transportstart und finale Antwort ohne vorgespieltes Streaming. Android-Build, Instrumentation-Testkompilierung und sämtliche 22 Unit-Tests erfolgreich. Kein Android-Gerätetest, kein tatsächlicher SDK-Publisher-/Callable-Verbindungstest. `AppContainer` bleibt unverändert auf dem direkten Client; Kostenlimit daher weiterhin nicht im aktiven Textchat wirksam. Kein Deployment, keine Modellaufrufe.

### Separat einschaltbarer iOS-Transport

`ServerStreamingAITextService` nutzt die im installierten Firebase-SDK vorhandene typisierte `Callable.stream`-API. Delta-Textstücke werden gesammelt und an den UI-Callback weitergegeben. Die finale Antwort verwendet dieselbe Quota-/Retention-Validierung wie der vorbereitete CompleteResponse-Adapter; sie muss zum gelieferten Text passen. Fehlender Abschluss, weitere Events nach Abschluss und ungültige Quota führen zum Fehler. Keine automatische Wiederholung, kein Provider-Fallback. Die Iterator-Brücke beendet ihren lokalen Task bei Stream-Terminierung; das garantiert keinen Provider-Abbruch oder Wegfall von Kosten.

Der neue Adapter wird nicht im aktiven Chat instanziiert. Android-Streaming-Transport und Emulator-End-to-End-Prüfung bleiben offen. Es wurden keine SDK-Versionen geändert und keine Functions veröffentlicht. Lokale Mocktests prüfen Delta-Reihenfolge, Quota-Validierung, fehlenden Abschluss und Cancellation vor Transportstart.

Verifikation: iOS-Simulatorbuild und alle 17 Tests der `AIStreamingServiceTests` erfolgreich (`TEST SUCCEEDED`), einschließlich der drei neuen Adaptertests. Der typisierte SDK-Transport kompiliert; getestet wurde der injizierte Mocktransport, nicht eine reale Callable-Verbindung. Der App-Testhost meldet bestehende Firebase-Installations-/Keychain-Probleme beim Start; das ist kein erfolgreicher Live-Verbindungstest.

iOS und Android erhalten einen reinen Stream-Accumulator für den `{delta}`-Vertrag. Er sammelt Text in Reihenfolge, begrenzt ihn auf 64.000 UTF-16-Einheiten und bestätigt einen finalen nichtleeren Text nur, wenn er zu den bereits gelieferten Textstücken passt (äußere Leerzeichen bereinigt). Ohne Textstücke darf eine vollständige finale Antwort angenommen werden. Wiederholter Abschluss und Textstücke nach Abschluss werden verworfen. Die Helfer sind noch nicht an Firebase-Streaming oder den aktiven Chat angebunden; sie validieren nur den Text, nicht Auth-/Quota-Metadaten.

Je zwei neue lokale Tests prüfen Reihenfolge, widersprüchlichen Abschluss, verspätete Updates, Emoji-Übergröße und CompleteResponse ohne Textstücke. Android-Build/Testkompilierung und achtzehn Unit-Tests erfolgreich. Keine Transport-/Provider-Aufrufe. Firebase-Streaming-Transport, vollständige finale Usage-Validierung und ViewModel-End-to-End-Tests bleiben offen.

Abschließender iOS-Simulatorlauf: alle vierzehn Tests der `AIStreamingServiceTests` erfolgreich (`TEST SUCCEEDED`). Damit sind die neuen Text-Accumulator auf beiden Plattformen lokal geprüft; dies bestätigt noch keine Firebase-Transportintegration oder wirksame Kostenbegrenzung im aktiven Chat.
