# SKYDOWN · Lokalisierungsleitfaden

Maßgeblich sind der [aktuelle Audit](localization-audit.md) und die
[Freigabematrix](localization-roadmap.md). Vorhandene Ressourcen sind keine Sprachabnahme.

## Language System

iOS:

- localized strings live in `*.lproj/Localizable.strings`
- SwiftUI source still contains hardcoded literals in several areas

Android:

- localized strings live in `res/values*/strings.xml`
- Compose source still contains hardcoded literals in several areas

Audit:

```bash
python3 scripts/audit_app_localization.py
python3 scripts/audit_app_localization.py --json
```

## Arbeitsreihenfolge statt Sprachversprechen

DE und EN zuerst fachlich abschließen, dann ES, FR, IT, JA, NL, PL, PT und TR
anhand derselben Kriterien prüfen. Kritische Nutzerwege:

- login/session
- Home
- AI and Agent
- Membership
- Shop/cart/orders
- Profile
- Settings
- Legal and support
- delete/logout/billing restore

## Key Rules

Use keys that are:

- stable
- descriptive
- grouped by feature
- reusable where the exact phrase is truly shared
- not coupled to temporary layout

Avoid:

- raw technical strings in UI
- duplicated near-identical keys
- hardcoded billing warnings
- placeholder text in production screens
- machine-looking fallback strings

## Terminology

Use the glossary in `docs/localization-terminology-glossary.md`.

Core terms should remain consistent:

- SKYDOWN
- Home
- AI
- Agent
- Bot
- Membership
- Plan
- Restore
- Orders
- Support
- Legal Center

Do not switch between terms such as membership/subscription/plan unless the context requires that distinction.

## Fallback Rules

Fallback copy must:

- be understandable
- avoid blame
- tell the user what to do next
- avoid exposing internal error details
- preserve trust in billing, AI, account, and legal flows

Examples of acceptable tone:

- "Bitte melde dich an, um Bestellungen zu laden."
- "Support findest du in den Einstellungen."
- "Der Status konnte gerade nicht aktualisiert werden. Bitte versuche es erneut."

Examples to avoid:

- raw exception names
- provider stack traces
- "failed"
- "invalid payload"
- unexplained "permission denied"

## Layout Safety

Before release, check:

- German labels that run longer than English
- button text in billing and order actions
- legal document titles
- Settings rows
- AI limit cards
- membership plan names
- small devices
- dynamic type/accessibility text size where supported

If a string does not fit, adjust layout or copy intentionally. Do not shrink text globally.

## Audit Interpretation

The inventory counts locale keys. It does not prove translation quality, which translations
are reached at runtime, or whether the bundled content and remote surfaces are localized.

Use audit results to:

- identify missing base and locale keys, then inspect concrete screens for hardcoded UI text
- prioritize Settings, AI, Cart, Orders, Home, Profile, and Legal
- detect missing locale expansion
- keep release notes honest

The [current audit](localization-audit.md) confirms incomplete coverage. Compare the
specific candidate before approving any fully localized language claim.

## Release Localization Checklist

- Critical flows translated and reviewed for each advertised language and platform.
- Legal titles and support routes translated.
- Billing and membership language reviewed by product/legal.
- AI limit and retry messages reviewed.
- No placeholder copy remains in visible release paths.
- Audit output attached to release notes.
