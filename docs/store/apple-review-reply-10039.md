# Apple Review Reply - Build 10039

## Do This Before Submitting

1. Upload build `1.0 (10039)`.
2. In App Store Connect, attach both auto-renewable subscriptions to the same app version:
   - `com.skydown.ai.creator`
   - `com.skydown.ai.studio`
3. Confirm both subscriptions are submitted for review and no longer show `Missing Metadata`:
   - App Review screenshot uploaded
   - display name and description set
   - price set
   - availability set
   - subscription group configured
4. Confirm the Paid Apps Agreement is `Active`.
5. In App Review Information, attach the 5.2.3 evidence packet or a PDF statement that build
   `1.0 (10039)` removes third-party media/catalog/discovery surfaces from the review binary.
6. Provide the Firebase test account created by `functions/scripts/bootstrap-apple-reviewer.mjs`.
7. Deploy Cloud Functions and ensure `system/runtimeConfig.appCheckAiSoftFailEnabled` is `true`
   for the review window.

Do not resubmit while either subscription is still in `Missing Metadata`, `Ready to Submit`, or
unattached to the app version.

## Reply Text

```text
Hello App Review,

Thank you for the review. We uploaded build 1.0 (10039) to address the outstanding items.

Guideline 5.2.3:
Build 10039 removes the Music and Video tabs and hides Spotify, YouTube, and social-discovery
surfaces from the review binary. The submitted build no longer provides access to third-party
audio/video streaming, catalog, or discovery services. We have also attached supporting
documentation in App Review Information for the app content and rights position.

Guideline 2.1(b):
The two auto-renewable subscriptions used by the app are configured, attached to this app version,
and submitted for review:

- Creator Monthly: com.skydown.ai.creator
- AI Studio Monthly: com.skydown.ai.studio

The membership sheet loads these native StoreKit products and displays App Store prices before
purchase.

Guideline 2.1(a):
Build 10039 fixes the AI request path for new reviewer accounts and release devices. New Apple,
Google, and email registrations now start with AI access enabled unless the user disables it, and
authenticated AI requests have a server-side App Check recovery path for review-device attestation
edge cases, so signed-in reviewers can initiate AI requests with an active internet connection.

Steps to test:
1. Open the app and sign in with the provided reviewer account, or create a new account.
2. Open AI.
3. Send a short text prompt.
4. Open AI Membership to view the Creator and AI Studio StoreKit subscription options.

Best regards,
22kydwn / Skydown
```
