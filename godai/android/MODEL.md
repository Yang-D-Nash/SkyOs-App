# Godai · Android-Modell und lokale Release-Bundles

**Keine Freigabe zur Weitergabe.** Diese Abhängigkeiten sind für die lokale Entwicklung der
beiden Android-Apps vorgesehen. Der Abruf erfolgt nur durch einen ausdrücklichen Aufruf am
Entwicklungsrechner, nicht aus der App, einem Build oder einer CI-Prüfung heraus. Das Modell
benötigt für Antworten weder einen Cloud-Zugang noch eine Anmeldung bei einem Anbieter.

## Herkunft der acht Dateien

| Lokaler Name | Festgelegte Quelle |
| --- | --- |
| `genai-0.14.0.aar` | Microsoft [ONNX Runtime GenAI 0.14.0](https://github.com/microsoft/onnxruntime-genai/releases/tag/v0.14.0), Datei `onnxruntime-genai-android-0.14.0.aar` · [MIT-Lizenz](https://github.com/microsoft/onnxruntime-genai/blob/v0.14.0/LICENSE) |
| `runtime.aar` | Microsoft [ONNX Runtime Android 1.26.0](https://repo.maven.apache.org/maven2/com/microsoft/onnxruntime/onnxruntime-android/1.26.0/), Datei `onnxruntime-android-1.26.0.aar` · [MIT-Lizenz](https://github.com/microsoft/onnxruntime/blob/v1.26.0/LICENSE) |
| `model.onnx`, `tokenizer.json`, `genai_config.json`, `tokenizer_config.json`, `config.json`, `chat_template.jinja` | [ONNX Community · Qwen3-0.6B-ONNX](https://huggingface.co/onnx-community/Qwen3-0.6B-ONNX/tree/79346d370dfae34801d26993fda9ae2372900fd0/onnxruntime/cpu_and_mobile/cpu-int4-kld-block-128), Revision `79346d370dfae34801d26993fda9ae2372900fd0`, CPU INT4, Blockgröße 128 |

Die [Modellkarte der Konvertierung](https://huggingface.co/onnx-community/Qwen3-0.6B-ONNX)
verweist auf [Qwen/Qwen3-0.6B](https://huggingface.co/Qwen/Qwen3-0.6B) als Ursprung.
Das Original nennt [Apache 2.0](https://huggingface.co/Qwen/Qwen3-0.6B/blob/main/LICENSE).
Das allein klärt nicht die Nutzungsbedingungen jeder konvertierten oder mitgelieferten Datei.
Vor jeder Verteilung, auch an externe Tester, müssen Herkunft und Bedingungen des konkreten
Exports, Tokenizers, Templates und aller nativen Abhängigkeiten geprüft sowie Lizenztexte,
Urheberhinweise, gegebenenfalls Änderungsvermerke und Drittanbieterhinweise vollständig mit
dem ausgelieferten Paket bereitgestellt werden. Diese Übersicht ersetzt die Hinweise nicht.

## Bereitstellung am Entwicklungsrechner

Bereits vorhandene Dateien **nicht** erneut herunterladen. Den Inhalt des lokalen Ordners
an den acht Prüfsummen aus [model.sha256](../model.sha256) messen. Für eine neue Ablage
Node.js 24.2 oder neuer verwenden, aus dem Repository-Stamm. Die folgenden Pfade sind
Beispiele; der übergeordnete, private Ordner muss schon existieren. Mindestens 620 MB
für die acht Dateien einplanen (619.670.440 Bytes), zuzüglich Build- und Gerätespeicher.

```sh
node scripts/prepare_godai_android_model.mjs /absoluter/privater/Ordner/GodaiAssets
```

Dieser einzelne Befehl erzeugt Netzwerkverkehr zu den genannten Quellen und ihren
freigegebenen Download-Domains. Das Skript liest keine Schlüssel, Konten oder Prompts.
Es akzeptiert keine alternativen Download-URLs, verwendet HTTPS und vergleicht Dateigrößen
sowie SHA-256 mit den festen Vorgaben. Die Dateien werden zunächst in einem privaten
Nachbarordner geprüft und erst als vollständiger Satz per Umbenennung bereitgestellt.
Bestehende Ziele, auch symbolische Links, werden abgewiesen. Bei einem Abbruch durch das
Betriebssystem kann ein unvollständiger `.godai-download-…`-Ordner zurückbleiben; diesen
nicht als Modellquelle einsetzen. Nie lokale Modell- oder AAR-Dateien ins Repository einchecken.

## Offline-Build

Für beide Apps und Buildtypen kann die Ablage über
`-PgodaiModelDir=/absoluter/privater/Ordner/GodaiAssets` gewählt werden.
Ohne Angabe ist der lokale Suchpfad `../BuildCache/GodaiAssets` relativ zum Repository-Stamm.
Beide Release-Ziele verlangen die vollständige, geprüfte Ablage. Nur Debug ohne angelegte
Ablage und ohne expliziten Pfad darf auf die Werkzeug-/Guide-Variante ausweichen.
Eine Änderung an Revision, Quellen, Größen oder Prüfsummen muss separat geprüft werden.
Weder den manuellen Vorbereitungsschritt als Gradle-Abhängigkeit einbauen noch bei
fehlenden Dateien einen Online-Anbieter als Ersatz verwenden.

### Auslieferungswege

- **Play-Bundle:** `:godai_model` stellt das Modell einmalig als [Install-time AI Pack](https://developer.android.com/google/play/on-device-ai)
  neben dem Basis-Modul bereit. Die Installation enthält das Modell vollständig; weder
  Play-Core-Abruf noch eigener Download, Konto oder Modellserver sind im Antwortpfad.
  Eine isoliert kopierte Basis-APK reicht nicht aus.
- **Einzel-APK:** `assembleRelease` bettet statt des Packs die gleichen geprüften Assets direkt
  ein. Diese Variante und `bundleRelease` immer in getrennten Gradle-Aufrufen erstellen.
  Der [Release-Helfer](../../scripts/android_release_clean_build.sh) trennt beide Schritte.
- **CPU und Format:** ARM64 und x86-64 sind die unterstützten 64-Bit-Architekturen für
  die Generierung. INT4 bezeichnet die Quantisierung von Gewichten im Modell, nicht den
  Prozessor. Die übrigen Funktionen hängen nicht von einer geladenen KI-Bibliothek ab.
  Ohne geeigneten Prozessor oder ausreichend Speicher gibt es keinen Remote-Ersatz.
- **Platzbedarf:** Modell und Tokenizer sind schon vor dem Packen verlustfrei mit Gzip
  komprimiert. Die Prüfsummen beziehen sich auf die entpackten Originale. ONNX benötigt
  beim ersten Modellstart eine eigene Verzeichniskopie (ca. 511 MiB pro App) zusätzlich
  zum Installationspaket. Extraktion im IO-Kontext, ein temporärer Schreibplatz,
  Größenlimit und SHA-256 vor der atomaren Übernahme. Im Modellordner stehen keine Chats.
  App-Sandbox und Backup-Ausschluss bleiben getrennt, auch wenn beide Apps installiert sind.

### Messwerte richtig lesen

Lokale Referenz der Einzel-App mit Bundletool 1.18.3, synthetischem ARM64-Profil
(Android API 35, Sprache de-DE, 420 dpi) und einem **unsignierten** APK-Satz:

| Größe | Wert | Bedeutung |
| --- | ---: | --- |
| AAB der Einzel-App | 526,69 MiB | Enthält Varianten für mehrere Geräte, kein Nutzerdownload |
| Geschätzter Transfer für das Profil | 518.521.601 Bytes | Rund 519 MB dezimal; keine verbindliche Größe aus Play |
| Installierter Modell-Split | 487.726.428 Bytes | 465,13 MiB statt 511,20 MiB im ersten Split ohne Vorverdichtung |
| Private Arbeitskopie | ca. 511,20 MiB | Beim ersten Start einer freien Antwort, nicht für den Guide |

SKYDOWN, gleiches Profil: AAB 549,54 MiB, geschätzter Transfer 532.208.546 Bytes,
gleiche Modell-Split-Größe. Die beiden letzten Tabellenwerte addieren sich: ca. 976 MiB nur für die Modelldaten je App,
ohne Bibliotheken und anderen App-Inhalt. Nicht mit dem Arbeitsspeicher verwechseln.
Der Adapter verlangt einen 64-Bit-Prozess, mindestens 3,5 GB gemeldetes RAM, kein
Low-RAM-Gerät und beim Start mindestens 1,2 GB verfügbares RAM. Das ist eine
Zulassungsschwelle, keine Messung des maximalen Speicherverbrauchs. Ohne Modell
bleiben Guide, Rechner und Textzähler auf dem Gerät. Eine Zusage zur Qualität
freier Antworten erfordert eine getrennte, reale Geräteabnahme.

### Lokale Abnahme der Pakete

Beispiel für einen lokalen Build mit vorhandenem SDK und Cache. Ohne Release-Schlüssel
ist die explizite Debug-Signieroption nur für die lokale Prüfung von SKYDOWN gedacht.
Die Einzel-App hat hier keine Distributionssignatur. Keine dieser Dateien hochladen.

```sh
scripts/gradle_local_ssd.sh --offline --max-workers=2 -x test \
  -PallowDebugReleaseSigning=true -PgodaiDelivery=play \
  -x :androidApp:uploadCrashlyticsMappingFileRelease \
  :godaiAndroid:bundleRelease :androidApp:bundleRelease
node scripts/check_godai_release.mjs \
  godai/android/build/outputs/bundle/release/godaiAndroid-release.aab \
  androidApp/build/outputs/bundle/release/androidApp-release.aab
```

Zusätzlich die gerätespezifischen Splits mit Bundletool kontrollieren. Die Größe des AAB
ist weder der Download für ein Gerät noch der Speicherbedarf nach dem ersten Modellstart.
Vor Freigabe erste Antwort im Flugmodus, Abbruch, Speicherknappheit, App-Update und
Netzwerkverkehr auf realen Geräten prüfen. Siehe [Abnahme](../../docs/godai-local.md#abnahme-vor-einer-veröffentlichung).
