# KI: Credits, Modelle pro Aufgabe, Co-Writer-Bibliothek, Anleitung (Plan 04.12.2026)

Owner-Auftrag: Mehr KI anbieten können (Token sinnvoll nutzen, passende Modelle), den Co-Writer zu einem
persönlichen Gedächtnis machen und Nutzer, die nicht wissen, wie KI funktioniert, einfach anleiten.

Owner-Entscheidungen (04.12.):
- Kontingent: **Chat frei (Fair Use), Credits für Kreatives**, Gratis täglich, bezahlt monatlich, Crew unbegrenzt.
- Co-Writer: **persönliche Bibliothek mit Grenzen je Tarif** (Empfehlung angenommen, Grenzen anpassbar).
- Modelle: erst die Modellliste des Gateways lesen, dann pro Aufgabe zuordnen.
- Video: **nicht** anbieten. Das Gateway hat nur CogVideoX Flash (NovAI) mit 5 Videos/Tag gesamt und Wasserzeichen.

Leitplanken: Das FreeLLMAPI-Gateway gehört der anderen Session – hier nur lesen und Wünsche formulieren.
Kein Deploy aus dieser Arbeit (Functions-Änderungen deployt der Owner). iOS und Android im Paar. Keine Feature-Logik
in `functions/index.js`; neue Module unter `functions/src/`. Bestehende Datenfreigabe-, Mitgliedschafts- und
Kostenregeln bleiben vor jedem Senden wirksam.

## Ist-Stand (gelesen 04.12.)

App/Functions:
- Text, Bild, Transkription, Agent und Co-Writer senden immer `model: "auto"` an das Gateway.
- Kontingent zählt Anfragen pro Tag: Gratis 30 Text / 4 Bild / 18 Agent, Creator 120/20/70, Studio 240/40/140.
  Eine Co-Writer-Strophe mit Profil + 14.000 Zeichen Material + 2.048 Ausgabe-Token zählt wie eine Chatfrage.
- Co-Writer-Nutzung wird als `provider: "google_vertex"` protokolliert, obwohl sie über FreeLLMAPI läuft.
- Co-Writer speichert pro Person nur ein Stil-Profil (≤ 4.000 Zeichen); jede Stil-Analyse überschreibt es.
  Notizen, Bilder, Memos werden pro Anfrage aufbereitet und nicht aufbewahrt.

Gateway (Dashboard, nur gelesen):
- Monats-Token-Budget der aktiven Kette ≈ 1,1 Mrd., verbraucht 4,2 Mio. Engpass sind nicht die Token, sondern
  Raten je Anbieter (RPM/RPD) und wenige starke Modelle mit kleinen Kontingenten.
- Routing aktuell: Zuverlässigkeit 70 % · Geschwindigkeit 15 % · Intelligenz 15 %.
- **Benannte Fallback-Ketten** sind als `auto:<name>` aufrufbar (derzeit 1 Kette). Damit kann jede Aufgabe ihre
  eigene Modellreihenfolge bekommen, ohne dass die App Modellnamen kennt.
- Starke Chat-Modelle mit großem Kontingent u. a.: Qwen3.8 27B (Groq, 6 Mio./Mo, Intelligenz 98), Gemini 3.x Flash
  (je 3 Mio./Mo), Gemma 4 31B (30 Mio./Mo), GPT-OSS 120B (51 Mio./Mo über 4 Anbieter), GLM 4.7 Flash (75 Mio./Mo),
  Llama 3.3 70B (CF, 45 Mio./Mo, nur 24K Kontext).
- Einbettungen: `bge-m3` (mehrsprachig, 8K Token, Cloudflare 10K Neurons/Tag geteilt), `gemini-embedding-001`
  (1.000/Tag).

## 1. Credits (umgesetzt lokal, 04.12.)

Owner-Entscheidung nach Marktvergleich (ChatGPT/Gemini: normales Chatten praktisch frei; Suno gratis 50 Credits/Tag,
Pro 10 $ = 2.500/Monat; Leonardo gratis 150 Token/Tag; Higgsfield ab 19 $ = 270 Credits): **Chat frei, Credits für
Kreatives.**

| Aktion | Credits |
| --- | --- |
| Chatfrage | 0 (Fair Use: Gratis 100, Creator 300, Studio 600 pro Tag) |
| Co-Writer ohne Material (Reime, Hook, Strophe, Punch, Check) | 5 |
| Co-Writer mit Material, Bild-Modus oder Stil-Analyse | 10 |
| Agent-Aktion / Automation | 5 / 10 |
| Bild erzeugen | 10 |

| Tarif | Credits |
| --- | --- |
| Gratis | 50 pro Tag (füllt sich täglich auf) |
| Creator (4,99 €) | 1.500 pro Monat |
| Studio (9,99 €) | 4.000 pro Monat |
| Owner, Crew (Rolle admin → internal_team) | unbegrenzt |

Umsetzung: reines Modul `functions/src/ai/credits.js`, gebucht in der bestehenden Transaktion von
`authorizeAiUsage`; Tagestopf im Nutzungsdokument des Tages, Monatstopf in `users/{uid}/aiCredits/{monat}` (nur
Server). Ersetzt die Anfrage-Limits je Art; Level-Limits, Spam-Bremse, globaler Tagesdeckel und Geldbudgets bleiben.
Rückschalten ohne Deploy: `adminConfig/aiRuntime.creditsEnabled = false`. Pro Nutzer anhebbar über
`users/{uid}.aiCreditAllowance`. Apps zeigen „34 von 50 Credits heute“ / „… diesen Monat“ / „Unbegrenzt“ und im
Co-Writer „Kostet 5 Credits“. Ältere App-Versionen erhalten weiter Restmengen in den alten Feldern.

## 2. Modelle pro Aufgabe

Functions senden statt `auto` eine Aufgaben-Kette und fallen auf `auto` zurück, wenn die Kette fehlt:

| Kette (Wunsch an die Gateway-Session) | Aufgabe | Reihenfolge-Idee |
| --- | --- | --- |
| `auto:chat` | Chat, Captions, FAQ | schnell + großes Kontingent: GPT-OSS 120B/20B, GLM 4.7 Flash, Gemma 4, Llama 3.3 70B |
| `auto:cowriter` | Co-Writer (Deutsch, Reime, JSON) | Intelligenz zuerst: Qwen3.8 27B, Gemini 3.x Flash, Gemma 4 31B, GPT-OSS 120B |
| `auto:vision` | Bildbeschreibung im Co-Writer | Gemini Flash, Qwen3.8 (Vision), Llama 4 Scout |
| `auto:agent` | Agent | Werkzeug-fähig und zuverlässig: Gemini 3.x Flash, GPT-OSS 120B, Qwen3.8 27B |

Transkription bleibt Whisper. Ketten anlegen macht die Gateway-Session; diese Arbeit ändert nur die Functions-Seite
(Kettenname je Aufgabe, Rückfall auf `auto`).

## 3. Co-Writer-Bibliothek („Dein Gedächtnis“)

**Umgesetzt lokal (04.12.):** Pfad abweichend `users/{uid}/songwritingLibrary/{entryId}` (eigene Untersammlung statt
unter `songwriting/`). Auswahl aus den jüngsten 200 Einträgen pro Anfrage, nur bei Treffern. Das Stil-Profil ist im Blatt
„Dein Gedächtnis“ sichtbar, bearbeitbar und löschbar; die Stil-Analyse schreibt es fort. Details in der Checkliste.

- Firestore `users/{uid}/songwriting/library/{entryId}`: `type` (Text, Idee, Notiz, Transkript, Szene), `title`,
  `text` (≤ 4.000 Zeichen), `tags`, `createdAt`, `updatedAt`. Nur der Server liest/schreibt (wie das Stil-Profil);
  die App nutzt Callables zum Auflisten, Speichern, Bearbeiten, Löschen.
- Grenzen je Tarif (Vorschlag): Gratis 25, Creator 250, Studio 1.000 Einträge. Medien werden nie gespeichert –
  nur Transkripte und Bildbeschreibungen.
- Speichern: „In meine Bibliothek“ an Ergebnissen, Notizen und Memo-Transkripten.
- Auswahl pro Anfrage: höchstens 6 Einträge / 6.000 Zeichen, nach Tag-/Wort-Überschneidung und Aktualität
  (kein zusätzlicher KI-Aufruf). Später optional Einbettungen mit `bge-m3`.
- Stil-Profil wird fortgeschrieben statt überschrieben (altes Profil + neue Zeilen → zusammengeführt) und ist in
  der App sichtbar und bearbeitbar.
- Nur mit KI-Datenfreigabe; „Alles löschen“; Datenschutztext (`docs/legal/privacy.md`) ergänzen.

## 4. Anleitung für Menschen ohne KI-Vorwissen

- Beim ersten Öffnen der KI vier kurze Karten:
  1. Sie weiß nur, was du ihr gibst.
  2. Je genauer, desto besser – mit schwachem und gutem Beispiel.
  3. Dein Gedächtnis: Profil und Bibliothek, du entscheidest, was drin ist.
  4. Sie kann sich irren – prüfe das Ergebnis. Dazu: was Credits sind.
- Im Co-Writer je Modus ein Beispiel im Eingabefeld und eine Zeile „Das braucht die KI“.
- „Das weiß die KI über dich“: Profil + Bibliothek an einem Ort.
- Bestehende Übung „Den KI-Chat üben“ und Co-Writer-Kurzanleitung bleiben; Texte angleichen.

## Reihenfolge

1. Credits (Server-Modul + Anzeige, iOS/Android) – lokal umgesetzt, Deploy durch den Owner. (Die vermutete
   Protokoll-Korrektur entfällt: `provider: "google_vertex"` ist bewusst der Schlüssel der Tarif-Freigabe.)
2. Kettennamen pro Aufgabe in den Functions; Wunschliste an die Gateway-Session.
3. Bibliothek + fortgeschriebenes Profil – lokal umgesetzt (04.12.).
4. Anleitung.

Jeder Schritt: statische Checks, Kompilierung, Sichtprüfung getrennt ausweisen; Checkliste nachführen.
