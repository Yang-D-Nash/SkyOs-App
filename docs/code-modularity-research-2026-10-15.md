# Codehygiene: Launch und Home-Briefing

## Offizielle Grundlagen, recherchiert am 15.10.2026

- [Apple: Managing model data](https://developer.apple.com/documentation/swiftui/managing-model-data-in-your-app):
  Datenmodell von Darstellung trennen; Observation kann UI-Abhängigkeiten gezielter abbilden.
  Ableitung: Werte-/Präsentationsmodell ohne SwiftUI/UIKit/Firebase, Rendering separat. Keine
  pauschale ObservableObject-Migration ohne Prüfung der vorhandenen Lebenszyklen.
- [Apple: Local packages](https://developer.apple.com/documentation/xcode/organizing-your-code-with-local-packages):
  geeignete Verantwortlichkeiten zuerst identifizieren, dann lokale Packages mit expliziten
  Abhängigkeiten verwenden. Hier zunächst kohärente Quelldateien; noch keine Packagegrenzen behaupten.
- [Google: Architecture recommendations](https://developer.android.com/topic/architecture/recommendations):
  UI-/Datenschicht, Repositories, unidirektionaler Datenfluss, lifecyclegebundene Beobachtung und
  injizierte Abhängigkeiten. Empfehlungen an das Produkt anpassen, nicht jeden Teil maximal abstrahieren.
- [Google: Modularization](https://developer.android.com/topic/modularization):
  Module kapseln Verantwortung und Sichtbarkeit; sinnvolle Granularität statt Module pro Einzelview.

Apple-Inhalte zusätzlich am offiziellen Dokumentations-Markdownendpunkt gelesen. Google empfiehlt
auch Tests; Betreiberentscheidung dieses Arbeitsstands bleibt ohne Testsuiten. Build/static guards
sind kein gleichwertiger Ersatz für Regression-/Sicherheits-/Performanceabnahme.

## Umgesetzt

1. Nicht mehr referenzierte private alte LaunchLandingView samt exklusiven Hilfstypen entfernt:
   ca. 1041 Zeilen alte UI. Originalassets und Introvideo nicht gelöscht. In Git-Diff wiederherstellbar.
2. AVPlayerLayer-/UIView-Brücke in IntroVideoSurface.swift separiert. LaunchScreenView bleibt
   Phasenrouter/Intro-Lebenszyklus, ArrivalView verantwortet die interaktive Startoberfläche.
   LaunchScreenView von 1315 auf 238 Zeilen reduziert.
3. FounderBriefingPresentation/Mode/Feedback und textbasierte Exportnormalisierung ohne UI-SDK in
   eigene fokussierte Datei. ResultSheet/lesbare Darstellung in eigener SwiftUI-Datei. HomeView
   von 2524 auf 2213 Zeilen reduziert. Sichtbarkeit nur modul-intern erweitert, nichts public.
4. Ungenutzte InterfaceWeight→DisplayWeight-Konvertierung nach der Systemschriftmigration entfernt.
5. Statischen Guard für fünf betroffene Module ergänzt: SDK-/Transportgrenzen, fokussierte
   Dateibudgets und Wiederkehr der alten Landingtypen. Er ist gezielte Textprüfung, kein allgemeiner
   Dependencygraph oder Beweis vollständiger Modularität.

## Grenzen und nächste Refactorings

HomeView bleibt groß: Briefing-Netzwerkaufruf/Parsing und zustandsgebundene Orchestrierung müssen
noch in einen injizierbaren Service/Stateholder. Dieses Paket verschiebt diese Logik nicht bloß
in eine Viewextension. Settings, VideoHub, CartView und functions/index.js bleiben weitere Hotspots.
Noch keine neuen Swift-Packages/Gradle-Module, CI-Jobänderung, globale Concurrency-Migration oder
vollständige Dead-Code-Analyse. Android in diesem iOS-Paket unverändert.

## Verifikation und Auslieferung

`node scripts/check_launch_briefing_boundaries.mjs`, bestehender Shopguard, Diffprüfung und
vollständiger iOS-Debugbuild. Logs: `/tmp/skyos-iphone-20261015.QGZGEM/code-hygiene-modules-ios.log`
und `/tmp/skyos-iphone-20261015.QGZGEM/code-hygiene-modules-final-ios.log`.
Keine Testsuiten, Geräte-/Screenshotabnahme, Installation, Git-Push oder Cloud-/Store-Rollout.
Bestehende uncommittete Arbeit bleibt erhalten; Änderungen auf main, nicht automatisch gesichert
oder veröffentlicht. Eine kleinere Datei beweist kein unverändertes Laufzeitverhalten.
