# An SKYDOWN mitarbeiten

Dieses Repository ist privat. Für Änderungen sind Zugriff und ein freigegebener
Arbeitsauftrag nötig. Die App wird nativ mit SwiftUI und Jetpack Compose entwickelt;
gemeinsame Modelle und Verträge liegen in `shared/`.

## Einstieg

1. Lies den [Dokumentationsindex](docs/README.md), die [Architektur](docs/architecture.md)
   und die [Modulgrenzen](docs/module-boundaries.md).
2. Folge dem Setup für [iOS](docs/ios.md), [Android](docs/android.md) oder
   [Firebase](docs/backend.md). Nutze den Gradle-Wrapper des Projekts und für die
   Functions die Node-Version aus `functions/package.json`. Lokale SSD- und
   SDK-Pfade gehören nicht in die Versionsverwaltung.
3. Halte Änderungen klein und prüfbar. Prüfe bei einem gemeinsamen Nutzerablauf
   beide Plattformen. Aktualisiere die zugehörigen Verträge, Ressourcen und
   Handbücher, wenn sich Verhalten oder Voraussetzungen ändern.

## Vor der Übergabe

```bash
git diff --check
./scripts/ci_local_gate.sh --static-only
python3 scripts/audit_app_localization.py --check-complete-coverage
python3 scripts/audit_app_localization.py --check-account-checkout-support
node scripts/check_production_package_localization.mjs
```

Diese Prüfungen ändern keine Live-Systeme und starten keine Builds, Installationen
oder funktionalen Tests. In der Übergabe angeben: Was wurde geändert, welche
Plattformen und Sprachen sind betroffen, welche Prüfung lief tatsächlich, was
bleibt offen? Die [CI-Anleitung](docs/ci.md) trennt Prüfungen am eigenen Rechner
von GitHub Actions. Ein Push kann Actions auslösen.

Absender, Aktionen, Auswahlzustände und Fehlermeldungen gehören ins jeweilige
Sprachpaket. Keine sichtbaren Texte direkt in SwiftUI- oder Compose-Code setzen.
Übersetzungen mit Platzhaltern behalten Typ und Position der Argumente.
Der [Sprachfreigabeplan](docs/localization-roadmap.md) beschreibt die Abnahme für
alle zehn App-Sprachen.

Commit, Push, signierter Build, Installation, Firebase-Deployment und
Store-Veröffentlichung sind getrennte Schritte. Die [Release-Checkliste](docs/release-checklist.md)
beschreibt die Freigabe. Melde Sicherheitsprobleme über den in [SECURITY.md](SECURITY.md)
beschriebenen privaten Weg.
