# Chat-Ladeweg ohne Clientupdate

## Befund und Umfang

Die vorhandene iOS-App ruft Profil und Inbox nacheinander ab. Jeder Aufruf durchläuft eine Firestore-Transaktion zur Kontolöschsperre und den persönlichen/globalen Nutzungsgrenzen. Deren drei unabhängige Reads waren zusätzlich nacheinander implementiert. Die Livefunktion wurde lesend als ACTIVE in us-central1 mit minInstances=0 und maxInstances=3 bestätigt. Kaltstart/Region sind mögliche zusätzliche Faktoren, keine gemessene Ursache des Nutzerberichts.

## Kompatible Serveränderung

In `functions/src/chat/direct-chat-handler.js` laufen die drei unabhängigen Admission-Reads in derselben Transaktion über Promise.all. Entsprechend unabhängige Reads bei Profilanlage/Kontaktanfrage parallelisiert. Keine neuen Aktionen, Payloadfelder, Rückgabeformate, Caches oder Clientänderungen. Keine zusätzlichen DB-Operationen, keine veränderten Mengenlimits. Sämtliche Reads/Checks bleiben vor den Writes und der Rückgabe. App Check, Auth, Löschbarrieren und atomare globale Kontingente bleiben erhalten.

Nicht verändert: US-Region (alte Clients nutzen diesen Endpunkt), minInstances=0 (kein dauerhaft warmer kostenpflichtiger Server), Nachrichtenzugriffsrechte, Rules, Chatdaten und Abos. Kein privater Profil-/Nachrichtencache eingeführt. Das entfernt sequentielle Warteketten, aber weder die zwei Clientcalls noch die blockierende Clientdarstellung. Keine konkrete Millisekundenverbesserung gemessen oder zugesichert.

## Verifikation und Rollout

JS-Syntax, Chat-/Shop-Schichtenguards und Whitespaceprüfung bestanden. Keine funktionalen Tests oder echten Konten-/Nachrichtenaktionen ausgeführt. Statische Checks sind kein Ersatz für funktionale Sicherheitsabnahme.

Gezielt `functions:directChat` erfolgreich bereitgestellt. Unabhängige Cloud-Functions-Metadatenprüfung bestätigt ACTIVE, Revision `directchat-00002-jev`, Updatezeit 25.10.2026, 16:36:00 UTC (17:36 Uhr Europe/Berlin), minInstances=0 und maxInstances=3 unverändert. Kein authentifizierter Funktions-/Nachrichtenaufruf oder gemessener Vorher-/Nachher-Vergleich; die Bereitstellung beweist keine konkrete Verbesserung am Gerät. Keine mobile Installation oder Storeeinreichung erforderlich. Bestehende uncommittete Kostenkonfigurationsarbeit bleibt separat erhalten.
