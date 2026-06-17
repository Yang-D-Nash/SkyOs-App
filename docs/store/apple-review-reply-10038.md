# Apple Review Reply - Build 10038

## Do This Before Submitting

1. Wait until build 10038 finished processing in App Store Connect.
2. Select build 10038 on the iOS version page.
3. Attach both auto-renewable subscriptions to the same app version:
   - `com.skydown.ai.creator`
   - `com.skydown.ai.studio`
4. Make sure each subscription is no longer `Missing Metadata`:
   - Availability set
   - Price set
   - Localization display name and description set
   - App Review screenshot uploaded
5. Confirm the Paid Apps Agreement is `Active` under Business.
6. Attach the 5.2.3 evidence pack in App Review Information.

Do not submit again while either subscription still says `Missing Metadata` or while the Paid Apps Agreement is not active.

## Reply Text

Hello App Review,

Thank you for the review. We uploaded build 1.0 (10038) to address the current review notes.

For Guideline 4, build 10038 revises the membership purchase interface for iPad so the content is easier to read and the controls are easier to interact with.

For Guideline 2.1(b), build 10038 loads the native StoreKit products directly for the membership plans and displays the App Store price in the membership sheet:

- Creator Monthly: `com.skydown.ai.creator`
- AI Studio Monthly: `com.skydown.ai.studio`

Steps to locate the memberships in the app:

1. Open the app.
2. Sign in or create an account.
3. Open the AI area.
4. Tap the AI Membership / membership upgrade control.
5. The Creator and Studio membership options are shown in the native membership sheet.

The auto-renewable subscriptions have been configured in App Store Connect and submitted with this app version. The Paid Apps Agreement is active for the account.

For Guideline 5.2.3, we attached documentation showing the app only uses authorized media and catalog content. The app's media library is curated through our Firebase backend and contains content for which we have permission from the relevant artists/rightsholders. The app does not provide unauthorized downloading or redistribution of third-party audio/video streams. Spotify is used through developer access for permitted catalog/discovery functionality, and YouTube is not used as a content source for the app's library.

Best regards,
22kydwn / Skydown
