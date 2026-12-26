# SKYDOWN · Testerzugang

## Aktueller Einstieg

- **iOS:** [Öffentliche App](https://apps.apple.com/de/app/skydown/id6761268946).
  TestFlight ist ein anderer Kanal; bei Bedarf nur die freigegebene Einladung zum getesteten Build teilen.
- **Android:** Auf [skydown.de/#app](https://www.skydown.de/#app) zuerst der
  [Google-Gruppe beitreten](https://groups.google.com/g/22kydwn-android-testers), dann mit
  demselben Konto den [geschlossenen Play-Test starten](https://play.google.com/apps/testing/com.nash.skyos).
  Die Gruppe ist der konfigurierte Zugang zur Alpha. Die Website verteilt keine APK und
  macht den geschlossenen Test nicht zur öffentlichen Play-Version.

Beim dokumentierten Lesetest war der Gruppenbeitritt ohne einzelne Mailfreigabe konfiguriert;
Google Play zeigte mit dem vorhandenen Konto die Teilnahmeaktion an. Gruppenmitgliedschaft,
Play-Teilnahme und Installation sind unterschiedliche Zustände. Vor einem Tester-Aufruf
Gruppeneinstellungen, Track und Links erneut prüfen. Keine Testerlisten oder Kontaktdaten
im Repository veröffentlichen.

## 2) Tester Nachricht (Copy/Paste)

```text
Hey, teste bitte SKYDOWN 5 Minuten.

Starte ohne Vorwissen und versuche in den ersten 5 Minuten einen ersten sichtbaren Nutzen zu erreichen.

iOS: App-Store-Link oder die ausdrücklich freigegebene TestFlight-Einladung
Android: https://www.skydown.de/#app – zuerst der Testergruppe beitreten,
dann mit demselben Google-Konto den Play-Test starten

Sag mir danach bitte nur:
1) Wo du haengen bleibst
2) Was du glaubst die App macht
3) Ob du sie nochmal oeffnen wuerdest
4) Ob du dafuer zahlen wuerdest und wofuer
```

## 3) Testablauf (5 Minuten)

1. Installieren und App starten.
2. Erste Orientierung: "Was ist Skydown?"
3. Sign-up/Login falls erforderlich.
4. Ersten Kernnutzen erreichen (z. B. erster Hub-Entry/erstes relevantes Feature geoeffnet).
5. Feedback in 4 kurzen Antworten senden.

## 4) Erfolgskriterien für den Kurztest

- Mindestens 3 externe Tester durchlaufen den 5-Minuten-Test.
- Mindestens 2/3 erreichen einen ersten sichtbaren Nutzen.
- Mindestens 2/3 koennen in einem Satz erklaeren, was Skydown macht.
- Keine wiederholbaren P0-Blocker bei Install, Start oder erstem Einstieg.

Diese internen UX-Ziele sind kein Kriterium für die Google-Play-Produktionsfreigabe.
Den dafür maßgeblichen Status in der Play Console getrennt verfolgen.

## 5) Was gemessen werden soll

- Zeit bis Install
- Zeit bis Signup (falls Signup noetig)
- Zeit bis erster Nutzen
- Drop-off Punkt
- Qualitatives Feedback aus den 4 Fragen
