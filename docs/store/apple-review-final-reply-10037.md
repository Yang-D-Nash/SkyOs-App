# Apple App Review Final Reply - Build 10037

Use this reply for the full app build `1.0 (10037)` after all manual App Store Connect items are
done.

Before sending, confirm:

- Build `1.0 (10037)` is selected for the iOS version.
- The subscription products are attached/submitted with the app version.
- App Store metadata no longer contains Android or Google Play references.
- The 5.2.3 evidence packet is attached in App Review Information.

```text
Hello App Review team,

Thank you for the review. We uploaded build 1.0 (10037).

Guideline 2.1(a) - Sign in with Apple:
Firebase Sign in with Apple is now enabled and configured. Build 10037 supports first-time Sign in
with Apple directly from the login screen, and new Apple ID users can complete account setup from
that flow.

Guideline 2.1(b) - In-App Purchases:
The app uses these auto-renewable subscription product IDs:
- com.skydown.ai.creator
- com.skydown.ai.studio

The associated subscription products have been completed in App Store Connect and attached/submitted
with this app version.

Steps to locate the In-App Purchases:
1. Launch the app.
2. Tap the AI tab.
3. Sign in with Apple if prompted.
4. Tap "View AI memberships".
5. Select the available membership option to open the App Store subscription purchase sheet.
6. Restore purchases and manage subscription are available from the same membership screen.

Guideline 2.3.10 - Accurate Metadata:
We revised the App Store metadata and removed Android and Google Play references from the App Store
listing.

Guideline 5.2.3 - Legal:
We attached documentation showing that the app's audio/video/catalog/discovery surfaces are limited
to our own curated/authorized artist group content. The media library is managed by us through
Firebase and is not an open third-party streaming catalog.

Spotify is used only through official developer/API flows for authorized artist-related surfaces. The
submitted app content library is controlled by the app/operator through Firebase. The app does not
download, save, convert, extract, rehost, or redistribute third-party audio/video files, and it does
not sell access to Spotify, YouTube, or any other third-party media catalog. Subscriptions unlock the
app's own AI/productivity membership features, not third-party media access.

The attached evidence includes Spotify Developer app configuration, app-managed artist/content group
context, and artist/rightsholder authorization for the content presented in the app.

Please let us know if any additional documentation is required.
```
