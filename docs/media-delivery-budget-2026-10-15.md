# Medienauslieferung: sparsamer Ausbau

Status: Vorgaben für kommende Medienänderungen, keine bereits umgesetzte Komplettpipeline.

- Originale bleiben Produktionsmaterial; App-Auslieferung erhält separate optimierte Dateien.
- Statische Markenlogos bleiben gebündelt. Wechselnde Werke/Pieces können aus Storage kommen.
- Listen laden Thumbnails; Detailbilder erst bei Bedarf. Zielwerte zunächst 100–250 KB für
  Vorschaubilder, 300–800 KB für große Ansichten; Qualitätskontrolle entscheidet, keine pauschale
  Verschlechterung oder harte Zusage für jedes Motiv.
- Videos zeigen zunächst Poster. Keine automatisch heruntergeladenen 4K-Heroloops. Vollständige
  Wiedergabe nur nach bewusster Auswahl; vorhandene Provideranbindung nicht blind ersetzen.
- Gerätespeicher und Transfer getrennt begrenzen: begrenzter Diskcache mit Verdrängung, keine
  unbegrenzten Downloads oder Hintergrundplayer. Cacheverhalten noch durchgängig zu implementieren.
- Upload-UI soll optimierte Größe, Fortschritt, Abbruch und Ersatzbild zeigen. Alte referenzierte
  Dateien nicht einfach löschen; Orphans erst nach gesichertem Referenzabgleich bereinigen.
- Server-/Storage-Regeln müssen Dateityp, Größe und Rolle zusätzlich absichern. Clientkompression
  allein ist kein Missbrauchsschutz.
- 1 EUR/Monat ist derzeit nur Sparziel. Downloads, Speicher, Operationen und Verarbeitung zählen;
  konkrete Prognose braucht Bucketregion, Tarif, Dateigrößen und Abrufzahlen. Kein Kostenlimit aktiv gesetzt.
- Budgetwarnungen stoppen keine Nutzung. Aktuelle Spend Caps sind Preview, unterstützen bestimmte
  Dienste, nicht Cloud Storage, und können wegen Meldeverzögerung überschritten werden.

Quellen: [Firebase Storage](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024),
[Spend Caps](https://firebase.google.com/docs/projects/billing/spend-caps).

Dieses Paket verändert ausschließlich Typografierollen und Dokumentation. Keine Medien hochgeladen,
keine Cloudkonfiguration verändert und keine zusätzliche Bibliothek installiert.
