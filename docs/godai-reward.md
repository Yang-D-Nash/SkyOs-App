# Godai · freiwilliger Tagesbonus über AdMob

Lokaler Backend-Vertrag, standardmäßig **aus**. Keine SDK-Integration, Anzeigenbuchung,
Live-Konfiguration, Indexfreigabe oder Auslieferung durch diese Änderung. Das ist kein
Kauf, kein Geldguthaben, kein Pro-Zugang und keine Erhöhung des Betreiberbudgets.

## Angebot und App-Anbindung

1. Nur beim bestätigten Godai-Tageslimit im Free-Tarif anbieten. Die App beschreibt vor jedem
   Anzeigenstart die Aktion und den Umfang: freiwillig eine Rewarded Ad abschließen, einmalig
   fünf zusätzliche Nachrichten bis 00:00 UTC. Normale Nutzung, Ablehnen und Überspringen
   bleiben möglich. Werbe-/Datenschutzfreigaben, Altersregeln und die getrennte Zustimmung zur
   KI-Nutzung vor Aktivierung prüfen. Das Feld `consent` dokumentiert nur die Entscheidung
   für diese Anzeige, keine pauschale Einwilligung in Datenverarbeitung.
2. Nach expliziter Zustimmung und bei bereitstehender Anzeige den Callable `beginGodaiReward`
   mit Firebase Auth, gültigem App Check und exakt `{"consent":true}` aufrufen. Keinen Nutzer,
   Tarif, Betrag oder Beleg schicken. Nur bei erfolgreicher Antwort
   `{customData, expiresAtMillis, bonus: 5}` fortfahren. Der laufende Versuch bleibt an das
   ursprüngliche Konto und dessen Sitzung gebunden; bei Wechsel abbrechen. Ohne Ticket keine
   Anzeige. Ein abgebrochener Versuch blockiert ein neues Ticket bis zum Ende des Zeitfensters.
3. Vor dem Anzeigen den unveränderten einmaligen Wert `customData` im SDK setzen:
   [Android](https://developers.google.com/admob/android/ssv) über
   `ServerSideVerificationOptions.Builder().setCustomData(...)`, dann
   `ad.setServerSideVerificationOptions(...)`; [iOS](https://developers.google.com/admob/ios/ssv)
   über `ServerSideVerificationOptions().customRewardString` und
   `ad.serverSideVerificationOptions`. **Kein** `user_id`, keine UID, kein Chatinhalt. Das
   Ticket nicht speichern, wiederverwenden oder protokollieren.
4. Der lokale SDK-Callback darf nur „Bestätigung ausstehend“ anzeigen. Er gewährt nichts.
   Kein automatischer Chatversand, kein direkter Firestore-Zugriff: Beim nächsten ausdrücklich
   ausgelösten Senden entscheidet die normale Serverprüfung. Ein verspäteter Callback darf
   keine Nachricht, Wiederholung oder erneute Anzeige auslösen. Vor Liveeinsatz die
   Statusanzeige und einen Supportweg für ausbleibende Bestätigung abnehmen.

## Server und Einrichtung

- Voraussetzung im Godai-Textpfad: `GODAI_TEXT_MODE=production`. Free-Nachrichten
  laufen ausschließlich über `freellmapi`, auch nach dem Bonus. Die Freigabe für
  kostenpflichtige Pro-Modelle und deren Betreiberbudget sind hier keine Voraussetzung.
- Zusätzlich `GODAI_REWARDED_ENABLED=true` und `GODAI_REWARDED_AD_UNITS` mit bis zu acht
  kommagetrennten numerischen Ad-Unit-Suffixen. Keine vollständigen SDK-IDs, Platzhalter,
  Test-Units oder Wildcards in Produktion. Fehlende oder ungültige Konfiguration sperrt den Pfad.
- In AdMob pro freigegebener Einheit den SSV-Callback auf die HTTPS-URL der Funktion
  `godaiAdmobSSV` ohne eigene Query setzen. Reward-Item `godai_messages`, Betrag `5`.
  Die URL muss unverändert durch Proxy/Ingress gelangen. Nur GET; Signaturprüfung vor
  Firestore. Keine selbst gelieferten Schlüssel, kein Ereignis aus der App.
- Vor der Freigabe müssen die serverexklusiven Rules und der Collection-Group-Index
  `godaiRewards.nonceHash` aktiv sein; die [TTL-Konfiguration](https://firebase.google.com/docs/firestore/query-data/configure-indexes-json)
  für `godaiRewardClaims.expireAt` separat bestätigen. Abschalten über das Reward-Flag
  blockiert auch offene Rückmeldungen. Beim geplanten Rückbau zuerst Angebote ausblenden
  und offene Versuche auslaufen lassen.

## Grenzen, Daten und Ausfälle

Die Ausgabe prüft Konto, Löschsperre, KI-Zustimmung, Schreibsperren, den kanonischen
Free-Tarif und `users/{uid}/godaiMonths/{YYYY-MM}`. Erforderlich sind genau zehn
Tagesnachrichten, noch kein Bonus und mindestens fünf Plätze bis zum Monatslimit von
15. Bei bereits elf Nachrichten im Monat gibt es daher kein Angebot. Nur das
Tageslimit steigt um fünf. Monatslimit, Anfragen pro Minute und übrige
Schutzgrenzen bleiben bestehen. Die Gutschrift liest und verändert das gemeinsame
Budget für kostenpflichtige Modelle nicht. Frühere Pro-Reservierungen bleiben bei
einem Tarifwechsel erhalten. Die fünf zusätzlichen Free-Nachrichten reservieren
jeweils 0 EUR für Modellaufrufe und erlauben keinen kostenpflichtigen Ersatzweg.

`users/{uid}/godaiRewards/current` enthält höchstens einen aktuellen Versuch, den
SHA-256-Hash eines zufälligen 256-Bit-Tickets und Zeiten, nach Erfolg nur Tag und
Status. Ticketlaufzeit zehn Minuten, zwei Minuten Zustellpuffer, keine Ausgabe in den
letzten zwölf Minuten des UTC-Tages. Keine Übertragung auf den Folgetag. Der nächste
Versuch ersetzt den alten; die bestehende rekursive Kontolöschung entfernt die privaten
Nutzerdokumente. Ingress- und Cloud-Logaufbewahrung für Callback-URLs separat prüfen.

Der Server prüft [AdMob SSV](https://developers.google.com/admob/android/ssv) mittels
ECDSA/SHA-256 über die unveränderte Query vor `signature` und `key_id`. Schlüssel kommen
ausschließlich vom Google-Schlüsselserver, mit begrenzter Antwortgröße und sechs Stunden
Cache. Nur erlaubte Einheit, Betrag, Item, signierter Zeitstempel und exakter Ticketbezug
sind zulässig. Die Transaktion prüft erneut Tarif, Zustimmung, Kontozustand, UTC-Tag
und Zähler, verbraucht das Ticket und setzt ausschließlich `bonus`
von 0 auf 5. Der globale Deduplizierungseintrag `godaiRewardClaims/{sha256(transaction_id)}`
enthält nur einen Ablaufzeitpunkt nach 24 Stunden, keinen UID-Bezug. [TTL](https://firebase.google.com/docs/firestore/ttl)
löscht asynchron; ihre Verzögerung verlängert keine Berechtigung.

Signierte Wiederholungen und endgültig nicht berechtigte Rückmeldungen erhalten HTTP 200
ohne erneute Gutschrift, ungültige Anfragen 4xx, vorübergehende Schlüssel-/Datenbankfehler
503. Google versucht nur begrenzt erneut. Vor Aktivierung die [Reward-Richtlinien](https://support.google.com/admob/answer/7313578?hl=en),
Zustellung bei parallelen Anfragen, Löschung und Tarifwechsel, Support, Datenschutz,
Kosten für öffentliche HTTPS-Aufrufe, Firestore-Lese-/Schreibzugriffe und TTL-Löschungen
prüfen. Keine Erlöse oder Kostendeckung angenommen.

Die lokalen synthetischen Node-Tests liegen in
`functions/test/godai-reward-ssv.test.js` und `functions/test/godai-reward-store.test.js`.
Sie verwenden lokale Schlüssel, injizierte Antworten und einen Speicheradapter; kein
Nachweis für echte Google-Callbacks, parallele Firestore-Transaktionen oder Geräteverhalten.
