# Technische Recherche und erste Umsetzung

Stand: 13. Oktober 2026. Ziel: bestehende 22kydwn-Marke, neue Produktqualität; keine Behauptung eines feststehenden „2027-Standards“.

## Befunde im Repository

- iOS: SwiftUI, AVFoundation und Firebase AI. Der letzte Build vor dieser KI-Änderung war erfolgreich; den neuen Build separat prüfen.
- Android: Compose, Kotlin Multiplatform und Media3 1.8.0. Die gemeinsame Logik sollte wiederverwendet werden, nicht das native UI durch ein neues Cross-Platform-Framework ersetzt werden.
- KI-Text: Beide Clients verwenden direkt Firebase AI Logic mit `gemini-3.5-flash-lite`. Die UI signalisiert Streaming, die bisherige Anfrage wartete jedoch auf die komplette Antwort. Der Backend-Textpfad existiert zusätzlich mit anderen Modellvorgaben. Modell-, Budget- und Promptregeln sind deshalb nicht durchgängig an einer Stelle.
- Chat-Verlauf wird in Textprompts eingebettet. Direkte Textantworten liefern derzeit keine serverseitige Usage-Snapshot zurück. Die vorhandenen serverseitigen Limits sind damit nicht automatisch ein Schutz für diesen direkten Pfad.
- Musik/Video enthalten externe Embeds und eigene Medien. Diese haben unterschiedliche Rechte, Playerfähigkeiten und Lebenszyklen; ein Spotify- oder TikTok-artiges UI darf das nicht verschleiern.

## KI: empfohlene Zielarchitektur

Ein klarer Chat statt zahlreicher gleichrangiger Modi; Aufgaben wie Releaseplanung, Text und Visuals als verständliche Einstiege. Antwortdarstellung, Gesprächsspeicher, Modelladapter, Zugriffs-/Budgetprüfung und Aktionsausführung getrennt halten. Strukturierte Gesprächsrollen und Systemanweisungen ersetzen langfristig das Zusammenkleben des Verlaufs. Firebase dokumentiert bereits [Mehrturn-Chat](https://firebase.google.com/docs/ai-logic/chat) und [Textstreaming](https://firebase.google.com/docs/ai-logic/generate-text).

Modellwechsel nicht pauschal nach Aktualität: Qualität, Latenz, Kosten und benötigte Fähigkeiten pro Aufgabe testen. Das vorhandene [3.5-Flash-Lite-Modell](https://ai.google.dev/gemini-api/docs/models/gemini-3.5-flash-lite) ist nicht bloß wegen des alten UI veraltet. Konfiguration sollte versioniert und rückrollbar sein. Schreibende Agent-Aktionen benötigen Berechtigungsprüfung, Vorschau/Freigabe und idempotente Ausführung; Modelltext ist keine Autorisierung.

Die [Firebase-Produktionscheckliste](https://firebase.google.com/docs/ai-logic/production-checklist) empfiehlt stabile Modelle, Remote Config beziehungsweise Server-Promptvorlagen, App Check, Authentifizierung und Ausgaben-/Ratenbegrenzung. Sie kündigt verpflichtendes App Check für AI Logic ab **2. November 2026** an. Das tatsächliche Enforcement im Live-Projekt wurde nicht geprüft. Vor Release müssen Auth-, Abuse- und Kostenregeln für direkten UND serverseitigen Zugriff verifiziert werden.

## Musik und Video

Spotify dient als UX-Vorbild: Entdecken, Suche, Sammlung, Warteschlange und beständiger Miniplayer. Datenrechte und Playback bleiben jedoch getrennte Fähigkeiten. [Spotifys Quota-Modi](https://developer.spotify.com/documentation/web-api/concepts/quota-modes) müssen vor einem breiten API-Feature geprüft werden; eine schöne Oberfläche macht eingeschränkte APIs nicht verfügbar.

Eigene/lizenzierte Videos: native Wiedergabe mit klarer Player-Ownership, Audio-Fokus, Unterbrechungen und Freigabe beim Verlassen. [Apple empfiehlt](https://developer.apple.com/documentation/avfoundation/observing-playback-state-in-swiftui), Playbackobjekte nicht beiläufig im View-Rendering zu erzeugen; kontinuierliche Zeitupdates benötigen geeignete Beobachter. Für kurze eigene Clips kann [Media3-Preloading](https://developer.android.com/media/media3/exoplayer/preloading-media/preloadmanager/concepts) benachbarte Medien priorisieren. Erst Speicher-/Datenverbrauch und Geräteverhalten messen, dann einsetzen.

Für YouTube bleiben der [offizielle IFrame-Player](https://developers.google.com/youtube/iframe_api_reference) und dessen Steuerungsgrenzen maßgeblich. Kein Extrahieren externer Videos für einen selbstgebauten Player. Lange Videos und kurze Clips brauchen unterschiedliche Navigation, nicht einen pauschalen Endlosfeed.

Androids [Media3-Releaseübersicht](https://developer.android.com/jetpack/androidx/releases/media3) nennt aktuell 1.11.1 als stabile Version. Upgrade von 1.8.0 zunächst separat mit Migrations- und Wiedergabetests prüfen; noch keine Versionsänderung vorgenommen.

## UI, Motion und Messung

Bestehende Design-Tokens konsolidieren. Native Transitionen zuerst, zusätzliche Animationsbibliotheken nur für konkrete, nachweisbar benötigte Szenen. [Liquid Glass](https://developer.apple.com/documentation/TechnologyOverviews/adopting-liquid-glass) gezielt in der Bedienebene einsetzen, nicht flächendeckend hinter Inhalten. Reduce Motion, Kontrast, große Schrift, VoiceOver/TalkBack und Tastatursteuerung gehören zur Abnahme.

Messen: Zeit bis zum ersten sichtbaren Antworttext, Gesamtlatenz, Fehler-/Abbruchquote, Playbackstart, Rebuffering, Speicher, Scroll-Ruckler und Kosten pro erfolgreicher Aufgabe. Keine kosmetischen Typing-Simulationen oder erfundenen Erfolgszustände. KI-Evals mit deutsch/englischen Creator-Aufgaben, unvollständigen Anfragen, manipulativen Dokumenten, gesperrten Aktionen und Wiederholungen anlegen. Erst gemessene Baselines festhalten, dann Zielwerte setzen.

## In dieser Iteration lokal umgesetzt

- Echtes Textstreaming in beiden Clients mit begrenzter UI-Update-Frequenz.
- Antwort stoppen: Request-Kontext ungültig machen, laufende Task/Coroutine abbrechen, bereits sichtbaren Text als gestoppt kennzeichnen. Keine gestoppten Antworten als abgeschlossene Ergebnisse im Verlauf speichern.
- Cancellation nicht als Servicefehler umdeuten. iOS-Visual-Retry nach Abbruch verhindern.
- Bestehende iOS-Serviceimplementierungen bleiben über eine kompatible Default-Methode nutzbar; Tests dafür ergänzt.

Ein Stop beendet die lokale Verarbeitung; er garantiert keine Rückerstattung oder sofortige serverseitige Beendigung bereits gestarteter Providerarbeit. Änderungen noch nicht veröffentlicht. Neue App-Builds, Tests und ein echter Streaming-Test in einer isolierten Testumgebung sind vor Release erforderlich.

## Verifikationsstand dieser Iteration

- iOS-Simulator-Build erfolgreich. Beide neuen Service-Kompatibilitäts-/Cancellation-Tests sind im Simulator erfolgreich.
- Swift-Syntax, deutsche/englische Stringdateien und Diff-Whitespace geprüft.
- Android-Kompilierung des Streaming-Umbaus erfolgreich in einer temporären Kopie ohne Release-Signierschlüssel. Gradle/JDK mussten zunächst geladen werden. Die Konfiguration meldet veraltete AGP-Opt-outs (`android.builtInKotlin=false`, `android.newDsl=false`); eine gesonderte Migration ist Teil der Framework-Arbeiten, kein ungeprüfter Schalterwechsel.
- Kein echter Modellaufruf zur Verifikation, keine Cloud-Konfigurationsänderung und kein Deployment vorgenommen.

## Zweiter Schritt: begrenzter Gesprächskontext

Beide Clients behalten die aktuelle Nutzerfrage vollständig und wählen innerhalb eines 12.000-Zeichen-Anfragebudgets die jüngsten vollständigen Nachrichten aus. Überschreitet die Nutzerfrage 10.000 Zeichen, wird vor dem Senden eine verständliche Meldung angezeigt. Die Serviceadapter schneiden übergroße Eingaben nicht mehr stillschweigend ab. Tests für Reihenfolge, volle aktuelle Anfrage und Größenlimits ergänzt. Das bleibt ein Übergangsadapter mit Textverlauf, noch keine Migration auf native Gesprächsrollen. Die Build-/Testprüfung dieses neuen Schritts erfolgt separat.

## Dritter Schritt: sichtbarer KI-Einstieg

Betreiberreferenzen: Gemini, ChatGPT und Claude für den fokussierten Assistenten; Apple-Fotos-/Galerie-Anmutung für die zukünftigen Medienbereiche. Bestehende Marke beibehalten, keine originalgetreue Kopie fremder Oberflächen. Nicht behaupten, dass diese Referenzprodukte oder ein allgemeiner „2027-Standard“ bereits vollständig umgesetzt sind.

Der leere KI-Start zeigt jetzt einen ruhigen Willkommenstext, drei aufgabengerechte Einstiege und einen dauerhaft sichtbaren Composer. Vorschläge füllen ausschließlich den Entwurf. Der zusätzliche schwebende Composer-Knopf entfällt; Modus-, Visual- und Detailfunktionen bleiben über den Composer erreichbar. Auf beiden Plattformen gemeinsame DE/EN-Texte und größere Touchflächen. Bestehender Android-Visual-Flow-Test an den neuen Einstieg angepasst; Instrumentierungstest noch nicht ausgeführt.

Der Build-/Unit-Testlauf mit diesem neuen Einstieg war erfolgreich: vier iOS-Tests im Simulator, drei Android-Kontexttests. Die danach ergänzten Mindestgrößen/Accessibility-IDs sind syntaktisch geprüft; vollständigen Lauf vor Release wiederholen. Screenshots auf kleinen/großen Geräten, Light/Dark und großer Schrift sowie echte Streaming- und UI-Flow-Tests fehlen noch. Musik, Video/Galerie und weitere Appmodule sind noch nicht visuell überarbeitet.
