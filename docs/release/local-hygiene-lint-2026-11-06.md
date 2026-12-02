# Lokale Hygiene und WebView-Lint — 06.11.2026

Auftrag: die 72 Detektfunde des Releaseaudits bereinigen und die neun Android-Lintwarnungen
prüfen, ohne Installation, Push, Budgeterhöhung oder Liveänderungen. Arbeit auf lokalem `main`
über die SSD; bestehender Änderungsbestand bleibt erhalten.

## Befunde und Umsetzung

| Ausgangsbefund | Änderung |
| --- | --- |
| 62 `WildcardImport` | Explizite verwendete Imports in 41 Produktions-/Testdateien; keine Abhängigkeiten installiert |
| 6 `EmptyElseBlock` | Verdichtete Semikolon-/Guardausdrücke in eindeutige, mehrzeilige Kontrollflüsse überführt |
| 4 `ThrowsCount` | Zusammengehörige Identitäts-/Sitzungsvalidierung gebündelt; KI-Titelschreiben in Commitresultat, Serverlesen und Quittungsprüfung gegliedert |
| 2 `RequiresFeature` | `WEB_MESSAGE_LISTENER` unmittelbar vor Installation und Entfernung prüfen; nicht nur auf den aufrufenden Screen vertrauen |
| 7 `MissingOnRenderProcessGone` | Gemeinsamer und konsumierender WebView-Client behandeln Renderertermination, entfernen/zerstören die konkrete Instanz und melden einen Fehler statt automatischem Neustart |

Die sieben Rendererwarnungen enthielten doppelte Meldungen an denselben Stellen. Sie sind keine
sieben verschiedenen Rendererprobleme. Keine Detekt-/Lintregel oder Fehlerbehandlung pauschal
deaktiviert; `ignoreFailures=false` bleibt bestehen. Der alte gegenteilige Konfigurationskommentar
wurde berichtigt, nicht die Konfiguration geändert.

Zusätzlich drei Compilerhinweise bereinigt: unnötigen Mapcast entfernt; zwei begrenzte
UI-Zustandstypen verwenden konsistente Sichtbarkeit ihrer generierten `copy`-Methoden.
Im anschließenden Compilerpass zwei weitere Hinweise in `ExternalVideoWebPlayer.kt` entfernt:
nach dem vorhandenen Null-/Disposalguard ist die konkrete View bereits nicht-null; die beiden
folgenden Pauseaufrufe benötigen keinen Safe-Call. Kein Wegfall des Guards oder geänderter Pauseablauf.
Keine Preis-, Produkt-, Zahlungs-, Rollen-, Quoten- oder Modellbudgetwerte verändert.

## Erhaltene Sicherheits- und Finanzgrenzen

- Ungültige Künstlerhistorien bleiben auch bei unverändertem Namen ungültig; Aliasgrenzen und
  bestehende Rohhistorie werden nicht abgeschnitten oder umgeschrieben.
- Künstlerwrites prüfen denselben Kontokontext weiterhin vor, während und nach der Transaktion.
- Warenkorbaddition prüft Konto und Generation vor **und innerhalb** des bestehenden Commits.
  Produktsnapshot, Sichtbarkeit und Variante bleiben Voraussetzung. Bestehende `Result`- und
  Fehlerabbildung bleibt erhalten, einschließlich möglicher Fehler bei der Textauflösung.
- KI-Titel: erfolgreiche Transaktion allein ist keine Serverquittung. Konto, Quelle, erwarteter
  Titel, frischer bestätigter Snapshot und Servertimestamp bleiben erforderlich; Konflikt,
  Kontowechsel und bereits bestätigter Commit bleiben getrennte Fehlerfakten.
- Der Warenkorb-Quellguard wurde auf den fokussierten Sitzungshelfer angepasst und prüft nun
  zusätzlich dessen konkrete Identitäts-/Generationsbedingungen sowie beide Aufrufstellen.
  Kein Wegfall der bisherigen Produkt-/Sichtbarkeitsprüfung.

## WebView-Lebensdauer

Google verlangt, eine WebView nach Renderertermination aus der Hierarchie zu entfernen und zu
zerstören; die betroffene Instanz darf nicht wiederverwendet werden. Der Callback bezieht sich
auf die jeweils übergebene View, nicht pauschal auf andere Instanzen.
[Android: WebView-Verwaltung](https://developer.android.com/develop/ui/views/layout/webapps/managing-webview#termination-handle),
[WebViewClient-Callback](https://developer.android.com/reference/android/webkit/WebViewClient#onRenderProcessGone(android.webkit.WebView,%20android.webkit.RenderProcessGoneDetail)).

Umgesetzt sind:

- SDK-freie `WebViewRetirement`-Identitätsgrenze mit schwachen Referenzen: eine konkrete View
  kann nur einmal aufgeräumt werden; wertgleiche oder neue Instanzen sind unabhängig.
- Gemeinsamer Disposer entfernt zuerst die Instanz aus ihrer Viewhierarchie und verhindert
  doppelte Freigabe. Nach Renderertermination keine JS-, Navigations-, Pause- oder Historyaufrufe
  mehr an den toten Renderer; spätere normale Releasecallbacks sind wirkungslos.
- Managed-Views, Navigation und Pausepfad verwenden keine bereits freigegebene Instanz.
  Späte Seiten-/Fehlercallbacks eines externen Players überschreiben den Fehlerzustand nicht.
- YouTube schließt seine aktuelle Lease/Arbitratorregistrierung, erhält den letzten gespeicherten
  Checkpoint und meldet Fehler. Kein erneutes Abspielen, Seek-/Reloadautomat oder offener
  `JavascriptInterface`-Fallback. Herkunfts-/Mainframe-/Leaseprüfungen bleiben erhalten.
- Ein alter Popup-/Playercallback schließt nicht versehentlich die aktuelle Ersatzinstanz.
- Der Originalbrowser leert seine Referenz und Zurück-/Vorwärtsaktionen und zeigt einen
  verständlichen Fehler. Schließen/erneut öffnen oder externes Öffnen bleiben bewusste Aktionen.
- Featurechecks stehen an beiden Bridge-APIaufrufen entsprechend der
  [AndroidX-Feature-API](https://developer.android.com/reference/androidx/webkit/WebViewFeature).

Keine neue WebView-/Animationsbibliothek, keine globalen Timerpausen, keine Hintergrundabfrage
und kein automatisches Neuladen. Neue Rendererfehlertexte sind DE/EN vorhanden; andere Sprachen
verwenden die vorhandene Fallbacklogik.

## Lokale Nachweise

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/hygiene-lint/`.

- `verification.log`: Detekt erfolgreich, 475 JVM-Tests in 92 Testsuiten ohne Fehler/Skips;
  Produktions-, Android-Testquellen- und Shared-Host-/Metadatakompilierung erfolgreich.
- Neue Tests prüfen Identitätsfreigabe, Parallelfreigabe, KI-Titel-Commit ohne Serverquittung,
  ausstehende Doppeltipps, A→B→A, Konflikt/Quelle und Offline-/Invalid-Zustände. Sie verwenden
  ausschließlich Speicherports; kein echter Firebasewrite oder Modellaufruf.
- `lint.log`: separater stabiler Lauf erfolgreich, **keine Lintfunde**.
- `static.log`: 99 Quellguards und Apple-Ressourcen-/Backendsyntaxprüfungen erfolgreich.
- `final-gate.log`: kombiniertes Abschlussgate nach letzter Callbackabsicherung erfolgreich.
  Die damals noch zwei unnötigen Safe-Calls sind im nachfolgenden Pass bereinigt.
- `../server-endpoint-preparation/android-gate.log`: frischer kombinierter Lauf nach dieser
  Bereinigung erfolgreich (1m 45s): Detekt, gezielte JVM-Tests, Lint, Android-Testquellen und
  Shared-Host-/Metadatakompilierung. Keine Kotlin-Compilerhinweise mehr in diesem Lauf;
  der separate SDK-XML-Toolinghinweis bleibt sichtbar.
- Ein früherer Lintzwischenlauf brach mit einem FIR-Analysefehler ab, während Quellen noch
  geändert wurden; `lint-inflight-analysis.log` bleibt erhalten. Der anschließende Lauf auf
  unveränderten Eingaben war erfolgreich. Keine Lintprüfung zur Umgehung abgeschaltet.
- SDK-XML-v3/v4-Toolinghinweis bleibt separat sichtbar; kein SDK nachinstalliert oder aktualisiert.

Kein echter WebViewrenderer zum Absturz gebracht, kein Gerät/Emulator installiert oder gestartet,
kein Stream, Kauf, Modellaufruf oder Livekonto verwendet. JVM-Identitätstests und Quell-/Lintchecks
beweisen keine echte JNI-/Hersteller-WebView-/Speicherdruckabnahme. Keine neue iOS-Laufzeitänderung
in diesem Android-Hygieneschritt; kein neuer iOS-Build behauptet.

## Release und Sicherung

Die drei Server-Endpunkte aus der vorherigen [Releaseprüfung](release-readiness-2026-11-06.md)
bleiben als Freigabeblocker offen. Ihre [lokale Vertrags-/Rolloutvorbereitung](commerce-endpoint-preparation-2026-11-06.md)
ist separat dokumentiert; kein erneuter Liveinventarabruf oder Deployment. Ein sauberes lokales Gate
ist keine Veröffentlichungserlaubnis.

Git bleibt auf `main` / Basiscommit `78b2a292`, ohne neuen Commit/Push oder Actionslauf.
Bestehendes WIP, die bereits zuvor entfernte Pricingcard und alle ursprünglichen 10060-Artefakte
bleiben erhalten bzw. in ihrem bestehenden Zustand. IPA-/AAB-SHA256 erneut unverändert geprüft.
Keine geänderte Version, kein neues Releasearchiv, kein Storeupload und keine Installation.
