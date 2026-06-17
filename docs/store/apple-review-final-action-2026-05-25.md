# Apple Review Action Plan - 2026-05-25

Review:

- App: `22kydwn`
- Version reviewed: `1.0 (10040)`
- Submission ID: `3b976f23-7763-4857-89a5-2b0e799086df`
- Open issues: Guideline `5.2.3`, Guideline `2.3.2`

## Guideline 5.2.3

Apple is asking for documentary evidence, not another technical explanation.

Attach a ZIP/PDF in App Review Information that contains:

1. Signed rights declaration from the app/operator.
2. Spotify Developer Dashboard screenshot for the Spotify app/client.
3. Spotify for Artists/team screenshot or artist/rightsholder proof, if Spotify artist/catalog
   surfaces are visible.
4. Firebase Console screenshot showing that the Firebase project/backend is controlled by the
   app/operator.
5. Firebase Storage/video proof or ownership statement for videos streamed by the app.
6. Shopify admin/store screenshot showing that the Shopify catalog/merch store is controlled by the
   app/operator.

The key message:

Firebase is first-party backend infrastructure. Spotify is official API/link integration. Shopify is
first-party commerce infrastructure. The app does not download, convert, extract, rehost, or sell
access to third-party media streams.

## Guideline 2.3.2

The current promoted In-App Purchase images are invalid because they are the same as the app icon
and duplicated between products.

Fastest fix:

- Delete the optional App Store promotional image from both subscriptions if the subscriptions do
  not need to be promoted on the App Store product page.

Alternative fix:

- Upload unique `1024 x 1024` PNG images:
  - `store-assets/in-app-purchases/creator-monthly-promotional-1024.png`
  - `store-assets/in-app-purchases/ai-studio-monthly-promotional-1024.png`

Do not delete the App Review screenshot. The App Review screenshot is different from the optional
App Store promotional image.

## App Review Reply

```text
Hello App Review team,

Thank you for the continued review.

Guideline 5.2.3:
We have attached documentary evidence for the app's audio/video/catalog/discovery surfaces. The
evidence includes an operator rights declaration, Spotify Developer Dashboard evidence,
Firebase project/backend control evidence, Firebase-hosted video/content ownership confirmation,
and Shopify store/catalog ownership evidence.

Firebase is our own backend/database and video delivery infrastructure for app-managed content.
It is not a third-party streaming catalog. Spotify is used only through our Spotify Developer app
and official Spotify API/link flows. Shopify is used only for our own commerce/catalog operations.

The app does not download, save, convert, extract, rehost, or redistribute Spotify, YouTube, or
other third-party provider media files. The app subscriptions unlock our own AI/productivity
features, not access to Spotify, YouTube, or any third-party media catalog.

Guideline 2.3.2:
We corrected the promoted In-App Purchase metadata. The previous promotional images that matched
the app icon and duplicated each other have been removed/replaced with unique promotional images
that represent each associated subscription product.

Please let us know if any additional documentation is required.

Best regards,
22kydwn / Skydown
```
