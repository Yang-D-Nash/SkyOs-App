# Apple Review Reply - Build 10042

Review context:

- Previous reviewed build: `1.0 (10041)`
- Replacement build to upload: build `10042`
- Submission ID: `3b976f23-7763-4857-89a5-2b0e799086df`
- Review date: `2026-06-02`
- Review device: `iPad Air 11-inch (M3)`, `iPadOS 26.5`
- Open issues: Guideline `2.1(a)`, Guideline `2.3.2`

## Console Actions Before Replying

1. Upload and select the new iOS build `10042`.
2. In App Store Connect, replace or remove the promoted In-App Purchase promotional images for:
   - `com.skydown.ai.creator`
   - `com.skydown.ai.studio`
3. If keeping promoted IAP images, use the unique assets:
   - `store-assets/in-app-purchases/creator-monthly-promotional-1024.png`
   - `store-assets/in-app-purchases/ai-studio-monthly-promotional-1024.png`
4. Keep the App Review screenshots separate from the optional App Store promotional images.
5. Run an iPad launch/navigation smoke on the uploaded build or a matching release archive.

## Reply Text

```text
Hello App Review team,

Thank you for the continued review.

For Guideline 2.1(a), we investigated the random unexpected close reported on iPad Air 11-inch (M3), iPadOS 26.5. We submitted a new build with additional launch stability hardening. The app no longer starts StoreKit subscription product loading or transaction listeners before the subscription configuration is available, and the Settings artist-page ordering path now tolerates duplicate remote/cached names without trapping. We also verified that the app remains a universal iPhone/iPad build.

For Guideline 2.3.2, we corrected the promoted In-App Purchase metadata. The previous promotional images that matched the app icon or duplicated each other have been removed or replaced with unique promotional images that represent each associated subscription product.

Please review the replacement build 10042. Let us know if you need any additional crash detail or reproduction notes.

Best regards,
22kydwn / Skydown
```
