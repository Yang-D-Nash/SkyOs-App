# KI-Anbieter im FreeLLMAPI-Gateway: Datennutzung (Stand 05.12.2026)

Anlass: Die App schickt Chat-, Co-Writer- und Agent-Anfragen über das Owner-Gateway (FreeLLMAPI, Modell `auto`)
an wechselnde Anbieter, überwiegend in kostenlosen Kontingenten. Kostenlose Kontingente erlauben teils Training
auf Eingaben. Das ist für eine öffentliche App mit Nutzerdaten das größte offene Datenschutzrisiko.

Grundlage: öffentliche Anbieter-Dokumentation und Sekundärquellen (Web-Recherche 05.12.2026), Anbieterliste aus
`docs/legal/privacy.md` Abschnitt 4. **Keine Rechtsberatung.** Verträge/DPAs wurden nicht vollständig gelesen;
die Gateway-Konfiguration (welche Konten, welche Einstellungen) liegt bei der Gateway-Session und wurde nicht geprüft.

## Bewertung je Anbieter

| Anbieter | Training auf Eingaben (kostenlos) | Einschätzung | Nötige Aktion |
|---|---|---|---|
| Google Gemini / AI Studio (unbezahltes Kontingent) | Ja – Inhalte und Antworten zur Produktverbesserung, menschliche Prüfer möglich. **Ausnahmen:** aktives Cloud-Billing am Projekt, oder Nutzung aus EWR/Schweiz/UK (dann gelten die Paid-Bedingungen auch für das Gratis-Kontingent). | Bedingt ok | Prüfen, dass das Gateway-Projekt in Deutschland/EWR registriert ist **oder** ein Billing-Konto aktiv ist. Sonst raus aus der Kette. |
| Groq | Nein laut Vertrag/DPA; standardmäßig keine Speicherung von Inferenzdaten (bis 30 Tage nur für Missbrauch/Fehlersuche). | Ok | „Zero Data Retention“ in den Data Controls einschalten. |
| Mistral (Experiment-Plan) | **Ja, standardmäßig**, abschaltbar. „Labs“-Modelle trainieren unabhängig vom Opt-out. | Ok nach Opt-out | Im Admin Console → Privacy das Training ausschalten; keine Labs-Modelle verwenden. |
| OpenRouter (Gratis-Modelle) | Je nach Unteranbieter **ja**; laut Sekundärquelle etwa die Hälfte der Gratis-Modelle. | Nur mit Filter | In den Konto-Einstellungen „Anbieter, die trainieren dürfen“ für Gratis- **und** Bezahlmodelle ausschalten (oder ZDR erzwingen). Folge: weniger Gratis-Modelle verfügbar. |
| NVIDIA (build.nvidia.com, API Trial) | Unklar; Trial-Bedingungen erlauben laut Forum ggf. Nutzung zur Produktverbesserung. Trial ist für Test/Prototyp gedacht, nicht Produktion. | Nicht für Produktion | Aus der Produktionskette nehmen, bis Trial-Bedingungen (Abschnitt 3.3) geprüft sind. |
| Cloudflare Workers AI | Nein – kein Training, keine Verbesserung ohne ausdrückliche Zustimmung; Verarbeitung nur solange nötig. | Ok | AI-Gateway-Logging bei Cloudflare nicht einschalten. |
| Zhipu / Z.ai (GLM) | Unklar: API-Zusatzvereinbarung soll keine Speicherung/kein Training vorsehen (nicht selbst gelesen); Konzern in China, Datenstandort unklar; Vorfall Sept. 2026 (ZCode lud Arbeitsdaten ohne Zustimmung hoch). | Nicht vertretbar | Aus der Kette für Nutzerdaten entfernen, bis DPA, Standort und Übermittlungsgrundlage geklärt sind. |

## Empfehlung

1. **Sofort (Gateway-Session, keine App-Änderung):** Zhipu und NVIDIA aus den Ketten für Chat, Co-Writer, Vision
   und Agent nehmen; Mistral-Training ausschalten; Groq-ZDR einschalten; OpenRouter-Trainingsfilter setzen.
2. **Google:** Standort/Billing des Gateway-Projekts bestätigen. Ist das nicht sicher, Billing aktivieren
   (Gratis-Kontingent bleibt, Daten fallen unter Paid-Bedingungen) oder Google aus der Kette nehmen.
3. **Danach App/Recht:** `docs/legal/privacy.md` Abschnitt 4/5 und das In-App-Sheet „Deine Daten im KI-Chat“
   auf die verbleibenden Anbieter anpassen (Anbieterliste, „kein Training auf deinen Eingaben“ erst dann zusagen,
   wenn 1. und 2. erledigt sind). `AVV_VERARBEITER_REGISTER.md` um die Anbieter ergänzen.
4. **Vor öffentlichem Start:** DPAs/AVV je verbleibendem Anbieter ablegen und Drittlandübermittlung (USA:
   Data Privacy Framework bzw. SCC) dokumentieren – Anwalt.

## Quellen

- Google: https://ai.google.dev/gemini/terms
- Groq: https://console.groq.com/docs/your-data, https://console.groq.com/docs/legal/customer-data-processing-addendum
- Mistral: https://help.mistral.ai/en/articles/347614-can-i-opt-out-of-my-input-or-output-data-being-used-for-training,
  https://docs.mistral.ai/admin/monitor-comply/privacy-data-controls
- OpenRouter: https://openrouter.ai/docs/guides/privacy/provider-logging, https://openrouter.ai/docs/guides/features/zdr,
  https://www.truefoundry.com/blog/openrouter-free-models-whats-actually-free-and-what-it-costs-you
- NVIDIA: https://forums.developer.nvidia.com/t/clarification-on-trial-api-use/334275
- Cloudflare: https://developers.cloudflare.com/workers-ai/platform/privacy/
- Z.ai: https://docs.z.ai/legal-agreement/privacy-policy, https://standardcompute.com/providers/z-ai,
  https://www.theregister.com/security/2026/09/22/zai-says-sorry-for-slurping-up-your-code-open-sources-zcode/5298300
