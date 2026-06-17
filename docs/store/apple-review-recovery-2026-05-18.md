# Apple Review Recovery - 2026-05-18

Submission:

- Submission ID: `3b976f23-7763-4857-89a5-2b0e799086df`
- Reviewed build: `1.0 (10034)`
- Next build to upload: `1.0.0 (10035)`
- Bundle ID: `com.skydown.ios`

## What Was Fixed In The App

- Guideline 4.8: Added Sign in with Apple as an equivalent login option next to Google sign-in.
- Guideline 2.3.10: Removed Android references from App Store listing copy.
- Build number bumped from `10034` to `10035`.
- Release archive `build/ios/22kydwn-1.0.0-10035-20260518.xcarchive` was created successfully with `-allowProvisioningUpdates`.
- Build `10035` was uploaded to App Store Connect successfully on 2026-05-18; App Store Connect still needs to finish processing before it can be selected for the version.

## Manual App Store Connect Checklist

### 1. Sign in with Apple

- Apple Developer -> Certificates, Identifiers & Profiles -> Identifier `com.skydown.ios`.
- Enable `Sign in with Apple`.
- Make sure automatic signing has a fresh provisioning profile with the capability.
- Firebase Console -> Authentication -> Sign-in method -> Apple provider enabled/configured.

### 2. Paid Apps Agreement

- App Store Connect -> Business -> Agreements.
- Confirm the Paid Apps Agreement is active.
- If the agreement is missing, accept it before resubmitting.

### 3. Subscriptions / In-App Purchases

- App Store Connect -> app -> Features -> Subscriptions.
- Create or complete the subscription group.
- Create/complete products matching the app config exactly:
  - `com.skydown.ai.creator`
  - `com.skydown.ai.studio`
- Add required metadata for each product:
  - reference name
  - display name
  - description
  - pricing
  - localization
  - App Review screenshot
- Suggested existing review screenshot: `screenshots/final/ipad/07-membership.png`.
- Attach/submit the subscriptions with the new app version before submitting the app build.

### 4. App Store Metadata

- Use the cleaned App Store copy from `docs/store/app-store.md`.
- Do not include Android, Google Play, or third-party platform wording in App Store Connect metadata.

### 5. Third-Party Rights Evidence

Upload documentary evidence in App Review Information for every third-party audio/video/catalog/discovery surface in the app.

Use the prepared evidence packet:

- `docs/store/apple-review-5.2.3-evidence-pack.md`
- `docs/store/artist-rights-authorization-template.md`

Prepare at least one of these:

- rights-holder letter or license agreement covering music/video/catalog use in the app
- Spotify/YouTube channel or artist ownership screenshots
- label/artist authorization for ZweiZwei / Skydown Entertainment content
- explanation that the app only presents owned/authorized embedded content and does not provide a general third-party streaming catalog

If rights evidence cannot be provided, remove or hide the third-party streaming/discovery features from the review build.

## Build Commands

Create the release archive:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild \
  -allowProvisioningUpdates \
  -project "Skydown App.xcodeproj" \
  -scheme "Skydown App" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "build/ios/22kydwn-1.0.0-10035-20260518.xcarchive" \
  archive
```

Upload to App Store Connect:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild \
  -allowProvisioningUpdates \
  -exportArchive \
  -archivePath "build/ios/22kydwn-1.0.0-10035-20260518.xcarchive" \
  -exportOptionsPlist "build/ios/ExportOptions-app-store-upload-10035.plist" \
  -exportPath "build/ios/upload-10035"
```

## App Review Reply Draft

```text
Hello App Review team,

Thank you for the review.

For Guideline 4.8, we added Sign in with Apple as an equivalent login option. The app now offers Sign in with Apple next to the existing third-party login flow.

For Guideline 2.1(b), we completed the subscription setup in App Store Connect, attached/submitted the in-app purchase products for review, and uploaded a new binary build 1.0.0 (10035). We also confirmed that the app uses the App Store Connect product identifiers configured for the subscriptions.

For Guideline 2.3.10, we revised the App Store metadata and removed Android references from the App Store listing.

For Guideline 5.2.3, we attached documentation in App Review Information showing that we have the required rights/permissions for the audio/video/catalog content shown in the app. The app does not provide unauthorized access to a general third-party streaming catalog.

Please let us know if any additional information is needed.
```
