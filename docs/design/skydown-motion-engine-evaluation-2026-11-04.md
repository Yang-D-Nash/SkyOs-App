# Skydown: Rive, dotLottie und native Motion

Recherche vom 04.11.2026, vor einem möglichen Runtimewechsel. Keine neue Abhängigkeit,
Editoranmeldung, kostenpflichtige Aktivierung, Installation, Veröffentlichung oder Migration.

Nachtrag desselben Tages: Der Nutzer hat anschließend einen kostenlosen lokalen Rive-Pilot
freigegeben. [Umsetzung und tatsächliche Prüfgrenzen](skydown-rive-home-pilot-2026-11-04.md).
Die folgenden Aussagen beschreiben die vorherige Auswahlphase, nicht den aktuellen Paketstand.

## Ergebnis und Empfehlung

Rive ist ein ernsthafter Kandidat für **eine interaktive Skydown-Markenbühne** mit
Berührungsreaktion, zustandsabhängiger Lichtführung und gemeinsam gestalteten Übergängen.
Das ist eine produktspezifische Bewertung, kein gemessener Performancevorsprung gegenüber
unserem aktuellen Lottie-Code.

Empfohlen bleibt ein hybrides System: native SwiftUI-/Compose-Bedienung, vorhandene kleine
Statuscues und zunächst höchstens ein isolierter Rive- oder dotLottie-Pilot. Kein Komplettumbau
von Chat, Shop, Formularen oder Navigation in ein Grafikcanvas.

| Option | Geeigneter Einsatz für Skydown | Wichtige Grenze |
| --- | --- | --- |
| Native SwiftUI/Compose | Navigation, Tastatur, Auswahl, Formulare, Buttonreaktion, Medien-/Shopübergänge | Gleiche Gestaltungsregeln müssen auf beiden Plattformen gesondert implementiert und geprüft werden |
| Vorhandenes Airbnb-Lottie | Kleine bekannte Pending-/Attention-/Guidance-/Confirmation-Cues | Unsere sechs vorhandenen Dateien ersetzen keine individuell gestaltete interaktive Szene |
| Rive | Eigene reagierende Logo-/Horizon-Lichtwelt, optionales interaktives Onboarding | Zusätzliche Runtime-/Editorpipeline, Feature-/Rendererparität und Autorenkosten prüfen |
| dotLottie | Alternative für zustandsgetriebene Animationen mit offenem Format | Nicht mit unseren derzeitigen Airbnb-JSON-Playern gleichsetzen; neue Runtime und Lifecycleprüfung nötig |

Rive unterstützt native Apple- und Androidintegration, Zustandsmaschinen und Data Binding.
Apple dokumentiert einen Swift-first-Concurrency-Ansatz; Android empfiehlt seine neue
Compose-API, bezeichnet sie aber zugleich als Beta. Feature-/Rendererunterstützung kann
zwischen Plattformen abweichen. Keine automatische 1:1- oder Stabilitätsgarantie.
[Apple](https://rive.app/docs/runtimes/apple/apple),
[Android](https://rive.app/docs/runtimes/android/android),
[Featurematrix](https://rive.app/docs/feature-support).

Die aktuelle Rive-Dokumentation beschreibt außerdem GPU Canvas für 3D-Inhalte auf Apple.
Für echte Produkt-3D-Ansichten bleiben eigene 3D-Assets, Interaktionsdesign und native
Plattformprüfung erforderlich; vorhandene Merchbilder werden durch einen Runtimewechsel
nicht automatisch zu einem korrekten 3D-Produktmodell.
[GPU Canvas](https://rive.app/docs/runtimes/apple/gpu-canvas).

Auch dotLottie bietet inzwischen Zustandsmaschinen und Theming auf iOS und Android.
„Lottie ist grundsätzlich nur Abspielen, Rive ist allein interaktiv“ wäre deshalb eine
unzutreffende Vereinfachung. Unsere bestehende Integration nutzt allerdings Airbnb-Lottie,
nicht diese dotLottie-State-Machine-Runtimes.
[Interaktivität](https://docs.lottiefiles.com/en/format/dotlottie/interactivity),
[Format und Runtime-Lizenz](https://lottiefiles.com/dotlottie).

## Kosten: Editor, Runtime und Betrieb getrennt

- Rive-Runtimes sind MIT-lizenziert und kommerziell nutzbar. Das ist nicht dasselbe wie ein
  kostenloser Editorplan ohne Branding oder eine Lizenz an beliebigen Marketplace-Dateien.
  [Runtime-Lizenz](https://github.com/rive-app/rive-runtime/blob/main/LICENSE).
- Wichtige aktuelle Änderung: Rive Free kann `.riv` für die Runtime exportieren, aber mit
  kurzem Rive-Vorspann. Bezahlte Pläne exportieren ohne diesen Vorspann. Der ältere Hinweis
  „Export generell nur kostenpflichtig“ ist damit überholt.
  [Offizielle Ankündigung](https://community.rive.app/c/announcements/rive-editor-0-9-46).
- Die aktuellen Preisunterlagen nennen Cadet mit 17 US-Dollar/Sitz bei monatlicher Zahlung
  bzw. 108 US-Dollar/Sitz/Jahr bei jährlicher Vorauszahlung (9 Dollar als Monatsäquivalent).
  Kein Abo abgeschlossen; Abrechnungsbedingungen und gegebenenfalls Steuer vor Kauf erneut prüfen.
  [Preisunterlagen](https://rive.app/docs/account-admin/pricing).
- Für einen streng kostenlosen, brandingfreien Weg bleiben native Motion und unsere eigenen
  lokalen Lottie-Assets die direkte Ausgangsbasis; dotLottie ist ein zusätzlicher Prüfkandidat.
- Geplant wären vollständig gebündelte Assets ohne CDN, externe Schrift-/Bild-/Audionachladung
  oder Telemetrie. In einer solchen Architektur löst die Animation selbst keine Firebaseabfrage
  aus. CPU/GPU, Speicher, Akku und Appgröße bleiben dennoch zu messen. Kein Gesamt-Eurodeckel
  für Firebase oder die App wird dadurch geschaffen.

## Konkreter Pilot, noch nicht implementiert

Eine einzige Home-/Eintrittsszene, mit vorhandenen Skydown-Logos und realen Bildmotiven:

1. Ruhige Horizon-/Logolicht-Komposition mit klarer Typografie; kein erzwungener Introdelay.
2. Sichtbare Reaktion auf tatsächliches Drücken und Auswahl; gleiche Zustandsnamen und
   Signale auf beiden Plattformen. Keine erfundene Chatpräsenz, Zahlung oder Cloudbestätigung.
3. Native Buttons, Texte, Fokus, Navigation und Barrierefreiheit behalten ihre Zuständigkeit.
4. Reduzierte Bewegung, Energiesparen, Hintergrund und nicht sichtbare Ansichten bekommen
   statische bzw. pausierte Varianten; Lade-/Rendererfehler einen nativen Fallback.
5. Gegen dieselbe nativ/Lottie gestaltete Szene vergleichen: Release-Download-/Installgröße,
   Kaltstart, Framepacing während Scrollen und Medienwiedergabe, CPU/GPU, Speicher und Energie.

Ein neues Framework wird erst nach diesem begrenzten Vergleich und geklärten Exportbedingungen
empfohlen. Die vorhandene Artworkgröße (21.617 Bytes pro Plattform für sechs Vektoren) ist
**nicht** die Gesamtgröße unserer Lottie-Runtime und kein fairer Vergleich mit einer kompletten
Rive-Bibliothek. Veröffentlichte Herstellerbenchmarks sind keine Messwerte unserer App.

Native Grundlagen:
[SwiftUI PhaseAnimator](https://developer.apple.com/documentation/swiftui/phaseanimator),
[Compose-Animationen](https://developer.android.com/develop/ui/compose/animation/introduction).

## Stand der gleichzeitig begonnenen Cloudtitel-Arbeit

Für diese Recherche ist der begonnene Cloudtitel-Umbau eingefroren, nicht abgeschlossen.
Der aktuelle iOS-Zwischenstand ist wegen noch nicht umgestellter UI-Aufrufe **nicht buildbereit**;
Androids neue Titelbausteine sind noch unverdrahtet und ungeprüft. Die zuletzt grünen Builds
aus dem vorherigen Chat-/KI-Aktionspass gelten nicht als Nachweis für diesen neuen Zwischenstand.
Details zur Wiederaufnahme: [Cloudtitel-Arbeitsstand](skydown-ai-title-cloud-wip-2026-11-04.md).
