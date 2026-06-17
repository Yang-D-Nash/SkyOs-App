# App Review Reply - Version 1.0 Build 10043 Follow-Up

Review context:

- Submission ID: `3b976f23-7763-4857-89a5-2b0e799086df`
- Review date: `2026-06-11`
- Review device: `iPad Air 11-inch (M3)`, `iPadOS 26.5`
- Version reviewed: `1.0 (10043)`
- Current blocker: Guidelines `5.1.1(i)` and `5.1.2(i)` for AI data sharing disclosure and permission

## 2026-06-12 Privacy / AI Consent Fix

Implemented changes for the next upload:

- AI consent is opt-in by default on registration.
- The registration screen now states that AI prompts and optional attachments are sent to `Google Cloud / Vertex AI (Gemini)`.
- The consent disclosure lists the data categories before opt-in: prompts, optional attachments, recent conversation context, account identifier, usage metadata, and AI outputs.
- Apple/Google sign-in no longer creates an implicit AI consent. New social accounts are rejected into the explicit registration flow.
- Existing accounts with AI disabled now see a consent card in the AI tab before any AI request can be sent.
- Backend authorization continues to block AI calls unless `aiAccessEnabled` / `aiConsentGiven` are true.
- Missing legacy AI consent now defaults to disabled for non-owner accounts.
- The in-app Privacy Policy, AI Usage Notice, static privacy page, and review-account bootstrap are aligned with the same provider and data-category disclosure.

## Reply Text - Guidelines 5.1.1(i) / 5.1.2(i)

```text
Hello App Review,

Thank you for the detailed guidance.

We have revised the app so that AI data sharing is explicit opt-in before any personal data is sent to a third-party AI service.

In the next build, AI is off by default for new accounts. The registration screen now explains that, if the user enables AI, 22kydwn sends AI prompts, optional file attachments, recent conversation context, the account identifier, usage metadata, and AI outputs to Google Cloud / Vertex AI (Gemini) so Bot, Visuals, and Agent can respond. The user must actively enable this AI data sharing before AI features are available.

We also removed implicit AI consent from Apple/Google sign-in. New social sign-ins are directed to the registration flow, where Terms, Privacy, and AI data-sharing consent are shown before AI can be enabled.

For existing accounts where AI is not enabled, the AI tab now shows a dedicated consent card before any AI request can be sent. It identifies Google Cloud / Vertex AI (Gemini), lists the data categories, and includes an explicit "Allow AI data sharing" action. The backend blocks AI callables unless the account has AI access and AI consent enabled.

The in-app Privacy Policy and AI Usage Notice have also been updated to identify the data collected, how it is used, the AI provider involved, optional Agent/workflow providers where configured, retention/usage purposes, and the requirement that third-party providers provide appropriate contractual, technical, and organizational protections.

Please continue reviewing the revised build.

Thank you.
```

## Local Evidence

- App archive exists: `build/ios/Skydown-App-1.0-10043.xcarchive`
- Archive app identity: `22kydwn`, `com.skydown.ios`, `1.0.0 (10043)`, `UIDeviceFamily = [1]`
- Archive metadata records App Store upload success for uploaded build number `10043` at `2026-06-04T10:59:35Z`
- Remote production config check on `2026-06-07`: `appConfig/paymentMethods.aiSubscriptions` is currently empty/missing. This is a blocker because build `10043` disables StoreKit loading until this remote config is enabled.
- Promoted IAP PNGs are `1024 x 1024`, unique, and not byte-identical to the app icon:
  - `store-assets/in-app-purchases/creator-monthly-promotional-1024.png`
  - `store-assets/in-app-purchases/ai-studio-monthly-promotional-1024.png`
- Signed 5.2.3 evidence ZIP exists:
  - `build/review-10043/apple-review-5.2.3-evidence-pack-10043-SIGNED.zip`

Do not upload `build/review-10043/INCOMPLETE_DO_NOT_UPLOAD_missing-signed-artist-documents-10043.zip`.

## App Store Connect Checklist Before Replying

1. Open **App Store Connect -> Apps -> 22kydwn -> App Store -> iOS App 1.0**.
2. In the app version's **Build** section, select the processed revised build `1.0.0 (10043)`. This must be attached to the App Store version submission, not only available in TestFlight.
3. In the active draft submission, confirm that the app version item shows build `10043`, then use **Submit for Review** from the draft submission.
4. For promoted In-App Purchases, use the lowest-risk path: remove the optional App Store promotional image / promotion from both subscription products unless App Store promotion is actually needed right now.
5. If keeping promoted IAPs instead of removing them, upload the two unique PNGs above and confirm each product has a different image.
6. Fix production Firebase config before resubmitting. Current remote state has no `aiSubscriptions`, so StoreKit products will not load in build `10043`.
7. At minimum, set these fields on `appConfig/paymentMethods` with merge semantics:

```json
{
  "aiSubscriptions": {
    "enabled": true,
    "iosCreatorProductId": "com.skydown.ai.creator",
    "iosStudioProductId": "com.skydown.ai.studio",
    "iosAppAppleId": "6761268946"
  }
}
```

If saving through the Owner UI instead of Firestore Console, also fill the required Stripe Creator/Studio Price IDs before enabling, because the UI validates them.

8. Confirm the native IAP products exactly match the shipped code:
   - Creator Monthly: `com.skydown.ai.creator`
   - AI Studio Monthly: `com.skydown.ai.studio`
9. Confirm Paid Apps Agreement is active under **Business** in App Store Connect.
10. Confirm both subscriptions have complete metadata, pricing, localization, review screenshot, subscription group, and at least one country/region availability.
11. Add the IAP/subscription products to the same draft submission if App Store Connect shows them as ready to submit.
12. Attach `build/review-10043/apple-review-5.2.3-evidence-pack-10043-SIGNED.zip` again under **App Review Information**.
13. Add App Review notes that the subscriptions unlock AI/productivity quota and do not unlock Spotify, YouTube, or third-party media catalogs.

## Reply Text

```text
Hello App Review,

Thank you for the clarification.

We have corrected the App Store Connect submission for version 1.0 and selected the revised binary build 1.0.0 (10043) in the current app-version submission, rather than relying on TestFlight processing.

For Guideline 2.3.2, we corrected the promoted In-App Purchase metadata. The previous promotional images that matched the app icon or duplicated another promoted item have been removed from App Store promotion. If any promoted In-App Purchase remains visible, it now uses a unique 1024 x 1024 image that represents the associated subscription product.

For Guideline 2.1(b), we verified the native StoreKit product identifiers and App Store Connect subscription configuration for:

- com.skydown.ai.creator
- com.skydown.ai.studio

The subscriptions are configured for App Store sandbox review, the Paid Apps Agreement is active, and the products are attached to the submission where App Store Connect requires review with the app version.

For Guideline 5.2.3, we attached documentary evidence again in App Review Information. The evidence shows our rights/permissions and control for the app's artist content, backend, catalog, and discovery surfaces. The app does not provide unauthorized access to third-party streaming catalogs; subscriptions unlock our own AI/productivity features, not Spotify, YouTube, or third-party media access.

Please continue reviewing version 1.0 with build 10043.

Thank you.
```

## Apple References

- Submit app versions: https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-app
- Promoted In-App Purchase image guidance: https://developer.apple.com/app-store/promoting-in-app-purchases/
- IAP information and promotional image dimensions: https://developer.apple.com/help/app-store-connect/reference/in-app-purchase-information
- Troubleshooting IAP sandbox availability: https://developer.apple.com/documentation/technotes/tn3186-troubleshooting-in-app-purchases-availability-in-the-sandbox
