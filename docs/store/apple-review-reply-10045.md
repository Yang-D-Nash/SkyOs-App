# App Review Reply - Version 1.0 Build 10045

Review context:

- Submission ID: `3b976f23-7763-4857-89a5-2b0e799086df`
- Review date: `2026-06-13`
- Review device: `iPad Air 11-inch (M3)`
- Version rejected by Apple: `1.0 (10044)`
- New build to upload: `1.0.0 (10045)`
- Current blocker: Guidelines `5.1.1(i)` and `5.1.2(i)` for AI data sharing disclosure and permission

## 2026-06-14 AI Consent Hardening

Implemented for build `10045`:

- AI access now requires both `aiAccessEnabled == true` and `aiConsentGiven == true`.
- Missing legacy AI consent now resolves to `false` for non-owner accounts on iOS, Android/shared mapping, and backend bootstrap/repair paths.
- Existing or review accounts with AI access but no explicit AI consent now see the AI consent card before any Bot, Visuals, or Agent request can be sent.
- The AI consent card identifies `Google Cloud / Vertex AI (Gemini)` and lists the data categories before opt-in: prompts, optional attachments, recent conversation context, account ID, usage metadata, and AI outputs.
- User opt-in updates both account AI access and AI consent metadata with timestamp and source.
- Owner/Admin account-access changes no longer set user AI consent on the user's behalf.
- Backend AI limits/callable access now treat AI as enabled only when both access and consent are explicitly true.

## Reply Text

```text
Hello App Review,

Thank you for the detailed guidance. We have uploaded a new build, 1.0.0 (10045), that further hardens AI data-sharing consent.

In build 10045, AI features require both account AI access and explicit user AI consent before any Bot, Visuals, or Agent request can be sent. If a user account does not already have explicit AI consent, the AI tab shows a consent screen first. This screen identifies the third-party AI provider as Google Cloud / Vertex AI (Gemini), lists the data categories that may be sent, and requires the user to tap "Allow AI data sharing" before AI is enabled.

The disclosed data categories are: AI prompts, optional file attachments, recent conversation context, account identifier, usage metadata, and AI outputs. The app states that nothing is sent to the AI provider until the user allows this sharing.

We also updated the legacy account handling and backend authorization. Missing legacy AI consent now defaults to disabled for non-owner accounts, and backend AI execution only treats AI as enabled when both AI access and AI consent are explicitly true. Owner/Admin account access changes do not create user AI consent on the user's behalf.

The in-app Privacy Policy, AI Usage Notice, and public Privacy Policy identify the collected data, collection method, use, provider, optional configured automation providers, retention/usage purposes, and third-party protection requirement.

Please review the new build 1.0.0 (10045).

Thank you.
```

## App Store Connect Notes

Add this to **App Review Information** as well as the reply thread:

```text
For AI review: Sign in with the review account, open the AI tab, and the app will show the AI data-sharing consent screen before any AI prompt can be sent if consent is not already enabled. The screen names Google Cloud / Vertex AI (Gemini), lists the data categories, and includes the explicit "Allow AI data sharing" action.
```
