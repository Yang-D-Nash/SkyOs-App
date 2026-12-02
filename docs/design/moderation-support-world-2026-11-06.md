# Moderation und Support als Skydown-Arbeitswelt

Lokaler Stand vom 06.11.2026. Keine Installation, kein Commit/Push, keine Liveänderung,
keine echten Nachrichten oder Moderationsaktionen. Veröffentlichter Build 10060 bleibt geschützt.

## Für Owner / Supportteam

### Moderation

- Administration-Lichtwelt mit Horizontnaht, vorhandenen Workspaceheadern und ruhigen
  Reportkarten. Grund und Datum bleiben lesbar; keine dreizeilige Abschneidung des Meldungsgrunds.
- „Zu prüfen“ statt einer irreführenden pauschalen Offen-Kennung: Nicht abgeschlossene
  unbekannte Statuswerte bleiben prüfbedürftig und werden nicht als abgeschlossene Fälle ausgegeben.
- Die Detailansicht erklärt den Ablauf und den begrenzten, eingereichten Ausschnitt. Weiterhin
  maximal fünf übermittelte Nachrichten, keine neue Einsicht in vollständige private Nutzerchats.
- Vor einer Entscheidung werden Meldungs-ID, gespeicherte Revision, Zugriffsrevision,
  Entscheidung und Begründung eingefroren. Die Bestätigung wird vor dem Aufruf verbraucht und
  gegen den aktuellen Stand geprüft. Neue Eingaben oder andere Meldungen werden nicht übernommen.
- Die native Entscheidung bleibt ausdrücklich zweistufig; eine Chatkontosperre bleibt als
  destruktive Aktion erkennbar und betrifft nicht automatisch Shop oder andere Appbereiche.
- Ungespeicherte Begründungen erhalten einen bestätigten Rückweg: weiter bearbeiten oder
  verwerfen. Während einer laufenden Moderationsoperation wird nicht erneut bestätigt/verlassen.
- Bestätigte Entscheidung und anschließendes Nachladen sind getrennt. Scheitert nur die
  Listenaktualisierung, bleibt die Schreibbestätigung erhalten; keine irreführende Aufforderung,
  die Entscheidung nochmals auszuführen. Android meldet den Abschluss nun vor diesem Nachladen,
  wie der bestehende iOS-Pfad. Beide behalten den bestätigten Zustand für den Folgefehler.

### Support-Eingang / Zuweisungen

- Header bleibt auch bei gefüllten Listen aussagekräftig, mit rollenpassender Administration-
  oder Connection-Welt. Kontext → alternativer E-Mail-Kontakt → Aktualisieren/Neue Anfrage →
  Rückmeldungen → Anfragen. Aktualisieren ist auf iOS nicht mehr am Listenende versteckt.
- Native Karten verwenden gemeinsame Titelrollen und ruhige Flächen. Lange Anliegen können
  vollständig aufgeklappt und gelesen werden, statt abgeschnitten zu sein.
- „Unterhaltung öffnen“ bleibt die klare Hauptaktion. Zuweisungsentwürfe bleiben pro Ticket;
  bekannte aktive Zustände bieten Zuweisung/Schließen an, unbekannte Zustände nicht mehr pauschal.
- Schließen einer Anfrage bleibt eine separate Bestätigung und löscht keinen Verlauf. Bestehende
  Rollen-, Revisions- und Zielkontoprüfungen des Servers bleiben die letzte Autorität.

## Für Kunden / Gesprächsteilnehmer

- Ungesendete Supportnachrichten werden beim Zurückgehen nicht still verworfen. Die Abfrage
  bezieht sich auf genau die betroffene Unterhaltung, aktuelle Zugriffsrevision und denselben Text.
- Laufendes Senden blockiert den geschützten Rückweg; bloßes Nachladen nicht. Androids alte
  Leseantwort kann nach dem Zurückgehen keine geschlossene Unterhaltung wieder sichtbar machen.
- Accountwechsel setzen Entwurf-/Bestätigungszustände zurück. Die neuen Prüfungen verwenden
  auf beiden Plattformen exakte UTF-16-Gleichheit, auch bei unterschiedlich kodierten Akzenten.
- Anfrage, Übernahme und Live-Erreichbarkeit bleiben unterschiedliche Zustände. Keine neue
  Live-, Push-, Besetzungs- oder Wartezeitgarantie. Support bleibt in diesem Umfang manuell aktualisiert.

## Architektur, Bewegung und Kosten

Gepaarte SDK-freie `ChatWorkspaceContext`, `ChatWorkspaceLeaveRequest` und
`ChatModerationDecision` gehören zum Chatfeature. Sie besitzen keine Berechtigungs-, Netzwerk-
oder Finanzautorität. `SupportRequestActions` ist lediglich UI-Verfügbarkeit, kein Rollencheck.

Neue Reportkarten und native Discard-Bestätigungen sind wert-/callbackbasierte UI-Blätter.
Die iOS-Discard-Bestätigung hat einen separaten Präsentationsanker, um nicht mit der eigentlichen
Moderationsentscheidung um denselben Dialoganker zu konkurrieren. Die bestehenden nativen
Disclosures, reduzierte Bewegung und endlichen Android-Listenübergänge bleiben im Einsatz.
Keine neue Animationsbibliothek, Lottie-/Rive-Datei oder Dauerdekoration.

Store/ViewModel behalten Schreib-/Requesthoheit; Repositories/Services behalten Transport und
Zugriffssicherung. Der Android-Moderationswrite verlangt jetzt ausdrücklich den erwarteten Report
und dessen Revision, statt erst später eine beliebige aktuelle Detailauswahl zu verwenden.

Keine zusätzliche automatische Aktualisierung, kein Polling, kein neuer Listener oder Queryumfang,
keine neuen Cloudfunktionen/Rules/Indizes. Das bestehende Nachladen nach einer Entscheidung bleibt.
Kein Eingriff in Preise, Abos, Limits oder Billing. Der Schritt ist kein Firebase-Eurodeckel.

Die iOS-Discard-Bestätigung fragt ihren Owner beim tatsächlichen Bestätigen über einen Callback
nach dem aktuellen Kontext/Text/Busy-Zustand, statt eine beim Rendern kopierte Prüfsicht zu verwenden.
Android liest im entsprechenden Callback den aktuellen ViewModelstand und die aktuellen Statewerte.

## Autorisierte lokale Prüfung

Nur simulierte Daten, tatsächliche SDK-freie Modelle/Stores/ViewModels und Speichertransporte:

- Swift: 293 Assertions zu Leave-/Entscheidungsregeln: leerer/geänderter Entwurf, Busy,
  Meldungs-/Revisions-/Zugriffswechsel, unbekannter Status, ungültige Entscheidung, UTF-16-Grenze
  einschließlich Emoji und kanonisch ähnlich aussehenden, aber anders kodierten Eingaben.
- Swift tatsächlicher `ChatModerationStore`: falsche Revision/Begründung ohne Write, Doppelaufruf,
  Schreibbestätigung vor fehlgeschlagenem Nachladen und verspätete Antwort nach Zugriffswechsel.
- Bestehende Swift-Supportstores erneut gegen Speichertransporte: sechs Write-/Recoveryfälle,
  getrennte Schreib-/Leseantwort, wiederverwendete Retry-ID, Reset und verspätete Leseantworten.
- Android: 15 gezielte JVM-Tests (3 Interaktionsregeln, 3 tatsächliche Moderations-ViewModelfälle,
  9 Support-ViewModelfälle einschließlich Rückkehr während eines noch offenen Reads).
- Native Debug-/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich, getrennt im Evidenzordner
  dokumentiert. Die bisherige nicht blockierende AppIntents-Metadatenwarnung ohne AppIntents-
  Abhängigkeit bleibt sichtbar. Kompilierung ist keine Geräte-/Backendabnahme.
- 87 registrierte Quellguards und Whitespaceprüfung erfolgreich. Neue SDK-freie Modelle haben
  100-Zeilen-Budgets, Reportkarten 80 und Discardblätter 60; vorhandene Chatgrenzen bleiben erhalten.

Geschützte 10060-Artefakte erneut per SHA-256 geprüft, unverändert:

- IPA: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- AAB: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`

Arbeitsstand weiterhin uncommitted auf `main`; bestehender letzter Commit `78b2a292`.
Keine Remote-CI-/GitHub-Actions-Ausführung oder Storefreigabe aus diesem Schritt.

Reproduktion der Swift-Prüfungen:

```sh
bash scripts/tests/run-moderation-support-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/moderation-support-world/swift
```

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/moderation-support-world/`.

## Offene Abnahme / klare Grenzen

Native Sicht-, Tastatur-, Großschrift-, VoiceOver-/TalkBack-, Dialog-, Swipe-/Hardware-Back- und
Navigationstests sind offen; keine Pixelidentität behauptet. Bestätigungen sind lokal geprüft,
nicht auf einem Gerät bedient. Neue/angepasste Editorhinweise bleiben im bestehenden deutschen
Chattextsystem; eine vollständige zusätzliche Sprachabnahme ist nicht erfolgt.

Die neuen Entwurfssicherungen schützen die beschriebenen Rückwege, sind aber keine dauerhafte
Speicherung für Appbeendigung, Prozessverlust oder sämtliche globalen Navigationseinsprünge.
Die Form zum Erstellen einer Supportanfrage behält ihren bisherigen Entwurfsvertrag innerhalb
der geöffneten Übersicht. Keine allgemeine neue Autosave-Funktion.

Unklare tatsächliche Serverantworten können weiter nur durch serverseitige Revision/Zugriffsprüfung
und bewusstes Neuladen geklärt werden. Lokale Guards ersetzen weder Rules-/Backendtests noch
eine Abnahme echter Sperren, Zuweisungen, Versand-/Pushzustände oder Multi-Geräte-Konflikte.
Katalogpflege und Rollen-/Aboeditoren bleiben die nächsten separaten Admin-Abgleichblöcke.
