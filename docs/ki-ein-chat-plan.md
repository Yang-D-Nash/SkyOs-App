# KI-Seite: ein Chat für alles (Hero-Phase 9)

Entscheidung des Owners (03.12.2026): Die KI-Seite wird ein einziger Chat. Darin gebündelt:
KI-Chat, Bilderzeugung, Agent-Funktionen (Aufgaben, Notizen, Erinnerungen, Briefing),
Workflows und der Gesprächsverlauf. Die Absicht wird automatisch erkannt; ein kleiner Chip zeigt,
was passiert. Backend: die eigene FreeLLMAPI (Text, Bild, Agent – bereits live, kein bezahlter Fallback).

## Leitplanken
- Keine Feature-Logik in `functions/index.js` oder Composition Roots (`MainTabView`, `SkydownApp`): fokussierte Module, nur verdrahten.
- Bestehende Server-Funktionen weiterverwenden (`generateAiText`, `generateAiVisual`, Agent-Route über FreeLLMAPI). Kein Deploy aus dieser Arbeit.
- Kontingent-, Mitgliedschafts- und Datenschutzregeln (KI-Datenfreigabe im Profil) bleiben unverändert und greifen weiter vor jedem Senden.
- Agent-Wege folgen dem heutigen Agent-Zugang (jeder mit KI-Zugang); ohne Zugang erkennt der Router keine Agent-Absicht.
- Agent-Aktionen mit Folgen (Aufgabe anlegen, Erinnerung setzen) zeigen vor dem Ausführen einen Bestätigungs-Chip – keine stillen Seiteneffekte.
- iOS und Android paarweise; statischer Check `check_ai_unified_chat.mjs`.

## Schritte
1. **Absichts-Router** (`AIIntentRouter.swift` / `AiIntentRouter.kt`): deterministisch, DE/EN-Schlüsselwörter.
   Ergebnis: Text, Bild oder Agent (Aufgabe, Notiz, Erinnerung, Briefing). Agent-Zugang nötig für Agent.
   Erkennung ist nur ein Vorschlag: der Chip lässt sich vor dem Senden umschalten.
2. **Ein Einstieg**: Modus-Leiste (KI-Chat / Agent) und Workflows-Schalter entfallen; die Seite zeigt einen Chat.
   Workflows werden zu Startvorschlägen im leeren Chat („Ideen zum Start“).
3. **Ein Composer, drei Wege**: Senden fragt den Router; Text → bestehende Bot-Pipeline, Bild → Visual-Pipeline
   (Ergebnis inline im Verlauf mit Zoom-Hero), Agent → Agent-Pipeline mit Bestätigungs-Chip.
4. **Agent als Panel** (Owner-Entscheidung 03.12., 22:15): Agent fährt als Sheet über dem Chat hoch, vorbefüllt mit dem Entwurf; eigener Agent-Verlauf bleibt, damit Server-Aktionen, Warteschlange und Doppel-Schutz unverändert sind.
   oben („Neuer Chat“ / frühere Chats).
5. **Aufräumen**: alte Modus-Komponenten entfernen, wenn nichts mehr darauf zeigt; Strings DE/EN.
6. **Abnahme**: Gerät iOS + Android; Kontingent-Grenzen, Datenfreigabe aus, Nicht-Owner, Reduce Motion, Fehler der FreeLLMAPI.

## Stand
- [x] Schritt 1: Router auf beiden Plattformen + statischer Check.
