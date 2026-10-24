import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { resolve } from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
const files = new Map([
  ['Skydown App/Views/AI/AIHistoryLoadingControls.swift', 80],
  ['Skydown App/Views/Chat/DirectChatComposer.swift', 100],
  ['Skydown App/Views/Shop/MerchFinalConfirmSheet.swift', 240],
  ['Skydown App/Views/Cart/SubView/CartSubmitBar.swift', 110],
  ['Skydown App/Views/Cart/SubView/CartCheckoutRecoveryCard.swift', 80],
  ['Skydown App/Views/Music/MusicCatalogSongRow.swift', 100],
  ['Skydown App/Views/Music/MusicCatalogControls.swift', 70],
  ['Skydown App/Utilities/Design/SkydownDestinationCard.swift', 100],
  ['Skydown App/Utilities/Design/SkydownDestinationTokens.swift', 60],
  ['Skydown App/Views/Music/VideoCatalogControls.swift', 120],
  ['Skydown App/Views/Music/VideoCategoryRail.swift', 100],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/VideoCategoryRail.kt', 100],
  ['Skydown App/Views/Music/ArtistVideoCatalogSection.swift', 110],
  ['Skydown App/Views/Music/VideoCatalogEditor.swift', 100],
  ['Skydown App/Views/Shop/MerchBuyerSelection.swift', 100],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/MerchBuyerPickers.kt', 100],
  ['Skydown App/Views/Home/ProjectInquiryHandoffSection.swift', 100],
  ['Skydown App/Views/Home/HomeHorizonStatement.swift', 80],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/HomeHorizonStatement.kt', 80],
  ['Skydown App/Views/Settings/SettingsRootNavigation.swift', 90],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/SettingsAreaNavigation.kt', 100],
  ['Skydown App/Utilities/Design/SkydownToolbarAction.swift', 80],
  ['Skydown App/Views/Music/NicmaProfileSwitcher.swift', 100],
  ['Skydown App/Views/Shop/ShopCollectionWaitingView.swift', 100],
  ['Skydown App/Views/Shop/ShopLandingCuratedModule.swift', 210],
  ['Skydown App/Views/Shop/ShopEditorialArtwork.swift', 80],
  ['Skydown App/Views/Music/ProducedWithArtistRow.swift', 180],
  ['Skydown App/Views/Music/CollaborationSocialActions.swift', 100],
  ['Skydown App/Views/Music/CollaborationPortfolio.swift', 130],
  ['Skydown App/Views/Music/PortfolioWorkRow.swift', 100],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/PortfolioWorkRow.kt', 100],
  ['Skydown App/Views/Music/VideoEquipmentDetailSheet.swift', 110],
  ['Skydown App/Views/Music/VideoFocusDetails.swift', 90],
  ['Skydown App/Views/Music/VideoClipSelectionRow.swift', 90],
  ['Skydown App/Views/Music/StudioServiceMenu.swift', 100],
  ['Skydown App/Views/Music/MusicPreviewTrackRow.swift', 120],
  ['Skydown App/Views/Music/MusicRelatedVideoPicker.swift', 100],
  ['androidApp/src/main/java/com/nash/skyos/ui/component/MusicRelatedVideoPicker.kt', 100],
  ['Skydown App/Views/Music/MusicListeningStage.swift', 150],
  ['Skydown App/Views/Music/MusicArtistSelector.swift', 100],
  ['Skydown App/Utilities/Design/SkydownScreenBackground.swift', 60],
  ['Skydown App/Utilities/Design/SkydownScreenHeading.swift', 70],
  ['Skydown App/Views/AI/AgentNoteDetailSheet.swift', 150],
  ['Skydown App/ViewModels/AI/AgentNoteDraftStore.swift', 100],
  ['Skydown App/Views/Profile/ProfileStatusComponents.swift', 100],
  ['Skydown App/Views/Profile/ProfileIdentityComponents.swift', 160],
  ['Skydown App/Views/Profile/ProfileGalleryGrid.swift', 150],
  ['Skydown App/Views/Profile/ProfileGalleryViewer.swift', 150],
  ['Skydown App/Views/AI/AIUsageNotices.swift', 100],
  ['Skydown App/Views/AI/AIMembershipPlanCard.swift', 80],
  ['Skydown App/Views/AI/NativeAIMembershipSheet.swift', 250],
  ['Skydown App/Views/AI/AIMembershipEntrySheets.swift', 80],
  ['Skydown App/Views/ProductionCalculator/ProductionLeadCaptureSheet.swift', 250],
  ['Skydown App/Views/ProductionCalculator/ProductionLeadFormComponents.swift', 120],
  ['Skydown App/Utilities/Design/SkydownPremiumTextInput.swift', 130],
]);
const errors = [];
for (const [file, budget] of files) {
  const source = readFileSync(resolve(root, file), 'utf8');
  if (source.split('\n').length > budget) errors.push(`${file}: exceeds focused UI budget ${budget}`);
  if (/^import Firebase\w*/m.test(source) || /\b(Firestore|Functions|URLSession)\s*\./.test(source) || /\b(invokeCallable|addSnapshotListener)\s*\(/.test(source)) {
    errors.push(`${file}: infrastructure does not belong in extracted presentation components`);
  }
}
// Legacy roots retain orchestration; these are migration ceilings, not clean-layer assertions.
for (const [file, budget] of [
  ['Views/Cart/CartView.swift', 1800],
  ['Views/Profile/ProfileView.swift', 900], ['Views/AI/AIView.swift', 1750],
  ['Views/AI/AgentView.swift', 3500], ['Views/Support/AppSupportRequestSheet.swift', 320],
]) {
  const source = readFileSync(resolve(root, 'Skydown App', file), 'utf8');
  if (source.split('\n').length > budget) errors.push(`${file}: legacy root exceeds migration ceiling ${budget}`);
}
if (errors.length) {
  process.stderr.write(`${errors.join('\n')}\n`);
  process.exitCode = 1;
} else {
  process.stdout.write('Screen component boundaries OK (static only; no functional or visual acceptance).\n');
}
