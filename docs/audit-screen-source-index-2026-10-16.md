# Index der iOS-Viewdeklarationen und Präsentationsstellen

Automatisch aus dem lokalen Swift-Quelltext am 16.10.2026 erfasst. Das ist ein Suchindex, kein Beweis von Erreichbarkeit, Vollständigkeit dynamischer Routen oder Laufzeitverhalten. Viewbausteine sind nicht automatisch eigenständige Screens. `.sheet`/Dialogaufrufe können mehrere Ziele enthalten; daher keine künstliche Gesamtzahl abgenommener Screens.

## Skydown App/Views/AI/AIConversationSessionViews.swift

Views: AIConversationSessionStrip, AIConversationSessionsSheet, AIConversationSessionRow.


## Skydown App/Views/AI/AIMembershipEntrySheets.swift

Views: AIMembershipSheet, AgentMembershipSheet.


## Skydown App/Views/AI/AIMembershipPlanCard.swift

Views: AIMembershipPlanCard.


## Skydown App/Views/AI/AIUsageNotices.swift

Views: AIUsageReasonCard, AILowerCostNotice, AIRetryNotice.


## Skydown App/Views/AI/AIView.swift

Views: AIView, AIWelcomePanel, AIPlanPreviewCard, AIRevenueUsageCard, AIDecisionTransparencyCard, AIEmptyStateHeader, AIStatusChip, AIDisabledCard, AIQuickPromptCard, AIVisualPromptCard, AIMessageBubble, AIGeneratedVisualViewer, AIThreadFollowUpBar, AIPromptFab, AIInlineNotice, AIPromptComposerSheet, AIBadge, AISessionSignalCard.

- Zeile 42: `.sheet(isPresented: $showingPromptComposer) {`
- Zeile 70: `.sheet(isPresented: $showingConversationSessions) {`
- Zeile 93: `.confirmationDialog(`
- Zeile 1002: `.sheet(isPresented: $showingShareSheet) {`
- Zeile 1005: `.fullScreenCover(isPresented: $showingImageViewer) {`
- Zeile 1089: `.sheet(isPresented: $showingShareSheet) {`

## Skydown App/Views/AI/AgentNoteDetailSheet.swift

Views: AgentNoteDetailSheet.

- Zeile 58: `.confirmationDialog(AppLocalized.text("notes.delete.confirm", fallback: "Delete this note?"), isPresented: $confirmDelete, titleVisibility: .visible) {`
- Zeile 64: `.confirmationDialog(AppLocalized.text("notes.discard.confirm", fallback: "Discard unsaved changes?"), isPresented: $confirmDiscard, titleVisibility: .visible) {`

## Skydown App/Views/AI/AgentView.swift

Views: AgentView, AgentPlanPreviewCard, AgentRevenueUsageCard, AgentEmptyStateHeader, AgentStatusChip, AgentTheaterPhaseStrip, AgentProductivityDockCard, AgentFeatureStatusCard, AgentTaskSectionCard, AgentNoteSectionCard, AgentDisabledCard, AgentPromptFab, AgentAccessibilityMarker, AgentThreadFollowUpBar, SocialHandleTextField, AgentPromptComposerSheet, AgentInlineErrorCard, AgentQuickPromptCard, AgentMessageBubble, AgentStructuredResultsView, AgentImageResultCard, AgentVideoResultCard, AgentInlineVideoPlayer, AgentAudioResultCard, AgentInlineAudioPlayer, AgentFileResultCard, AgentLinkResultCard, AgentOpenResultButton, AgentTableResultCard, AgentTableRow, AgentHTMLResultCard, AgentFallbackResultCard, AgentFallbackResultText, AgentWorkflowResultCard.

- Zeile 74: `.sheet(isPresented: $showingPromptComposer) {`
- Zeile 129: `.sheet(isPresented: $showingConversationSessions) {`
- Zeile 152: `.sheet(isPresented: $showingTaskSurface) {`
- Zeile 255: `.sheet(isPresented: $showingNoteSurface) {`
- Zeile 350: `.sheet(item: $selectedNote) { note in`
- Zeile 383: `.confirmationDialog(`
- Zeile 2431: `.sheet(isPresented: $showingShareSheet) {`

## Skydown App/Views/AI/NativeAIMembershipSheet.swift

Views: NativeAIMembershipSheet.


## Skydown App/Views/AI/PremiumPromptSheetChrome.swift

Views: PremiumPromptSheetHeader, PremiumPromptSectionHeader, PremiumPromptProgressBanner, PremiumPromptPrimaryButton.


## Skydown App/Views/Cart/CartView.swift

Views: CartView, PricingSummaryCard, PaymentMethodSelectionCard, SelectedPaymentMethodInfoCard, CartHeroCard, CartHandoverStrip, CartItemCard, CartInputField, CartOptionalRevealButton, CartCheckoutConfirmSheet, CartCheckoutSafetyZone, CartSubmitBar, CartBadge.

- Zeile 583: `.sheet(item: activePresentedSheetBinding) { sheet in`
- Zeile 596: `.sheet(isPresented: $showCheckoutConfirmSheet) {`

## Skydown App/Views/Cart/SubView/CartItemSectionView.swift

Views: CartItemSectionView.


## Skydown App/Views/Cart/SubView/ContactSectionView.swift

Views: ContactSectionView.


## Skydown App/Views/Cart/SubView/MerchandiseDetailView.swift

Views: MerchandiseDetailView, MerchDetailHeroCard, MerchVariantPill, MerchCheckoutConfidenceStrip, MerchFinalConfirmSheet, MerchDetailHeroImage, MerchDetailFullscreenGalleryView, MerchGalleryImage, MerchDetailReadinessStrip, MerchDetailTrustModule, MerchDetailBadge.

- Zeile 543: `.sheet(isPresented: $showingConfirmSheet) {`
- Zeile 581: `.fullScreenCover(isPresented: $showingFullscreenGallery) {`

## Skydown App/Views/Cart/SubView/SubmitSectionView.swift

Views: SubmitSectionView.

- Zeile 34: `.confirmationDialog(`

## Skydown App/Views/Home/HomeFounderBriefingResultSheet.swift

Views: FounderBriefingResultSheet, FounderBriefingReadableBody.

- Zeile 126: `.sheet(isPresented: $showsShareSheet) {`
- Zeile 129: `.confirmationDialog(`

## Skydown App/Views/Home/HomeFullscreenVideoViewer.swift

Views: HomeFullscreenVideoViewer.


## Skydown App/Views/Home/HomeHero.swift

Views: HomeMapBackdrop, HomeBackdropHalo, HomeHeroIntroCard.


## Skydown App/Views/Home/HomeMediaCluster.swift

Views: HomeMediaCluster, HomeLatestReleaseCard, HomeLatestVideoCard, HomeActionButton.


## Skydown App/Views/Home/HomeMediaSections.swift

Views: HomeMediaClusterSection, HomeLiveSignalSection.


## Skydown App/Views/Home/HomeOwnerWorkflowSection.swift

Views: HomeOwnerWorkflowSection.


## Skydown App/Views/Home/HomeProductivityComposerSheets.swift

Views: HomeReminderComposerSheet, HomeTaskComposerSheet, HomeNoteComposerSheet.


## Skydown App/Views/Home/HomeProductivityControls.swift

Views: HomeSectionEyebrow, HomeRecoveryInlineBanner, HomeCollapsedMetricChip, HomeQuickActionButton.


## Skydown App/Views/Home/HomeProductivityManagementSheets.swift

Views: HomeManageableItemRow, HomeReminderManagerSheet, HomeTaskManagerSheet, HomeNoteManagerSheet.


## Skydown App/Views/Home/HomeProductivityMutationFeedback.swift

Views: keine direkte Deklaration erfasst.

- Zeile 18: `.alert(`

## Skydown App/Views/Home/HomeProductivityOverviewSection.swift

Views: HomeProductivityOverviewSection.


## Skydown App/Views/Home/HomeProductivityRows.swift

Views: HomeTaskProductivityRow, HomeProductivityRow, HomeCountBadge.


## Skydown App/Views/Home/HomeServicesOverview.swift

Views: HomeServicesOverview.

- Zeile 80: `.sheet(isPresented: $showsProjectDraft) { ProjectInquiryDraftSheet() }`

## Skydown App/Views/Home/HomeSignals.swift

Views: HomeSectionBanner, HomeStatusCapsule, HomeDailyOpsStrip, HomeCommandDockStrip, HomeLiveSignalSurface.


## Skydown App/Views/Home/HomeUtilityRow.swift

Views: HomeUtilityRow, HomeArtistSocialLinksRow.


## Skydown App/Views/Home/HomeView.swift

Views: HomeView, HomeViewContent.

- Zeile 357: `.sheet(item: activePresentedSheetBinding) { sheet in`
- Zeile 420: `.fullScreenCover(item: $originalVideoViewerTarget) { target in`
- Zeile 423: `.fullScreenCover(item: $fullscreenVideoTarget) { target in`
- Zeile 439: `.sheet(item: $briefingStore.presentation) { presentation in`
- Zeile 448: `.alert(`

## Skydown App/Views/Home/ProjectInquiryDraftSheet.swift

Views: ProjectInquiryDraftSheet.

- Zeile 100: `.confirmationDialog(copy("discard", "Discard unsaved changes?"), isPresented: $confirmClose, titleVisibility: .visible) {`
- Zeile 105: `.alert(copy("delete_confirm", "Delete the saved draft and unsaved changes on this device? This cannot be undone."), isPresented: $confirmDelete) {`

## Skydown App/Views/LaunchScreenView.swift

Views: LaunchScreenView.


## Skydown App/Views/LogIn/LogInView.swift

Views: LoginView, SocialSignInConsentSheet.

- Zeile 188: `.sheet(isPresented: $showingRegistrationSheet) {`
- Zeile 225: `.sheet(item: $pendingSocialProvider) { provider in`

## Skydown App/Views/LogIn/SubView/RegistrationSheet.swift

Views: RegistrationSheet, AIDataSharingDisclosure.

- Zeile 243: `.sheet(item: $activeLegalDocument) { document in`

## Skydown App/Views/MainTabView.swift

Views: MainTabView, DeferredSettingsPresentation, AppSessionToolbarActions, SessionToolbarIconButton, AIHubView, AIHubAgentWarmupView, VideoHubTabView, AIHubLoginCard, AIHubRestrictedCard, AIHubCompactHeader, AIWorkflowWorkspaceCard, AIWorkflowStepRow, AIHubBadge.

- Zeile 164: `.sheet(item: activeModalBinding) { modal in`
- Zeile 1061: `.sheet(`

## Skydown App/Views/Music/ArtistPageView.swift

Views: ArtistPageView, ArtistPageAvatar, ArtistPageBadge, ArtistSectionBanner, ArtistSupportMessage, ArtistInfoMetric, ArtistPageInputField, ArtistPageMultilineInput.

- Zeile 358: `.confirmationDialog("Änderungen verwerfen?", isPresented: $confirmsDiscard, titleVisibility: .visible) {`
- Zeile 403: `.sheet(item: activePresentedSheetBinding) { sheet in`

## Skydown App/Views/Music/CollaborationSocialActions.swift

Views: CollaborationSocialActions.


## Skydown App/Views/Music/MusicArtistSelector.swift

Views: MusicArtistSelector.


## Skydown App/Views/Music/MusicHubPresentation.swift

Views: ShellActionCard, MusicHubStatusCard.


## Skydown App/Views/Music/MusicListeningStage.swift

Views: MusicListeningStage.


## Skydown App/Views/Music/MusicPreviewTrackRow.swift

Views: MusicPreviewTrackRow.


## Skydown App/Views/Music/MusicView.swift

Views: MusicView.

- Zeile 249: `.sheet(item: activePresentedSheetBinding) { sheet in`

## Skydown App/Views/Music/NicmaProducerView.swift

Views: NicmaProducerView.


## Skydown App/Views/Music/NicmaProfileSwitcher.swift

Views: NicmaProfileSwitcher.


## Skydown App/Views/Music/ProducedWithArtistRow.swift

Views: ProducedWithArtistRow.


## Skydown App/Views/Music/StudioServiceMenu.swift

Views: StudioServiceMenu.


## Skydown App/Views/Music/SubView/MusicSharedComponents.swift

Views: MusicArtworkThumbnail, MusicArtistDiscoveryCard, MusicBadge, MusicInstagramHubCard, NicmaProducerPriceCard, NicmaUploadField, NicmaSelectedFileRow, SkydownKeyboardDismissAccessory.


## Skydown App/Views/Music/SubView/SpotifyEmbedPlayerView.swift

Views: SpotifyEmbedPlayerView.


## Skydown App/Views/Music/SubView/TrackView.swift

Views: TrackView, TrackTag.

- Zeile 253: `.sheet(isPresented: $showSpotifyPlayer) {`

## Skydown App/Views/Music/SubView/YouTubeEmbedPlayerView.swift

Views: YouTubeEmbedPlayerView.


## Skydown App/Views/Music/VideoClipSelectionRow.swift

Views: VideoClipSelectionRow.


## Skydown App/Views/Music/VideoEquipmentDetailSheet.swift

Views: VideoEquipmentDetailSheet.


## Skydown App/Views/Music/VideoFocusDetails.swift

Views: VideoFocusDetails.


## Skydown App/Views/Music/VideoHubView.swift

Views: VideoHubView, YouTubeLinkPreviewCard, VideoHubLibraryRow, VideoOwnerEditPanel, VideoReelViewer, ReelProgressRail, VideoEquipmentCard, VideoHubQuickActionDock, VideoEquipmentRow, VideoYouTubeRow, VideoPublicConfigEditorCard, SkydownSelectedVideoRow, SkydownOriginalVideoDestinationView, SkydownVideoFullscreenCloseButton, SkydownVideoFullscreenControlBar, SkydownVideoFullscreenIconButton, SkydownViewerToolbarButton, SkydownManagedBrowserView.

- Zeile 246: `.sheet(item: activePresentedSheetBinding) { sheet in`
- Zeile 252: `.sheet(item: $selectedEquipmentItem) { item in`
- Zeile 258: `.sheet(isPresented: $showingAdminEditor, onDismiss: {`
- Zeile 312: `.fullScreenCover(isPresented: $showingReelViewer) {`
- Zeile 320: `.fullScreenCover(item: $originalViewerTarget) { target in`
- Zeile 2661: `.sheet(item: $pendingUploadTarget) { target in`

## Skydown App/Views/Music/ZweizweiTabView.swift

Views: ZweizweiTabView.


## Skydown App/Views/Orders/OrderView.swift

Views: OrderView.


## Skydown App/Views/Orders/OrdersDetailComponents.swift

Views: OrderMetaBlock, OrdersBadge.


## Skydown App/Views/Orders/OrdersOrderCard.swift

Views: OrdersOrderCard.


## Skydown App/Views/Orders/OrdersOverviewComponents.swift

Views: OrdersHeroCard, OrdersPostCheckoutStrip.


## Skydown App/Views/ProductionCalculator/ProductionCalculatorView.swift

Views: ProductionCalculatorView, ProductionCalculatorProgressHeader, ProductionProgressStepPill, ProductionCalculatorQuestionHeader, ProductionMiniBadge, ProductionClientSegmentStep, ProductionClientSegmentCard, ProductionProjectTypeStep, ProductionSegmentInsightCard, ProductionProjectTypeCard, ProductionShootDaysStep, ProductionExtrasStep, ProductionExtraCard, ProductionPriceBadge, ProductionSelectedSignal, ProductionDayRail, ProductionResultStep, ProductionBudgetComfortCard, ProductionNextStepsCard, ProductionResultMetricStrip, ProductionResultMetric, ProductionQuoteLineRow, ProductionOptionIcon, ProductionAnimatedPriceText, ProductionCalculatorStickyCTA, ProductionCalculatorEntryCard, ProductionCalculatorEntryPill.

- Zeile 90: `.sheet(isPresented: $showingLeadCapture) {`
- Zeile 102: `.alert("Anfrage gesendet", isPresented: $showingLeadConfirmation) {`

## Skydown App/Views/ProductionCalculator/ProductionLeadCaptureSheet.swift

Views: ProductionLeadCaptureSheet.


## Skydown App/Views/ProductionCalculator/ProductionLeadFormComponents.swift

Views: ProductionInlineStatusMessage, ProductionLeadSummaryMetric, ProductionLeadField, ProductionLeadMessageField, ProductionConsentToggle.


## Skydown App/Views/Profile/ProfileGalleryGrid.swift

Views: ProfileGalleryEmptyState, ProfileMediaGridTile.


## Skydown App/Views/Profile/ProfileGalleryViewer.swift

Views: ProfileGalleryMediaViewerSheet.


## Skydown App/Views/Profile/ProfileIdentityComponents.swift

Views: ProfileAvatarView, ProfileMetaPill, ProfileLinkPill, ProfileCompactActionPill.


## Skydown App/Views/Profile/ProfileStatusComponents.swift

Views: ProfileUploadStatusCard, ProfileMetricCard, ProfileHistoryRow.


## Skydown App/Views/Profile/ProfileView.swift

Views: ProfileView.

- Zeile 118: `.sheet(item: $pendingImagePickerTarget) { target in`
- Zeile 123: `.fullScreenCover(item: $galleryPreviewTarget) { target in`
- Zeile 128: `.confirmationDialog(`

## Skydown App/Views/Settings/AISubscriptionPricingCard.swift

Views: AISubscriptionPricingCard.


## Skydown App/Views/Settings/BankTransferSettingsCard.swift

Views: BankTransferSettingsCard.


## Skydown App/Views/Settings/NativeAISubscriptionStatusCard.swift

Views: NativeAISubscriptionStatusCard.


## Skydown App/Views/Settings/OwnerCommandCenterCard.swift

Views: OwnerCommandCenterCard, OwnerCommandSignalButton.


## Skydown App/Views/Settings/OwnerHubView.swift

Views: OwnerHubView, OwnerHubMetricCard.


## Skydown App/Views/Settings/PaymentProviderSettingsCard.swift

Views: PaymentProviderSettingsCard.


## Skydown App/Views/Settings/SettingsAdminAccountHeader.swift

Views: SettingsAdminAccountHeader.


## Skydown App/Views/Settings/SettingsAdminWorkspaceNavigation.swift

Views: SettingsCommerceAreaPicker, SettingsAdminWorkspaceChip, SettingsAdminWorkspaceListRow, SettingsAdminWorkspaceSidebarButton, SettingsAdminWorkspaceSummaryCard.


## Skydown App/Views/Settings/SettingsArtistPageCard.swift

Views: SettingsArtistPageCard.


## Skydown App/Views/Settings/SettingsArtistPageCreateCard.swift

Views: SettingsArtistPageCreateCard.


## Skydown App/Views/Settings/SettingsHeroCard.swift

Views: SettingsHeroCard.


## Skydown App/Views/Settings/SettingsInputFields.swift

Views: SettingsFormInputField, SettingsSecureInputField, SettingsMultilineInputField, SettingsFieldTitle.


## Skydown App/Views/Settings/SettingsProfileEditorCard.swift

Views: SettingsProfileEditorCard.


## Skydown App/Views/Settings/SettingsRootNavigation.swift

Views: SettingsRootNavigation.


## Skydown App/Views/Settings/SettingsStatusComponents.swift

Views: SettingsInlineStatusStrip, SettingsUtilityRow, SettingsStatusCard.


## Skydown App/Views/Settings/SettingsSurfaceComponents.swift

Views: SettingsToggleCard, AppearanceChoiceCard, SettingsBadge, SettingsLockedHintCard.


## Skydown App/Views/Settings/SettingsView.swift

Views: SettingsView, SettingsAdminRoleGuideCard, SettingsAdminUserCard.

- Zeile 1001: `.sheet(item: activePresentedSheetBinding) { sheet in`
- Zeile 1005: `.alert(item: $activeAlert) { alert in`

## Skydown App/Views/Settings/StripeBackendSecretsCard.swift

Views: StripeBackendSecretsCard.


## Skydown App/Views/Settings/SubView/PolicyView.swift

Views: PolicyView.


## Skydown App/Views/Settings/SubView/SettingsMembershipCommandCenterView.swift

Views: SettingsMembershipCommandCenterView, SettingsInputField.


## Skydown App/Views/Shop/ManualMerchFulfillmentEditor.swift

Views: ManualMerchFulfillmentEditor.

- Zeile 117: `.confirmationDialog("Nicht gespeicherte Eingaben verwerfen und Serverstand laden?", isPresented: $confirmReload, titleVisibility: .visible) {`

## Skydown App/Views/Shop/ManualMerchFulfillmentHistorySection.swift

Views: ManualMerchFulfillmentHistorySection.


## Skydown App/Views/Shop/ManualMerchOrderCard.swift

Views: ManualMerchOrderCard.


## Skydown App/Views/Shop/ManualMerchOrdersView.swift

Views: ManualMerchOrdersView.


## Skydown App/Views/Shop/MerchAdminComponents.swift

Views: MerchAdminProductRow, MerchAdminImage, MerchAdminCategoryRow.


## Skydown App/Views/Shop/MerchCatalogAdminView.swift

Views: MerchCatalogAdminView.

- Zeile 166: `.sheet(item: $productDraft) { product in`
- Zeile 171: `.sheet(isPresented: $isImportPresented) {`
- Zeile 174: `.sheet(item: $categoryDraft) { category in`
- Zeile 179: `.confirmationDialog(pendingProducts.isEmpty ? "Kategorien löschen?" : "Pieces archivieren?", isPresented: Binding(`
- Zeile 189: `.alert("Katalog konnte nicht aktualisiert werden", isPresented: Binding(`

## Skydown App/Views/Shop/MerchCategoryEditor.swift

Views: MerchCategoryEditor.

- Zeile 79: `.alert("Speichern fehlgeschlagen", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {`

## Skydown App/Views/Shop/MerchCollectionImportView.swift

Views: MerchCollectionImportView.


## Skydown App/Views/Shop/MerchEditorAreaPicker.swift

Views: MerchEditorAreaPicker.


## Skydown App/Views/Shop/MerchEditorDiscardButton.swift

Views: MerchEditorDiscardButton.

- Zeile 16: `.confirmationDialog("Ungespeicherte Änderungen verwerfen?", isPresented: $asksToDiscard, titleVisibility: .visible) {`

## Skydown App/Views/Shop/MerchFinancialViews.swift

Views: MerchFinancialSummaryCard, MerchFinancialRow.


## Skydown App/Views/Shop/MerchPricingPlanner.swift

Views: MerchPricingPlanner.


## Skydown App/Views/Shop/MerchProductEditor.swift

Views: MerchProductEditor.

- Zeile 319: `.alert("Speichern fehlgeschlagen", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {`

## Skydown App/Views/Shop/MerchRetailPriceProposalSection.swift

Views: MerchRetailPriceProposalSection.

- Zeile 26: `.confirmationDialog("Entwurfspreise ersetzen?", isPresented: $confirmsReplacement, titleVisibility: .visible) {`

## Skydown App/Views/Shop/MerchSizeGuideEditor.swift

Views: MerchSizeGuideEditor.


## Skydown App/Views/Shop/MerchSizeGuideView.swift

Views: MerchSizeGuideView.


## Skydown App/Views/Shop/MerchStoreApprovalSection.swift

Views: MerchStoreApprovalSection.

- Zeile 24: `.confirmationDialog("Prüfung verbindlich bestätigen?", isPresented: $confirmsSave, titleVisibility: .visible) {`

## Skydown App/Views/Shop/MerchVariantEditor.swift

Views: MerchVariantEditor.


## Skydown App/Views/Shop/MerchVariantReleaseSection.swift

Views: MerchVariantReleaseSection.

- Zeile 23: `.confirmationDialog("Alle Varianten freigeben?", isPresented: $confirmsRelease, titleVisibility: .visible) {`

## Skydown App/Views/Shop/ShopCollectionWaitingView.swift

Views: ShopCollectionWaitingView.


## Skydown App/Views/Shop/ShopEditorialArtwork.swift

Views: ShopEditorialArtwork.


## Skydown App/Views/Shop/ShopLandingCuratedModule.swift

Views: ShopLandingCuratedModule.


## Skydown App/Views/Shop/ShopView.swift

Views: ShopView, ShopClosedScreen, ShopHeroCard, ShopWelcomeQuickEntryCard, ShopCollectionLanePage, ShopHeroMetricTile, ShopAdminControlsPanel, ShopMerchOpeningBlock, ShopBrowseEntryHint, ShopInfoCard, ShopBadge.

- Zeile 371: `.sheet(item: $selectedItem) { item in`
- Zeile 381: `.sheet(isPresented: $isCatalogAdminPresented, onDismiss: { viewModel.fetchData() }) {`

## Skydown App/Views/Shop/SubView/MerchandiseCollabNavigator.swift

Views: MerchandiseCollabSidebar, MerchandiseCollabQuickGrid, MerchandiseCollabCarousel, MerchandiseCollabSelectionCard, MerchandiseCollabSidebarButton, MerchandiseCollabFocusMetric, MerchandiseCollabMetaPill.


## Skydown App/Views/Shop/SubView/MerchandiseItemView.swift

Views: MerchandiseItemView, MerchCatalogThumbImage, MerchGalleryImage, MerchandiseFullscreenGalleryView, MerchInfoBadge.

- Zeile 106: `.fullScreenCover(isPresented: $showingFullscreenGallery) {`

## Skydown App/Views/Shop/SubView/MerchandiseRowView.swift

Views: MerchandiseRowView.


## Skydown App/Views/Shop/SubscriptionReviewAdminView.swift

Views: ProjectNotificationAdminView, SubscriptionReviewAdminView.


## Skydown App/Views/SkydownLaunchArrivalView.swift

Views: SkydownLaunchArrivalView.


## Skydown App/Views/Support/AppSupportRequestSheet.swift

Views: AppSupportRequestSheet, AppSupportField, AppSupportMessageField, AppSupportInlineMessage.


## Skydown App/Views/Toast/ToastView.swift

Views: ToastView.
