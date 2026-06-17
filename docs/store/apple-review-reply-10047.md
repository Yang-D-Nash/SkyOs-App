# App Review Reply - Version 1.0 Build 10047

Review context:

- Submission ID: `3b976f23-7763-4857-89a5-2b0e799086df`
- Review date: `2026-06-16`
- Review device: `iPad Air 11-inch (M3)`
- Version rejected by Apple: `1.0 (10046)`
- New build uploaded: `1.0.0 (10047)`
- Current blockers: Guideline `2.1(a)` for Sign in with Apple error, and Guidelines `5.1.1(i)` / `5.1.2(i)` for AI data-sharing disclosure and permission

## 2026-06-16 Apple Sign-In and AI Consent Hardening

Implemented for build `10047`:

- Sign in with Apple from the login screen now opens an in-app consent sheet before provider authentication can create or connect an account.
- The consent sheet requires Terms and Privacy Policy acceptance before continuing.
- The consent sheet includes an optional AI data-sharing toggle, default off, before Apple/Google provider sign-in starts.
- The AI disclosure names `Google Cloud / Vertex AI (Gemini)` and lists the data categories: AI prompts, optional file attachments, recent conversation context, account identifier, usage metadata, and AI outputs.
- If the AI toggle remains off, AI stays disabled for the account and no AI request data is sent to the third-party AI service.
- The Sign in with Apple login path now passes registration consent into the auth service, so a fresh Apple ID is no longer rejected for not using the separate Register flow.
- Fresh Apple/Google social users now receive server-side profile bootstrap, with a client-side fallback profile bootstrap after successful provider auth if the callable is unavailable but Firestore rules allow the signed-in user to create their profile.
- Previous build `10046` launch hardening is retained: default launch opens the interactive landing immediately and no longer waits for intro video playback.

Verification performed:

- Release simulator build passed on iPad Air 11-inch (M4), iPadOS 26.5 simulator.
- Fresh install and launch passed on iPad Air 11-inch (M4), iPadOS 26.5 simulator.
- Screenshot captured after launch: `/private/tmp/skydown-auth-10047-launch.png`.
- App archive `build/ios/Skydown-App-1.0-10047.xcarchive` built successfully.
- App code signature verified after archive cleanup.
- App Store Connect upload succeeded for build `10047` at 2026-06-16 15:57 CEST.
- Production `system/runtimeConfig` was checked at 2026-06-16 16:08 CEST: registrations and user writes are enabled and lockdown is disabled for App Review.

## Reply Text

```text
Hello App Review,

Thank you for the updated review details. We have uploaded a new build, 1.0.0 (10047), to address both the Sign in with Apple issue and the AI data-sharing consent issue.

For Guideline 2.1(a), the Sign in with Apple flow on the login screen has been corrected. The previous login path could treat a first-time Apple ID as an error if the account had not come through the separate registration consent flow. In build 10047, tapping Sign in with Apple first shows an in-app consent sheet, then proceeds with Apple authentication using that consent. Fresh Apple sign-in users are no longer rejected for using the login screen, and the app creates or repairs the required user profile after successful provider authentication.

For Guidelines 5.1.1(i) and 5.1.2(i), the same pre-auth consent sheet explains the data sharing before Apple/Google sign-in can create or connect an account. The sheet requires Terms and Privacy Policy acceptance, identifies the third-party AI provider as Google Cloud / Vertex AI (Gemini), and includes an optional AI data-sharing toggle that is off by default.

The disclosed AI data categories are: AI prompts, optional file attachments, recent conversation context, account identifier, usage metadata, and AI outputs. If the user leaves the AI toggle off, AI remains disabled for that account and no AI request data is sent to Google Cloud / Vertex AI (Gemini). AI features also continue to require explicit in-app consent before Bot, Visuals, or Agent requests can be sent.

The launch fix from build 10046 is retained in build 10047, so a clean install opens directly to the interactive landing screen.

We verified build 10047 with a Release build on an iPad Air 11-inch simulator running iPadOS 26.5 by uninstalling the app, installing fresh, launching successfully, and confirming the app remains responsive.

Please review the new build 1.0.0 (10047).

Thank you.
```

## App Store Connect Notes

Add this to **App Review Information** as well as the reply thread:

```text
Please review build 1.0.0 (10047).

For Sign in with Apple verification: On a clean install, open the app and choose Sign in with Apple from the login screen. Before Apple authentication begins, the app now shows an in-app consent sheet. Accept Terms and Privacy Policy to continue. The AI data-sharing toggle is optional and is off by default.

For AI consent verification: The social sign-in consent sheet identifies Google Cloud / Vertex AI (Gemini) and lists the data categories that may be sent only if the user enables AI sharing: AI prompts, optional file attachments, recent conversation context, account identifier, usage metadata, and AI outputs. If the AI toggle remains off, AI stays disabled and no AI request data is sent to the third-party AI service.

The prior launch fix is also included: build 10047 opens directly to the interactive landing screen and does not wait for intro video playback.
```
