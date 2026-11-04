# Skydown: Nutzerchat und KI-Motion — 04.11.2026

Fortsetzung: [Verlauf, Suche und Fehler-Rückwege](skydown-conversation-navigation-2026-11-04.md)
mit lokaler Verlaufsauswahl und gezielten Support-/Destruktivaktionskorrekturen.

## Umfang

Lokaler Folgepass auf `main`/Yotta für SwiftUI und Compose. Nutzerchat, KI-/Agent-Status und
Antwortdarstellung wurden angeglichen; keine neue Chat-, Modell- oder Serverarchitektur.
Keine Installation, Git-Commit/Push, Veröffentlichung, Livekonten, Nachrichten oder Modellaufrufe.
Die bisherige [Lottie-/Flowprüfung](skydown-lottie-motion-flows-2026-11-04.md) bleibt die Basis.

## Für Nutzer

| Situation | Rückmeldung | Erhaltene Grenze |
| --- | --- | --- |
| Leeres Gespräch lädt | Pending im bestehenden Statuspanel | Kein künstlicher Prozentsatz und keine zusätzliche Mindestwartezeit |
| Leeres Gespräch mit Fehler | Attention und bisheriger Fehlerhinweis | Kein automatischer erneuter Versand und kein falscher Gesprächsstart |
| Leeres, bereites Gespräch | Einmalige Guidance | Kein Kontakt-/Onlinesignal; Senden erfordert weiterhin den Sendepfeil |
| Eigene Nachricht wird gesendet | Fester 22-Punkte-Pending-Slot im 48-Punkte-Button | Kein zweites Antippen während `sending`/`busy`; Entwurf, Fokus und UTF-16-Grenzen unverändert |
| Nachrichtensuche | Kurze Reaktion von Randfarbe/-breite | Keine Einblendkaskade oder Neuinszenierung alter Nachrichten beim Scrollen |
| Neutrale KI-Arbeitsphase | Kompakte Statuszeile, Pending und sichtbares „Bitte nicht erneut senden.“ | Nur redundante Arbeitsdetails optional klappbar |
| Freigabe, Warnung, Fehler oder Ergebnis-Einschränkung | Erklärung sofort vollständig sichtbar; Guidance bei Freigabe, Attention bei Fehler | Keine versteckten Kosten-/Auftragswarnungen, keine Successanimation für eine bloße Antwort |
| Antwort wird tatsächlich gestreamt, noch ohne Text | Kleine Pending-Zeile im Nachrichtenbereich | Keine Animation einzelner Zeichen oder künstliches Tippen |
| Antworttext trifft ein | Ruhiger statischer Hinweis auf die noch unvollständige Antwort | Kein fertiges Ergebnis oder gespeicherter Workflow behauptet |
| Gespeicherter Agent-Zwischenstand ohne Streamflag | Statische Darstellung „Abschluss nicht bestätigt“ | Ein historischer Progress-Eintrag aktiviert keine dauerhafte Arbeitsanimation |

Die Chatblasen nutzen beidseitig dieselbe zurückhaltende Lichtstaffelung: Kartengrundlage,
14→6-%-Akzent bei eigenen Nachrichten und 4→1-%-Luminanz bei empfangenen Nachrichten.
Text, Auswahl, Kopieren und vorhandene Metadaten bleiben bedienbar. Gesendet bedeutet weiterhin
serverbestätigt, nicht zugestellt/gelesen. Es wurden keine Typing-/Präsenz-/Lesesignale erfunden.

## Für Entwickler

- Nutzerchat: bestehende `DirectChatComposer`, `DirectChatConnectionStatus`,
  `DirectChatConversationState` und `DirectChatMessageBubble` auf beiden Plattformen.
  Fokus, Entwurf, Sendecallbacks und Eligibility-Regeln wurden nicht verlagert.
- Composer-Readiness und Suchmarkierung reagieren mit dem vorhandenen Micro-Motion-Token.
  Reduce Motion verwendet unmittelbare Zustandswechsel. Die iOS-Indikatortransaktion verhindert
  implizite ausgehende Player-Überblendungen; keine parallelen Pending-Loops durch Crossfade.
- `AIRequestStatusCard`/`AiRequestStatusCard` delegieren an fokussierte native
  `AIRequestStatusNotice`/`AiRequestStatusNotice`-Leaves. Der Statusslot ist 28×20 statt eines
  großen Symbolkastens. Alle bisherigen Erklärungen bleiben erhalten.
- Reine `AIRequestNoticePresentation`-/`AiRequestNoticePresentation`-Policy:
  Details nur bei `loading && !warning && !failed && !needsApproval` optional. Phasen-/Titel-
  Identität setzt Disclosure und Player zurück, nicht jeder neue Texttoken.
- Reine `AIReplyActivityPresentation`-/`AiReplyActivityPresentation`-Policy:
  Nutzernachrichten verborgen; Live-Placeholder nur bei Streamflag; teilweise Antwort statisch;
  gespeicherter Fortschritt ohne Streamflag statisch. Ein aktiver Player pro Indikator;
  nur dessen Beschriftung erhält eine kurze Transition.
- Bestehende private Bot-/Agent-Bubbles werden über diese Leaves verdrahtet. Ein Quellreview
  fand eine bestehende Paritätslücke: iOS zeigte die Agent-Folgeaktionsgruppen bereits während
  eines Streams. Sie sind nun wie auf Android bis `!message.isStreaming` ausgeblendet.
  Das ist eine UX-Grenze der Aktionsgruppen, keine neue Serverautorisierung oder Sperre nativer
  Textauswahlmenüs.
- Neue UI-Leaves mit 60/100/110-Zeilenbudgets und reine Policies mit 60-Zeilenbudgets registriert.
  Keine bestehenden Limits erhöht. Keine Zustands-/Businesslogik im Lottie-Player ergänzt.

## Für Owner: Kosten und Betrieb

Die bestehenden sechs eigenen Lottie-Dateien werden wiederverwendet: **21.617 Bytes pro
Plattform** für Artwork. Keine neue Runtimeabhängigkeit, LottieFiles-Subscription, CDN-,
Firebase-, KI- oder Activepieces-Anbindung. Die Animationen erzeugen keine zusätzlichen
Cloud-/Modellanfragen. Bestehende Betriebskosten und serverseitige Grenzen bleiben unverändert;
dieser UI-Pass ist kein neuer Eurodeckel und keine Billingprüfung.

Der Pass verbessert Zustandsverständlichkeit, nicht die gemessene Netz-/Serverlatenz des Chats.
Es wurden keine neuen Listener, Abfragen, Versandwiederholungen oder Hintergrundjobs eingebaut.

## Tatsächliche Prüfung

- Swift-Produktionspolicies: je 16 Reply-/Notice-Kombinationen sowie Stream→Text→Ende,
  gespeicherter Zwischenstand und Ergebnis-/Reconnect-Erklärung erfolgreich geprüft.
- **27/27 gezielte Android-JVM-Tests**, keine Fehler/Skips: Replydarstellung 3,
  Requestdarstellung 3, Lottie-Playbackpolicy 7, bestehende Entwurfsregeln 5 und Chat-Abbruch-Store
  9. Der Store nutzt Speicherrepository und virtuelle Zeit; keine echten Firebase-/Provideraufrufe.
  Die Entwurfsprüfungen sind SDK-freie Support-/Operationsverträge, keine native Tastaturabnahme.
- Vollständiger unsigned iOS-Debugbuild erfolgreich. Bestehender AppIntents-Metadatenhinweis
  ohne Frameworkabhängigkeit nicht blockierend. Android-Kotlin/Ressourcen/Asset-Merge und Detekt
  erfolgreich. Alle 58 Quellprüfungen plus Apple-Ressourcensyntax und Diffprüfung bestanden.
- Unabhängiger Quellreview einbezogen. Logs:
  `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/conversation-motion/` mit `ios-build.log`,
  `android-tests-build.log`, `source-guards-final.log`, `reply-policy.log`, `request-policy.log`.

## Offen

Keine gemessene native Kontrast-/Framepacing-/Energie-/VoiceOver-/TalkBack-/Tastaturabnahme.
Große Schrift, lange Texte, wechselnde Lichtwelten, echte Stream-/Reconnect-Latenz und
Navigations-/Sheet-Lifecycle müssen auf beiden Renderern separat geprüft werden. Teilstrom- und
Zwischenstandtexte wurden deutsch/englisch ergänzt; keine vollständige Lokalisierungsprüfung
aller übrigen Sprachen. Kein Nachweis pixelidentischer Darstellung oder vollständiger
End-to-End-Freigabe der gesamten App aus diesen lokalen Prüfungen.
