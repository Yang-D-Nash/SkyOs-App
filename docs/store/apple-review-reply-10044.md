# App Review Reply - Version 1.0 Build 10044

Review context:

- Submission ID: `3b976f23-7763-4857-89a5-2b0e799086df`
- Review date: `2026-06-11`
- Review device: `iPad Air 11-inch (M3)`
- Version reviewed by Apple: `1.0 (10043)`
- New uploaded build for review: `1.0.0 (10044)`
- Current blocker: Guidelines `5.1.1(i)` and `5.1.2(i)` for AI data sharing disclosure and permission

## 2026-06-12 Privacy / AI Consent Fix

Implemented and uploaded in build `10044`:

- AI consent is opt-in by default on registration.
- The registration screen states that AI prompts and optional attachments are sent to `Google Cloud / Vertex AI (Gemini)`.
- The consent disclosure lists the data categories before opt-in: prompts, optional attachments, recent conversation context, account identifier, usage metadata, and AI outputs.
- Apple/Google sign-in no longer creates implicit AI consent. New social accounts are directed to the explicit registration flow.
- Existing accounts with AI disabled now see a consent card in the AI tab before any AI request can be sent.
- Backend authorization blocks AI callables unless `aiAccessEnabled` / `aiConsentGiven` are true.
- Missing legacy AI consent now defaults to disabled for non-owner accounts.
- The in-app Privacy Policy, AI Usage Notice, static privacy page, and review-account bootstrap are aligned with the same provider and data-category disclosure.

## Reply Text

```text
Hello App Review,

Thank you for the detailed guidance.

We have revised the app in the newly uploaded build 1.0.0 (10044) so that AI data sharing is explicit opt-in before any personal data is sent to a third-party AI service.

AI is now off by default for new accounts. The registration screen explains that, if the user enables AI, 22kydwn sends AI prompts, optional file attachments, recent conversation context, the account identifier, usage metadata, and AI outputs to Google Cloud / Vertex AI (Gemini) so Bot, Visuals, and Agent can respond. The user must actively enable this AI data sharing before AI features are available.

We also removed implicit AI consent from Apple/Google sign-in. New social sign-ins are directed to the registration flow, where Terms, Privacy, and AI data-sharing consent are shown before AI can be enabled.

For existing accounts where AI is not enabled, the AI tab now shows a dedicated consent card before any AI request can be sent. It identifies Google Cloud / Vertex AI (Gemini), lists the data categories, and includes an explicit "Allow AI data sharing" action. The backend blocks AI callables unless the account has AI access and AI consent enabled.

The in-app Privacy Policy and AI Usage Notice have also been updated to identify the data collected, how it is collected, how it is used, the AI provider involved, optional Agent/workflow providers where configured, retention/usage purposes, and the requirement that third-party providers provide appropriate contractual, technical, and organizational protections.

Please review the newly uploaded build 1.0.0 (10044).

Thank you.
```

## Local Evidence

- Archive: `build/ios/Skydown-App-1.0-10044.xcarchive`
- Archive app identity: `22kydwn`, `com.skydown.ios`, `1.0.0 (10044)`, `UIDeviceFamily = [1]`
- App Store Connect upload: `xcodebuild -exportArchive` succeeded on `2026-06-12 00:25 CEST`; uploaded package is processing.
- Upload warning: dSYM upload warnings for binary Firebase/gRPC frameworks only; the app package upload succeeded.

## App Store Connect Checklist

1. Wait until build `10044` finishes App Store Connect processing.
2. Open **App Store Connect -> Apps -> 22kydwn -> App Store -> iOS App 1.0**.
3. In the app version's **Build** section, select build `1.0.0 (10044)`.
4. Paste the reply text above into App Review messages or App Review Information.
5. Submit the app version for review.
