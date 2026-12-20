# Mindestbuild für Skydown

Der App-Einstieg auf iOS und Android verwendet die bestehende Firebase Remote Config. Es gibt keine neue Function, keine Änderung an Rules und keine Konfiguration, die durch einen App-Upload automatisch live geht.

| Plattform | Mindestbuild | Im öffentlichen Store bestätigter Build |
| --- | --- | --- |
| iOS | `app_ios_minimum_build` | `app_ios_store_available_build` |
| Android | `app_android_minimum_build` | `app_android_store_available_build` |

Beide Werte einer Plattform müssen als positive Dezimalzahlen aus Remote Config vorliegen. Blockiert wird nur, wenn der bestätigte Store-Build mindestens dem Mindestbuild entspricht und der installierte Build darunter liegt. Fehlende, ungültige oder widersprüchliche Werte aktivieren keine Sperre. Verglichen werden `CFBundleVersion` und Android `versionCode`, nicht die Marketingversion.

## Späteres Freischalten durch den Betreiber

1. Einen Build mit diesem Update-Bildschirm auf der jeweiligen Plattform abnehmen und veröffentlichen. Bereits veröffentlichte Builds ohne diese Logik können durch diesen Mechanismus nicht nachträglich gesperrt werden.
2. Mit einem normalen Konto und kompatiblem Gerät verifizieren, dass der Zielbuild in allen betroffenen Ländern und Nutzergruppen tatsächlich installierbar ist. Ein interner oder geschlossener Test, eine Review-Freigabe oder ein noch laufender gestaffelter Rollout genügt für eine globale Sperre nicht.
3. Erst danach das Wertepaar nur für die bestätigte Plattform setzen. Die andere Plattform bleibt unabhängig. Die Store-Links sind fest im Client hinterlegt, nicht frei konfigurierbar.
4. Rücknahme: Mindestbuild der betroffenen Plattform entfernen oder auf `0` setzen. Die App prüft beim Start und bei Rückkehr in den Vordergrund. Der konfigurierte Fetch-Cache beträgt eine Stunde, Firebase kann zusätzlich drosseln. Offline kann eine bereits aktivierte Sperre bis zu einem erfolgreichen Abruf bestehen bleiben; eine Rücknahme wirkt daher nicht sofort auf allen Geräten.

Dies ist eine App-weite UI-Sperre im unterstützten Client, keine serverseitige Autorisierung oder Abschaltung für ältere Binärversionen. Die bestehenden Backend-Schutzmechanismen bleiben unverändert.

## Lokale Abnahme

Debug-Build 10062 wurde für den iPhone-Simulator und Android-Emulator kompiliert. Beide Artefakte enthielten denselben Videokatalog wie das Backend. Die lokalen Einstiege simulieren `Mindestbuild:bestätigter Store-Build`: iOS per `SIMCTL_CHILD_SKYDOWN_UI_TEST_UPDATE_BUILDS`, Android per Debug-Intent-Extra `ui_test_update_builds`. Die Fixture ersetzt den Remote-Config-Abruf und ist für Release-Starts nicht zugänglich.

Mit installiertem Build 10062: `10063:10063` zeigt den Update-Bildschirm; `10063:10062` und `10062:10062` lassen den normalen Einstieg zu. Die Store-Links wurden angezeigt, nicht ausgelöst. Die Live-Konfiguration und eine signierte Store-Version wurden nicht geprüft oder geändert.
