# Lokale Node-22-Zahlungsprüfung — 09.11.2026

**Die lokale Prüfung unter der deklarierten Node-Hauptversion ist bestanden.**
Die Veröffentlichung des neuen Gesamtstands bleibt nicht freigegeben.
Dieser Lauf ergänzt den [vorherigen Node-24-Nachweis](local-payment-recheck-2026-11-09.md).

- **Laufzeit:** Node v22.23.4, macOS arm64. Nur die offizielle portable Binärdatei aus dem
  [Node-22-Archiv](https://nodejs.org/dist/v22.23.4/) nach Yotta entpackt.
  Archiv-SHA256 `c9e1dbc748b33ed2d14f42445191ecaf14c56259c7a9a26d0042c49ec2b66428`
  gegen die [offizielle Prüfsummenliste](https://nodejs.org/dist/latest-v22.x/SHASUMS256.txt)
  geprüft; lokale Code-Signaturprüfung bestanden. Keine Systeminstallation, kein PATH-Wechsel.
- **Zahlungstests:** 342 bestanden, 0 fehlgeschlagen, 0 übersprungen; dieselben 18 Testdateien.
  Vier fokussierte Quellprüfungen und Syntaxprüfung von 139 Backendmodulen bestanden.
  Die zuvor bestandenen 86 Swift-Sandboxclient-Fälle wurden nicht erneut ausgeführt.
- **Isolation:** Testprozesse mit bereinigter Umgebung und gesperrtem Netzwerk.
  Vor dem Teststart wurden der verweigerte Netzwerkzugriff und der verweigerte Zugriff
  auf das persönliche Codex-Verzeichnis überprüft. Keine echten Anbieterfälle oder neuen Emulatorfälle.
- **Quellen und Artefakte:** Backend-Fingerprint vor/nach Prüfung und gegenüber dem Node-24-Lauf
  identisch: `d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed`.
  Original-IPA und -AAB von Build 10060 erneut SHA256-identisch.
- **Evidenz auf Yotta:** `/Volumes/SkyOS-Workspace/IDE/PaymentNode22-20261109.TwJ986/attempt-2/`,
  insbesondere `summary.json` und `payment-local.log`. Zahlungsfälle am 09.11.2026
  zwischen 00:48:35 und 00:49:16 Uhr (Europe/Berlin).

**Offen:** isolierte Anbieterumgebung, 37 echte Anbieterfälle und kompatibler Serverrollout.
Die lokale macOS-Prüfung belegt die Node-Hauptversion, nicht die tatsächlich bereitgestellte
Cloud-Runtime, Anbieterrechte oder Live-Kompatibilität. Kein Push, Deployment, Kauf oder App-Update.
