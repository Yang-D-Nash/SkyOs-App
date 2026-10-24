# Einstellungen: Bereiche sichtbar statt versteckt

## Geändert

Die bisherigen Menü-/Dropdown-Einstiege für Mein Konto, Meine Werkzeuge und Verwaltung
sind auf beiden Plattformen direkt sichtbare Karten. Bestehende Rollensichtbarkeit bleibt
erhalten: Konto immer, Werkzeuge bei Anmeldung, Verwaltung nur bei Owner-Flag.
Das sind Präsentationsbedingungen, keine neu eingeführte Berechtigungsautorität.

- Adaptive Spalten mit ungefähr 145 Punkten/dp Mindestbreite, bei großer Schrift eine
  Spalte; Titel umbrechbar, keine Schrumpftypografie oder festes Zeilenlimit.
- Icon plus lesbarer Name, Auswahlhäkchen zusätzlich zu Farbe/Rahmen. Bestehende
  Selection-Bindings/Callbacks statt neuer Navigation oder eigener Kontozustände.
- Erklärung des aktiven Bereichs bleibt erhalten; iOS-Erklärung DE/EN lokalisiert.
- iOS-Benachrichtigungsaktion nutzt vorhandenen Brand-Button (Erlauben primär,
  Systemeinstellungen sekundär); Android-Systemverwaltung als klarer OutlinedButton.
  Kein neuer App-Toggle, kein simulierter Systemstatus und keine Berechtigungsänderung.

## Grenzen

Nicht das gesamte Settings-System neu gestaltet. Android zeigt weiterhin einen
Boolean-Systemstatus; iOS besitzt mehrere konkrete Berechtigungszustände. Keine
behauptete Funktionsparität dieser Zustandsmodelle. Große Legacy-Settings-Roots und
weitere Formulare sind weiterhin schrittweise zu modularisieren.

Keine neuen Downloads, Listener, Cloudschreibvorgänge oder Frameworks. Keine Installation.
Geräteabnahme für kleine Breiten, sehr große Schrift, Auswahl-/Accountwechsel,
VoiceOver/TalkBack und Rückkehr aus Systemeinstellungen bleibt offen. Keine Funktionstests.

## Technischer Nachweis

Gerätefreier Gesamtcheck bestanden (`/tmp/skyos-settings-nav-quality.log`),
erweiterter Komponenten-Guard zusätzlich bestanden. iOS unsignierter Debug-Build
`BUILD SUCCEEDED` (`/tmp/skyos-settings-nav-ios.log`); Android Release-Kotlin
`BUILD SUCCESSFUL` (`/tmp/skyos-settings-nav-android.log`). Keine visuelle Abnahme.
